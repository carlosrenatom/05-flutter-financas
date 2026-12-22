# Finanças Pessoais — App em Flutter

App de finanças pessoais: controle de receitas, despesas, categorias, metas de economia e saldo, com gráficos por categoria. Tudo salvo localmente no aparelho.

## O que faz

- **Dashboard**: saldo total, receitas e despesas do mês, gráfico de despesas por categoria e últimas transações.
- **Transações**: lista com filtro por tipo, categoria e mês; adicionar, editar e excluir. Excluir atualiza o saldo na hora.
- **Categorias**: Alimentação, Transporte, Moradia, Lazer, Saúde, Salário e outras, cada uma com cor.
- **Metas**: crie metas de economia com valor alvo, acompanhe o progresso e adicione valores guardados.
- **Ajustes**: resumo da conta (transações, categorias, metas e saldo).

## Regras

- Transação só é criada com valor maior que zero, título, categoria e data.
- Saldo = receitas − despesas.
- Meta só é criada com valor alvo maior que zero; o progresso é `guardado / alvo`.
- Filtro por mês usa o ano e o mês da data da transação.

## Tecnologias

- **Flutter + Dart** — Material Design, interface em português (pt-BR)
- **Provider (ChangeNotifier)** — gerenciamento de estado
- **sqflite (SQLite)** — persistência local no aparelho
- **intl** — localização pt-BR

O Flutter é um projeto open source sob licença BSD-3-Clause: https://github.com/flutter/flutter

## Como rodar

Pré-requisitos: Flutter SDK 3.24 ou superior instalado.

```bash
# 1. Instalar as dependências
flutter pub get

# 2. Rodar os testes
flutter test

# 3. Verificar o código
flutter analyze

# 4. Rodar no emulador ou aparelho conectado
flutter run

# Rodar na web (para testar rápido no navegador)
flutter run -d chrome
```

## Testes

```bash
flutter test
```

Os testes cobrem: cálculo de saldo, soma de receitas e despesas, soma por categoria, filtro por mês, validação de transação inválida (valor zero, negativo e título vazio), progresso e conclusão de metas, formatação de valores em reais e o widget do gráfico de categorias.

## Estrutura

```
lib/
  main.dart                  # App, Provider e navegação inferior
  models/models.dart         # Transaction, Category e Goal
  services/
    finance_service.dart     # Lógica de negócio pura (saldo, filtros, metas)
    database_helper.dart     # sqflite: tabelas, seed e CRUD
  providers/finance_provider.dart  # ChangeNotifier
  screens/                   # Dashboard, Transações, Categorias, Metas, Ajustes
  widgets/                   # Formulário de transação e gráfico por categoria
test/
  finance_service_test.dart  # Testes de unidade da lógica de negócio
  widget_test.dart           # Testes de widget do gráfico
```

## Licença

MIT — veja o arquivo [LICENSE](LICENSE).
