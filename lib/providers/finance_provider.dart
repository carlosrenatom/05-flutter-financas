import 'package:flutter/foundation.dart' hide Category;

import '../models/models.dart';
import '../services/database_helper.dart';
import '../services/finance_service.dart';

/// Estado do app, com ChangeNotifier (Provider).
///
/// Carrega as transações, categorias e metas do banco local e expõe os
/// totais calculados por [FinanceService]. Toda alteração salva no banco e
/// notifica a interface.
class FinanceProvider extends ChangeNotifier {
  final DatabaseHelper db;

  FinanceProvider({DatabaseHelper? db}) : db = db ?? DatabaseHelper.instance;

  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  List<Goal> _goals = [];
  bool _loading = true;

  List<Transaction> get transactions => List.unmodifiable(_transactions);
  List<Category> get categories => List.unmodifiable(_categories);
  List<Goal> get goals => List.unmodifiable(_goals);
  bool get loading => _loading;

  double get balance => FinanceService.balance(_transactions);
  double get totalIncome => FinanceService.totalIncome(_transactions);
  double get totalExpense => FinanceService.totalExpense(_transactions);

  /// Transações do mês de [month] (padrão: mês atual).
  List<Transaction> transactionsOfMonth([DateTime? month]) {
    final ref = month ?? DateTime.now();
    return FinanceService.filterByMonth(_transactions, ref.year, ref.month);
  }

  Map<String, double> expensesByCategory([DateTime? month]) {
    final list = month == null ? _transactions : transactionsOfMonth(month);
    return FinanceService.totalByCategory(list, type: TransactionType.expense);
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _transactions = await db.getTransactions();
    _categories = await db.getCategories();
    _goals = await db.getGoals();
    _loading = false;
    notifyListeners();
  }

  /// Adiciona uma transação já validada. Retorna a mensagem de erro, ou null.
  Future<String?> addTransaction(Transaction t) async {
    final error = FinanceService.validateTransaction(t);
    if (error != null) return error;
    final id = await db.insertTransaction(t);
    _transactions.insert(0, t.copyWith(id: id));
    notifyListeners();
    return null;
  }

  Future<String?> updateTransaction(Transaction t) async {
    final error = FinanceService.validateTransaction(t);
    if (error != null) return error;
    await db.updateTransaction(t);
    final index = _transactions.indexWhere((e) => e.id == t.id);
    if (index >= 0) _transactions[index] = t;
    notifyListeners();
    return null;
  }

  Future<void> deleteTransaction(int id) async {
    await db.deleteTransaction(id);
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> addCategory(Category c) async {
    final id = await db.insertCategory(c);
    _categories.add(c.copyWith(id: id));
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await db.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Future<String?> addGoal(Goal g) async {
    final error = FinanceService.validateGoal(g);
    if (error != null) return error;
    final id = await db.insertGoal(g);
    _goals.add(g.copyWith(id: id));
    notifyListeners();
    return null;
  }

  /// Soma [amount] ao valor guardado da meta.
  Future<void> addToGoal(Goal goal, double amount) async {
    final updated = goal.copyWith(savedAmount: goal.savedAmount + amount);
    await db.updateGoal(updated);
    final index = _goals.indexWhere((g) => g.id == goal.id);
    if (index >= 0) _goals[index] = updated;
    notifyListeners();
  }

  Future<void> deleteGoal(int id) async {
    await db.deleteGoal(id);
    _goals.removeWhere((g) => g.id == id);
    notifyListeners();
  }
}
