import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/providers.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';
import 'package:habit_tracker/features/habits/domain/usecases/compute_weekly_stats.dart';
import 'package:habit_tracker/features/habits/domain/usecases/get_habit_streak.dart';
import 'package:habit_tracker/utils/date_only.dart';

// ============================================================================
// STATE CLASSES
// ============================================================================

/// Состояние списка привычек
class HabitsState {
  const HabitsState({
    this.habits = const [],
    this.isLoading = false,
    this.error,
  });
  final List<Habit> habits;
  final bool isLoading;
  final String? error;

  HabitsState copyWith({List<Habit>? habits, bool? isLoading, String? error}) {
    return HabitsState(
      habits: habits ?? this.habits,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// ============================================================================
// DATA PROVIDERS
// ============================================================================

/// Провайдер для загрузки списка привычек
final habitsListProvider = FutureProvider<List<Habit>>((ref) async {
  final repo = ref.watch(habitsRepoProvider);
  return repo.list();
});

// ============================================================================
// USE CASE PROVIDERS
// ============================================================================

/// Провайдер для получения серии выполнения привычки
final habitStreakUseCaseProvider = Provider<GetHabitStreak>((ref) {
  return GetHabitStreak();
});

/// Провайдер для вычисления недельной статистики
final weeklyStatsUseCaseProvider = Provider<ComputeWeeklyStats>((ref) {
  return ComputeWeeklyStats();
});

// ============================================================================
// ACTION PROVIDERS
// ============================================================================

/// Провайдер для действий с привычками
final habitsActionsProvider = Provider<HabitsActions>((ref) {
  final repo = ref.watch(habitsRepoProvider);
  return HabitsActions(repo, ref);
});

/// Класс для действий с привычками
class HabitsActions {
  HabitsActions(this._repo, this._ref);
  final HabitsRepo _repo;
  final Ref _ref;

  /// Добавление новой привычки
  Future<void> addHabit(String title) async {
    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      createdAt: DateOnly.today(),
      completedDays: {},
    );

    await _repo.add(habit);
    _ref.invalidate(habitsListProvider); // Обновляем список
  }

  /// Переключение выполнения привычки на сегодня
  Future<void> toggleHabitToday(String habitId) async {
    await _repo.toggleCompleteToday(habitId, DateOnly.today());
    _ref.invalidate(habitsListProvider); // Обновляем список
  }

  /// Удаление привычки
  Future<void> deleteHabit(String habitId) async {
    await _repo.delete(habitId);
    _ref.invalidate(habitsListProvider); // Обновляем список
  }
}
