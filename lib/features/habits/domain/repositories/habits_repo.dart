import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';

/// Интерфейс репозитория для работы с привычками
abstract class HabitsRepo {
  /// Получить список всех привычек
  Future<List<Habit>> list();

  /// Добавить новую привычку
  Future<void> add(Habit habit);

  /// Переключить статус выполнения привычки на указанную дату
  Future<void> toggleCompleteToday(String habitId, DateOnly date);

  /// Получить привычку по ID
  Future<Habit?> getById(String habitId);

  /// Обновить привычку
  Future<void> update(Habit habit);

  /// Удалить привычку
  Future<void> delete(String habitId);
}
