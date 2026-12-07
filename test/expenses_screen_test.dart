import 'package:car_tracker/main.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/state/app_state.dart';
import 'package:car_tracker/utils/expense_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppState state;

  setUpAll(initTestDatabase);
  setUp(() async => state = await AppState.load(await openMemoryDatabase()));
  tearDown(() => state.dispose());

  final now = DateTime.now();
  final thisMonth = DateTime(now.year, now.month, 1);
  final lastMonth = DateTime(now.year, now.month - 1, 15);
  final lastYear = DateTime(now.year - 1, 6, 1);

  /// Mashina va uch oyga tarqalgan to'rt xarajat qo'shib, Xarajatlar
  /// bo'limini ochadi.
  Future<void> openExpenses(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() async {
      final car = await state.addCar(sampleCar());
      Future<void> add(ExpenseCategory c, int sum, DateTime d) =>
          state.addExpense(
            Expense(carId: car.id!, category: c, amount: sum, date: d),
          );
      await add(ExpenseCategory.fuel, 200000, thisMonth);
      await add(ExpenseCategory.wash, 50000, thisMonth);
      await add(ExpenseCategory.repair, 700000, lastMonth);
      await add(ExpenseCategory.fuel, 150000, lastYear);
    });
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
  }

  String total(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(const ValueKey('expenses-total'))).data!;

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.tap(find.byKey(ValueKey(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('ro\'yxat oylar bo\'yicha guruhlangan, jami to\'g\'ri', (
    tester,
  ) async {
    await openExpenses(tester);

    expect(total(tester), '1 100 000 so\'m');
    expect(find.text('4 ta xarajat'), findsOneWidget);
    // Oy sarlavhalari yangidan eskiga.
    final headers = [thisMonth, lastMonth, lastYear].map(formatMonth).toList();
    final ys = [for (final h in headers) tester.getTopLeft(find.text(h)).dy];
    expect(ys, orderedEquals([...ys]..sort()));
  });

  testWidgets('davr va kategoriya filtri jamini o\'zgartiradi', (tester) async {
    await openExpenses(tester);

    await tapKey(tester, 'period-thisMonth');
    expect(total(tester), '250 000 so\'m');
    expect(find.text('Filtr bo\'yicha jami'), findsOneWidget);

    await tapKey(tester, 'filter-fuel');
    expect(total(tester), '200 000 so\'m');
    expect(find.text('1 ta xarajat'), findsOneWidget);

    // Davr «Hammasi» — o'tgan yilgi yoqilg'i ham qo'shiladi.
    await tapKey(tester, 'period-all');
    expect(total(tester), '350 000 so\'m');

    // Mos yozuv yo'q holat va filtrni tozalash.
    await tapKey(tester, 'filter-fuel');
    await tapKey(tester, 'period-thisMonth');
    await tapKey(tester, 'filter-repair');
    expect(find.text('Mos xarajat topilmadi'), findsOneWidget);
    await tester.tap(find.text('Filtrni tozalash'));
    await tester.pumpAndSettle();
    expect(total(tester), '1 100 000 so\'m');
  });

  testWidgets('xarajatni ochib tahrirlash', (tester) async {
    await openExpenses(tester);
    final wash = state.expenses.firstWhere(
      (e) => e.category == ExpenseCategory.wash,
    );

    await tapKey(tester, 'expense-${wash.id}');
    await tester.enterText(find.byKey(const ValueKey('amount')), '60000');
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('save')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(state.expenses.firstWhere((e) => e.id == wash.id).amount, 60000);
    expect(state.expenses, hasLength(4));
    expect(total(tester), '1 110 000 so\'m');
  });

  testWidgets('surib o\'chirish tasdiq so\'raydi', (tester) async {
    await openExpenses(tester);
    final repair = state.expenses.firstWhere(
      (e) => e.category == ExpenseCategory.repair,
    );
    final tile = find.byKey(ValueKey('expense-${repair.id}'));

    // Bekor qilinsa — yozuv joyida qoladi.
    await tester.drag(tile, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bekor qilish'));
    await tester.pumpAndSettle();
    expect(tile, findsOneWidget);
    expect(state.expenses, hasLength(4));

    await tester.drag(tile, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'O\'chirish'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(tile, findsNothing);
    expect(state.expenses.map((e) => e.id), isNot(contains(repair.id)));
    expect(total(tester), '400 000 so\'m');
  });

  testWidgets('tahrirlash oynasidan o\'chirish', (tester) async {
    await openExpenses(tester);
    final wash = state.expenses.firstWhere(
      (e) => e.category == ExpenseCategory.wash,
    );

    await tapKey(tester, 'expense-${wash.id}');
    await tapKey(tester, 'delete-expense');
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'O\'chirish'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('save')), findsNothing); // forma yopildi
    expect(state.expenses, hasLength(3));
    expect(find.text('Moyka xarajati o\'chirildi'), findsOneWidget);
  });

  testWidgets('xarajat yo\'q bo\'lsa bo\'sh holat va qo\'shish oynasi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.runAsync(() => state.addCar(sampleCar()));
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Xarajatlar yo\'q'), findsOneWidget);
    await tapKey(tester, 'add-expense');
    expect(find.text('Qaysi xarajat?'), findsOneWidget);
    await tapKey(tester, 'category-fuel');
    expect(find.byKey(const ValueKey('amount')), findsOneWidget);
  });

  testWidgets('tor ekran va katta shriftda toshib chiqmaydi', (tester) async {
    await openExpenses(tester);
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
