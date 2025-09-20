import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';
import 'package:habit_tracker/features/habits/presentation/controllers/habits_controller.dart';
import 'package:habit_tracker/features/habits/presentation/screens/habits_list_screen.dart';
import 'package:habit_tracker/utils/date_only.dart';
import 'package:mocktail/mocktail.dart';

class MockHabitsRepo extends Mock implements HabitsRepo {}

class MockHabitsActions extends Mock implements HabitsActions {}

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

  group('HabitsListScreen Golden Tests', () {
    late MockHabitsActions mockActions;

    setUp(() {
      mockActions = MockHabitsActions();
    });

    testGoldens('should render empty state correctly', (tester) async {
      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith((ref) => Future.value(<Habit>[])),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pumpAndSettle();
      await screenMatchesGolden(tester, 'habits_list_screen_empty');
    });

    testGoldens('should render single habit correctly', (tester) async {
      final today = DateOnly.today();
      final habit = Habit(
        id: '1',
        title: 'Пить воду',
        createdAt: today.subtractDays(5),
        completedDays: {
          today.subtractDays(4),
          today.subtractDays(3),
          today.subtractDays(2),
          today.subtractDays(1),
          today,
        },
      );

      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith((ref) => Future.value([habit])),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pumpAndSettle();
      await screenMatchesGolden(tester, 'habits_list_screen_single_habit');
    });

    testGoldens('should render habit with long title correctly', (
      tester,
    ) async {
      final today = DateOnly.today();
      final habit = Habit(
        id: '1',
        title:
            'Очень длинное название привычки которое должно '
            'переноситься на несколько строк',
        createdAt: today.subtractDays(30),
        completedDays: {for (int i = 0; i < 30; i++) today.subtractDays(i)},
      );

      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith((ref) => Future.value([habit])),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pumpAndSettle();
      await screenMatchesGolden(tester, 'habits_list_screen_long_title');
    });

    testGoldens('should render multiple habits with different streaks', (
      tester,
    ) async {
      final today = DateOnly.today();
      final habits = [
        Habit(
          id: '1',
          title: 'Зарядка',
          createdAt: today.subtractDays(10),
          completedDays: {today.subtractDays(2), today.subtractDays(1), today},
        ),
        Habit(
          id: '2',
          title: 'Медитация',
          createdAt: today.subtractDays(20),
          completedDays: {for (int i = 0; i < 7; i++) today.subtractDays(i)},
        ),
        Habit(
          id: '3',
          title: 'Чтение',
          createdAt: today.subtractDays(5),
          completedDays: {},
        ),
        Habit(
          id: '4',
          title: 'Изучение языка',
          createdAt: today.subtractDays(50),
          completedDays: {for (int i = 0; i < 15; i++) today.subtractDays(i)},
        ),
      ];

      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith((ref) => Future.value(habits)),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pumpAndSettle();
      await screenMatchesGolden(tester, 'habits_list_screen_multiple_habits');
    });

    testGoldens('should render loading state correctly', (tester) async {
      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith(
              (ref) =>
                  Future.delayed(const Duration(seconds: 10), () => <Habit>[]),
            ),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pump();
      await screenMatchesGolden(tester, 'habits_list_screen_loading');
    });

    testGoldens('should render error state correctly', (tester) async {
      await tester.pumpWidgetBuilder(
        ProviderScope(
          overrides: [
            habitsListProvider.overrideWith(
              (ref) => Future.error('Ошибка загрузки данных'),
            ),
            habitsActionsProvider.overrideWith((ref) => mockActions),
          ],
          child: const HabitsListScreen(),
        ),
        wrapper: materialAppWrapper(theme: ThemeData.light()),
        surfaceSize: const Size(400, 800),
      );

      await tester.pumpAndSettle();
      await screenMatchesGolden(tester, 'habits_list_screen_error');
    });
  });
}
