import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/engagement_stats.dart';

/// `.ret` — three equal-width retention tiles (DAY 1 / DAY 7 / DAY 30).
class RetentionRow extends StatelessWidget {
  const RetentionRow({
    required this.buckets,
    this.colors = const <Color>[
      AppColors.cobalt,
      AppColors.tangerine,
      AppColors.coral,
    ],
    super.key,
  });

  final List<RetentionBucket> buckets;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < buckets.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _RetentionTile(
                bucket: buckets[i],
                color: colors[i % colors.length],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// `.ret .b` — a single value/label tile on the muted track surface.
class _RetentionTile extends StatelessWidget {
  const _RetentionTile({required this.bucket, required this.color});

  final RetentionBucket bucket;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.track,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Formatters.percent(bucket.percent),
              style: AppTypography.retentionValue.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 3),
          Text(bucket.label, style: AppTypography.retentionKey),
        ],
      ),
    );
  }
}
