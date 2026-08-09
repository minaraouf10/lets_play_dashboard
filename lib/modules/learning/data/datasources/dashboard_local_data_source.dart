import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/storage_service.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../models/dashboard_snapshot_model.dart';

/// Caches the last successful snapshot so the dashboard can render offline.
abstract class DashboardLocalDataSource {
  Future<void> cacheSnapshot(DashboardSnapshotModel snapshot);

  /// Returns the cached snapshot, or throws [CacheException] when there is
  /// none for this range.
  Future<DashboardSnapshotModel> getCachedSnapshot(DateRange range);

  Future<void> clear();
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  const DashboardLocalDataSourceImpl(this._storage);

  final StorageService _storage;

  static const String _keyPrefix = 'cached_dashboard_';

  /// Cached data older than this is treated as a miss.
  static const Duration _maxAge = Duration(hours: 6);

  String _key(DateRange range) => '$_keyPrefix${range.name}';

  @override
  Future<void> cacheSnapshot(DashboardSnapshotModel snapshot) =>
      _storage.setJson(_key(snapshot.range), snapshot.toJson());

  @override
  Future<DashboardSnapshotModel> getCachedSnapshot(DateRange range) async {
    final Map<String, dynamic>? json = _storage.getJson(_key(range));
    if (json == null) {
      throw const CacheException(message: 'No cached dashboard available.');
    }

    final DashboardSnapshotModel snapshot =
        DashboardSnapshotModel.fromJson(json);

    if (DateTime.now().difference(snapshot.generatedAt) > _maxAge) {
      throw const CacheException(message: 'Cached dashboard is stale.');
    }
    return snapshot;
  }

  @override
  Future<void> clear() async {
    for (final DateRange range in DateRange.values) {
      await _storage.remove(_key(range));
    }
  }
}
