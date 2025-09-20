import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/providers.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';
import 'package:habit_tracker/features/habits/presentation/controllers/habits_controller.dart';
import 'package:habit_tracker/utils/date_only.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitsRepo extends Mock implements HabitsRepo {}

void main() {
  setUpAll(() {
    // Регистрируем fallback значения для mocktail
    registerFallbackValue(
      Habit(
        id: 'test',
        title: 'Test Habit',
        createdAt: DateOnly.today(),
        completedDays: {},
      ),
    );
  });

  group('HabitsController Tests', () {
    late MockHabitsRepo mockRepo;
    late ProviderContainer container;

    setUp(() {
      mockRepo = MockHabitsRepo();
      container = ProviderContainer(
        overrides: [
          // Мокаем репозиторий через правильный провайдер
          habitsRepoProvider.overrideWith((ref) => mockRepo),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    group('HabitsActions', () {
      test('should add habit and invalidate list', () async {
        // Arrange
        when(() => mockRepo.add(any())).thenAnswer((_) async {});
        when(() => mockRepo.list()).thenAnswer((_) async => []);

        final actions = container.read(habitsActionsProvider);

        // Act
        await actions.addHabit('Тестовая привычка');

        // Assert
        verify(
          () => mockRepo.add(
            any(
              that: isA<Habit>().having(
                (h) => h.title,
                'title',
                'Тестовая привычка',
              ),
            ),
          ),
        ).called(1);
      });

      test('should toggle habit today and invalidate list', () async {
        // Arrange
        const habitId = 'test-id';
        final today = DateOnly.today();

        when(
          () => mockRepo.toggleCompleteToday(habitId, today),
        ).thenAnswer((_) async {});
        when(() => mockRepo.list()).thenAnswer((_) async => []);

        final actions = container.read(habitsActionsProvider);

        // Act
        await actions.toggleHabitToday(habitId);

        // Assert
        verify(() => mockRepo.toggleCompleteToday(habitId, today)).called(1);
      });

      test('should delete habit and invalidate list', () async {
        // Arrange
        const habitId = 'test-id';

        when(() => mockRepo.delete(habitId)).thenAnswer((_) async {});
        when(() => mockRepo.list()).thenAnswer((_) async => []);

        final actions = container.read(habitsActionsProvider);

        // Act
        await actions.deleteHabit(habitId);

        // Assert
        verify(() => mockRepo.delete(habitId)).called(1);
      });
    });

    group('Habit Extensions - Streak Logic', () {
      test('should return 0 streak for habit with no completed days', () {
        // Arrange
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: DateOnly.today(),
          completedDays: {},
        );

        // Act & Assert
        expect(habit.currentStreak, 0);
      });

      test(
        'should calculate current streak correctly when completed today',
        () {
          // Arrange
          final today = DateOnly.today();
          final habit = Habit(
            id: '1',
            title: 'Test',
            createdAt: today.subtractDays(10),
            completedDays: {
              today.subtractDays(2),
              today.subtractDays(1),
              today,
            },
          );

          // Act & Assert
          expect(habit.currentStreak, 3);
        },
      );

      test(
        'should calculate current streak correctly when not completed today',
        () {
          // Arrange
          final today = DateOnly.today();
          final habit = Habit(
            id: '1',
            title: 'Test',
            createdAt: today.subtractDays(10),
            completedDays: {
              today.subtractDays(3),
              today.subtractDays(2),
              today.subtractDays(1),
            },
          );

          // Act & Assert
          expect(habit.currentStreak, 3);
        },
      );

      test('should return 0 streak when there is a gap in completion', () {
        // Arrange
        final today = DateOnly.today();
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: today.subtractDays(10),
          completedDays: {
            today.subtractDays(5),
            today.subtractDays(4),
            today.subtractDays(1),
            today,
          },
        );

        // Act & Assert
        expect(habit.currentStreak, 2); // Только последние 2 дня подряд
      });

      test('should toggle completion correctly', () {
        // Arrange
        final today = DateOnly.today();
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: today,
          completedDays: {},
        );

        // Act - добавляем выполнение
        final habitWithCompletion = habit.toggleCompletionFor(today);

        // Assert
        expect(habitWithCompletion.completedDays.contains(today), true);
        expect(habitWithCompletion.currentStreak, 1);

        // Act - убираем выполнение
        final habitWithoutCompletion = habitWithCompletion.toggleCompletionFor(
          today,
        );

        // Assert
        expect(habitWithoutCompletion.completedDays.contains(today), false);
        expect(habitWithoutCompletion.currentStreak, 0);
      });

      test('should toggle completion today correctly', () {
        // Arrange
        final today = DateOnly.today();
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: today,
          completedDays: {},
        );

        // Act
        final toggledHabit = habit.toggleCompletionToday();

        // Assert
        expect(toggledHabit.isCompletedToday, true);
        expect(toggledHabit.currentStreak, 1);
      });

      test('should calculate total completed days correctly', () {
        // Arrange
        final today = DateOnly.today();
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: today.subtractDays(10),
          completedDays: {
            today.subtractDays(5),
            today.subtractDays(3),
            today.subtractDays(1),
            today,
          },
        );

        // Act & Assert
        expect(habit.totalCompletedDays, 4);
      });

      test('should check if completed on specific date', () {
        // Arrange
        final today = DateOnly.today();
        final yesterday = today.subtractDays(1);
        final habit = Habit(
          id: '1',
          title: 'Test',
          createdAt: today.subtractDays(10),
          completedDays: {today},
        );

        // Act & Assert
        expect(habit.isCompletedOn(today), true);
        expect(habit.isCompletedOn(yesterday), false);
      });

      test('should check if completed today', () {
        // Arrange
        final today = DateOnly.today();
        final habitCompleted = Habit(
          id: '1',
          title: 'Test',
          createdAt: today,
          completedDays: {today},
        );

        final habitNotCompleted = Habit(
          id: '2',
          title: 'Test',
          createdAt: today,
          completedDays: {},
        );

        // Act & Assert
        expect(habitCompleted.isCompletedToday, true);
        expect(habitNotCompleted.isCompletedToday, false);
      });
    });
  });
}
