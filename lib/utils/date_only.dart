import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

/// Утилита для работы с датами без времени
@immutable
@JsonSerializable()
class DateOnly {
  /// Создает новую дату с указанным годом, месяцем и днем
  const DateOnly(this.year, this.month, this.day);

  /// Создает DateOnly из JSON
  factory DateOnly.fromJson(Map<String, dynamic> json) {
    return DateOnly(
      json['year'] as int,
      json['month'] as int,
      json['day'] as int,
    );
  }

  /// Создает DateOnly из dynamic JSON (для Hive)
  factory DateOnly.fromDynamicJson(Map<dynamic, dynamic> json) {
    return DateOnly(
      json['year'] as int,
      json['month'] as int,
      json['day'] as int,
    );
  }

  /// Создает DateOnly из DateTime
  factory DateOnly.fromDateTime(DateTime dateTime) {
    return DateOnly(dateTime.year, dateTime.month, dateTime.day);
  }

  /// Создает DateOnly для сегодняшней даты
  factory DateOnly.today() {
    final now = DateTime.now();
    return DateOnly(now.year, now.month, now.day);
  }

  /// Год даты
  final int year;

  /// Месяц даты (1-12)
  final int month;

  /// День даты (1-31)
  final int day;

  /// Конвертирует DateOnly в JSON
  Map<String, dynamic> toJson() {
    return {'year': year, 'month': month, 'day': day};
  }

  /// Конвертирует в DateTime (время будет 00:00:00)
  DateTime toDateTime() {
    return DateTime(year, month, day);
  }

  /// Добавляет дни к текущей дате
  DateOnly addDays(int days) {
    final dateTime = toDateTime().add(Duration(days: days));
    return DateOnly.fromDateTime(dateTime);
  }

  /// Вычитает дни из текущей даты
  DateOnly subtractDays(int days) {
    final dateTime = toDateTime().subtract(Duration(days: days));
    return DateOnly.fromDateTime(dateTime);
  }

  /// Возвращает разность в днях между датами
  int differenceInDays(DateOnly other) {
    return toDateTime().difference(other.toDateTime()).inDays;
  }

  /// Проверяет, является ли дата сегодняшней
  bool get isToday {
    final today = DateOnly.today();
    return year == today.year && month == today.month && day == today.day;
  }

  /// Проверяет, является ли дата из будущего
  bool get isFuture {
    return toDateTime().isAfter(DateTime.now());
  }

  /// Возвращает день недели (1 = понедельник, 7 = воскресенье)
  int get weekday => toDateTime().weekday;

  /// Возвращает начало недели (понедельник)
  DateOnly get startOfWeek {
    final daysFromMonday = weekday - 1;
    return subtractDays(daysFromMonday);
  }

  /// Возвращает конец недели (воскресенье)
  DateOnly get endOfWeek {
    final daysToSunday = 7 - weekday;
    return addDays(daysToSunday);
  }

  /// Форматирует дату в строку
  String format([String pattern = 'yyyy-MM-dd']) {
    final yearStr = year.toString().padLeft(4, '0');
    final monthStr = month.toString().padLeft(2, '0');
    final dayStr = day.toString().padLeft(2, '0');

    return pattern
        .replaceAll('yyyy', yearStr)
        .replaceAll('MM', monthStr)
        .replaceAll('dd', dayStr);
  }

  /// Сравнивает две даты на равенство
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DateOnly &&
        other.year == year &&
        other.month == month &&
        other.day == day;
  }

  /// Возвращает хеш-код для даты
  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => format();

  /// Сравнение дат
  int compareTo(DateOnly other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  /// Проверяет, меньше ли эта дата другой
  bool operator <(DateOnly other) => compareTo(other) < 0;

  /// Проверяет, меньше или равна ли эта дата другой
  bool operator <=(DateOnly other) => compareTo(other) <= 0;

  /// Проверяет, больше ли эта дата другой
  bool operator >(DateOnly other) => compareTo(other) > 0;

  /// Проверяет, больше или равна ли эта дата другой
  bool operator >=(DateOnly other) => compareTo(other) >= 0;
}

/// Расширение для DateTime для удобного создания DateOnly
extension DateTimeExtension on DateTime {
  /// Преобразует DateTime в DateOnly
  DateOnly get dateOnly => DateOnly.fromDateTime(this);
}
