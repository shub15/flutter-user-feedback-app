import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/feedback_entry.dart';
import '../models/owner.dart';

/// The single source of truth for local persistence.
///
/// Every CRUD operation for owners and feedback goes through this service so
/// that SQL never leaks into widgets or blocs.
class DatabaseService {
  DatabaseService({
    DatabaseFactory? factory,
    String? databasePath,
    String databaseName = 'echo_feedback.db',
  }) : _factory = factory,
       _databasePath = databasePath,
       _databaseName = databaseName;

  final DatabaseFactory? _factory;
  final String? _databasePath;
  final String _databaseName;

  Database? _database;

  Database get _db {
    final Database? database = _database;
    if (database == null) {
      throw StateError('DatabaseService.init() must be called first.');
    }
    return database;
  }

  bool get isOpen => _database?.isOpen ?? false;

  Future<void> init() async {
    if (isOpen) return;

    final DatabaseFactory factory = _factory ?? databaseFactory;
    final String path =
        _databasePath ?? p.join(await getDatabasesPath(), _databaseName);

    _database = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onConfigure: (Database db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: (Database db, int version) async {
          await db.execute('''
            CREATE TABLE owners (
              uid TEXT PRIMARY KEY,
              display_name TEXT NOT NULL,
              email TEXT NOT NULL,
              photo_url TEXT,
              last_login_at TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE TABLE feedback (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              owner_uid TEXT NOT NULL,
              owner_name TEXT NOT NULL,
              owner_email TEXT NOT NULL,
              user_name TEXT NOT NULL,
              user_email TEXT NOT NULL,
              user_contact TEXT NOT NULL,
              device_model TEXT NOT NULL,
              device_os TEXT NOT NULL,
              issue_title TEXT NOT NULL,
              description TEXT NOT NULL,
              media_json TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');

          await db.execute('''
            CREATE INDEX idx_feedback_owner_created
            ON feedback (owner_uid, created_at DESC)
          ''');
        },
      ),
    );
  }

  Future<void> upsertOwner(Owner owner) async {
    await _db.insert(
      'owners',
      owner.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, Object?>?> findOwner(String uid) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'owners',
      where: 'uid = ?',
      whereArgs: <Object?>[uid],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<int> insertFeedback(FeedbackEntry entry) async {
    return _db.insert('feedback', entry.toDbMap());
  }

  Future<List<FeedbackEntry>> feedbackForOwner(String ownerUid) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'feedback',
      where: 'owner_uid = ?',
      whereArgs: <Object?>[ownerUid],
      orderBy: 'created_at DESC, id DESC',
    );
    return rows.map(FeedbackEntry.fromDbMap).toList(growable: false);
  }

  Future<int> countFeedbackForOwner(String ownerUid) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      'SELECT COUNT(*) AS total FROM feedback WHERE owner_uid = ?',
      <Object?>[ownerUid],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> deleteFeedbackForOwner(String ownerUid) async {
    return _db.delete(
      'feedback',
      where: 'owner_uid = ?',
      whereArgs: <Object?>[ownerUid],
    );
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
