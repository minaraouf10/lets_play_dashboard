import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges a [Stream] into the [Listenable] that `GoRouter.refreshListenable`
/// expects, so the router re-evaluates its redirect whenever auth state moves.
class StreamRefreshListenable extends ChangeNotifier {
  StreamRefreshListenable(Stream<dynamic> stream) {
    // Emit once up front so the first redirect runs against current state.
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
