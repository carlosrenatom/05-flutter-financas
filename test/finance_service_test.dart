import 'package:flutter_test/flutter_test.dart';
import 'package:financas_pessoais/models/models.dart';
import 'package:financas_pessoais/services/finance_service.dart';

void main() {
  final income = Transaction(
    title: 'Salário',
    amount: 5000,
    type: TransactionType.income,
    category: 'Salário',
    date: DateTime(2026, 12, 5),
  );
  final food = Transaction(
    title: 'Supermercado',
    amount: 400,
    type: TransactionType.expense,
    category: 'Alimentação',
    date: DateTime(2026, 12, 8),
  );
  final rent = Transaction(
    title: 'Aluguel',
    amount: 1500,
    type: TransactionType.expense,
    category: 'Moradia',
    date: DateTime(2026, 11, 10),
  );
  final all = [income, food, rent];

  group('saldo', () {
    test('saldo = receitas - despesas', () {
      expect(FinanceService.balance(all), 3100);
    });

    test('saldo vazio é zero', () {
      expect(FinanceService.balance([]), 0);
    });

    test('total de receitas e despesas', () {
      expect(FinanceService.totalIncome(all), 5000);
      expect(FinanceService.totalExpense(all), 1900);
    });
  });

  group('soma por categoria', () {
    test('soma despesas por categoria', () {
      final byCategory = FinanceService.totalByCategory(
        all,
        type: TransactionType.expense,
      );
      expect(byCategory['Alimentação'], 400);
      expect(byCategory['Moradia'], 1500);
      expect(byCategory.containsKey('Salário'), isFalse);
    });
  });

  group('filtro por mês', () {
    test('filtra apenas o mês informado', () {
      final december = FinanceService.filterByMonth(all, 2026, 12);
      expect(december.length, 2);
      expect(december.map((t) => t.title),
          containsAll(['Salário', 'Supermercado']));
    });

    test('mês sem transações retorna lista vazia', () {
      expect(FinanceService.filterByMonth(all, 2026, 1), isEmpty);
    });
  });

  group('validação de transação', () {
    test('valor zero é inválido', () {
      expect(
        Transaction.validate(title: 'X', amount: 0, category: 'Outros'),
        isNotNull,
      );
    });

    test('valor negativo é inválido', () {
      expect(
        Transaction.validate(title: 'X', amount: -10, category: 'Outros'),
        isNotNull,
      );
    });

    test('título vazio é inválido', () {
      expect(
        Transaction.validate(title: '  ', amount: 10, category: 'Outros'),
        isNotNull,
      );
    });

    test('transação válida passa', () {
      expect(
        Transaction.validate(
            title: 'Salário', amount: 100, category: 'Salário'),
        isNull,
      );
    });
  });

  group('metas', () {
    test('progresso é guardado / alvo', () {
      const goal = Goal(
          title: 'Reserva', targetAmount: 10000, savedAmount: 2500);
      expect(goal.progress, 0.25);
      expect(goal.isReached, isFalse);
    });

    test('meta atingida quando guardado >= alvo', () {
      const goal = Goal(
          title: 'Reserva', targetAmount: 1000, savedAmount: 1000);
      expect(goal.isReached, isTrue);
      expect(FinanceService.goalRemaining(goal), 0);
    });

    test('meta com alvo zero é inválida', () {
      expect(Goal.validate(title: 'Meta', target: 0), isNotNull);
    });

    test('falta o restante para atingir a meta', () {
      const goal = Goal(
          title: 'Reserva', targetAmount: 10000, savedAmount: 2500);
      expect(FinanceService.goalRemaining(goal), 7500);
    });
  });

  group('formatação', () {
    test('formata valor em reais', () {
      expect(FinanceService.formatBRL(1234.56), 'R\$ 1.234,56');
      expect(FinanceService.formatBRL(0), 'R\$ 0,00');
      expect(FinanceService.formatBRL(-50), '-R\$ 50,00');
    });
  });
}
