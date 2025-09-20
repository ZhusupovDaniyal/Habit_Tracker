/// Текстовые константы приложения
class AppStrings {
  // Предотвращаем создание экземпляров
  AppStrings._();

  // ============================================================================
  // ОБЩИЕ СТРОКИ
  // ============================================================================

  static const String appTitle = 'Трекер привычек';
  static const String ok = 'ОК';
  static const String cancel = 'Отмена';
  static const String delete = 'Удалить';
  static const String add = 'Добавить';
  static const String save = 'Сохранить';
  static const String edit = 'Редактировать';

  // ============================================================================
  // ЭКРАН СПИСКА ПРИВЫЧЕК
  // ============================================================================

  static const String habitsListTitle = 'Мои привычки';
  static const String addHabitTitle = 'Добавить привычку';
  static const String habitTitleHint = 'Название привычки';
  static const String emptyHabitsTitle = 'Пока нет привычек';
  static const String emptyHabitsSubtitle =
      'Добавьте первую привычку, чтобы начать отслеживание';
  static const String deleteHabitTitle = 'Удалить привычку?';
  static const String deleteHabitMessage = 'Это действие нельзя отменить';

  // ============================================================================
  // СТАТИСТИКА И ПРОГРЕСС
  // ============================================================================

  static const String thisWeek = 'Эта неделя';
  static const String streak = 'Серия';
  static const String days = 'дней';
  static const String day = 'день';
  static const String totalDays = 'Всего дней';
  static const String completedDays = 'Выполнено дней';

  // ============================================================================
  // ОШИБКИ
  // ============================================================================

  static const String errorGeneral = 'Произошла ошибка';
  static const String errorLoadingHabits = 'Ошибка загрузки привычек';
  static const String errorSavingHabit = 'Ошибка сохранения привычки';
  static const String errorDeletingHabit = 'Ошибка удаления привычки';
  static const String errorEmptyTitle = 'Название не может быть пустым';
  static const String errorTitleTooLong = 'Название слишком длинное';

  // ============================================================================
  // ДНИ НЕДЕЛИ
  // ============================================================================

  static const List<String> weekDaysShort = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Вс',
  ];

  static const List<String> weekDaysFull = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];
}
