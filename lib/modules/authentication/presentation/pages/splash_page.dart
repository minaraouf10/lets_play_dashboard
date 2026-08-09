import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../learning/presentation/widgets/lets_play_logo.dart';

/// Shown while the persisted session resolves. The router redirects away as
/// soon as [AuthStatus] leaves `unknown`.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            LetsPlayLogo(size: 88),
            SizedBox(height: 26),
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
          ],
        ),
      ),
    );
  }
}
