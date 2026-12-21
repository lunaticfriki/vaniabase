import 'package:frontend/modules/kakebo/application/movement/movement_read_model.dart';

abstract class MovementReadService {
  Stream<List<MovementReadModel>> watchMovements();

  Future<MovementReadModel> getMovement({required String id});
}
