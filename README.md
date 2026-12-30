# Violet Spend Tracker

Aplicativo Flutter de controle financeiro pessoal 100% offline. Todos os dados ficam em um único arquivo SQLite portátil (`.db`), gerenciado com Drift e Riverpod.

## Regras arquiteturais

- **Inteiros em centavos.** Todas as colunas monetárias (`value_cents`, `limit_cents`) usam `INTEGER` no SQLite e `int` no Dart. A formatação para `BRL` acontece apenas na interface com `NumberFormat.currency(locale: 'pt_BR')` e `FontFeature.tabularFigures()`.
- **Faturas automáticas por cartão.** Compras com `payment_method == 'credit_card'` comparam o dia da compra com `closing_day`: compras antes do fechamento entram na fatura do mês atual, e compras no dia do fechamento ou depois entram na fatura do mês seguinte. A constraint `UNIQUE(credit_card_code, reference_month, reference_year)` impede duplicidade de faturas.
- **Cálculo reativo via SQL.** O total da fatura (`SUM(value_cents)`), o limite comprometido (faturas com `status != 'paid'`) e o saldo disponível em conta são calculados diretamente por consultas SQL reativas do Drift.
- **Backup de arquivo único.** Antes de compartilhar o banco, `DatabaseBackupService` executa `VACUUM INTO ?` no SQLite para gerar um snapshot `.db` autônomo, livre de dependências `-wal` e `-shm`. Na restauração, o serviço valida a assinatura SQLite e o schema, fecha a conexão ativa do Drift, substitui o arquivo `.db` e invalida o `appDatabaseProvider`.

## Estrutura de diretórios

- `lib/core/database/`: tabelas do Drift, enums, DAOs (`UsersDao`, `TransactionsDao`, `CardsDao`, `InvestmentsDao`), `DatabaseBackupService` e providers Riverpod.
- `lib/core/theme/`: tokens de cor (`AppColors`), tipografia `Plus Jakarta Sans` (`AppTypography`) e `AppTheme`.
- `lib/core/widgets/`: botões em pílula, botões circulares `42x42`, barra de progresso de limite (`8dp`), linhas de movimentação e barra de navegação flutuante.
- `lib/features/home/`: dashboard principal com Hero card `#B4F55A`, ações rápidas, resumo de limite `#FCECF3`, resumo de investimentos `#EEF4FA` e atividade recente.
- `lib/features/transactions/`: modal de criação e edição de receitas e despesas com prévia automática da fatura de destino.
- `lib/features/cards/`: gestão de cartões, barra de limite disponível, navegador mensal de faturas e quitação de fatura.
- `lib/features/investments/`: cadastro e listagem de aportes com gráfico de alocação em `fl_chart`.
- `lib/features/backup/`: diagnóstico do arquivo `.db`, exportação `VACUUM INTO`, restauração e perfil local com bloqueio opcional por hash SHA-256.
- `test/financial_rules_test.dart`: testes unitários cobrindo alocação antes/depois do `closingDay`, constraint `UNIQUE` de faturas, liberação de limite após pagamento e snapshot `VACUUM INTO`.

## Como executar

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter test
flutter run
```
