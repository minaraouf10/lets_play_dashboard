import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/dependency_injection/injection_container.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/brick_card.dart';
import '../../domain/entities/game.dart';
import '../cubit/games_cubit.dart';

/// Lists the mini-games available at the current level.
class GamesPage extends StatelessWidget {
  const GamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<GamesCubit>(
      create: (_) => sl<GamesCubit>()..load(),
      child: const _GamesView(),
    );
  }
}

class _GamesView extends StatelessWidget {
  const _GamesView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Games', style: AppTypography.sectionTitle),
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
      ),
      body: BlocBuilder<GamesCubit, GamesState>(
        builder: (BuildContext context, GamesState state) {
          return switch (state.status) {
            GamesStatus.initial || GamesStatus.loading =>
              const AppLoadingView(height: 400),
            GamesStatus.failure => AppErrorView(
                message: state.failure?.message ?? 'Could not load games.',
                onRetry: () =>
                    context.read<GamesCubit>().load(level: state.level),
                height: 400,
              ),
            GamesStatus.success when state.games.isEmpty =>
              const AppEmptyView(
                message: 'No games unlocked at this level yet.',
                height: 400,
              ),
            GamesStatus.success => ListView.separated(
                padding: const EdgeInsets.all(AppDimens.gridGap),
                itemCount: state.games.length,
                separatorBuilder: (BuildContext _, int _) =>
                    const SizedBox(height: AppDimens.gridGap),
                itemBuilder: (BuildContext context, int index) =>
                    _GameTile(game: state.games[index]),
              ),
          };
        },
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  const _GameTile({required this.game});

  final Game game;

  @override
  Widget build(BuildContext context) {
    return BrickCard(
      studColor: game.isUnlocked ? AppColors.cobalt : AppColors.line,
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: game.isUnlocked ? AppColors.cobalt : AppColors.track,
              borderRadius: BorderRadius.circular(AppDimens.tileRadius),
            ),
            child: Text(
              game.letter,
              style: AppTypography.alphabetTile.copyWith(
                color:
                    game.isUnlocked ? Colors.white : AppColors.tileIdle,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(game.type.label, style: AppTypography.sectionTitle),
                const SizedBox(height: 2),
                Text(
                  game.type.arabicLabel,
                  style: AppTypography.sectionCaption,
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
          Icon(
            game.isUnlocked
                ? Icons.play_circle_fill_rounded
                : Icons.lock_outline_rounded,
            color: game.isUnlocked ? AppColors.green : AppColors.tileIdle,
            size: 28,
          ),
        ],
      ),
    );
  }
}
