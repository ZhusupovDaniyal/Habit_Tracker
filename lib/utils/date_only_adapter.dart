import 'package:habit_tracker/utils/date_only.dart';
import 'package:hive/hive.dart';

/// Hive адаптер для DateOnly
class DateOnlyAdapter extends TypeAdapter<DateOnly> {
  @override
  final int typeId = 1;

  @override
  DateOnly read(BinaryReader reader) {
    final json = Map<String, dynamic>.from(
      reader.readMap().cast<String, dynamic>(),
    );
    return DateOnly.fromJson(json);
  }

  @override
  void write(BinaryWriter writer, DateOnly obj) {
    final json = obj.toJson();
    writer.writeMap(json);
  }
}
