import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart'; // Sếp nhớ import cái này để tự tạo ID cho user nhé
import '../../../domain/entities/item.dart';
import '../../interfaces/repositories/i_item_repository.dart';

class SqliteItemRepositoryImpl implements IItemRepository {
  Database? _database;
  final _uuid = const Uuid();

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
        // 1. TẠO BẢNG TÀI KHOẢN (USERS)
        await db.execute('''
          CREATE TABLE users(
            id TEXT PRIMARY KEY,
            username TEXT UNIQUE,
            password TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE items(
            id TEXT PRIMARY KEY,
            name TEXT,
            targetPrice REAL,
            currentPrice REAL,
            isBought INTEGER,
            categoryId TEXT,
            purchaseDate TEXT,
            createdAt TEXT,
            userId TEXT -- Cột này để nhận diện đồ của ai
          )
        ''');
      },
    );
  }

  Future<String?> registerAndSync(String username, String password) async {
    final db = await database;
    try {
      String newUserId = _uuid.v4();

      await db.insert('users', {
        'id': newUserId,
        'username': username,
        'password': password,
      });
      await db.rawUpdate('UPDATE items SET userId = ? WHERE userId IS NULL', [newUserId]);

      return newUserId;
    } catch (e) {
      print("Lỗi đăng ký (có thể trùng tên đăng nhập): $e");
      return null;
    }
  }

  Future<String?> login(String username, String password) async {
    final db = await database;
    List<Map<String, dynamic>> result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first['id'] as String;
    }
    return null;
  }

  Future<List<Item>> getItemsForUser(String? currentUserId) async {
    final db = await database;
    List<Map<String, dynamic>> maps;

    if (currentUserId == null) {
      maps = await db.query('items', where: 'userId IS NULL');
    } else {
      maps = await db.query('items', where: 'userId = ?', whereArgs: [currentUserId]);
    }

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
        userId: map['userId'],
      );
    }).toList();
  }

  @override
  Future<List<Item>> getAllItems() async {
    return getItemsForUser(null);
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
        'createdAt': item.createdAt.toIso8601String(),
        'userId': item.userId,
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
          'userId': item.userId,
        },
        where: 'id = ?', whereArgs: [item.id]
    );
  }

  @override
  Future<void> deleteItem(String id) async {
    final db = await database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
  }
}