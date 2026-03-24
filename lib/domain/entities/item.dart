class Item {
  final String id;
  final String name;
  final double targetPrice;
  final double? currentPrice;
  final bool isBought;
  final String categoryId;
  final DateTime? purchaseDate;
  final DateTime createdAt;
  final String? userId;

  Item({
    required this.id,
    required this.name,
    required this.targetPrice,
    this.currentPrice,
    required this.isBought,
    required this.categoryId,
    this.purchaseDate,
    required this.createdAt,
    this.userId,
  });
}