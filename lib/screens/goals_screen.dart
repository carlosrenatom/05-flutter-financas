import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';
import '../services/finance_service.dart';

/// Metas de economia: valor alvo, progresso, prazo e aportes.
class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _titleController = TextEditingController();
  final _targetController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _targetController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _showNewGoalDialog() async {
    _titleController.clear();
    _targetController.clear();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nova meta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Título'),
            ),
            TextField(
              controller: _targetController,
              decoration:
                  const InputDecoration(labelText: 'Valor alvo (R\$)'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final target =
                  double.tryParse(_targetController.text.replaceAll(',', '.'));
              final error = Goal.validate(
                title: _titleController.text,
                target: target ?? 0,
              );
              if (error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(error)),
                );
                return;
              }
              await context.read<FinanceProvider>().addGoal(
                    Goal(
                      title: _titleController.text.trim(),
                      targetAmount: target!,
                    ),
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Criar'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddAmountDialog(Goal goal) async {
    _amountController.clear();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Adicionar à meta "${goal.title}"'),
        content: TextField(
          controller: _amountController,
          decoration: const InputDecoration(labelText: 'Valor (R\$)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final amount = double.tryParse(
                  _amountController.text.replaceAll(',', '.'));
              if (amount == null || amount <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Informe um valor maior que zero.')),
                );
                return;
              }
              await context
                  .read<FinanceProvider>()
                  .addToGoal(goal, amount);
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Metas')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showNewGoalDialog,
        child: const Icon(Icons.add),
      ),
      body: provider.goals.isEmpty
          ? const Center(
              child: Text('Nenhuma meta ainda. Crie a primeira!'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.goals.length,
              itemBuilder: (context, i) {
                final goal = provider.goals[i];
                final progress = goal.progress.clamp(0.0, 1.0);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                goal.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (goal.isReached)
                              const Chip(
                                label: Text('Atingida!'),
                                backgroundColor: Colors.green,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: progress),
                        const SizedBox(height: 8),
                        Text(
                          '${FinanceService.formatBRL(goal.savedAmount)} de ${FinanceService.formatBRL(goal.targetAmount)} '
                          '(${(goal.progress * 100).toStringAsFixed(0)}%)',
                        ),
                        if (goal.deadline != null)
                          Text(
                              'Prazo: ${goal.deadline!.day}/${goal.deadline!.month}/${goal.deadline!.year}'),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: () => _showAddAmountDialog(goal),
                              child: const Text('Adicionar valor'),
                            ),
                            const SizedBox(width: 8),
                            if (goal.id != null)
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () =>
                                    provider.deleteGoal(goal.id!),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
