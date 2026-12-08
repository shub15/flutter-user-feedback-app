import '../models/feedback_entry.dart';
import '../services/database_service.dart';

/// Application-facing API for feedback persistence.
class FeedbackRepository {
  FeedbackRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<FeedbackEntry> save(FeedbackEntry entry) async {
    final int id = await _databaseService.insertFeedback(entry);
    return entry.copyWith(id: id);
  }

  Future<List<FeedbackEntry>> allForOwner(String ownerUid) {
    return _databaseService.feedbackForOwner(ownerUid);
  }

  Future<int> countForOwner(String ownerUid) {
    return _databaseService.countFeedbackForOwner(ownerUid);
  }

  Future<int> clearForOwner(String ownerUid) {
    return _databaseService.deleteFeedbackForOwner(ownerUid);
  }
}
