import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../providers/finance_provider.dart';

/// Lista de categorias, com contagem de transações por categoria.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Categorias')),
      body: ListView.builder(
        itemCount: provider.categories.length,
        itemBuilder: (context, i) {
          final c = provider.categories[i];
          final count = provider.transactions
              .where((t) => t.category == c.name)
              .length;
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(c.colorValue),
              child: const Icon(Icons.category, color: Colors.white),
            ),
            title: Text(c.name),
            subtitle: Text(
              '${c.type == TransactionType.income ? 'Receita' : 'Despesa'} • $count transações',
            ),
            trailing: count == 0 && c.id != null
                ? IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => provider.deleteCategory(c.id!),
                  )
                : null,
          );
        },
      ),
    );
  }
}
