import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';
import 'package:habit_tracker/utils/date_only.dart';
import 'package:hive/hive.dart';

/// Реализация репозитория привычек с использованием Hive
class HabitsRepoHive implements HabitsRepo {
  static const String _boxName = 'habits';
  Box<Habit>? _box;

  /// Инициализация Hive box
  Future<void> _ensureBoxOpen() async {
    _box ??= await Hive.openBox<Habit>(_boxName);
  }

  @override
  Future<List<Habit>> list() async {
    await _ensureBoxOpen();
    return _box!.values.toList();
  }

  @override
  Future<void> add(Habit habit) async {
    await _ensureBoxOpen();
    await _box!.put(habit.id, habit);
  }

  @override
  Future<void> update(Habit habit) async {
    await _ensureBoxOpen();
    await _box!.put(habit.id, habit);
  }

  @override
  Future<void> delete(String habitId) async {
    await _ensureBoxOpen();
    await _box!.delete(habitId);
  }

  @override
  Future<void> toggleCompleteToday(String habitId, DateOnly date) async {
    await _ensureBoxOpen();

    final habit = _box!.get(habitId);
    if (habit == null) return;

    final completedDays = Set<DateOnly>.from(habit.completedDays);

    if (completedDays.contains(date)) {
      completedDays.remove(date);
    } else {
      completedDays.add(date);
    }

    final updatedHabit = habit.copyWith(completedDays: completedDays);
    await _box!.put(habitId, updatedHabit);
  }

  @override
  Future<Habit?> getById(String habitId) async {
    await _ensureBoxOpen();
    return _box!.get(habitId);
  }

  /// Закрытие box (для тестов)
  Future<void> close() async {
    await _box?.close();
    _box = null;
  }

  /// Очистка всех данных (для тестов)
  Future<void> clear() async {
    await _ensureBoxOpen();
    await _box!.clear();
  }
}
