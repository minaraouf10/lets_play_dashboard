import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/networking/network_info.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_local_data_source.dart';
import '../datasources/dashboard_remote_data_source.dart';
import '../models/dashboard_snapshot_model.dart';

/// Coordinates the remote and local sources and converts every infrastructure
/// exception into a domain [Failure].
///
/// Read policy: online → fetch and cache; offline → serve cache; if the
/// network read fails but a cache exists, fall back to it rather than showing
/// an error over data we already have.
class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({
    required DashboardRemoteDataSource remote,
    required DashboardLocalDataSource local,
    required NetworkInfo networkInfo,
  })  : _remote = remote,
        _local = local,
        _networkInfo = networkInfo;

  final DashboardRemoteDataSource _remote;
  final DashboardLocalDataSource _local;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, DashboardSnapshot>> getSnapshot(
    DateRange range,
  ) async {
    if (!await _networkInfo.isConnected) {
      return _readCache(range, fallbackFailure: const NetworkFailure());
    }

    try {
      final DashboardSnapshotModel snapshot =
          await _remote.fetchSnapshot(range);
      await _local.cacheSnapshot(snapshot);
      return Right<Failure, DashboardSnapshot>(snapshot);
    } on AppException catch (e) {
      // Stale data beats an error screen when we have something to show.
      return _readCache(range, fallbackFailure: _toFailure(e));
    }
  }

  @override
  Stream<Either<Failure, DashboardSnapshot>> watchSnapshot(
    DateRange range,
  ) async* {
    // Errors are surfaced as a Left instead of tearing down the subscription,
    // so the UI can render the failure and keep listening for recovery.
    final StreamController<Either<Failure, DashboardSnapshot>> controller =
        StreamController<Either<Failure, DashboardSnapshot>>();

    final StreamSubscription<DashboardSnapshotModel> subscription =
        _remote.watchSnapshot(range).listen(
      (DashboardSnapshotModel snapshot) {
        // Fire-and-forget: a cache write must not stall the live stream.
        unawaited(_local.cacheSnapshot(snapshot));
        controller.add(Right<Failure, DashboardSnapshot>(snapshot));
      },
      onError: (Object error) {
        controller.add(
          Left<Failure, DashboardSnapshot>(
            error is AppException ? _toFailure(error) : const UnknownFailure(),
          ),
        );
      },
      onDone: () => unawaited(controller.close()),
    );

    controller.onCancel = subscription.cancel;

    yield* controller.stream;
  }

  @override
  Future<Either<Failure, Unit>> invalidateCache() async {
    try {
      await _local.clear();
      return const Right<Failure, Unit>(unit);
    } on AppException catch (e) {
      return Left<Failure, Unit>(_toFailure(e));
    }
  }

  /// Serves the cache, reporting [fallbackFailure] when there is nothing there.
  Future<Either<Failure, DashboardSnapshot>> _readCache(
    DateRange range, {
    required Failure fallbackFailure,
  }) async {
    try {
      final DashboardSnapshotModel cached =
          await _local.getCachedSnapshot(range);
      return Right<Failure, DashboardSnapshot>(cached);
    } on AppException {
      return Left<Failure, DashboardSnapshot>(fallbackFailure);
    }
  }

  Failure _toFailure(AppException e) => mapExceptionToFailure(e);
}
