import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/finance_service.dart';
import '../widgets/transaction_form.dart';

/// Lista de transações, com filtro por tipo, categoria e mês.
class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TransactionType? _typeFilter;
  String? _categoryFilter;
  DateTime? _monthFilter;

  List<Transaction> _filtered(FinanceProvider provider) {
    var list = provider.transactions;
    if (_typeFilter != null) {
      list = FinanceService.filter(list, type: _typeFilter);
    }
    if (_categoryFilter != null) {
      list = FinanceService.filter(list, category: _categoryFilter);
    }
    if (_monthFilter != null) {
      list = FinanceService.filterByMonth(
          list, _monthFilter!.year, _monthFilter!.month);
    }
    return list;
  }

  Future<void> _openForm([Transaction? existing]) async {
    await showDialog<void>(
      context: context,
      builder: (_) => TransactionFormDialog(existing: existing),
    );
  }

  Future<void> _confirmDelete(Transaction t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir transação?'),
        content: Text('Excluir "${t.title}"? O saldo será atualizado.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (ok == true && t.id != null) {
      if (!mounted) return;
      await context.read<FinanceProvider>().deleteTransaction(t.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();
    final list = _filtered(provider);
    final categories =
        provider.categories.map((c) => c.name).toSet().toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text('Transações')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: _typeFilter == null,
                  onSelected: (_) => setState(() => _typeFilter = null),
                ),
                ChoiceChip(
                  label: const Text('Receitas'),
                  selected: _typeFilter == TransactionType.income,
                  onSelected: (_) => setState(
                      () => _typeFilter = TransactionType.income),
                ),
                ChoiceChip(
                  label: const Text('Despesas'),
                  selected: _typeFilter == TransactionType.expense,
                  onSelected: (_) => setState(
                      () => _typeFilter = TransactionType.expense),
                ),
                DropdownButton<String?>(
                  value: _categoryFilter,
                  hint: const Text('Categoria'),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Todas')),
                    ...categories.map((c) => DropdownMenuItem(
                        value: c, child: Text(c))),
                  ],
                  onChanged: (v) => setState(() => _categoryFilter = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const Center(
                    child: Text('Nenhuma transação com esses filtros.'))
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      final t = list[i];
                      return Dismissible(
                        key: ValueKey(t.id ?? i),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          await _confirmDelete(t);
                          return false;
                        },
                        child: ListTile(
                          leading: Icon(
                            t.type == TransactionType.income
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: t.type == TransactionType.income
                                ? Colors.green
                                : Colors.red,
                          ),
                          title: Text(t.title),
                          subtitle: Text(
                              '${t.category} • ${t.date.day}/${t.date.month}/${t.date.year}'),
                          trailing: Text(FinanceService.formatBRL(
                              t.type == TransactionType.income
                                  ? t.amount
                                  : -t.amount)),
                          onTap: () => _openForm(t),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
