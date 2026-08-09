import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/firestore_service.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../models/dashboard_snapshot_model.dart';

/// Reads pre-aggregated dashboard documents from Cloud Firestore.
///
/// The dashboard is written by a scheduled backend job into
/// `dashboard_snapshots/{range}`, so the client performs a single document read
/// instead of aggregating thousands of events on-device.
abstract class DashboardRemoteDataSource {
  Future<DashboardSnapshotModel> fetchSnapshot(DateRange range);

  Stream<DashboardSnapshotModel> watchSnapshot(DateRange range);
}

class DashboardRemoteDataSourceImpl implements DashboardRemoteDataSource {
  const DashboardRemoteDataSourceImpl(this._firestore);

  final FirestoreService _firestore;

  @override
  Future<DashboardSnapshotModel> fetchSnapshot(DateRange range) async {
    final Map<String, dynamic> data = await _firestore.getDocument(
      collection: FirestorePaths.dashboardSnapshots,
      documentId: _documentId(range),
    );
    return _parse(data);
  }

  @override
  Stream<DashboardSnapshotModel> watchSnapshot(DateRange range) => _firestore
      .watchDocument(
        collection: FirestorePaths.dashboardSnapshots,
        documentId: _documentId(range),
      )
      .map(_parse);

  DashboardSnapshotModel _parse(Map<String, dynamic> data) {
    try {
      return DashboardSnapshotModel.fromJson(data);
    } on TypeError catch (e) {
      throw ParsingException(
        message: 'Dashboard document has an unexpected shape: $e',
      );
    }
  }

  /// One document per reporting window, keyed by the range's storage key.
  String _documentId(DateRange range) => switch (range) {
        DateRange.last30Days => 'last_30_days',
        DateRange.last90Days => 'last_90_days',
        DateRange.thisQuarter => 'this_quarter',
      };
}

/// Query helpers for the raw collections, used by drill-down screens that need
/// more than the aggregate document.
abstract final class DashboardQueries {
  /// Most recent lesson-progress documents for a learner.
  static Query<Map<String, dynamic>> recentProgress(
    CollectionReference<Map<String, dynamic>> ref, {
    required String learnerId,
    int limit = 50,
  }) =>
      ref
          .where('learnerId', isEqualTo: learnerId)
          .orderBy('completedAt', descending: true)
          .limit(limit);
}
