import '../models/models.dart';

/// Lógica de negócio pura de finanças pessoais, sem dependência do Flutter.
///
/// Fica separada da interface para ser testada com `flutter test` (ou com
/// `dart test` puro) sem precisar de emulador nem de banco de dados.
class FinanceService {
  /// Saldo = receitas - despesas.
  static double balance(List<Transaction> transactions) {
    var total = 0.0;
    for (final t in transactions) {
      total += t.type == TransactionType.income ? t.amount : -t.amount;
    }
    return total;
  }

  /// Soma das receitas.
  static double totalIncome(List<Transaction> transactions) =>
      transactions
          .where((t) => t.type == TransactionType.income)
          .fold(0.0, (sum, t) => sum + t.amount);

  /// Soma das despesas.
  static double totalExpense(List<Transaction> transactions) =>
      transactions
          .where((t) => t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount);

  /// Soma por categoria (só despesas por padrão; passe [type] para filtrar).
  static Map<String, double> totalByCategory(
    List<Transaction> transactions, {
    TransactionType? type,
  }) {
    final result = <String, double>{};
    for (final t in transactions) {
      if (type != null && t.type != type) continue;
      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }
    return result;
  }

  /// Transações de um mês específico (ano + mês).
  static List<Transaction> filterByMonth(
    List<Transaction> transactions,
    int year,
    int month,
  ) {
    return transactions
        .where((t) => t.date.year == year && t.date.month == month)
        .toList();
  }

  /// Transações de um tipo e/ou categoria.
  static List<Transaction> filter(
    List<Transaction> transactions, {
    TransactionType? type,
    String? category,
  }) {
    return transactions.where((t) {
      if (type != null && t.type != type) return false;
      if (category != null && t.category != category) return false;
      return true;
    }).toList();
  }

  /// Progresso de uma meta (0.0 a 1.0+, igual a [Goal.progress]).
  static double goalProgress(Goal goal) => goal.progress;

  /// Quanto ainda falta para atingir a meta (nunca negativo).
  static double goalRemaining(Goal goal) {
    final remaining = goal.targetAmount - goal.savedAmount;
    return remaining > 0 ? remaining : 0;
  }

  /// Valida uma transação antes de salvar. Retorna null quando válida.
  static String? validateTransaction(Transaction t) =>
      Transaction.validate(
        title: t.title,
        amount: t.amount,
        category: t.category,
      );

  /// Valida uma meta antes de salvar. Retorna null quando válida.
  static String? validateGoal(Goal g) =>
      Goal.validate(title: g.title, target: g.targetAmount);

  /// Formata um valor em reais (pt-BR), sem depender do pacote intl.
  static String formatBRL(double value) {
    final sign = value < 0 ? '-' : '';
    final abs = value.abs();
    final cents = ((abs - abs.truncate()) * 100).round();
    var integer = abs.truncate().toString();
    final groups = <String>[];
    while (integer.length > 3) {
      groups.insert(0, integer.substring(integer.length - 3));
      integer = integer.substring(0, integer.length - 3);
    }
    groups.insert(0, integer);
    final centsStr = cents.toString().padLeft(2, '0');
    return '${sign}R\$ ${groups.join('.')},$centsStr';
  }
}
