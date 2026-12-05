import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/expense_item.dart';

class ExpenseService {
  static final ExpenseService _instance = ExpenseService._internal();
  factory ExpenseService() => _instance;
  ExpenseService._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'akshu_expenses.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE expenses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            category TEXT NOT NULL,
            date TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> addExpense(ExpenseItem item) async {
    final db = await database;
    return await db.insert('expenses', item.toMap());
  }

  Future<List<ExpenseItem>> getTodayExpenses() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      where: 'date LIKE ?',
      whereArgs: ['$today%'],
      orderBy: 'id DESC',
    );
    return maps.map((e) => ExpenseItem.fromMap(e)).toList();
  }

  Future<double> getTodayTotal() async {
    final list = await getTodayExpenses();
    double total = 0.0;
    for (final item in list) {
      total += item.amount;
    }
    return total;
  }

  Future<List<ExpenseItem>> getAllExpenses() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'expenses',
      orderBy: 'id DESC',
    );
    return maps.map((e) => ExpenseItem.fromMap(e)).toList();
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}

