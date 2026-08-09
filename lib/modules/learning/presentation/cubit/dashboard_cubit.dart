import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../../domain/entities/dashboard_snapshot.dart';
import '../../domain/usecases/get_dashboard_snapshot.dart';

part 'dashboard_state.dart';

/// Drives the impact dashboard: initial load, range switching, refresh, and
/// the optional live subscription.
///
/// It depends on use cases only — never on repositories or Firebase — so the
/// screen can be tested by faking three small contracts.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({
    required GetDashboardSnapshot getSnapshot,
    required WatchDashboardSnapshot watchSnapshot,
    required RefreshDashboard refreshDashboard,
  })  : _getSnapshot = getSnapshot,
        _watchSnapshot = watchSnapshot,
        _refreshDashboard = refreshDashboard,
        super(const DashboardState());

  final GetDashboardSnapshot _getSnapshot;
  final WatchDashboardSnapshot _watchSnapshot;
  final RefreshDashboard _refreshDashboard;

  StreamSubscription<Either<Failure, DashboardSnapshot>>? _liveSubscription;

  /// Loads the dashboard for the current (or given) range.
  Future<void> load({DateRange? range}) async {
    final DateRange target = range ?? state.range;

    emit(
      state.copyWith(
        status: state.hasData
            ? DashboardStatus.refreshing
            : DashboardStatus.loading,
        range: target,
        clearFailure: true,
      ),
    );

    final Either<Failure, DashboardSnapshot> result =
        await _getSnapshot(DashboardParams(range: target));

    if (isClosed) return;

    emit(
      result.fold(
        (Failure failure) => state.copyWith(
          status: DashboardStatus.failure,
          failure: failure,
        ),
        (DashboardSnapshot snapshot) => state.copyWith(
          status: DashboardStatus.success,
          snapshot: snapshot,
          clearFailure: true,
        ),
      ),
    );
  }

  /// Switches the reporting window. No-op when the range is unchanged.
  Future<void> changeRange(DateRange range) async {
    if (range == state.range) return;
    await load(range: range);
    if (_liveSubscription != null) await subscribeToLiveUpdates();
  }

  /// Clears the cache and reloads from the network.
  Future<void> refresh() async {
    await _refreshDashboard(const NoParams());
    await load();
  }

  /// Starts (or restarts) the live Firestore subscription.
  Future<void> subscribeToLiveUpdates() async {
    await _liveSubscription?.cancel();

    _liveSubscription =
        _watchSnapshot(DashboardParams(range: state.range)).listen(
      (Either<Failure, DashboardSnapshot> result) {
        if (isClosed) return;
        emit(
          result.fold(
            (Failure failure) => state.copyWith(
              status: DashboardStatus.failure,
              failure: failure,
            ),
            (DashboardSnapshot snapshot) => state.copyWith(
              status: DashboardStatus.success,
              snapshot: snapshot,
              clearFailure: true,
            ),
          ),
        );
      },
    );
  }

  Future<void> unsubscribeFromLiveUpdates() async {
    await _liveSubscription?.cancel();
    _liveSubscription = null;
  }

  @override
  Future<void> close() async {
    await _liveSubscription?.cancel();
    return super.close();
  }
}
