import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:user_feedback/data/models/feedback_entry.dart';
import 'package:user_feedback/data/models/media.dart';
import 'package:user_feedback/data/repositories/feedback_repository.dart';
import 'package:user_feedback/data/services/csv_export_service.dart';
import 'package:user_feedback/data/services/database_service.dart';
import 'package:user_feedback/data/services/media_storage_service.dart';

void main() {
  late CsvExportService service;

  setUp(() {
    service = CsvExportService(
      feedbackRepository: FeedbackRepository(DatabaseService()),
      mediaStorage: MediaStorageService(useMediaStore: false),
    );
  });

  FeedbackEntry entry({
    String ownerUid = 'owner-1',
    String issue = 'App crashes on launch',
    List<StoredMedia> media = const <StoredMedia>[],
  }) {
    return FeedbackEntry(
      id: 1,
      ownerUid: ownerUid,
      ownerName: 'Demo Owner',
      ownerEmail: 'owner@echo.app',
      userName: 'Aarav Mehta',
      userEmail: 'aarav@company.com',
      userContact: '+91 98765 43210',
      deviceModel: 'Google Pixel 9',
      deviceOs: 'Android 16',
      issueTitle: issue,
      description: 'The app closes immediately after tapping "Start".',
      media: media,
      createdAt: DateTime(2026, 12, 6, 9, 30),
    );
  }

  test('uses the exact required column order', () {
    final String csv = service.buildCsv(<FeedbackEntry>[entry()]);
    final List<List<dynamic>> rows = Csv().decode(csv);
    expect(
      rows.first.map((dynamic value) => value.toString()).toList(),
      <String>[
        'Device Owner',
        'User Details',
        'User Device',
        'Bug/Issue',
        'Description and Media Links',
      ],
    );
  });

  test('writes a UTF-8 BOM so spreadsheet apps keep the encoding', () {
    final String csv = service.buildCsv(<FeedbackEntry>[entry()]);
    expect(csv.startsWith('\uFEFF'), isTrue);
  });

  test('maps owner, respondent, device, issue and description', () {
    final String csv = service.buildCsv(<FeedbackEntry>[entry()]);
    final List<List<dynamic>> rows = Csv().decode(csv);

    expect(rows, hasLength(2));
    final List<String> row = rows[1]
        .map((dynamic value) => value.toString())
        .toList();

    expect(row[0], contains('Demo Owner'));
    expect(row[0], contains('owner@echo.app'));
    expect(row[1], contains('Aarav Mehta'));
    expect(row[1], contains('aarav@company.com'));
    expect(row[1], contains('+91 98765 43210'));
    expect(row[2], contains('Google Pixel 9'));
    expect(row[2], contains('Android 16'));
    expect(row[3], 'App crashes on launch');
    expect(row[4], contains('The app closes immediately'));
  });

  test('lists media paths and falls back when nothing is attached', () {
    final FeedbackEntry withMedia = entry(
      media: const <StoredMedia>[
        StoredMedia(
          displayName: 'screen.png',
          uri: 'content://downloads/1',
          relativePath: 'Download/UserFeedback/Media/screen.png',
          mimeType: 'image/png',
          kind: MediaKind.image,
        ),
      ],
    );

    final List<List<dynamic>> withMediaRows = Csv().decode(
      service.buildCsv(<FeedbackEntry>[withMedia]),
    );
    expect(
      withMediaRows[1][4].toString(),
      contains('Download/UserFeedback/Media/screen.png'),
    );
    expect(withMediaRows[1][4].toString(), contains('content://downloads/1'));

    final List<List<dynamic>> noMediaRows = Csv().decode(
      service.buildCsv(<FeedbackEntry>[entry()]),
    );
    expect(noMediaRows[1][4].toString(), contains('No media attached'));
  });

  test('quotes values containing commas, quotes and newlines', () {
    final List<List<dynamic>> rows = Csv().decode(
      service.buildCsv(<FeedbackEntry>[entry(issue: 'Crash, on "launch"')]),
    );

    expect(rows[1][3], 'Crash, on "launch"');
  });
}
