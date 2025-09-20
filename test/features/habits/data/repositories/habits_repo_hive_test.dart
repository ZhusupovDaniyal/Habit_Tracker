import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/features/habits/data/adapters/habit_adapter.dart';
import 'package:habit_tracker/features/habits/data/repositories/habits_repo_hive.dart';
import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:habit_tracker/utils/date_only.dart';
import 'package:habit_tracker/utils/date_only_adapter.dart';
import 'package:hive/hive.dart';

void main() {
  group('HabitsRepoHive', () {
    late HabitsRepoHive repository;
    late Directory tempDir;

    setUpAll(() async {
      // Регистрация адаптеров (только если еще не зарегистрированы)
      if (!Hive.isAdapterRegistered(0)) {
        Hive.registerAdapter(HabitAdapter());
      }
      if (!Hive.isAdapterRegistered(1)) {
        Hive.registerAdapter(DateOnlyAdapter());
      }
    });

    setUp(() async {
      // Создание временной директории для тестов
      tempDir = await Directory.systemTemp.createTemp('testHive');
      Hive.init(tempDir.path);

      repository = HabitsRepoHive();
    });

    tearDown(() async {
      // Очистка после каждого теста
      try {
        await repository.close();
        await Hive.close();
      } catch (e) {
        // Игнорируем ошибки закрытия
      }

      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    group('Основные операции', () {
      test('должен возвращать пустой список изначально', () async {
        final habits = await repository.list();
        expect(habits, isEmpty);
      });

      test('должен добавлять привычку', () async {
        final habit = Habit(
          id: '1',
          title: 'Тестовая привычка',
          createdAt: DateOnly.today(),
        );

        await repository.add(habit);
        final habits = await repository.list();

        expect(habits, hasLength(1));
        expect(habits.first.id, equals('1'));
        expect(habits.first.title, equals('Тестовая привычка'));
      });

      test('должен получать привычку по ID', () async {
        final habit = Habit(
          id: '1',
          title: 'Тестовая привычка',
          createdAt: DateOnly.today(),
        );

        await repository.add(habit);
        final retrieved = await repository.getById('1');

        expect(retrieved, isNotNull);
        expect(retrieved!.id, equals('1'));
        expect(retrieved.title, equals('Тестовая привычка'));
      });

      test('должен возвращать null для несуществующей привычки', () async {
        final retrieved = await repository.getById('nonexistent');
        expect(retrieved, isNull);
      });

      test('должен обновлять привычку', () async {
        final habit = Habit(
          id: '1',
          title: 'Старое название',
          createdAt: DateOnly.today(),
        );

        await repository.add(habit);

        final updatedHabit = habit.copyWith(title: 'Новое название');
        await repository.update(updatedHabit);

        final retrieved = await repository.getById('1');
        expect(retrieved!.title, equals('Новое название'));
      });

      test('должен удалять привычку', () async {
        final habit = Habit(
          id: '1',
          title: 'Тестовая привычка',
          createdAt: DateOnly.today(),
        );

        await repository.add(habit);
        await repository.delete('1');

        final habits = await repository.list();
        expect(habits, isEmpty);
      });
    });

    group('Toggle операции', () {
      late Habit testHabit;

      setUp(() async {
        testHabit = Habit(
          id: '1',
          title: 'Тестовая привычка',
          createdAt: DateOnly.today(),
        );
        await repository.add(testHabit);
      });

      test('должен отмечать привычку как выполненную', () async {
        final today = DateOnly.today();

        await repository.toggleCompleteToday('1', today);

        final updated = await repository.getById('1');
        expect(updated!.completedDays, contains(today));
      });

      test('должен снимать отметку о выполнении', () async {
        final today = DateOnly.today();

        // Сначала отмечаем как выполненную
        await repository.toggleCompleteToday('1', today);
        // Затем снимаем отметку
        await repository.toggleCompleteToday('1', today);

        final updated = await repository.getById('1');
        expect(updated!.completedDays, isNot(contains(today)));
      });

      test('должен работать с разными датами', () async {
        final today = DateOnly.today();
        final yesterday = DateOnly(today.year, today.month, today.day - 1);

        await repository.toggleCompleteToday('1', today);
        await repository.toggleCompleteToday('1', yesterday);

        final updated = await repository.getById('1');
        expect(updated!.completedDays, contains(today));
        expect(updated.completedDays, contains(yesterday));
        expect(updated.completedDays, hasLength(2));
      });
    });

    group('Negative/Edge кейсы', () {
      late Habit testHabit;

      setUp(() async {
        testHabit = Habit(
          id: '1',
          title: 'Тестовая привычка',
          createdAt: DateOnly.today(),
        );
        await repository.add(testHabit);
      });

      test('повторный toggle в один день должен снимать отметку', () async {
        final today = DateOnly.today();

        // Первый toggle - отмечаем
        await repository.toggleCompleteToday('1', today);
        var updated = await repository.getById('1');
        expect(updated!.completedDays, contains(today));

        // Второй toggle - снимаем отметку
        await repository.toggleCompleteToday('1', today);
        updated = await repository.getById('1');
        expect(updated!.completedDays, isNot(contains(today)));

        // Третий toggle - снова отмечаем
        await repository.toggleCompleteToday('1', today);
        updated = await repository.getById('1');
        expect(updated!.completedDays, contains(today));
      });

      test('должен работать с датой из будущего', () async {
        const futureDate = DateOnly(2025, 12, 31);

        await repository.toggleCompleteToday('1', futureDate);

        final updated = await repository.getById('1');
        expect(updated!.completedDays, contains(futureDate));
      });

      test(
        'toggle для несуществующей привычки не должен вызывать ошибку',
        () async {
          final today = DateOnly.today();

          // Не должно выбрасывать исключение
          await repository.toggleCompleteToday('nonexistent', today);

          // Проверяем, что наша тестовая привычка не изменилась
          final updated = await repository.getById('1');
          expect(updated!.completedDays, isEmpty);
        },
      );

      test('должен работать с экстремальными датами', () async {
        const minDate = DateOnly(1900, 1, 1);
        const maxDate = DateOnly(2100, 12, 31);

        await repository.toggleCompleteToday('1', minDate);
        await repository.toggleCompleteToday('1', maxDate);

        final updated = await repository.getById('1');
        expect(updated!.completedDays, contains(minDate));
        expect(updated.completedDays, contains(maxDate));
      });

      test('должен сохранять данные в box', () async {
        final today = DateOnly.today();

        // Добавляем данные
        await repository.toggleCompleteToday('1', today);

        // Проверяем, что данные сохранились
        final updated = await repository.getById('1');
        expect(updated!.completedDays, contains(today));
      });
    });

    group('Множественные операции', () {
      test('должен работать с множественными привычками', () async {
        final habits = List.generate(
          5,
          (i) => Habit(
            id: 'habit_$i',
            title: 'Привычка $i',
            createdAt: DateOnly.today(),
          ),
        );

        // Добавляем все привычки
        for (final habit in habits) {
          await repository.add(habit);
        }

        final retrieved = await repository.list();
        expect(retrieved, hasLength(5));

        // Проверяем, что все привычки добавились
        for (var i = 0; i < 5; i++) {
          expect(retrieved.any((h) => h.id == 'habit_$i'), isTrue);
        }
      });

      test('должен очищать все данные', () async {
        // Добавляем несколько привычек
        for (var i = 0; i < 3; i++) {
          await repository.add(
            Habit(
              id: 'habit_$i',
              title: 'Привычка $i',
              createdAt: DateOnly.today(),
            ),
          );
        }

        await repository.clear();
        final habits = await repository.list();
        expect(habits, isEmpty);
      });
    });
  });
}
