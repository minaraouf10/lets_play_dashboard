import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/dashboard_snapshot.dart';

/// What the learning module needs from the outside world, expressed without
/// naming Firestore, Dio, or any other mechanism.
///
/// The data layer supplies the implementation; the domain layer owns the
/// contract — dependencies point inward.
abstract class DashboardRepository {
  /// Fetches one snapshot for the requested reporting window.
  Future<Either<Failure, DashboardSnapshot>> getSnapshot(DateRange range);

  /// Emits a new snapshot whenever the underlying data changes.
  Stream<Either<Failure, DashboardSnapshot>> watchSnapshot(DateRange range);

  /// Drops any cached snapshot, forcing the next read to hit the network.
  Future<Either<Failure, Unit>> invalidateCache();
}
