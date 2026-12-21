import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

Map<CalendarDay, List<MovementReadModel>> groupMovementsByDayUtil(
  Iterable<MovementReadModel> movements,
) {
  final byDay = <CalendarDay, List<MovementReadModel>>{};
  for (final movement in movements) {
    byDay.putIfAbsent(movement.day, () => []).add(movement);
  }
  for (final list in byDay.values) {
    list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }
  return byDay;
}
