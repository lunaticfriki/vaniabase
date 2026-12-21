import 'package:frontend/modules/catalog/application/item/item_read_model.dart';

abstract class CatalogBackupReadService {
  Future<List<ItemReadModel>> fetchAllItems();
}
