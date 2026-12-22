import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:financas_pessoais/widgets/category_chart.dart';

void main() {
  testWidgets('CategoryChart mostra as categorias e porcentagens',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: CategoryChart(
            data: {'Alimentação': 400, 'Moradia': 1500},
          ),
        ),
      ),
    );

    expect(find.text('Alimentação'), findsOneWidget);
    expect(find.text('Moradia'), findsOneWidget);
    // Moradia (1500 de 1900) ≈ 79%.
    expect(find.text('79%'), findsOneWidget);
  });

  testWidgets('CategoryChart vazio mostra mensagem implícita sem erro',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: CategoryChart(data: {})),
      ),
    );
    expect(find.byType(CategoryChart), findsOneWidget);
  });
}
