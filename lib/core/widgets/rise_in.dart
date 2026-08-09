import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';

/// Ports the `.rise` → `.rise.in` entrance: fade up 14px over 500ms, with a
/// 60ms per-index stagger capped at six items (as the page's
/// `IntersectionObserver` wiring does).
class RiseIn extends StatefulWidget {
  const RiseIn({
    required this.child,
    this.index = 0,
    super.key,
  });

  final Widget child;

  /// Position in the entrance sequence; drives the stagger delay.
  final int index;

  @override
  State<RiseIn> createState() => _RiseInState();
}

class _RiseInState extends State<RiseIn> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDurations.rise,
  );

  late final Animation<double> _opacity = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
  );

  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, 14),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      // `cubic-bezier(.2,.7,.2,1)` from the stylesheet.
      curve: const Cubic(0.2, 0.7, 0.2, 1),
    ),
  );

  Timer? _staggerTimer;
  bool _scheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduled) return;
    _scheduled = true;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }

    final int steps = widget.index.clamp(0, AppDurations.riseStaggerCap);
    if (steps == 0) {
      _controller.forward();
      return;
    }
    _staggerTimer = Timer(
      AppDurations.riseStagger * steps,
      () {
        if (mounted) _controller.forward();
      },
    );
  }

  @override
  void dispose() {
    _staggerTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(offset: _offset.value, child: child),
      ),
      child: widget.child,
    );
  }
}
