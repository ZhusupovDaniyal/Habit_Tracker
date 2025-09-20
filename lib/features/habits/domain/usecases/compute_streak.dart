import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';

/// Use-case для вычисления стрика (количества дней подряд выполнения привычки)
class ComputeStreak {
  /// Вычисляет текущий стрик для привычки
  ///
  /// Стрик считается с последнего дня выполнения назад.
  /// Если привычка выполнена сегодня, стрик включает сегодняшний день.
  /// Если не выполнена сегодня, стрик считается с вчерашнего дня.
  int call(Habit habit, {DateOnly? fromDate}) {
    final completedDays = habit.completedDays;
    if (completedDays.isEmpty) return 0;

    final startDate = fromDate ?? DateOnly.today();
    final sortedDays = completedDays.toList()..sort((a, b) => b.compareTo(a));

    // Определяем начальную дату для подсчета стрика
    var checkDate = startDate;

    // Если указанная дата не выполнена, начинаем с предыдущего дня
    if (!completedDays.contains(startDate)) {
      checkDate = startDate.subtractDays(1);
    }

    var streak = 0;

    // Идем по отсортированным дням и считаем непрерывную последовательность
    for (final completedDay in sortedDays) {
      if (completedDay == checkDate) {
        streak++;
        checkDate = checkDate.subtractDays(1);
      } else if (completedDay < checkDate) {
        // Если есть пропуск в днях, прерываем подсчет
        break;
      }
    }

    return streak;
  }

  /// Вычисляет максимальный стрик за всю историю привычки
  int computeMaxStreak(Habit habit) {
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

  /// Вычисляет стрик на определенную дату в прошлом
  int computeStreakAt(Habit habit, DateOnly date) {
    return call(habit, fromDate: date);
  }
}
