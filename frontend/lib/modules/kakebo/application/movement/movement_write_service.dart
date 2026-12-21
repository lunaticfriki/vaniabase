import 'package:frontend/modules/kakebo/application/movement/movement_input.dart';

abstract class MovementWriteService {
  Future<String> createMovement(MovementInput input);

  Future<void> updateMovement({
    required String id,
    required MovementInput input,
  });

  Future<void> deleteMovement({required String id});
}
