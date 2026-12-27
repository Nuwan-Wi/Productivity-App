import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'database_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future get database async {
    if (_database != null) return _database!;
    _database = await _initDB('productivity.db');
    return _database!;
  }

  Future _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _createDB(Database db, int version) async {
    // Tasks Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.tasksTable} (
        ${DatabaseConstants.id} TEXT PRIMARY KEY,
        ${DatabaseConstants.title} TEXT NOT NULL,
        ${DatabaseConstants.description} TEXT,
        ${DatabaseConstants.category} TEXT,
        ${DatabaseConstants.priority} TEXT NOT NULL,
        ${DatabaseConstants.dueDate} TEXT,
        ${DatabaseConstants.isCompleted} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.createdAt} TEXT NOT NULL,
        ${DatabaseConstants.updatedAt} TEXT NOT NULL
      )
    ''');

    // Wishlist Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.wishlistTable} (
        ${DatabaseConstants.id} TEXT PRIMARY KEY,
        ${DatabaseConstants.title} TEXT NOT NULL,
        ${DatabaseConstants.price} REAL,
        ${DatabaseConstants.link} TEXT,
        ${DatabaseConstants.notes} TEXT,
        ${DatabaseConstants.category} TEXT,
        ${DatabaseConstants.isPurchased} INTEGER NOT NULL DEFAULT 0,
        ${DatabaseConstants.createdAt} TEXT NOT NULL,
        ${DatabaseConstants.updatedAt} TEXT NOT NULL
      )
    ''');

    // Grocery Table
    await db.execute('''
      CREATE TABLE ${DatabaseConstants.groceryTable} (
        ${DatabaseConstants.id} TEXT PRIMARY KEY,
        ${DatabaseConstants.title} TEXT NOT NULL,
        ${DatabaseConstants.quantity} TEXT NOT NULL,
        ${DatabaseConstants.category} TEXT,
        ${DatabaseConstants.status} TEXT NOT NULL DEFAULT 'pending',
        ${DatabaseConstants.createdAt} TEXT NOT NULL,
        ${DatabaseConstants.updatedAt} TEXT NOT NULL
      )
    ''');

    // Expenses Table
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'paid',
        date TEXT NOT NULL,
        due_date TEXT,
        notes TEXT,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    // Add expenses table
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'paid',
        date TEXT NOT NULL,
        due_date TEXT,
        notes TEXT,
        is_recurring INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }
}

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}