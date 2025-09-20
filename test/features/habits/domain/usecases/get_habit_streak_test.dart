import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/usecases/get_habit_streak.dart';
import 'package:habit_tracker/utils/date_only.dart';

void main() {
  group('GetHabitStreak Tests', () {
    late GetHabitStreak useCase;

    setUp(() {
      useCase = GetHabitStreak();
    });

    group('Базовые сценарии streak', () {
      test('должен возвращать 0 для привычки без выполненных дней', () {
        // Arrange
        const habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: DateOnly(2024, 1, 1),
        );
        const today = DateOnly(2024, 1, 10);

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(0));
      });

      test('должен возвращать 1 для привычки выполненной только сегодня', () {
        // Arrange
        const today = DateOnly(2024, 1, 10);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {today},
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(1));
      });

      test('должен возвращать правильный streak для последовательных дней', () {
        // Arrange
        const today = DateOnly(2024, 1, 10);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 8), // 2 дня назад
            const DateOnly(2024, 1, 9), // вчера
            const DateOnly(2024, 1, 10), // сегодня
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(3));
      });

      test('должен возвращать 0 если сегодня не выполнено и вчера тоже', () {
        // Arrange
        const today = DateOnly(2024, 1, 10);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 7), // 3 дня назад
            const DateOnly(2024, 1, 8), // 2 дня назад
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(0));
      });
    });

    group('Прерывистые дни', () {
      test('должен останавливать подсчет на первом пропуске', () {
        // Arrange
        const today = DateOnly(2024, 1, 10);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 5), // старый streak
            const DateOnly(2024, 1, 6), // старый streak
            // пропуск 7 и 8
            const DateOnly(2024, 1, 9), // вчера
            const DateOnly(2024, 1, 10), // сегодня
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(2)); // только 9 и 10 января
      });

      test(
        'должен считать streak с вчерашнего дня если сегодня не выполнено',
        () {
          // Arrange
          const today = DateOnly(2024, 1, 10);
          final habit = Habit(
            id: '1',
            title: 'Test Habit',
            createdAt: const DateOnly(2024, 1, 1),
            completedDays: {
              const DateOnly(2024, 1, 7), // 3 дня назад
              const DateOnly(2024, 1, 8), // 2 дня назад
              const DateOnly(2024, 1, 9), // вчера
              // сегодня не выполнено
            },
          );

          // Act
          final result = useCase(habit, today);

          // Assert
          expect(result, equals(3)); // 7, 8, 9 января
        },
      );

      test('должен правильно обрабатывать одиночные выполненные дни', () {
        // Arrange
        const today = DateOnly(2024, 1, 10);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 3), // одиночный день
            const DateOnly(2024, 1, 5), // одиночный день
            const DateOnly(2024, 1, 9), // вчера
            // сегодня не выполнено
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(1)); // только 9 января
      });
    });

    group('Переход месяца', () {
      test('должен правильно считать streak через переход месяца', () {
        // Arrange
        const today = DateOnly(2024, 2, 2); // 2 февраля
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            const DateOnly(2024, 1, 30), // 30 января
            const DateOnly(2024, 1, 31), // 31 января
            const DateOnly(2024, 2, 1), // 1 февраля
            const DateOnly(2024, 2, 2), // 2 февраля
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(4));
      });

      test('должен правильно обрабатывать февраль в високосном году', () {
        // Arrange
        const today = DateOnly(2024, 3, 1); // 1 марта 2024 (високосный год)
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 2, 1),
          completedDays: {
            const DateOnly(2024, 2, 28), // 28 февраля
            const DateOnly(2024, 2, 29), // 29 февраля (високосный)
            const DateOnly(2024, 3, 1), // 1 марта
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(3));
      });

      test('должен правильно обрабатывать февраль в обычном году', () {
        // Arrange
        const today = DateOnly(2023, 3, 1); // 1 марта 2023 (обычный год)
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 2, 1),
          completedDays: {
            const DateOnly(2023, 2, 27), // 27 февраля
            const DateOnly(2023, 2, 28), // 28 февраля (последний день)
            const DateOnly(2023, 3, 1), // 1 марта
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(3));
      });
    });

    group('Переход года', () {
      test('должен правильно считать streak через Новый год', () {
        // Arrange
        const today = DateOnly(2024, 1, 2); // 2 января 2024
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 12, 1),
          completedDays: {
            const DateOnly(2023, 12, 30), // 30 декабря 2023
            const DateOnly(2023, 12, 31), // 31 декабря 2023
            const DateOnly(2024, 1, 1), // 1 января 2024
            const DateOnly(2024, 1, 2), // 2 января 2024
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(4));
      });

      test('должен обрабатывать пропуск в Новый год', () {
        // Arrange
        const today = DateOnly(2024, 1, 3); // 3 января 2024
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2023, 12, 1),
          completedDays: {
            const DateOnly(2023, 12, 30), // 30 декабря 2023
            const DateOnly(2023, 12, 31), // 31 декабря 2023
            // пропуск 1 января 2024
            const DateOnly(2024, 1, 2), // 2 января 2024
            const DateOnly(2024, 1, 3), // 3 января 2024
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(2)); // только 2 и 3 января
      });
    });

    group('Часовые пояса и DateOnly', () {
      test('должен работать корректно с DateOnly независимо от времени', () {
        // DateOnly не зависит от часовых поясов,
        // но проверим корректность работы
        const today = DateOnly(2024, 6, 15); // Летнее время
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 6, 1),
          completedDays: {
            const DateOnly(2024, 6, 13),
            const DateOnly(2024, 6, 14),
            const DateOnly(2024, 6, 15),
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(3));
      });

      test('должен работать с датами в разных месяцах одного года', () {
        const today = DateOnly(2024, 7, 1);
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 6, 1),
          completedDays: {
            const DateOnly(2024, 6, 29),
            const DateOnly(2024, 6, 30),
            const DateOnly(2024, 7, 1),
          },
        );

        // Act
        final result = useCase(habit, today);

        // Assert
        expect(result, equals(3));
      });
    });

    group('Дополнительные методы', () {
      test('getCurrentStreak должен использовать сегодняшнюю дату', () {
        // Arrange
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: DateOnly.today().subtractDays(5),
          completedDays: {DateOnly.today().subtractDays(1), DateOnly.today()},
        );

        // Act
        final result = useCase.getCurrentStreak(habit);

        // Assert
        expect(result, equals(2));
      });

      test('getMaxStreak должен возвращать максимальный streak', () {
        // Arrange
        final habit = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: const DateOnly(2024, 1, 1),
          completedDays: {
            // Первый streak: 3 дня
            const DateOnly(2024, 1, 1),
            const DateOnly(2024, 1, 2),
            const DateOnly(2024, 1, 3),
            // Пропуск
            // Второй streak: 5 дней (максимальный)
            const DateOnly(2024, 1, 10),
            const DateOnly(2024, 1, 11),
            const DateOnly(2024, 1, 12),
            const DateOnly(2024, 1, 13),
            const DateOnly(2024, 1, 14),
            // Пропуск
            // Третий streak: 2 дня
            const DateOnly(2024, 1, 20),
            const DateOnly(2024, 1, 21),
          },
        );

        // Act
        final result = useCase.getMaxStreak(habit);

        // Assert
        expect(result, equals(5));
      });

      test('isStreakActive должен возвращать true если выполнено '
          'сегодня или вчера', () {
        // Arrange
        final today = DateOnly.today();
        final yesterday = today.subtractDays(1);

        final habitToday = Habit(
          id: '1',
          title: 'Test Habit',
          createdAt: today.subtractDays(5),
          completedDays: {today},
        );

        final habitYesterday = Habit(
          id: '2',
          title: 'Test Habit',
          createdAt: today.subtractDays(5),
          completedDays: {yesterday},
        );

        final habitInactive = Habit(
          id: '3',
          title: 'Test Habit',
          createdAt: today.subtractDays(5),
          completedDays: {today.subtractDays(2)},
        );

        // Act & Assert
        expect(useCase.isStreakActive(habitToday), isTrue);
        expect(useCase.isStreakActive(habitYesterday), isTrue);
        expect(useCase.isStreakActive(habitInactive), isFalse);
      });

      test(
        'getDaysUntilStreakLoss должен возвращать правильное количество дней',
        () {
          // Arrange
          final today = DateOnly.today();
          final yesterday = today.subtractDays(1);

          final habitToday = Habit(
            id: '1',
            title: 'Test Habit',
            createdAt: today.subtractDays(5),
            completedDays: {today},
          );

          final habitYesterday = Habit(
            id: '2',
            title: 'Test Habit',
            createdAt: today.subtractDays(5),
            completedDays: {yesterday},
          );

          final habitLost = Habit(
            id: '3',
            title: 'Test Habit',
            createdAt: today.subtractDays(5),
            completedDays: {today.subtractDays(2)},
          );

          // Act & Assert
          expect(useCase.getDaysUntilStreakLoss(habitToday), equals(1));
          expect(useCase.getDaysUntilStreakLoss(habitYesterday), equals(0));
          expect(useCase.getDaysUntilStreakLoss(habitLost), equals(0));
        },
      );
    });
  });
}
