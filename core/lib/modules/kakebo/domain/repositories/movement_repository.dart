import 'package:core/modules/identity/domain/value_objects/user_id.dart';
import 'package:core/modules/kakebo/domain/entities/movement.dart';
import 'package:core/modules/kakebo/domain/value_objects/account_id.dart';
import 'package:core/modules/kakebo/domain/value_objects/calendar_day.dart';
import 'package:core/modules/kakebo/domain/value_objects/movement_id.dart';

abstract class MovementRepository {
  Future<Movement?> findById(MovementId id);

  Future<List<Movement>> listByOwner(
    UserId ownerId, {
    CalendarDay? from,
    CalendarDay? to,
    AccountId? account,
  });

  Future<void> save(Movement movement);

  Future<void> delete(MovementId id);
}
