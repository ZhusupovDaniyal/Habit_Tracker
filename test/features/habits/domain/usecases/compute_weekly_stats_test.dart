import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/usecases/compute_weekly_stats.dart';
import 'package:habit_tracker/utils/date_only.dart';

void main() {
  group('ComputeWeeklyStats Tests', () {
    late ComputeWeeklyStats useCase;

    setUp(() {
      useCase = ComputeWeeklyStats();
    });

    group('Базовые сценарии недели', () {
      test('должен возвращать List<bool>(7) для пустой привычки', () {
        // Arrange
        const habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: DateOnly(2024, 1, 1),
        );
        const endDate = DateOnly(2024, 1, 7); // Воскресенье

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        expect(
          result,
          equals([false, false, false, false, false, false, false]),
        );
      });

      test('должен возвращать правильную статистику для полной недели', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 7); // Воскресенье
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 1), // Понедельник
            const DateOnly(2024, 1, 3), // Среда
            const DateOnly(2024, 1, 5), // Пятница
            const DateOnly(2024, 1, 7), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        expect(result, equals([true, false, true, false, true, false, true]));
        // Пн=true, Вт=false, Ср=true, Чт=false, Пт=true, Сб=false, Вс=true
      });

      test('должен правильно обрабатывать endDate не в воскресенье', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 5); // Пятница
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 1), // Понедельник
            const DateOnly(2024, 1, 3), // Среда
            const DateOnly(2024, 1, 7), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя должна быть 1-7 января (Пн-Вс)
        expect(result, equals([true, false, true, false, false, false, true]));
      });
    });

    group('Переходы месяцев', () {
      test('должен правильно обрабатывать переход с января на февраль', () {
        // Arrange
        const endDate = DateOnly(2024, 2, 4); // Воскресенье, 4 февраля
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 29), // Понедельник
            const DateOnly(2024, 1, 31), // Среда
            const DateOnly(2024, 2, 2), // Пятница
            const DateOnly(2024, 2, 4), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя: 29 янв - 4 фев (Пн-Вс)
        expect(result, equals([true, false, true, false, true, false, true]));
      });

      test('должен правильно обрабатывать февраль в високосном году', () {
        // Arrange
        const endDate = DateOnly(2024, 3, 3); // Воскресенье, 3 марта 2024
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 2, 1),
          completedDays: {
            const DateOnly(2024, 2, 26), // Понедельник
            const DateOnly(2024, 2, 28), // Среда
            const DateOnly(2024, 2, 29), // Четверг (високосный день)
            const DateOnly(2024, 3, 1), // Пятница
            const DateOnly(2024, 3, 3), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя: 26 фев - 3 мар (Пн-Вс)
        expect(result, equals([true, false, true, true, true, false, true]));
      });

      test('должен правильно обрабатывать февраль в обычном году', () {
        // Arrange
        const endDate = DateOnly(2023, 3, 5); // Воскресенье, 5 марта 2023
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 2, 1),
          completedDays: {
            const DateOnly(2023, 2, 27), // Понедельник
            const DateOnly(2023, 2, 28), // Вторник (последний день февраля)
            const DateOnly(2023, 3, 1), // Среда
            const DateOnly(2023, 3, 3), // Пятница
            const DateOnly(2023, 3, 5), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя: 27 фев - 5 мар (Пн-Вс)
        expect(result, equals([true, true, true, false, true, false, true]));
      });
    });

    group('Переходы годов', () {
      test('должен правильно обрабатывать переход через Новый год', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 7); // Воскресенье, 7 января 2024
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 12, 1),
          completedDays: {
            const DateOnly(2024, 1, 1), // Понедельник (Новый год)
            const DateOnly(2024, 1, 3), // Среда
            const DateOnly(2024, 1, 5), // Пятница
            const DateOnly(2024, 1, 7), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя: 1-7 января 2024 (Пн-Вс)
        expect(result, equals([true, false, true, false, true, false, true]));
      });

      test('должен правильно обрабатывать неделю пересекающую Новый год', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 7); // Воскресенье
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 12, 1),
          completedDays: {
            const DateOnly(2024, 1, 1), // Понедельник
            const DateOnly(2024, 1, 2), // Вторник
            const DateOnly(2024, 1, 6), // Суббота
            const DateOnly(2024, 1, 7), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        expect(result, equals([true, true, false, false, false, true, true]));
      });
    });

    group('Различные дни недели как endDate', () {
      test('должен правильно обрабатывать понедельник как endDate', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 8); // Понедельник
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 8), // Понедельник (endDate)
            const DateOnly(2024, 1, 10), // Среда
            const DateOnly(2024, 1, 14), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя должна быть 8-14 января (Пн-Вс)
        expect(result, equals([true, false, true, false, false, false, true]));
      });

      test('должен правильно обрабатывать среду как endDate', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 10); // Среда
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 8), // Понедельник
            const DateOnly(2024, 1, 10), // Среда (endDate)
            const DateOnly(2024, 1, 12), // Пятница
            const DateOnly(2024, 1, 14), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя должна быть 8-14 января (Пн-Вс)
        expect(result, equals([true, false, true, false, true, false, true]));
      });

      test('должен правильно обрабатывать субботу как endDate', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 13); // Суббота
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 8), // Понедельник
            const DateOnly(2024, 1, 11), // Четверг
            const DateOnly(2024, 1, 13), // Суббота (endDate)
            const DateOnly(2024, 1, 14), // Воскресенье
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        // Неделя должна быть 8-14 января (Пн-Вс)
        expect(result, equals([true, false, false, true, false, true, true]));
      });
    });

    group('Дополнительные методы', () {
      test('getCurrentWeek должен использовать текущую дату', () {
        // Arrange
        final today = DateOnly.today();
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: today.subtractDays(10),
          completedDays: {today},
        );

        // Act
        final result = useCase.getCurrentWeek(habit);

        // Assert
        expect(result, hasLength(7));
        // Проверяем, что сегодняшний день отмечен как выполненный
        final todayWeekday = today.weekday - 1; // 0-6 для Пн-Вс
        expect(result[todayWeekday], isTrue);
      });

      test('getPreviousWeek должен возвращать предыдущую неделю', () {
        // Arrange
        final today = DateOnly.today();
        final lastWeek = today.subtractDays(7);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: today.subtractDays(20),
          completedDays: {lastWeek},
        );

        // Act
        final result = useCase.getPreviousWeek(habit);

        // Assert
        expect(result, hasLength(7));
      });

      test('countCompletedDays должен правильно считать выполненные дни', () {
        // Arrange
        final weekStats = [true, false, true, true, false, false, true];

        // Act
        final result = useCase.countCompletedDays(weekStats);

        // Assert
        expect(result, equals(4));
      });

      test('isWeekPerfect должен определять идеальную неделю', () {
        // Arrange
        final perfectWeek = [true, true, true, true, true, true, true];
        final imperfectWeek = [true, false, true, true, true, true, true];

        // Act & Assert
        expect(useCase.isWeekPerfect(perfectWeek), isTrue);
        expect(useCase.isWeekPerfect(imperfectWeek), isFalse);
      });

      test('getWeekCompletionRate должен возвращать правильный процент', () {
        // Arrange
        final weekStats1 = [true, true, true, true, true, true, true]; // 100%
        final weekStats2 = [
          true,
          false,
          true,
          false,
          true,
          false,
          true,
        ]; // 4/7 ≈ 57%
        final weekStats3 = [
          false,
          false,
          false,
          false,
          false,
          false,
          false,
        ]; // 0%

        // Act & Assert
        expect(useCase.getWeekCompletionRate(weekStats1), equals(1.0));
        expect(
          useCase.getWeekCompletionRate(weekStats2),
          closeTo(0.571, 0.001),
        );
        expect(useCase.getWeekCompletionRate(weekStats3), equals(0.0));
      });
    });

    group('Граничные случаи', () {
      test('должен обрабатывать привычку с одним выполненным днем', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 7); // Воскресенье
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {const DateOnly(2024, 1, 3)}, // Только среда
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        expect(
          result,
          equals([false, false, true, false, false, false, false]),
        );
      });

      test('должен обрабатывать привычку с выполненными днями вне недели', () {
        // Arrange
        const endDate = DateOnly(2024, 1, 7); // Воскресенье
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 12, 1),
          completedDays: {
            const DateOnly(2023, 12, 25), // Вне недели
            const DateOnly(2024, 1, 15), // Вне недели
          },
        );

        // Act
        final result = useCase(habit, endDate);

        // Assert
        expect(result, hasLength(7));
        expect(
          result,
          equals([false, false, false, false, false, false, false]),
        );
      });
    });
  });
}
