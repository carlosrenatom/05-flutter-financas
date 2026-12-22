import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../services/finance_service.dart';

/// Ajustes e perfil simples: resumo geral e informações do app.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 36,
            child: Icon(Icons.person, size: 36),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('Minha conta', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.receipt_long),
            title: const Text('Transações registradas'),
            trailing: Text('${provider.transactions.length}'),
          ),
          ListTile(
            leading: const Icon(Icons.category),
            title: const Text('Categorias'),
            trailing: Text('${provider.categories.length}'),
          ),
          ListTile(
            leading: const Icon(Icons.flag),
            title: const Text('Metas ativas'),
            trailing: Text('${provider.goals.length}'),
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Saldo total'),
            trailing: Text(FinanceService.formatBRL(provider.balance)),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.info),
            title: Text('Finanças Pessoais'),
            subtitle: Text(
                'Versão 1.0.0 • Dados salvos localmente no aparelho (SQLite).'),
          ),
        ],
      ),
    );
  }
}
