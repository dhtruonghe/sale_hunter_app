class Category {
  final String id;
  final String name;
  final String iconHex;
  final double? budgetLimit;
  Category({
    required this.id,
    required this.name,
    this.iconHex = '',
    this.budgetLimit,
  });
}