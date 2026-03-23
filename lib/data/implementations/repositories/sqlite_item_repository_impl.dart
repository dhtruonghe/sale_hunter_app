import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../domain/entities/item.dart';
import '../../interfaces/repositories/i_item_repository.dart';

class SqliteItemRepositoryImpl implements IItemRepository {
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sale_hunter.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE items(
            id TEXT PRIMARY KEY,
            name TEXT,
            targetPrice REAL,
            currentPrice REAL,
            isBought INTEGER,
            categoryId TEXT,
            purchaseDate TEXT,
            createdAt TEXT -- ĐÃ THÊM CỘT NGÀY TẠO
          )
        ''');
      },
    );
  }

  @override
  Future<List<Item>> getAllItems() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('items');
    return maps.map((map) {
      return Item(
        id: map['id'],
        name: map['name'],
        targetPrice: map['targetPrice'],
        currentPrice: map['currentPrice'],
        isBought: map['isBought'] == 1,
        categoryId: map['categoryId'],
        purchaseDate: map['purchaseDate'] != null ? DateTime.parse(map['purchaseDate']) : null,
        createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      );
    }).toList();
  }

  @override
  Future<void> addItem(Item item) async {
    final db = await database;
    await db.insert(
      'items',
      {
        'id': item.id,
        'name': item.name,
        'targetPrice': item.targetPrice,
        'currentPrice': item.currentPrice,
        'isBought': item.isBought ? 1 : 0,
        'categoryId': item.categoryId,
        'purchaseDate': item.purchaseDate?.toIso8601String(),
        'createdAt': item.createdAt.toIso8601String(), // LƯU NGÀY TẠO VÀO DB
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateItem(Item item) async {
    final db = await database;
    await db.update(
        'items',
        {
          'id': item.id,
          'name': item.name,
          'targetPrice': item.targetPrice,
          'currentPrice': item.currentPrice,
          'isBought': item.isBought ? 1 : 0,
          'categoryId': item.categoryId,
          'purchaseDate': item.purchaseDate?.toIso8601String(),
          'createdAt': item.createdAt.toIso8601String(),
        },
        where: 'id = ?', whereArgs: [item.id]
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    final db = await database;
    await db.delete(
        'items',
        where: 'id = ?', whereArgs: [id]
    );
  }
}