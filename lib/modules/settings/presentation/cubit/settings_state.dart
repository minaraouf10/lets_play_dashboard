part of 'settings_cubit.dart';

/// Settings always have a usable value, so there is no loading status here —
/// the defaults render immediately and are replaced once storage is read.
class SettingsState extends Equatable {
  const SettingsState({
    this.settings = const AppSettings(),
    this.failure,
  });

  final AppSettings settings;
  final Failure? failure;

  SettingsState copyWith({
    AppSettings? settings,
    Failure? failure,
    bool clearFailure = false,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }

  @override
  List<Object?> get props => <Object?>[settings, failure];
}
