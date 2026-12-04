import 'package:flutter/material.dart';

import '../theme/app_semantic_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

/// Gamification card: current level, points and how far the next level is.
///
/// Takes ready numbers: the design system does not know the level rules.
///
/// ```dart
/// LevelProgressCard(
///   levelName: 'Prata',
///   points: 820,
///   levelMinPoints: 500,
///   nextLevelName: 'Ouro',
///   nextLevelPoints: 1500,
///   benefit: '10% de desconto nos eletropostos',
/// )
/// ```
class LevelProgressCard extends StatelessWidget {
  const LevelProgressCard({
    required this.levelName,
    required this.points,
    required this.levelMinPoints,
    super.key,
    this.nextLevelName,
    this.nextLevelPoints,
    this.benefit,
    this.icon = Icons.military_tech_rounded,
  });

  final String levelName;
  final int points;

  /// Points where the current level starts.
  final int levelMinPoints;

  /// Null at the top level.
  final String? nextLevelName;
  final int? nextLevelPoints;

  /// What the level gives ("10% de desconto nos eletropostos").
  final String? benefit;
  final IconData icon;

  bool get isTopLevel => nextLevelName == null || nextLevelPoints == null;

  /// 0 to 1 inside the current level (1 at the top level).
  double get progress {
    final next = nextLevelPoints;
    if (isTopLevel || next == null || next <= levelMinPoints) return 1;
    return ((points - levelMinPoints) / (next - levelMinPoints))
        .clamp(0, 1)
        .toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final next = nextLevelPoints;
    final missing = next == null ? 0 : (next - points).clamp(0, next);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [semantic.brandStart, semantic.brandEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nível $levelName',
                      key: const Key('level_name'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$points pontos verdes',
                      key: const Key('level_points'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            label: isTopLevel
                ? 'Nível máximo'
                : 'Progresso para $nextLevelName: ${(progress * 100).round()}%',
            child: ClipRRect(
              borderRadius: AppRadius.pillAll,
              child: LinearProgressIndicator(
                key: const Key('level_progress'),
                value: progress,
                minHeight: 10,
                color: Colors.white,
                backgroundColor: Colors.white.withValues(alpha: 0.25),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            isTopLevel
                ? 'Você está no nível máximo!'
                : 'Faltam $missing pontos para o nível $nextLevelName',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
          ),
          if (benefit != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: AppRadius.pillAll,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.ev_station_rounded,
                    size: 16,
                    color: semantic.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(
                    child: Text(
                      benefit!,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
