import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

/// Answers "can we reach the network right now?" without leaking the checker
/// package into repositories.
abstract class NetworkInfo {
  Future<bool> get isConnected;

  Stream<bool> get onStatusChange;
}

class NetworkInfoImpl implements NetworkInfo {
  const NetworkInfoImpl(this._checker);

  final InternetConnection _checker;

  @override
  Future<bool> get isConnected => _checker.hasInternetAccess;

  @override
  Stream<bool> get onStatusChange => _checker.onStatusChange
      .map((InternetStatus status) => status == InternetStatus.connected);
}
