import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/dashboard_snapshot.dart';
import '../repositories/dashboard_repository.dart';

/// Loads the dashboard for one reporting window.
class GetDashboardSnapshot
    extends UseCase<DashboardSnapshot, DashboardParams> {
  const GetDashboardSnapshot(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, DashboardSnapshot>> call(DashboardParams params) =>
      _repository.getSnapshot(params.range);
}

/// Subscribes to live dashboard updates for one reporting window.
class WatchDashboardSnapshot
    extends StreamUseCase<DashboardSnapshot, DashboardParams> {
  const WatchDashboardSnapshot(this._repository);

  final DashboardRepository _repository;

  @override
  Stream<Either<Failure, DashboardSnapshot>> call(DashboardParams params) =>
      _repository.watchSnapshot(params.range);
}

/// Clears cached dashboard data ahead of a forced refresh.
class RefreshDashboard extends UseCase<Unit, NoParams> {
  const RefreshDashboard(this._repository);

  final DashboardRepository _repository;

  @override
  Future<Either<Failure, Unit>> call(NoParams params) =>
      _repository.invalidateCache();
}

class DashboardParams extends Equatable {
  const DashboardParams({this.range = DateRange.last90Days});

  final DateRange range;

  @override
  List<Object?> get props => <Object?>[range];
}
