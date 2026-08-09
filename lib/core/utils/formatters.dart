import 'package:intl/intl.dart';

/// Number and date formatting shared by every module.
abstract final class Formatters {
  static final NumberFormat _thousands = NumberFormat.decimalPattern('en_US');
  static final NumberFormat _oneDecimal = NumberFormat('#,##0.0', 'en_US');
  static final DateFormat _shortDate = DateFormat('d MMM yyyy', 'en_US');

  /// Mirrors the page's `n.toLocaleString('en-US')` — e.g. `12480` → `12,480`.
  static String thousands(num value) => _thousands.format(value);

  /// Compact axis notation used by the charts — e.g. `86300` → `86.3k`.
  static String compactThousands(num value) {
    if (value.abs() < 1000) return _thousands.format(value);
    final double inThousands = value / 1000;
    final String digits = inThousands.truncateToDouble() == inThousands
        ? inThousands.toStringAsFixed(0)
        : _oneDecimal.format(inThousands);
    return '${digits}k';
  }

  /// Renders a 0–100 value as a percentage label, e.g. `87` → `87%`.
  static String percent(num value) => '${value.round()}%';

  /// Renders a 0–1 ratio with two decimals, e.g. `0.42` → `0.42`.
  static String ratio(double value) => value.toStringAsFixed(2);

  static String shortDate(DateTime date) => _shortDate.format(date);

  /// Converts minutes into the `21 min` / `1h 20m` shape used in captions.
  static String duration(int minutes) {
    if (minutes < 60) return '$minutes min';
    final int hours = minutes ~/ 60;
    final int remainder = minutes % 60;
    return remainder == 0 ? '${hours}h' : '${hours}h ${remainder}m';
  }
}
