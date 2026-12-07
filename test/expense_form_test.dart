import 'package:car_tracker/main.dart';
import 'package:car_tracker/screens/expenses/expense_form_screen.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/expense_fields.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/screens/home/home_screen.dart';
import 'package:car_tracker/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppState state;

  setUpAll(initTestDatabase);
  setUp(() async => state = await AppState.load(await openMemoryDatabase()));
  tearDown(() => state.dispose());

  /// Mashina qo'shib, ilovani Asosiy oynada ochadi.
  Future<void> openHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.runAsync(() => state.addCar(sampleCar()));
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
  }

  Future<void> openCategory(WidgetTester tester, ExpenseCategory c) async {
    final tile = find.byKey(ValueKey('category-${c.name}'));
    // To'r holat kartalaridan pastda — ListView uni ko'ringanda quradi.
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    // Suzuvchi menyu ostidan chiqarish.
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String key, String text) async {
    final field = find.byKey(ValueKey(key));
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    await tester.pump();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('save')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  String fieldText(WidgetTester tester, String key) => tester
      .widget<EditableText>(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(EditableText),
        ),
      )
      .controller
      .text;

  /// Kalendarni ochib, taklif qilingan sanani tasdiqlaydi.
  Future<void> pickDate(WidgetTester tester, String key) async {
    final field = find.byKey(ValueKey(key));
    await tester.ensureVisible(field);
    await tester.tap(field);
    await tester.pumpAndSettle();
    await tester.tap(
      find
          .descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Asosiy oynada 14 ta kategoriya bor', (tester) async {
    await openHome(tester);
    for (final c in ExpenseCategory.values) {
      expect(find.byKey(ValueKey('category-${c.name}')), findsOneWidget);
    }
  });

  testWidgets('kategoriyalar to\'ri tor ekran va katta shriftda sig\'adi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.runAsync(() => state.addCar(sampleCar()));
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Forma ham toshib chiqmaydi.
    await openCategory(tester, ExpenseCategory.tires);
    expect(tester.takeException(), isNull);
  });

  testWidgets('summa bo\'sh bo\'lsa xarajat saqlanmaydi', (tester) async {
    await openHome(tester);
    await openCategory(tester, ExpenseCategory.wash);

    await save(tester);
    expect(find.text('Majburiy maydon'), findsOneWidget);

    // Nol summa ham qabul qilinmaydi (US-1.2).
    await enter(tester, 'amount', '0');
    await save(tester);
    expect(find.text('Summa noldan katta bo\'lishi kerak'), findsOneWidget);
    expect(state.expenses, isEmpty);
  });

  testWidgets('yoqilg\'ida summa miqdor × narxdan hisoblanadi', (tester) async {
    await openHome(tester);
    await openCategory(tester, ExpenseCategory.fuel);

    await enter(tester, 'detail-${DetailKeys.quantity}', '40,5');
    await enter(tester, 'detail-${DetailKeys.unitPrice}', '12500');
    expect(fieldText(tester, 'amount'), '506 250');

    await enter(tester, 'mileage', '86000');
    await save(tester);

    final e = state.expenses.single;
    expect(e.category, ExpenseCategory.fuel);
    expect(e.amount, 506250);
    expect(e.details[DetailKeys.quantity], 40.5);
    expect(e.details[DetailKeys.unitPrice], 12500);
    // Probeg kattaroq — mashina probegi yangilangan.
    expect(state.selectedCar?.mileage, 86000);
  });

  testWidgets('qo\'lda tuzatilgan yoqilg\'i summasi maydonni bosganda '
      'o\'zgarmaydi', (tester) async {
    await openHome(tester);
    // Chegirma bilan: 40 × 12 500 = 500 000, lekin to'langan 480 000.
    final saved = (await tester.runAsync(
      () => state.addExpense(
        Expense(
          carId: state.selectedCar!.id!,
          category: ExpenseCategory.fuel,
          amount: 480000,
          date: DateTime.now(),
          details: {DetailKeys.quantity: 40.0, DetailKeys.unitPrice: 12500},
        ),
      ),
    ))!;
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(HomeScreen));
    ExpenseFormScreen.open(
      context,
      car: state.selectedCar!,
      category: ExpenseCategory.fuel,
      expense: saved,
    );
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'amount'), '480\u202F000');

    // Faqat ko'rish uchun bosish — kursor o'zgaradi, matn emas.
    await tester.tap(
      find.byKey(const ValueKey('detail-${DetailKeys.quantity}')),
    );
    await tester.tap(
      find.byKey(const ValueKey('detail-${DetailKeys.unitPrice}')),
    );
    await tester.pump();
    expect(fieldText(tester, 'amount'), '480\u202F000');
    await save(tester);
    expect(state.expenses.single.amount, 480000);

    // Miqdor haqiqatan o'zgarsa — summa qayta hisoblanadi.
    ExpenseFormScreen.open(
      tester.element(find.byType(HomeScreen)),
      car: state.selectedCar!,
      category: ExpenseCategory.fuel,
      expense: state.expenses.single,
    );
    await tester.pumpAndSettle();
    await enter(tester, 'detail-${DetailKeys.quantity}', '41');
    expect(fieldText(tester, 'amount'), '512\u202F500');
  });

  testWidgets('moyda probeg majburiy va mashina moy ma\'lumoti yangilanadi', (
    tester,
  ) async {
    await openHome(tester);
    await openCategory(tester, ExpenseCategory.oil);

    await enter(tester, 'amount', '350000');
    await save(tester);
    expect(state.expenses, isEmpty);
    expect(find.text('Majburiy maydon'), findsOneWidget);

    await enter(tester, 'mileage', '90000');
    await tester.tap(find.byKey(const ValueKey('detail-filterChanged')));
    await save(tester);

    expect(state.expenses.single.details['filterChanged'], true);
    expect(state.selectedCar?.oilChangeMileage, 90000);
    expect(find.textContaining('moy ma\'lumoti'), findsOneWidget); // xabar
  });

  testWidgets('14 kategoriyaning har biri bo\'yicha xarajat saqlanadi', (
    tester,
  ) async {
    await openHome(tester);

    for (final c in ExpenseCategory.values) {
      // Oldingi saqlash xabari pastki qatordagi kategoriyalarni yopmasin.
      tester
          .state<ScaffoldMessengerState>(find.byType(ScaffoldMessenger))
          .clearSnackBars();
      await tester.pumpAndSettle();
      await openCategory(tester, c);
      await enter(tester, 'amount', '100000');
      if (c.requiresMileage) await enter(tester, 'mileage', '85000');
      for (final f in c.fields(FuelType.petrol).where((f) => f.required)) {
        if (f.kind == DetailKind.date) {
          await pickDate(tester, 'detail-${f.key}');
        } else {
          await enter(tester, 'detail-${f.key}', 'Test');
        }
      }
      await save(tester);
      expect(
        state.expenses.where((e) => e.category == c),
        hasLength(1),
        reason: c.label,
      );
    }
    expect(state.expenses, hasLength(ExpenseCategory.values.length));
    // Sug'urta va texosmotr muddati mashinaga yozilgan.
    expect(state.selectedCar?.insuranceUntil, isNotNull);
    expect(state.selectedCar?.inspectionUntil, isNotNull);
  });
}
