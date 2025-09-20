import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker/app/app.dart';
import 'package:habit_tracker/features/habits/data/adapters/habit_adapter.dart';
import 'package:habit_tracker/utils/date_only_adapter.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Точка входа в приложение с инициализацией
Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Инициализация Hive
  await Hive.initFlutter();

  // Регистрация адаптеров
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(DateOnlyAdapter());

  runApp(const ProviderScope(child: HabitTrackerApp()));
}
