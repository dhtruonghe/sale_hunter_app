import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sale_hunter_app/domain/entities/item.dart';
import 'package:sale_hunter_app/viewmodels/shopping_list_viewmodel.dart';
import 'package:uuid/uuid.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  String? _selectedCategoryId;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShoppingListViewModel>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ShoppingListViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Săn Sale Tết',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'clone') {
                _showCloneConfirmDialog(context);
              } else if (value == 'clear') {
                _showClearConfirmDialog(context);
              } else if (value == 'template') {
                _showTemplateDialog(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'template',
                child: Row(
                  children: [
                    Icon(Icons.library_add, color: Colors.green),
                    SizedBox(width: 8),
                    Text('Dùng danh sách mẫu'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clone',
                child: Row(
                  children: [
                    Icon(Icons.copy_all, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Nhân bản danh sách'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Xóa toàn bộ'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dự kiến', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), // Chữ xám đậm
                    Text(
                      '${viewModel.totalTargetPrice}đ',
                      style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16), // Số màu xanh (giống biểu đồ)
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Đã chi', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)), // Chữ xám đậm
                    Text(
                      '${viewModel.totalSpent}đ',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16), // Số màu đỏ (giống biểu đồ)
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(viewModel),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddForm(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(ShoppingListViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.errorMessage != null) {
      return Center(child: Text('Lỗi: ${viewModel.errorMessage}'));
    }

    final displayItems = viewModel.filteredItems;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Tìm món đồ (VD: Bia, Bánh...)',
              prefixIcon: const Icon(Icons.search, color: Colors.red),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide(color: Colors.grey.shade300, width: 1),
              ),
            ),
            onChanged: (value) {
              context.read<ShoppingListViewModel>().setSearchQuery(value);
            },
          ),
        ),

        Expanded(
          child: displayItems.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.shopping_basket_outlined,
                        size: 80,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Chưa có món nào trong giỏ!',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: displayItems.length,
                  itemBuilder: (context, index) {
                    final item = displayItems[index];
                    final isDeal = viewModel.isGoodDeal(item);
                    final category = viewModel.getCategoryById(item.categoryId);

                    return Dismissible(
                      key: ValueKey(item.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Colors.red,
                        ),
                        padding: const EdgeInsets.only(right: 20),
                        alignment: Alignment.centerRight,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (direction) {
                        viewModel.delete(item.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Đã xóa ${item.name}'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Card(
                        elevation: 2,
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          leading: IconButton(
                            icon: Icon(
                              item.isBought
                                  ? Icons.check_circle
                                  : Icons.radio_button_unchecked,
                              color: item.isBought ? Colors.green : Colors.grey,
                            ),
                            onPressed: () {
                              _updateItem(item);
                            },
                          ),
                          title: Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (category != null)
                                Text(
                                  '${category.iconHex} ${category.name}',
                                  style: const TextStyle(
                                    fontStyle: FontStyle.italic,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                              Text('Ngân sách: ${item.targetPrice}đ'),
                              if (item.currentPrice != null)
                                Text(
                                  'Giá thực tế: ${item.currentPrice}đ',
                                  style: TextStyle(
                                    color: isDeal
                                        ? Colors.green[700]
                                        : Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              if (item.purchaseDate != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Mua lúc: ${item.purchaseDate!.hour}:${item.purchaseDate!.minute.toString().padLeft(2, '0')} ngày ${item.purchaseDate!.day}/${item.purchaseDate!.month}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isDeal)
                                const Icon(
                                  Icons.local_fire_department,
                                  color: Colors.orange,
                                ),
                              if (!item.isBought)
                                IconButton(
                                  icon: const Icon(
                                    Icons.shopping_cart_checkout,
                                    color: Colors.blue,
                                  ),
                                  tooltip: 'Mua nhanh đúng giá dự kiến',
                                  onPressed: () {
                                    final updatedItem = Item(
                                      id: item.id,
                                      name: item.name,
                                      targetPrice: item.targetPrice,
                                      currentPrice: item.targetPrice,
                                      isBought: true,
                                      categoryId: item.categoryId,
                                      purchaseDate: DateTime.now(),
                                      createdAt: item.createdAt,
                                    );

                                    viewModel.update(updatedItem);

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Đã chốt đơn nhanh: ${item.name}',
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          onTap: () {
                            _showEditDialog(context, item);
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showAddForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nhập tên'),
              ),
              DropdownButtonFormField<String>(
                value:
                    _selectedCategoryId ??
                    context.read<ShoppingListViewModel>().categories.first.id,
                decoration: const InputDecoration(labelText: 'Hạng mục'),
                items: context.read<ShoppingListViewModel>().categories.map((
                  category,
                ) {
                  return DropdownMenuItem<String>(
                    value: category.id,
                    child: Text('${category.iconHex} ${category.name}'),
                  );
                }).toList(),
                onChanged: (String? newId) {
                  _selectedCategoryId = newId;
                },
              ),
              TextField(
                controller: _priceController,
                decoration: const InputDecoration(
                  labelText: 'Nhập giá dự kiến',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _addToCart,
                icon: const Icon(Icons.add_shopping_cart_outlined),
                label: const Text('Thêm vào giỏ'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  void _addToCart() {
    final name = _nameController.text;
    final price = double.tryParse(_priceController.text) ?? 0;

    if (name.trim().isEmpty) {
      return;
    }

    final uuid = const Uuid();
    String id = uuid.v4();
    final newItem = Item(
      id: id,
      name: name,
      targetPrice: price,
      isBought: false,
      categoryId:
          _selectedCategoryId ??
          context.read<ShoppingListViewModel>().categories.first.id,
      createdAt: DateTime.now(),
    );
    context.read<ShoppingListViewModel>().add(newItem);
    _nameController.clear();
    _priceController.clear();
    Navigator.pop(context);
  }

  void _updateItem(Item item) {
    final isNowBought = !item.isBought;
    final updatedItem = Item(
      id: item.id,
      name: item.name,
      targetPrice: item.targetPrice,
      currentPrice: item.currentPrice,
      isBought: isNowBought,
      categoryId: item.categoryId,
      purchaseDate: isNowBought ? DateTime.now() : null,
      createdAt: item.createdAt,
    );
    context.read<ShoppingListViewModel>().update(updatedItem);
  }

  void _showEditDialog(BuildContext context, Item currentItem) {
    final editTargetPriceController = TextEditingController(
      text: currentItem.targetPrice.toStringAsFixed(0),
    );
    final editActualPriceController = TextEditingController(
      text: currentItem.currentPrice?.toStringAsFixed(0) ?? '',
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cập nhật món đồ', style: TextStyle(fontSize: 18)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Món đồ: ${currentItem.name}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: editTargetPriceController,
                decoration: const InputDecoration(
                  labelText: 'Giá mục tiêu / Dự kiến (VNĐ)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: editActualPriceController,
                decoration: const InputDecoration(
                  labelText: 'Giá thực tế lúc mua (VNĐ)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                final newTargetPrice =
                    double.tryParse(editTargetPriceController.text) ??
                    currentItem.targetPrice;
                final newActualPrice = double.tryParse(
                  editActualPriceController.text,
                );

                final updatedItem = Item(
                  id: currentItem.id,
                  name: currentItem.name,
                  targetPrice: newTargetPrice,
                  currentPrice: newActualPrice,
                  isBought: newActualPrice != null
                      ? true
                      : currentItem.isBought,
                  categoryId: currentItem.categoryId,
                  purchaseDate: currentItem.purchaseDate,
                  createdAt: currentItem.createdAt,
                );

                context.read<ShoppingListViewModel>().update(updatedItem);
                Navigator.pop(context);
              },
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  void _showCloneConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.amber),
            SizedBox(width: 8),
            Text('Tạo đợt sắm mới?'),
          ],
        ),
        content: const Text(
            'Tính năng này sẽ nhân bản toàn bộ danh sách hiện tại.\n\nCác món mới sẽ được giữ nguyên Giá dự kiến, nhưng trạng thái sẽ trả về "Chưa mua". Rất tiện lợi cho đợt đi siêu thị tiếp theo!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            onPressed: () {
              context.read<ShoppingListViewModel>().cloneCurrentList();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('🎉 Đã nhân bản danh sách thành công!')),
              );
            },
            child: const Text('Nhân bản ngay'),
          ),
        ],
      ),
    );
  }

  void _showClearConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('CẢNH BÁO', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text('Bạn có chắc chắn muốn xóa TOÀN BỘ danh sách không? Dữ liệu thống kê cũng sẽ biến mất và không thể khôi phục!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              context.read<ShoppingListViewModel>().clearAllItems();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Đã dọn dẹp sổ sách!')),
              );
            },
            child: const Text('Xóa sạch'),
          ),
        ],
      ),
    );
  }

  void _showTemplateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Chọn danh sách có sẵn', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Text('🐓', style: TextStyle(fontSize: 28)),
              title: const Text('Mâm cúng Tất Niên', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Gà, xôi, ngũ quả, vàng mã...'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              tileColor: Colors.grey.shade100,
              onTap: () {
                context.read<ShoppingListViewModel>().loadTemplate('mam_cung');
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Đã nạp 5 món Đồ cúng vào giỏ!')),
                );
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Text('🍬', style: TextStyle(fontSize: 28)),
              title: const Text('Combo Tiếp khách', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('Bia, nước ngọt, bánh mứt...'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              tileColor: Colors.grey.shade100,
              onTap: () {
                context.read<ShoppingListViewModel>().loadTemplate('banh_keo');
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('✅ Đã nạp 5 món Bánh kẹo vào giỏ!')),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
