part of 'dashboard_cubit.dart';

/// Where the dashboard is in its load lifecycle.
enum DashboardStatus { initial, loading, refreshing, success, failure }

/// A single immutable state object for the dashboard screen.
///
/// Keeping [snapshot] alongside [status] lets the UI keep showing data while a
/// refresh is in flight, rather than flashing a spinner over good content.
class DashboardState extends Equatable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.snapshot,
    this.range = DateRange.last90Days,
    this.failure,
  });

  final DashboardStatus status;
  final DashboardSnapshot? snapshot;
  final DateRange range;
  final Failure? failure;

  bool get isInitialLoading =>
      status == DashboardStatus.loading && snapshot == null;

  bool get isRefreshing => status == DashboardStatus.refreshing;

  bool get hasData => snapshot != null;

  /// True only when there is nothing at all to render.
  bool get isBlankFailure =>
      status == DashboardStatus.failure && snapshot == null;

  DashboardState copyWith({
    DashboardStatus? status,
    DashboardSnapshot? snapshot,
    DateRange? range,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return DashboardState(
      status: status ?? this.status,
      snapshot: snapshot ?? this.snapshot,
      range: range ?? this.range,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[status, snapshot, range, failure];
}
