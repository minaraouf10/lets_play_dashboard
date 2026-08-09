import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/dependency_injection/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/brick_card.dart';
import '../../../authentication/presentation/cubit/auth_cubit.dart';
import '../../domain/entities/learner_profile.dart';
import '../cubit/profile_cubit.dart';

/// Shows the signed-in learner's profile and cumulative progress.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final String? userId = context.read<AuthCubit>().state.user?.id;

    return BlocProvider<ProfileCubit>(
      create: (_) {
        final ProfileCubit cubit = sl<ProfileCubit>();
        if (userId != null) cubit.load(userId);
        return cubit;
      },
      child: _ProfileView(userId: userId),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Profile', style: AppTypography.sectionTitle),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),
      body: userId == null
          ? const AppEmptyView(
              message: 'Sign in to view your profile.',
              height: 400,
            )
          : BlocBuilder<ProfileCubit, ProfileState>(
              builder: (BuildContext context, ProfileState state) {
                return switch (state.status) {
                  ProfileStatus.initial || ProfileStatus.loading =>
                    const AppLoadingView(height: 400),
                  ProfileStatus.failure => AppErrorView(
                      message: state.failure?.message ??
                          'Could not load your profile.',
                      onRetry: () =>
                          context.read<ProfileCubit>().load(userId!),
                      height: 400,
                    ),
                  ProfileStatus.success => _ProfileContent(
                      profile: state.profile!,
                    ),
                };
              },
            ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.profile});

  final LearnerProfile profile;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimens.gridGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          BrickCard(
            studColor: AppColors.cobalt,
            child: Column(
              children: <Widget>[
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.track,
                  backgroundImage: profile.avatarUrl == null
                      ? null
                      : NetworkImage(profile.avatarUrl!),
                  child: profile.avatarUrl != null
                      ? null
                      : const Icon(
                          Icons.person_rounded,
                          size: 40,
                          color: AppColors.tileIdle,
                        ),
                ),
                const SizedBox(height: 12),
                Text(profile.displayName, style: AppTypography.brandTitle),
                const SizedBox(height: 4),
                Text(
                  'Level ${profile.level}',
                  style: AppTypography.sectionCaption,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.gridGap),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatCard(
                  label: 'Letters',
                  value: '${profile.lettersMastered}',
                  color: AppColors.coral,
                ),
              ),
              const SizedBox(width: AppDimens.gridGap),
              Expanded(
                child: _StatCard(
                  label: 'Lessons',
                  value: '${profile.lessonsCompleted}',
                  color: AppColors.tangerine,
                ),
              ),
              const SizedBox(width: AppDimens.gridGap),
              Expanded(
                child: _StatCard(
                  label: 'Time',
                  value: Formatters.duration(profile.minutesLearned),
                  color: AppColors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppDimens.cardRadius),
        border: Border.all(color: AppColors.line),
        boxShadow: AppColors.shadowSm,
      ),
      child: Column(
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.retentionValue.copyWith(color: color),
            ),
          ),
          const SizedBox(height: 4),
          Text(label.toUpperCase(), style: AppTypography.retentionKey),
        ],
      ),
    );
  }
}
