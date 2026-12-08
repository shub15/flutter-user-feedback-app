import '../models/owner.dart';
import '../services/database_service.dart';

/// Stores the authenticated owner profile locally.
class OwnerRepository {
  OwnerRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<void> save(Owner owner) => _databaseService.upsertOwner(owner);

  Future<Owner?> find(String uid) async {
    final Map<String, Object?>? row = await _databaseService.findOwner(uid);
    if (row == null) return null;
    return Owner(
      uid: row['uid'] as String? ?? uid,
      name: row['display_name'] as String? ?? 'Owner',
      email: row['email'] as String? ?? '',
      photoUrl: row['photo_url'] as String?,
    );
  }
}
