import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';

/// Use-case для получения статуса выполнения привычки за неделю
class WeeklyPoints {
  /// Возвращает список из 7 булевых значений для недели
  /// начиная с понедельника до воскресенья
  ///
  /// [habit] - привычка для анализа
  /// [weekStart] - начало недели (понедельник), если не указано - текущая неделя
  List<bool> call(Habit habit, {DateOnly? weekStart}) {
    final startOfWeek = weekStart ?? DateOnly.today().startOfWeek;

    return List.generate(7, (index) {
      final date = startOfWeek.addDays(index);
      return habit.completedDays.contains(date);
    });
  }

  /// Возвращает статус выполнения для текущей недели
  List<bool> getCurrentWeek(Habit habit) {
    return call(habit);
  }

  /// Возвращает статус выполнения для предыдущей недели
  List<bool> getPreviousWeek(Habit habit) {
    final previousWeekStart = DateOnly.today().startOfWeek.subtractDays(7);
    return call(habit, weekStart: previousWeekStart);
  }

  /// Возвращает статус выполнения для недели, содержащей указанную дату
  List<bool> getWeekContaining(Habit habit, DateOnly date) {
    final weekStart = date.startOfWeek;
    return call(habit, weekStart: weekStart);
  }

  /// Подсчитывает количество выполненных дней в неделе
  int countCompletedDays(List<bool> weekPoints) {
    return weekPoints.where((completed) => completed).length;
  }

  /// Проверяет, выполнена ли привычка каждый день недели
  bool isWeekPerfect(List<bool> weekPoints) {
    return weekPoints.every((completed) => completed);
  }

  /// Возвращает процент выполнения за неделю (0.0 - 1.0)
  double getWeekCompletionRate(List<bool> weekPoints) {
    final completedDays = countCompletedDays(weekPoints);
    return completedDays / 7.0;
  }

  /// Возвращает дни недели в виде строк
  static const List<String> weekdayNames = [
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
