import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/finance_service.dart';
import '../widgets/category_chart.dart';
import 'transactions_screen.dart';

/// Dashboard: saldo total, receitas e despesas do mês e gráfico por categoria.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  String get _monthLabel {
    const months = [
      'janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho',
      'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro',
    ];
    return '${months[_month.month - 1]} de ${_month.year}';
  }

  void _changeMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    if (provider.loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final monthTx = provider.transactionsOfMonth(_month);
    final income = FinanceService.totalIncome(monthTx);
    final expense = FinanceService.totalExpense(monthTx);
    final byCategory = provider.expensesByCategory(_month);

    return Scaffold(
      appBar: AppBar(title: const Text('Finanças Pessoais')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo total'),
                  Text(
                    FinanceService.formatBRL(provider.balance),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Text(_monthLabel,
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: _SummaryTile(
                  label: 'Receitas',
                  value: income,
                  color: Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryTile(
                  label: 'Despesas',
                  value: expense,
                  color: Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Despesas por categoria',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (byCategory.isEmpty)
            const Text('Nenhuma despesa neste mês.')
          else
            CategoryChart(data: byCategory),
          const SizedBox(height: 16),
          Text('Últimas transações',
              style: Theme.of(context).textTheme.titleMedium),
          ...monthTx.take(5).map((t) => ListTile(
                leading: Icon(
                  t.type == TransactionType.income
                      ? Icons.arrow_upward
                      : Icons.arrow_downward,
                  color: t.type == TransactionType.income
                      ? Colors.green
                      : Colors.red,
                ),
                title: Text(t.title),
                subtitle: Text(t.category),
                trailing: Text(FinanceService.formatBRL(
                    t.type == TransactionType.income ? t.amount : -t.amount)),
              )),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                    builder: (_) => const TransactionsScreen()),
              );
            },
            icon: const Icon(Icons.add),
            label: const Text('Nova transação'),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            Text(
              FinanceService.formatBRL(value),
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
