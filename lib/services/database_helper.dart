import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' hide Transaction;

import '../models/models.dart';

/// Persistência local com sqflite (SQLite no aparelho).
///
/// Tabelas: transactions, categories e goals. Na primeira criação, as
/// categorias padrão e algumas transações de exemplo são inseridas.
class DatabaseHelper {
  static const _dbName = 'financas.db';
  static const _dbVersion = 1;

  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), _dbName);
    _db = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE categories(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        colorValue INTEGER NOT NULL,
        iconName TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE goals(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        targetAmount REAL NOT NULL,
        savedAmount REAL NOT NULL DEFAULT 0,
        deadline TEXT
      )
    ''');

    for (final c in Category.defaults()) {
      await db.insert('categories', c.toMap());
    }
    await _seed(db);
  }

  /// Transações de exemplo (mês atual), para o app não abrir vazio.
  Future<void> _seed(Database db) async {
    final now = DateTime.now();
    final examples = [
      Transaction(
        title: 'Salário',
        amount: 5000,
        type: TransactionType.income,
        category: 'Salário',
        date: DateTime(now.year, now.month, 5),
      ),
      Transaction(
        title: 'Supermercado',
        amount: 420.50,
        type: TransactionType.expense,
        category: 'Alimentação',
        date: DateTime(now.year, now.month, 8),
      ),
      Transaction(
        title: 'Ônibus e metrô',
        amount: 180,
        type: TransactionType.expense,
        category: 'Transporte',
        date: DateTime(now.year, now.month, 10),
      ),
      Transaction(
        title: 'Aluguel',
        amount: 1500,
        type: TransactionType.expense,
        category: 'Moradia',
        date: DateTime(now.year, now.month, 10),
      ),
    ];
    for (final t in examples) {
      await db.insert('transactions', t.toMap());
    }
    await db.insert(
      'goals',
      const Goal(
        title: 'Reserva de emergência',
        targetAmount: 10000,
        savedAmount: 2500,
      ).toMap(),
    );
  }

  // ---- Transações ----

  Future<List<Transaction>> getTransactions() async {
    final db = await database;
    final rows = await db.query('transactions', orderBy: 'date DESC, id DESC');
    return rows.map(Transaction.fromMap).toList();
  }

  Future<int> insertTransaction(Transaction t) async {
    final db = await database;
    return db.insert('transactions', t.toMap());
  }

  Future<int> updateTransaction(Transaction t) async {
    final db = await database;
    return db.update(
      'transactions',
      t.toMap(),
      where: 'id = ?',
      whereArgs: [t.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Categorias ----

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows = await db.query('categories', orderBy: 'name');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insertCategory(Category c) async {
    final db = await database;
    return db.insert('categories', c.toMap());
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Metas ----

  Future<List<Goal>> getGoals() async {
    final db = await database;
    final rows = await db.query('goals', orderBy: 'title');
    return rows.map(Goal.fromMap).toList();
  }

  Future<int> insertGoal(Goal g) async {
    final db = await database;
    return db.insert('goals', g.toMap());
  }

  Future<int> updateGoal(Goal g) async {
    final db = await database;
    return db.update('goals', g.toMap(), where: 'id = ?', whereArgs: [g.id]);
  }

  Future<int> deleteGoal(int id) async {
    final db = await database;
    return db.delete('goals', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
