import 'package:flutter/foundation.dart' hide Category;
import 'package:uuid/uuid.dart';
import '../domain/entities/item.dart';
import '../domain/entities/category.dart';
import '../data/interfaces/repositories/i_item_repository.dart';

class ShoppingListViewModel extends ChangeNotifier {
  final IItemRepository repo;

  ShoppingListViewModel({required this.repo});

  String _searchQuery = '';

  bool isLoading = false;
  String? errorMessage;

  List<Item> items = [];

  // BIẾN LƯU TRẠNG THÁI TÀI KHOẢN
  String? currentUserId;
  String? currentUserName;

  List<Category> categories = [
    Category(id: 'c1', name: 'Bánh kẹo', iconHex: '🍬'),
    Category(id: 'c2', name: 'Quà biếu', iconHex: '🎁'),
    Category(id: 'c3', name: 'Trang trí', iconHex: '🏮'),
    Category(id: 'c4', name: 'Lì xì', iconHex: '🧧'),
    Category(id: 'c5', name: 'Khác', iconHex: '🛒'),
  ];

  Category? getCategoryById(String categoryId) {
    try {
      return categories.firstWhere((c) => c.id == categoryId);
    } catch (e) {
      return null;
    }
  }

  Map<String, double> get categoryBudgets {
    Map<String, double> budgets = {};
    for (var item in items) {
      final category = getCategoryById(item.categoryId);
      final catName = category != null ? '${category.iconHex} ${category.name}' : 'Khác';
      budgets[catName] = (budgets[catName] ?? 0) + item.targetPrice;
    }
    return budgets;
  }

  Map<String, double> get categorySpent {
    Map<String, double> spent = {};
    for (var item in items) {
      if (item.isBought) {
        final category = getCategoryById(item.categoryId);
        final catName = category != null ? '${category.iconHex} ${category.name}' : 'Khác';
        spent[catName] = (spent[catName] ?? 0) + (item.currentPrice ?? 0);
      }
    }
    return spent;
  }

  double get totalTargetPrice {
    return items.fold(0, (sum, item) => sum + item.targetPrice);
  }

  double get totalSpent {
    return items
        .where((item) => item.isBought && item.currentPrice != null)
        .fold(0, (sum, item) => sum + item.currentPrice!);
  }

  bool isGoodDeal(Item item) {
    if (item.currentPrice == null) return false;
    return item.currentPrice! <= item.targetPrice;
  }

  // ==========================================
  // PHẦN 1: LOGIC TÀI KHOẢN (ĐĂNG NHẬP / ĐĂNG KÝ)
  // ==========================================

  Future<bool> login(String username, String password) async {
    final uid = await repo.login(username, password);
    if (uid != null) {
      currentUserId = uid;
      currentUserName = username;
      await init(); // Tải lại dữ liệu của user này
      return true;
    }
    return false; // Sai thông tin
  }

  Future<bool> register(String username, String password) async {
    final uid = await repo.registerAndSync(username, password);
    if (uid != null) {
      currentUserId = uid;
      currentUserName = username;
      await init(); // Tải lại đồ (lúc này đã được đồng bộ vào user mới)
      return true;
    }
    return false; // Trùng tài khoản
  }

  Future<void> logout() async {
    currentUserId = null;
    currentUserName = null;
    await init(); // Tải lại dữ liệu rỗng của Khách vãng lai
  }

  // ==========================================
  // PHẦN 2: LOGIC SẢN PHẨM (CRUD & ĐỒNG BỘ)
  // ==========================================

  // SỬA ĐỔI: Hàm init giờ sẽ lấy data theo User đang đăng nhập
  Future<void> init() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      items = await repo.getItemsForUser(currentUserId);
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> add(Item newItem) async {
    try {
      await repo.addItem(newItem);
      items.insert(0, newItem);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> update(Item updatedItem) async {
    try {
      await repo.updateItem(updatedItem);
      final index = items.indexWhere((i) => i.id == updatedItem.id);
      if (index != -1) {
        items[index] = updatedItem;
        notifyListeners();
      }
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> delete(String id) async {
    try {
      await repo.deleteItem(id);
      items.removeWhere((i) => i.id == id);
      notifyListeners();
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Item> get filteredItems {
    if (_searchQuery.isEmpty) {
      return items;
    }
    return items.where((item) =>
        item.name.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  Map<String, Map<String, double>> get dailyStats {
    Map<String, Map<String, double>> stats = {};

    String formatDate(DateTime date) {
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    }

    for (var item in items) {
      String dateStr = formatDate(item.createdAt);
      stats.putIfAbsent(dateStr, () => {'added': 0.0, 'spent': 0.0});
      stats[dateStr]!['added'] = (stats[dateStr]!['added'] ?? 0) + item.targetPrice;
    }

    for (var item in items) {
      if (item.isBought && item.purchaseDate != null) {
        String dateStr = formatDate(item.purchaseDate!);
        stats.putIfAbsent(dateStr, () => {'added': 0.0, 'spent': 0.0});
        stats[dateStr]!['spent'] = (stats[dateStr]!['spent'] ?? 0) + (item.currentPrice ?? 0);
      }
    }

    return stats;
  }

  Future<void> cloneCurrentList() async {
    final currentItems = List<Item>.from(items);
    const uuid = Uuid();

    for (var item in currentItems) {
      final clonedItem = Item(
        id: uuid.v4(),
        name: item.name,
        targetPrice: item.targetPrice,
        currentPrice: null,
        isBought: false,
        categoryId: item.categoryId,
        purchaseDate: null,
        createdAt: DateTime.now(),
        userId: currentUserId, // THÊM CÁI NÀY: Món mới đẻ ra phải ghi tên chủ
      );
      await repo.addItem(clonedItem);
      items.add(clonedItem);
    }
    notifyListeners();
  }

  Future<void> clearAllItems() async {
    for (var item in items) {
      await repo.deleteItem(item.id);
    }
    items.clear();
    notifyListeners();
  }

  Future<void> loadTemplate(String templateName) async {
    const uuid = Uuid();
    final now = DateTime.now();
    String defaultCategoryId = categories.isNotEmpty ? categories.first.id : '1';
    List<Item> templateItems = [];

    if (templateName == 'mam_cung') {
      templateItems = [
        Item(id: uuid.v4(), name: 'Gà trống luộc (Cúng)', targetPrice: 250000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Xôi gấc', targetPrice: 30000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Vàng mã, trầu cau', targetPrice: 50000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Hoa cúc vàng', targetPrice: 40000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Trái cây (Mâm ngũ quả)', targetPrice: 200000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
      ];
    }
    else if (templateName == 'banh_keo') {
      templateItems = [
        Item(id: uuid.v4(), name: 'Bánh quy Danisa', targetPrice: 180000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Hạt bí / Hạt dưa', targetPrice: 80000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Mứt dừa / Mứt gừng', targetPrice: 120000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Thùng bia Heineken', targetPrice: 420000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
        Item(id: uuid.v4(), name: 'Thùng Coca / Nước ngọt', targetPrice: 180000, isBought: false, categoryId: defaultCategoryId, createdAt: now, userId: currentUserId),
      ];
    }

    for (var item in templateItems) {
      await repo.addItem(item);
      items.add(item);
    }
    notifyListeners();
  }
}