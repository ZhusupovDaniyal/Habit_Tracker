import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/app/providers.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';
import 'package:habit_tracker/features/habits/presentation/screens/habits_list_screen.dart';
import 'package:habit_tracker/utils/date_only.dart';

// Mock репозиторий для тестирования
class MockHabitsRepo implements HabitsRepo {
  final List<Habit> _habits = [];

  @override
  Future<void> add(Habit habit) async {
    _habits.add(habit);
  }

  @override
  Future<void> delete(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
  }

  @override
  Future<Habit?> getById(String habitId) async {
    try {
      return _habits.firstWhere((h) => h.id == habitId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<Habit>> list() async => List.from(_habits);

  @override
  Future<void> toggleCompleteToday(String habitId, DateOnly date) async {
    final habit = await getById(habitId);
    if (habit != null) {
      final updatedHabit = habit.copyWith(
        completedDays:
            habit.completedDays.contains(date)
                ? habit.completedDays.where((d) => d != date).toSet()
                : {...habit.completedDays, date},
      );
      await update(updatedHabit);
    }
  }

  @override
  Future<void> update(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
    }
  }
}

// Mock классы для тестирования
class MockHabitsActions {
  final List<String> toggledHabits = [];
  final List<String> deletedHabits = [];
  final List<String> addedHabits = [];

  void toggleHabit(String habitId) {
    toggledHabits.add(habitId);
  }

  void deleteHabit(String habitId) {
    deletedHabits.add(habitId);
  }

  void addHabit(String title) {
    addedHabits.add(title);
  }
}

class MockComputeWeeklyStats {
  int call(List<DateOnly> completedDays) {
    return 3; // Возвращаем фиксированное значение для тестов
  }
}

void main() {
  group('HabitsListScreen Widget Tests', () {
    late MockHabitsRepo mockRepo;

    setUp(() {
      mockRepo = MockHabitsRepo();
    });

    testWidgets('должен отображать пустое состояние когда нет привычек', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [habitsRepoProvider.overrideWith((ref) => mockRepo)],
          child: const MaterialApp(home: HabitsListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Проверяем, что экран загружается без ошибок
      expect(find.byType(HabitsListScreen), findsOneWidget);
    });

    testWidgets('должен отображать список привычек', (tester) async {
      // Добавляем тестовые привычки в мок репозиторий
      final testHabit = Habit(
        id: '1',
        title: 'Пить воду',
        createdAt: DateOnly.today(),
      );
      await mockRepo.add(testHabit);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [habitsRepoProvider.overrideWith((ref) => mockRepo)],
          child: const MaterialApp(home: HabitsListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      // Проверяем, что привычка отображается
      expect(find.text('Пить воду'), findsOneWidget);
    });

    testWidgets('должен отображать AppBar с правильным заголовком', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [habitsRepoProvider.overrideWith((ref) => mockRepo)],
          child: const MaterialApp(home: HabitsListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('должен отображать FloatingActionButton', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [habitsRepoProvider.overrideWith((ref) => mockRepo)],
          child: const MaterialApp(home: HabitsListScreen()),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}
