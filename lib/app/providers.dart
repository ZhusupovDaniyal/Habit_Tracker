import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/features/habits/data/repositories/habits_repo_hive.dart';
import 'package:habit_tracker/features/habits/domain/repositories/habits_repo.dart';

/// Провайдер для репозитория привычек
final habitsRepoProvider = Provider<HabitsRepo>((ref) {
  return HabitsRepoHive();
});

/// Провайдер для инициализации хранилища
final storageInitProvider = FutureProvider<void>((ref) async {
  // Инициализация уже выполнена в bootstrap.dart
});
