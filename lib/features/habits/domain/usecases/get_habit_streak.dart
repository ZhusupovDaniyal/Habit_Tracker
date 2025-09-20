import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';

/// Use-case для получения текущего streak привычки
class GetHabitStreak {
  /// Возвращает текущий streak (количество дней подряд выполнения) для привычки
  ///
  /// [habit] - привычка для анализа
  /// [today] - дата, от которой считать streak (обычно сегодняшняя дата)
  ///
  /// Streak считается следующим образом:
  /// - Если привычка выполнена в указанную дату, streak включает эту дату
  /// - Если не выполнена в указанную дату, streak считается с предыдущего дня
  /// - Подсчет идет назад по дням до первого пропуска
  int call(Habit habit, DateOnly today) {
    final completedDays = habit.completedDays;
    if (completedDays.isEmpty) return 0;

    // Определяем начальную дату для подсчета streak
    var checkDate = today;

    // Если указанная дата не выполнена, начинаем с предыдущего дня
    if (!completedDays.contains(today)) {
      checkDate = today.subtractDays(1);
    }

    var streak = 0;

    // Идем назад по дням и считаем непрерывную последовательность
    while (completedDays.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtractDays(1);
    }

    return streak;
  }

  /// Возвращает текущий streak для сегодняшней даты
  int getCurrentStreak(Habit habit) {
    return call(habit, DateOnly.today());
  }

  /// Возвращает streak на указанную дату в прошлом
  int getStreakAt(Habit habit, DateOnly date) {
    return call(habit, date);
  }

  /// Возвращает максимальный streak за всю историю привычки
  int getMaxStreak(Habit habit) {
    final completedDays = habit.completedDays;
    if (completedDays.isEmpty) return 0;

    final sortedDays = completedDays.toList()..sort((a, b) => a.compareTo(b));

    var maxStreak = 1;
    var currentStreak = 1;

    for (var i = 1; i < sortedDays.length; i++) {
      final previousDay = sortedDays[i - 1];
      final currentDay = sortedDays[i];

      // Проверяем, идут ли дни подряд
      if (currentDay.differenceInDays(previousDay) == 1) {
        currentStreak++;
        maxStreak = maxStreak > currentStreak ? maxStreak : currentStreak;
      } else {
        currentStreak = 1;
      }
    }

    return maxStreak;
  }

  /// Проверяет, активен ли streak на сегодня
  bool isStreakActive(Habit habit) {
    final today = DateOnly.today();
    final yesterday = today.subtractDays(1);

    // Streak активен, если привычка выполнена сегодня или вчера
    return habit.completedDays.contains(today) ||
        habit.completedDays.contains(yesterday);
  }

  /// Возвращает количество дней до потери streak
  /// Возвращает 0, если streak уже потерян
  int getDaysUntilStreakLoss(Habit habit) {
    final today = DateOnly.today();

    if (habit.completedDays.contains(today)) {
      return 1; // Есть еще сегодня
    }

    final yesterday = today.subtractDays(1);
    if (habit.completedDays.contains(yesterday)) {
      return 0; // Нужно выполнить сегодня, иначе streak потеряется
    }

    return 0; // Streak уже потерян
  }
}
