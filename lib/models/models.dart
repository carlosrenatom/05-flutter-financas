/// Tipos de transação: receita ou despesa.
enum TransactionType { income, expense }

/// Uma transação financeira (receita ou despesa).
class Transaction {
  final int? id;
  final String title;
  final double amount;
  final TransactionType type;
  final String category;
  final DateTime date;
  final String? note;

  const Transaction({
    this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note,
  });

  /// Valida a transação. Retorna null quando válida, ou a mensagem de erro.
  static String? validate({
    required String title,
    required double amount,
    required String category,
  }) {
    if (title.trim().isEmpty) return 'Informe um título.';
    if (amount <= 0) return 'O valor deve ser maior que zero.';
    if (category.trim().isEmpty) return 'Informe uma categoria.';
    return null;
  }

  bool get isValid =>
      validate(title: title, amount: amount, category: category) == null;

  Transaction copyWith({
    int? id,
    String? title,
    double? amount,
    TransactionType? type,
    String? category,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'type': type.name,
        'category': category,
        'date': date.toIso8601String(),
        'note': note,
      };

  factory Transaction.fromMap(Map<String, Object?> map) {
    return Transaction(
      id: map['id'] as int?,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      type: TransactionType.values.byName(map['type'] as String),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
    );
  }
}

/// Uma categoria de transação, com cor (valor ARGB) e ícone (nome do ícone).
class Category {
  final int? id;
  final String name;
  final TransactionType type;
  final int colorValue;
  final String iconName;

  const Category({
    this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    required this.iconName,
  });

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type.name,
        'colorValue': colorValue,
        'iconName': iconName,
      };

  Category copyWith({
    int? id,
    String? name,
    TransactionType? type,
    int? colorValue,
    String? iconName,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
    );
  }

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
      type: TransactionType.values.byName(map['type'] as String),
      colorValue: map['colorValue'] as int,
      iconName: map['iconName'] as String,
    );
  }

  /// Categorias padrão criadas na primeira execução do app.
  static List<Category> defaults() => const [
        Category(name: 'Salário', type: TransactionType.income,
            colorValue: 0xFF2E7D32, iconName: 'work'),
        Category(name: 'Freelance', type: TransactionType.income,
            colorValue: 0xFF00897B, iconName: 'laptop'),
        Category(name: 'Outros ganhos', type: TransactionType.income,
            colorValue: 0xFF5E35B1, iconName: 'add'),
        Category(name: 'Alimentação', type: TransactionType.expense,
            colorValue: 0xFFE65100, iconName: 'restaurant'),
        Category(name: 'Transporte', type: TransactionType.expense,
            colorValue: 0xFF1565C0, iconName: 'directions_bus'),
        Category(name: 'Moradia', type: TransactionType.expense,
            colorValue: 0xFF6D4C41, iconName: 'home'),
        Category(name: 'Lazer', type: TransactionType.expense,
            colorValue: 0xFFAD1457, iconName: 'movie'),
        Category(name: 'Saúde', type: TransactionType.expense,
            colorValue: 0xFF00838F, iconName: 'local_hospital'),
        Category(name: 'Outros gastos', type: TransactionType.expense,
            colorValue: 0xFF616161, iconName: 'more_horiz'),
      ];
}

/// Uma meta de economia: juntar [targetAmount] até [deadline].
class Goal {
  final int? id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime? deadline;

  const Goal({
    this.id,
    required this.title,
    required this.targetAmount,
    this.savedAmount = 0,
    this.deadline,
  });

  /// Valida a meta. Retorna null quando válida, ou a mensagem de erro.
  static String? validate({required String title, required double target}) {
    if (title.trim().isEmpty) return 'Informe um título para a meta.';
    if (target <= 0) return 'O valor da meta deve ser maior que zero.';
    return null;
  }

  /// Progresso de 0.0 a 1.0 (pode passar de 1.0 quando a meta é superada).
  double get progress =>
      targetAmount <= 0 ? 0 : savedAmount / targetAmount;

  bool get isReached => progress >= 1.0;

  Goal copyWith({
    int? id,
    String? title,
    double? targetAmount,
    double? savedAmount,
    DateTime? deadline,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      deadline: deadline ?? this.deadline,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'deadline': deadline?.toIso8601String(),
      };

  factory Goal.fromMap(Map<String, Object?> map) {
    return Goal(
      id: map['id'] as int?,
      title: map['title'] as String,
      targetAmount: (map['targetAmount'] as num).toDouble(),
      savedAmount: (map['savedAmount'] as num).toDouble(),
      deadline: map['deadline'] == null
          ? null
          : DateTime.parse(map['deadline'] as String),
    );
  }
}
