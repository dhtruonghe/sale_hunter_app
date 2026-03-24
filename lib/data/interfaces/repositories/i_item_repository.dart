import '../../../domain/entities/item.dart';

abstract class IItemRepository {
  Future<List<Item>> getAllItems();

  Future<void> addItem(Item item);

  Future<void> updateItem(Item item);

  Future<void> deleteItem(String id);

  Future<String?> registerAndSync(String username, String password);

  Future<String?> login(String username, String password);

  Future<List<Item>> getItemsForUser(String? currentUserId);
}
