import 'package:habit_tracker/features/habits/domain/entities/habit.dart';
import 'package:hive/hive.dart';

/// Hive адаптер для сущности Habit
/// Использует JSON сериализацию для хранения данных
class HabitAdapter extends TypeAdapter<Habit> {
  @override
  final int typeId = 0;

  @override
  Habit read(BinaryReader reader) {
    final json = reader.readMap();
    return Habit.fromDynamicJson(json);
  }

  @override
  void write(BinaryWriter writer, Habit obj) {
    final json = obj.toJson();
    writer.writeMap(json);
  }
}
