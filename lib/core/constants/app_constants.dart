/// Константы приложения
class AppConstants {
  // Предотвращаем создание экземпляров
  AppConstants._();

  // ============================================================================
  // UI CONSTANTS
  // ============================================================================

  /// Стандартные отступы
  static const double paddingSmall = 8;
  static const double paddingMedium = 16;
  static const double paddingLarge = 24;

  /// Радиусы скругления
  static const double borderRadiusSmall = 8;
  static const double borderRadiusMedium = 12;
  static const double borderRadiusLarge = 16;

  /// Размеры иконок
  static const double iconSizeSmall = 16;
  static const double iconSizeMedium = 24;
  static const double iconSizeLarge = 32;

  // ============================================================================
  // BUSINESS LOGIC CONSTANTS
  // ============================================================================

  /// Минимальная длина названия привычки
  static const int minHabitTitleLength = 1;

  /// Максимальная длина названия привычки
  static const int maxHabitTitleLength = 100;

  /// Количество дней в неделе
  static const int daysInWeek = 7;

  // ============================================================================
  // STORAGE CONSTANTS
  // ============================================================================

  /// Ключ для хранения привычек в Hive
  static const String habitsBoxKey = 'habits';

  // ============================================================================
  // ANIMATION CONSTANTS
  // ============================================================================

  /// Стандартная длительность анимации
  static const Duration animationDuration = Duration(milliseconds: 300);

  /// Быстрая анимация
  static const Duration animationDurationFast = Duration(milliseconds: 150);

  /// Медленная анимация
  static const Duration animationDurationSlow = Duration(milliseconds: 500);
}
