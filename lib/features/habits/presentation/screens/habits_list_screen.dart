import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/presentation/controllers/habits_controller.dart';
import 'package:habit_tracker/features/habits/presentation/widgets/weekly_progress_widget.dart';

/// Экран со списком привычек
class HabitsListScreen extends ConsumerWidget {
  const HabitsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final habitsAsync = ref.watch(habitsListProvider);
    final habitsActions = ref.watch(habitsActionsProvider);
    final weeklyStatsUseCase = ref.watch(weeklyStatsUseCaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Привычки'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: habitsAsync.when(
        data: (habits) {
          if (habits.isEmpty) {
            return const _EmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: habits.length,
            itemBuilder: (context, index) {
              final habit = habits[index];
              final isCompletedToday = habit.isCompletedToday;
              final streak = habit.currentStreak;
              final weeklyProgress = weeklyStatsUseCase.getCurrentWeek(habit);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                child: InkWell(
                  onLongPress:
                      () => _showDeleteDialog(context, habit.title, () {
                        habitsActions.deleteHabit(habit.id);
                      }),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                habit.title,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StreakBadge(streak: streak),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Добавляем недельный прогресс
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Эта неделя',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  CompactWeeklyProgress(
                                    weeklyProgress: weeklyProgress,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${weeklyProgress.where((day) => day).length}/7',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Всего дней: ${habit.totalCompletedDays}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                            ElevatedButton.icon(
                              onPressed:
                                  () =>
                                      habitsActions.toggleHabitToday(habit.id),
                              icon: Icon(
                                isCompletedToday
                                    ? Icons.check
                                    : Icons.circle_outlined,
                                size: 18,
                              ),
                              label: Text(
                                isCompletedToday ? 'Готово' : 'Сделано',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    isCompletedToday
                                        ? Colors.green
                                        : Theme.of(context).colorScheme.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Ошибка: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(habitsListProvider),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddHabitDialog(context, habitsActions),
        tooltip: 'Добавить привычку',
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddHabitDialog(BuildContext context, HabitsActions actions) {
    final controller = TextEditingController();

    showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Новая привычка'),
            content: TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Название привычки',
                hintText: 'Например: Пить воду',
              ),
              autofocus: true,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    actions.addHabit(controller.text.trim());
                    Navigator.of(context).pop();
                  }
                },
                child: const Text('Добавить'),
              ),
            ],
          ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    String title,
    VoidCallback onDelete,
  ) {
    showDialog<void>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Удалить привычку?'),
            content: Text('Вы уверены, что хотите удалить "$title"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Отмена'),
              ),
              ElevatedButton(
                onPressed: () {
                  onDelete();
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Удалить'),
              ),
            ],
          ),
    );
  }
}

/// Виджет пустого состояния
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.track_changes, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text(
            'Пока нет привычек',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          SizedBox(height: 8),
          Text(
            'Добавьте первую привычку, чтобы начать отслеживание',
            style: TextStyle(fontSize: 14, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Виджет для отображения streak-счетчика
class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});
  final int streak;

  @override
  Widget build(BuildContext context) {
    if (streak == 0) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.local_fire_department,
              size: 16,
              color: Colors.grey[600],
            ),
            const SizedBox(width: 4),
            Text(
              '0',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    Color badgeColor;
    if (streak >= 30) {
      badgeColor = Colors.purple;
    } else if (streak >= 14) {
      badgeColor = Colors.orange;
    } else if (streak >= 7) {
      badgeColor = Colors.blue;
    } else {
      badgeColor = Colors.green;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_fire_department,
            size: 16,
            color: Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            '$streak',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}