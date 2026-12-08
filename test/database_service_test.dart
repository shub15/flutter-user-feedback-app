import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:user_feedback/data/models/feedback_entry.dart';
import 'package:user_feedback/data/models/media.dart';
import 'package:user_feedback/data/models/owner.dart';
import 'package:user_feedback/data/services/database_service.dart';

void main() {
  sqfliteFfiInit();

  late DatabaseService database;

  setUp(() async {
    database = DatabaseService(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await database.init();
  });

  tearDown(() async {
    await database.close();
  });

  FeedbackEntry entry({
    String ownerUid = 'owner-1',
    String issue = 'Login fails',
    DateTime? createdAt,
    List<StoredMedia> media = const <StoredMedia>[],
  }) {
    return FeedbackEntry(
      ownerUid: ownerUid,
      ownerName: 'Owner One',
      ownerEmail: 'owner@echo.app',
      userName: 'Aarav Mehta',
      userEmail: 'aarav@company.com',
      userContact: '+91 98765 43210',
      deviceModel: 'Pixel 9',
      deviceOs: 'Android 16',
      issueTitle: issue,
      description: 'Signing in with Google returns to the login screen.',
      media: media,
      createdAt: createdAt ?? DateTime(2026, 12, 6, 10),
    );
  }

  test('persists and restores the device owner', () async {
    const Owner owner = Owner(
      uid: 'owner-1',
      name: 'Owner One',
      email: 'owner@echo.app',
    );

    await database.upsertOwner(owner);
    final Map<String, Object?>? row = await database.findOwner('owner-1');

    expect(row, isNotNull);
    expect(row!['display_name'], 'Owner One');
    expect(row['email'], 'owner@echo.app');
    expect(await database.findOwner('missing'), isNull);
  });

  test('inserts feedback, returns it with an id and counts it', () async {
    final FeedbackEntry saved = entry();
    final int id = await database.insertFeedback(saved);

    expect(id, greaterThan(0));
    expect(await database.countFeedbackForOwner('owner-1'), 1);

    final List<FeedbackEntry> rows = await database.feedbackForOwner('owner-1');
    expect(rows, hasLength(1));
    expect(rows.first.id, id);
    expect(rows.first.userName, 'Aarav Mehta');
    expect(rows.first.issueTitle, 'Login fails');
  });

  test('round-trips media metadata through JSON', () async {
    final FeedbackEntry saved = entry(
      media: const <StoredMedia>[
        StoredMedia(
          displayName: 'shot.png',
          uri: 'content://downloads/42',
          relativePath: 'Download/UserFeedback/Media/shot.png',
          mimeType: 'image/png',
          kind: MediaKind.image,
        ),
        StoredMedia(
          displayName: 'clip.mp4',
          uri: 'content://downloads/43',
          relativePath: 'Download/UserFeedback/Media/clip.mp4',
          mimeType: 'video/mp4',
          kind: MediaKind.video,
        ),
      ],
    );

    await database.insertFeedback(saved);
    final FeedbackEntry row = (await database.feedbackForOwner('owner-1'))
        .single;

    expect(row.media, hasLength(2));
    expect(row.media.first.relativePath, contains('shot.png'));
    expect(row.media.last.kind, MediaKind.video);
  });

  test('scopes feedback and deletes per owner', () async {
    await database.insertFeedback(entry(ownerUid: 'owner-1'));
    await database.insertFeedback(
      entry(ownerUid: 'owner-2', issue: 'Other owner issue'),
    );

    expect(await database.countFeedbackForOwner('owner-1'), 1);
    expect(await database.countFeedbackForOwner('owner-2'), 1);

    final int deleted = await database.deleteFeedbackForOwner('owner-1');
    expect(deleted, 1);
    expect(await database.countFeedbackForOwner('owner-1'), 0);
    expect(await database.countFeedbackForOwner('owner-2'), 1);
  });

  test('orders newest feedback first', () async {
    await database.insertFeedback(
      entry(issue: 'Older', createdAt: DateTime(2026, 1, 1)),
    );
    await database.insertFeedback(
      entry(issue: 'Newer', createdAt: DateTime(2026, 6, 1)),
    );

    final List<FeedbackEntry> rows = await database.feedbackForOwner('owner-1');
    expect(rows.map((FeedbackEntry item) => item.issueTitle).toList(), <String>[
      'Newer',
      'Older',
    ]);
  });
}
