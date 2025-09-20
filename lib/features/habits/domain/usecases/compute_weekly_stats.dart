import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';

/// Use-case для вычисления недельной статистики привычки
class ComputeWeeklyStats {
  /// Возвращает список из 7 булевых значений для недели, заканчивающейся указанной датой
  ///
  /// [habit] - привычка для анализа
  /// [endDate] - конечная дата недели (воскресенье)
  ///
  /// Возвращает List<bool>(7) где:
  /// - индекс 0 = понедельник
  /// - индекс 1 = вторник
  /// - ...
  /// - индекс 6 = воскресенье
  List<bool> call(Habit habit, DateOnly endDate) {
    // Находим начало недели (понедельник)
    // Если endDate - воскресенье, то начало недели = endDate - 6 дней
    // Если endDate - другой день, корректируем
    final endWeekday = endDate.weekday; // 1 = понедельник, 7 = воскресенье
    final daysFromSunday = endWeekday == 7 ? 0 : 7 - endWeekday;
    final actualEndDate = endDate.addDays(daysFromSunday); // Воскресенье
    final startOfWeek = actualEndDate.subtractDays(6); // Понедельник

    return List.generate(7, (index) {
      final date = startOfWeek.addDays(index);
      return habit.completedDays.contains(date);
    });
  }

  /// Возвращает недельную статистику для текущей недели
  List<bool> getCurrentWeek(Habit habit) {
    return call(habit, DateOnly.today());
  }

  /// Возвращает недельную статистику для предыдущей недели
  List<bool> getPreviousWeek(Habit habit) {
    final lastWeekEnd = DateOnly.today().subtractDays(7);
    return call(habit, lastWeekEnd);
  }

  /// Возвращает недельную статистику для недели, содержащей указанную дату
  List<bool> getWeekContaining(Habit habit, DateOnly date) {
    return call(habit, date);
  }

  /// Подсчитывает количество выполненных дней в неделе
  int countCompletedDays(List<bool> weekStats) {
    return weekStats.where((completed) => completed).length;
  }

  /// Проверяет, выполнена ли привычка каждый день недели
  bool isWeekPerfect(List<bool> weekStats) {
    return weekStats.every((completed) => completed);
  }

  /// Возвращает процент выполнения за неделю (0.0 - 1.0)
  double getWeekCompletionRate(List<bool> weekStats) {
    final completedDays = countCompletedDays(weekStats);
    return completedDays / 7.0;
  }

  /// Возвращает дни недели в виде коротких строк
  static const List<String> weekdayShortNames = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Вс',
  ];

  /// Возвращает полные названия дней недели
  static const List<String> weekdayFullNames = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];
}
