import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ledger/core/app_localizations.dart';
import 'package:pocket_ledger/data/expense_repository.dart';
import 'package:pocket_ledger/features/reports/reports_page.dart';
import 'package:pocket_ledger/models/expense.dart';

class _FakeExpenseRepository extends Fake implements ExpenseRepository {
  _FakeExpenseRepository(this.totals);

  final List<CategoryTotal> totals;

  @override
  Future<List<CategoryTotal>> getCategoryTotals(DateTime month) async => totals;
}

void main() {
  testWidgets('category detail bars match chart colors within each currency', (
    tester,
  ) async {
    final repository = _FakeExpenseRepository([
      const CategoryTotal(
        category: 'Food',
        currencyCode: 'EGP',
        amountCents: 4000,
        expenseCount: 1,
      ),
      const CategoryTotal(
        category: 'Transport',
        currencyCode: 'EGP',
        amountCents: 2000,
        expenseCount: 1,
      ),
      const CategoryTotal(
        category: 'Transport',
        currencyCode: 'USD',
        amountCents: 7000,
        expenseCount: 1,
      ),
      const CategoryTotal(
        category: 'Food',
        currencyCode: 'USD',
        amountCents: 1000,
        expenseCount: 1,
      ),
    ]);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: ReportsPage(repository: repository)),
      ),
    );
    final egpChart = find.byKey(const ValueKey('category-donut-EGP'));
    for (
      var attempt = 0;
      attempt < 10 && egpChart.evaluate().isEmpty;
      attempt++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(egpChart, findsOneWidget);
    expect(find.byKey(const ValueKey('category-donut-USD')), findsOneWidget);

    for (final entry in const [
      ('EGP', 'Food'),
      ('EGP', 'Transport'),
      ('USD', 'Transport'),
      ('USD', 'Food'),
    ]) {
      final currencyCode = entry.$1;
      final category = entry.$2;
      final chartMarker = tester.widget<Container>(
        find.byKey(ValueKey('category-chart-color-$currencyCode-$category')),
      );
      final chartColor = (chartMarker.decoration! as BoxDecoration).color;
      final detailBar = tester.widget<LinearProgressIndicator>(
        find.byKey(ValueKey('category-detail-bar-$currencyCode-$category')),
      );

      expect(
        detailBar.valueColor!.value,
        chartColor,
        reason:
            '$currencyCode $category detail bar should match its chart marker.',
      );
    }
  });
}
