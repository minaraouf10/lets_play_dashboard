import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../utils/formatters.dart';

/// Ports the page's `countUp()` helper: animates 0 → [value] with the same
/// cubic ease-out (`1 - (1-p)^3`) and thousands separators.
///
/// Respects the platform's reduce-motion setting, matching the stylesheet's
/// `@media (prefers-reduced-motion:reduce)` block.
class CountUpText extends StatefulWidget {
  const CountUpText({
    required this.value,
    required this.style,
    this.duration = AppDurations.countUp,
    this.suffix,
    super.key,
  });

  final num value;
  final TextStyle style;
  final Duration duration;

  /// Appended verbatim after the formatted number, e.g. `%`.
  final String? suffix;

  @override
  State<CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<CountUpText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  late Animation<double> _animation = _buildAnimation(0, widget.value);

  Animation<double> _buildAnimation(num from, num to) => Tween<double>(
        begin: from.toDouble(),
        end: to.toDouble(),
      ).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
      );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(covariant CountUpText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      // Continue from whatever is on screen so the number never jumps back.
      _animation = _buildAnimation(_animation.value, widget.value);
      _controller
        ..reset()
        ..forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (BuildContext context, Widget? _) {
        final String text = Formatters.thousands(_animation.value.round());
        return Text(
          widget.suffix == null ? text : '$text${widget.suffix}',
          style: widget.style,
        );
      },
    );
  }
}
