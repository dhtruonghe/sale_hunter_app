import '../../../domain/entities/item.dart';

abstract class IItemRepository {
  Future<List<Item>> getAllItems();
  Future<void> addItem(Item item);
  Future<void> updateItem(Item item);
  Future<void> deleteItem(String id);
}