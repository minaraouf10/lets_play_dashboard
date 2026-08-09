import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/dependency_injection/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../cubit/dashboard_cubit.dart';
import '../widgets/dashboard_body.dart';

/// Route entry point for the impact dashboard.
///
/// Owns the [DashboardCubit]'s lifetime and paints the page's layered
/// background wash; all content lives in [DashboardBody].
class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<DashboardCubit>(
      create: (_) => sl<DashboardCubit>()..load(),
      child: const DashboardView(),
    );
  }
}

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: DecoratedBox(
        // Two radial blooms over the flat canvas, matching the `body`
        // background in the stylesheet.
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.7, -1.1),
            radius: 1.1,
            colors: <Color>[AppColors.canvasGlowCobalt, AppColors.canvas],
            stops: <double>[0, 0.6],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-1.05, 1.1),
              radius: 1,
              colors: <Color>[
                AppColors.canvasGlowTangerine,
                Color(0x00EEF1FF),
              ],
              stops: <double>[0, 0.55],
            ),
          ),
          child: SafeArea(
            child: BlocBuilder<DashboardCubit, DashboardState>(
              builder: (BuildContext context, DashboardState state) {
                if (state.isInitialLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.isBlankFailure) {
                  return Center(
                    child: AppErrorView(
                      message: state.failure?.message ??
                          'The dashboard could not be loaded.',
                      onRetry: () =>
                          context.read<DashboardCubit>().refresh(),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<DashboardCubit>().refresh(),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppDimens.maxContentWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            context.pagePadding,
                            22,
                            context.pagePadding,
                            40,
                          ),
                          child: DashboardBody(state: state),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
