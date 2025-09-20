import 'package:go_router/go_router.dart';
import 'package:habit_tracker/features/habits/presentation/screens/habits_list_screen.dart';

/// Конфигурация маршрутизации приложения
final appRouter = GoRouter(
  initialLocation: '/habits',
  routes: [
    GoRoute(
      path: '/habits',
      name: 'habits',
      builder: (context, state) => const HabitsListScreen(),
    ),
  ],
);

/// Константы маршрутов для типобезопасной навигации
class AppRoutes {
  static const String habits = '/habits';
}
