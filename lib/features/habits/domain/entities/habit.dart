import 'package:habit_tracker/utils/date_only.dart';

class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.createdAt,
    this.completedDays = const {},
  });

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateOnly.fromJson(json['createdAt'] as Map<String, dynamic>),
      completedDays:
          (json['completedDays'] as List<dynamic>)
              .map((e) => DateOnly.fromJson(e as Map<String, dynamic>))
              .toSet(),
    );
  }

  /// Безопасный fromJson для работы с Hive (Map<dynamic, dynamic>)
  factory Habit.fromDynamicJson(Map<dynamic, dynamic> json) {
    return Habit(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateOnly.fromDynamicJson(
        json['createdAt'] as Map<dynamic, dynamic>,
      ),
      completedDays:
          (json['completedDays'] as List<dynamic>)
              .map((e) => DateOnly.fromDynamicJson(e as Map<dynamic, dynamic>))
              .toSet(),
    );
  }
  final String id;
  final String title;
  final DateOnly createdAt;
  final Set<DateOnly> completedDays;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toJson(),
      'completedDays': completedDays.map((e) => e.toJson()).toList(),
    };
  }

  Habit copyWith({
    String? id,
    String? title,
    DateOnly? createdAt,
    Set<DateOnly>? completedDays,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      completedDays: completedDays ?? this.completedDays,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Habit &&
        other.id == id &&
        other.title == title &&
        other.createdAt == createdAt &&
        other.completedDays == completedDays;
  }

  @override
  int get hashCode {
    return Object.hash(id, title, createdAt, completedDays);
  }
}

/// Расширения для удобной работы с Habit
extension HabitExtensions on Habit {
  /// Проверяет, выполнена ли привычка в указанную дату
  bool isCompletedOn(DateOnly date) {
    return completedDays.contains(date);
  }

  /// Проверяет, выполнена ли привычка сегодня
  bool get isCompletedToday {
    return isCompletedOn(DateOnly.today());
  }

  /// Возвращает количество дней подряд с последнего выполнения
  int get currentStreak {
    if (completedDays.isEmpty) return 0;

    final today = DateOnly.today();
    final sortedDays = completedDays.toList()..sort((a, b) => b.compareTo(a));

    // Если сегодня не выполнено, проверяем вчера
    var checkDate = isCompletedToday ? today : today.subtractDays(1);

    var streak = 0;
    for (final completedDay in sortedDays) {
      if (completedDay == checkDate) {
        streak++;
        checkDate = checkDate.subtractDays(1);
      } else if (completedDay < checkDate) {
        break;
      }
    }

    return streak;
  }

  /// Возвращает общее количество выполненных дней
  int get totalCompletedDays => completedDays.length;

  /// Возвращает процент выполнения с момента создания
  double get completionRate {
    final daysSinceCreation = DateOnly.today().differenceInDays(createdAt) + 1;
    if (daysSinceCreation <= 0) return 0;
    return (totalCompletedDays / daysSinceCreation).clamp(0.0, 1.0);
  }

  /// Возвращает статус выполнения за последние 7 дней
  List<bool> get weeklyStatus {
    final today = DateOnly.today();
    final weekStart = today.startOfWeek;

    return List.generate(7, (index) {
      final date = weekStart.addDays(index);
      return isCompletedOn(date);
    });
  }

  /// Переключает статус выполнения для указанной даты
  Habit toggleCompletionFor(DateOnly date) {
    final newCompletedDays = Set<DateOnly>.from(completedDays);

    if (newCompletedDays.contains(date)) {
      newCompletedDays.remove(date);
    } else {
      newCompletedDays.add(date);
    }

    return copyWith(completedDays: newCompletedDays);
  }

  /// Переключает статус выполнения для сегодняшнего дня
  Habit toggleCompletionToday() {
    return toggleCompletionFor(DateOnly.today());
  }
}
