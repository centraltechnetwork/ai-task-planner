import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/providers/app_providers.dart';

class GamificationScreen extends ConsumerWidget {
  const GamificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final gamification = ref.watch(gamificationProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Level card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  CircularPercentIndicator(
                    radius: 60,
                    lineWidth: 10,
                    percent: gamification.levelProgress.clamp(0.0, 1.0),
                    center: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.emoji_events,
                          color: AppColors.pointsColor,
                          size: 28,
                        ),
                        Text(
                          gamification.level,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    progressColor: AppColors.achievementColor,
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                    circularStrokeCap: CircularStrokeCap.round,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${gamification.totalPoints} Points',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.pointsColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Stats grid
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.local_fire_department,
                  label: 'Current Streak',
                  value: '${gamification.currentStreak}',
                  suffix: 'days',
                  color: AppColors.streakColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.trending_up,
                  label: 'Best Streak',
                  value: '${gamification.longestStreak}',
                  suffix: 'days',
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.check_circle,
                  label: 'Today',
                  value: '${gamification.tasksCompletedToday}',
                  suffix: 'tasks',
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  icon: Icons.done_all,
                  label: 'Total Done',
                  value: '${gamification.totalTasksCompleted}',
                  suffix: 'tasks',
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Productivity score
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Productivity Score',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${gamification.productivityScore.toStringAsFixed(0)}%',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _getScoreColor(
                            gamification.productivityScore,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearPercentIndicator(
                    lineHeight: 12,
                    percent:
                        (gamification.productivityScore / 100).clamp(0.0, 1.0),
                    progressColor:
                        _getScoreColor(gamification.productivityScore),
                    backgroundColor:
                        theme.colorScheme.surfaceContainerHighest,
                    barRadius: const Radius.circular(6),
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _getScoreMessage(gamification.productivityScore),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Achievements
          Text(
            'Achievements',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _AchievementTile(
            icon: Icons.star,
            title: 'First Task',
            description: 'Complete your first task',
            isUnlocked: gamification.totalTasksCompleted >= 1,
          ),
          _AchievementTile(
            icon: Icons.local_fire_department,
            title: '3-Day Streak',
            description: 'Maintain a 3-day completion streak',
            isUnlocked: gamification.longestStreak >= 3,
          ),
          _AchievementTile(
            icon: Icons.workspace_premium,
            title: 'Task Master',
            description: 'Complete 10 tasks',
            isUnlocked: gamification.totalTasksCompleted >= 10,
          ),
          _AchievementTile(
            icon: Icons.military_tech,
            title: 'Week Warrior',
            description: 'Maintain a 7-day streak',
            isUnlocked: gamification.longestStreak >= 7,
          ),
          _AchievementTile(
            icon: Icons.diamond,
            title: 'Century Club',
            description: 'Complete 100 tasks',
            isUnlocked: gamification.totalTasksCompleted >= 100,
          ),
          _AchievementTile(
            icon: Icons.rocket_launch,
            title: 'Month Master',
            description: 'Maintain a 30-day streak',
            isUnlocked: gamification.longestStreak >= 30,
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.blue;
    if (score >= 40) return Colors.orange;
    return Colors.red;
  }

  String _getScoreMessage(double score) {
    if (score >= 80) return 'Outstanding! Keep up the great work!';
    if (score >= 60) return 'Good progress! You\'re doing well.';
    if (score >= 40) return 'Room for improvement. Stay consistent!';
    return 'Start completing tasks to boost your score!';
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String suffix;
  final Color color;

  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.suffix,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              suffix,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isUnlocked;

  const _AchievementTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: isUnlocked ? 2 : 0,
      color: isUnlocked
          ? null
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isUnlocked
                ? AppColors.achievementColor.withValues(alpha: 0.1)
                : theme.colorScheme.onSurface.withValues(alpha: 0.05),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: isUnlocked
                ? AppColors.achievementColor
                : theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isUnlocked
                ? null
                : theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
        subtitle: Text(
          description,
          style: TextStyle(
            color: isUnlocked
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ),
        trailing: isUnlocked
            ? const Icon(Icons.check_circle, color: Colors.green)
            : Icon(
                Icons.lock,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
      ),
    );
  }
}
