import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/car.dart';
import '../../models/db_date.dart';
import '../../models/expense.dart';
import '../../models/expense_category.dart';
import '../../models/expense_fields.dart';
import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../utils/car_updates.dart';
import '../../utils/formatters.dart';
import '../../utils/input_formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/date_field.dart';
import '../../widgets/form_section.dart';
import '../../widgets/plate_badge.dart';

/// Xarajat qo'shish yoki tahrirlash formasi — barcha 14 kategoriya uchun
/// bitta ekran.
///
/// Umumiy maydonlar (summa, sana, probeg, izoh) har doim bor;
/// kategoriyaga xos maydonlar `ExpenseCategory.fields()` ro'yxatidan
/// quriladi (`lib/models/expense_fields.dart`).
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    required this.car,
    required this.category,
    this.expense,
  });

  final Car car;
  final ExpenseCategory category;

  /// Berilsa — tahrirlash.
  final Expense? expense;

  static Future<void> open(
    BuildContext context, {
    required Car car,
    required ExpenseCategory category,
    Expense? expense,
  }) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: expense == null,
      builder: (_) =>
          ExpenseFormScreen(car: car, category: category, expense: expense),
    ),
  );

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final List<DetailField> _fields = widget.category.fields(
    widget.car.fuelType,
  );

  late final _amount = TextEditingController(
    text: widget.expense == null ? null : formatNumber(widget.expense!.amount),
  );
  late final _mileage = TextEditingController(
    text: widget.expense?.mileage == null
        ? null
        : formatNumber(widget.expense!.mileage!),
  );
  late final _note = TextEditingController(text: widget.expense?.note);
  late DateTime _date = widget.expense?.date ?? dateOnly(DateTime.now());

  /// Matnli qo'shimcha maydonlar (matn, butun, kasr son).
  late final Map<String, TextEditingController> _text = {
    for (final f in _fields)
      if (_isTextKind(f.kind))
        f.key: TextEditingController(text: _initialText(f)),
  };

  /// Tanlov, belgi va sana qiymatlari.
  late final Map<String, Object?> _values = {
    for (final f in _fields)
      if (!_isTextKind(f.kind)) f.key: _initialValue(f),
  };

  bool _saving = false;
  bool _submitted = false;

  /// Yoqilg'i summasi miqdor × narxdan hisoblangan bo'lsa — izoh uchun.
  bool _amountIsComputed = false;

  bool get _isEdit => widget.expense != null;
  bool get _isFuel => widget.category == ExpenseCategory.fuel;

  static bool _isTextKind(DetailKind k) =>
      k == DetailKind.text ||
      k == DetailKind.integer ||
      k == DetailKind.decimal;

  String? _initialText(DetailField f) {
    final v = widget.expense?.details[f.key];
    if (v == null) return null;
    return switch (f.kind) {
      DetailKind.integer => formatNumber(v as num),
      // 40.0 → «40», 40.5 → «40.5».
      DetailKind.decimal =>
        (v as num) == v.roundToDouble() ? '${v.toInt()}' : '$v',
      _ => '$v',
    };
  }

  Object? _initialValue(DetailField f) {
    final v = widget.expense?.details[f.key];
    return switch (f.kind) {
      DetailKind.date => decodeDateOrNull(v),
      DetailKind.flag => v == true,
      _ => v,
    };
  }

  /// Miqdor va narxning oxirgi matni. Controller kursor joyi o'zgarganda
  /// ham xabar beradi — maydonni shunchaki bosish qo'lda tuzatilgan
  /// summani qayta yozib yubormasligi kerak.
  String _lastQuantity = '';
  String _lastPrice = '';

  @override
  void initState() {
    super.initState();
    if (_isFuel) {
      _lastQuantity = _text[DetailKeys.quantity]!.text;
      _lastPrice = _text[DetailKeys.unitPrice]!.text;
      _text[DetailKeys.quantity]!.addListener(_recalcFuelAmount);
      _text[DetailKeys.unitPrice]!.addListener(_recalcFuelAmount);
    }
  }

  /// Yoqilg'ida miqdor va narx kiritilsa, summa avtomatik hisoblanadi.
  /// Foydalanuvchi summani keyin qo'lda o'zgartirishi mumkin.
  void _recalcFuelAmount() {
    final qText = _text[DetailKeys.quantity]!.text;
    final pText = _text[DetailKeys.unitPrice]!.text;
    if (qText == _lastQuantity && pText == _lastPrice) return;
    _lastQuantity = qText;
    _lastPrice = pText;
    final q = parseDecimal(qText);
    final p = parseGroupedInt(pText);
    if (q == null || p == null || q <= 0 || p <= 0) return;
    final sum = formatNumber((q * p).round());
    if (_amount.text != sum) {
      _amount.text = sum;
      setState(() => _amountIsComputed = true);
    }
  }

  @override
  void dispose() {
    for (final c in [_amount, _mileage, _note, ..._text.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, Object?> _collectDetails() {
    final details = <String, Object?>{};
    for (final f in _fields) {
      final Object? value = switch (f.kind) {
        DetailKind.text => _text[f.key]!.text.trim(),
        DetailKind.integer => parseGroupedInt(_text[f.key]!.text),
        DetailKind.decimal => parseDecimal(_text[f.key]!.text),
        DetailKind.choice => _values[f.key],
        DetailKind.flag => _values[f.key] == true ? true : null,
        DetailKind.date => encodeDateOrNull(_values[f.key] as DateTime?),
      };
      if (value != null && value != '') details[f.key] = value;
    }
    return details;
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _saving = true);

    final note = _note.text.trim();
    final expense = Expense(
      id: widget.expense?.id,
      carId: widget.car.id!,
      category: widget.category,
      amount: parseGroupedInt(_amount.text)!,
      date: _date,
      mileage: parseGroupedInt(_mileage.text),
      note: note.isEmpty ? null : note,
      details: _collectDetails(),
    );

    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    Car carNow() => state.cars.firstWhere((c) => c.id == widget.car.id);
    try {
      final before = carNow();
      if (_isEdit) {
        await state.updateExpense(expense);
      } else {
        await state.addExpense(expense);
      }
      final changes = describeCarChanges(before, carNow());
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${widget.category.label}: ${formatSum(expense.amount)} '
            '${_isEdit ? 'yangilandi' : 'saqlandi'}'
            '${changes.isEmpty ? '' : '\nMashinada yangilandi: ${changes.join(', ')}'}',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Saqlab bo\'lmadi. Qayta urinib ko\'ring.'),
        ),
      );
    }
  }

  /// Tahrirlanayotgan xarajatni tasdiq bilan o'chiradi. Mashina holati
  /// (probeg, moy va h.k.) orqaga qaytarilmaydi — u keyingi yozuvlarga
  /// ham bog'liq bo'lishi mumkin.
  Future<void> _delete() async {
    final e = widget.expense!;
    final ok = await confirmDestructive(
      context,
      title: 'Xarajatni o\'chirasizmi?',
      message:
          '${e.category.label}, ${formatSum(e.amount)}, ${formatDate(e.date)}. '
          'Bu amalni qaytarib bo\'lmaydi.',
    );
    if (!ok || !mounted) return;
    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      await state.deleteExpense(e.id!);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${e.category.label} xarajati o\'chirildi')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(content: Text('O\'chirib bo\'lmadi')),
      );
    }
  }

  // ---- Vidjetlar ----

  Widget _textField(DetailField f) {
    final validators = <String? Function(String?)>[
      if (f.required) Validators.required,
      if (f.kind == DetailKind.decimal) Validators.positiveDecimal,
    ];
    return TextFormField(
      key: ValueKey('detail-${f.key}'),
      controller: _text[f.key],
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: f.required ? '${f.label} *' : f.label,
        hintText: f.hint,
        suffixText: f.suffix,
        helperText: f.helper,
        helperMaxLines: 2,
      ),
      keyboardType: switch (f.kind) {
        DetailKind.integer => TextInputType.number,
        DetailKind.decimal => const TextInputType.numberWithOptions(
          decimal: true,
        ),
        _ => TextInputType.text,
      },
      textCapitalization: f.kind == DetailKind.text
          ? TextCapitalization.sentences
          : TextCapitalization.none,
      inputFormatters: switch (f.kind) {
        DetailKind.integer => const [GroupedIntFormatter(maxDigits: 9)],
        DetailKind.decimal => [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          LengthLimitingTextInputFormatter(8),
        ],
        _ => [LengthLimitingTextInputFormatter(120)],
      },
      textInputAction: TextInputAction.next,
      validator: (v) {
        for (final check in validators) {
          final error = check(v);
          if (error != null) return error;
        }
        return null;
      },
    );
  }

  Widget _choiceField(DetailField f) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          f.label,
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final o in f.options)
              ChoiceChip(
                key: ValueKey('detail-${f.key}-$o'),
                label: Text(o),
                selected: _values[f.key] == o,
                // Tanlangan variantni yana bosish — tanlovni bekor qiladi.
                onSelected: (on) =>
                    setState(() => _values[f.key] = on ? o : null),
              ),
          ],
        ),
      ],
    );
  }

  Widget _flagField(DetailField f) => SwitchListTile(
    key: ValueKey('detail-${f.key}'),
    contentPadding: EdgeInsets.zero,
    title: Text(f.label),
    subtitle: f.helper == null ? null : Text(f.helper!),
    value: _values[f.key] == true,
    onChanged: (v) => setState(() => _values[f.key] = v),
  );

  Widget _dateField(DetailField f) {
    final now = DateTime.now();
    return FormField<DateTime>(
      key: ValueKey('detail-${f.key}'),
      initialValue: _values[f.key] as DateTime?,
      validator: (v) =>
          f.required && v == null ? Validators.requiredMessage : null,
      builder: (field) => DateField(
        label: f.required ? '${f.label} *' : f.label,
        icon: Icons.event_available_rounded,
        value: field.value,
        errorText: field.errorText,
        clearable: !f.required,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 10),
        onChanged: (d) {
          field.didChange(d);
          _values[f.key] = d;
        },
      ),
    );
  }

  Widget _detail(DetailField f) => switch (f.kind) {
    DetailKind.text ||
    DetailKind.integer ||
    DetailKind.decimal => _textField(f),
    DetailKind.choice => _choiceField(f),
    DetailKind.flag => _flagField(f),
    DetailKind.date => _dateField(f),
  };

  @override
  Widget build(BuildContext context) {
    final today = dateOnly(DateTime.now());
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final category = widget.category;
    final car = widget.car;

    // Yoqilg'ida miqdor va narx summa tepasida turadi (summa shulardan
    // hisoblanadi); qolgan kategoriyalarda o'z maydonlari alohida bo'limda.
    final topDetails = _isFuel ? _fields : const <DetailField>[];
    final otherDetails = _isFuel ? const <DetailField>[] : _fields;
    final effect = category.carEffect(car.fuelType);
    final enteredKm = parseGroupedInt(_mileage.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(category.label),
        actions: [
          if (_isEdit)
            IconButton(
              key: const ValueKey('delete-expense'),
              tooltip: 'O\'chirish',
              onPressed: _saving ? null : _delete,
              icon: const Icon(Icons.delete_outline_rounded),
            ),
          Padding(
            padding: const EdgeInsets.only(right: Gap.lg),
            child: PlateBadge(car.plateNumber, compact: true),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormSection(
                icon: category.icon,
                color: category.color,
                title: car.title,
                subtitle: otherDetails.isEmpty ? effect : null,
                children: [
                  for (final f in topDetails) _detail(f),
                  TextFormField(
                    key: const ValueKey('amount'),
                    controller: _amount,
                    style: Theme.of(context).textTheme.titleLarge,
                    decoration: InputDecoration(
                      labelText: 'Summa *',
                      hintText: '500 000',
                      suffixText: 'so\'m',
                      helperText: _amountIsComputed
                          ? 'Miqdor × narx bo\'yicha hisoblandi'
                          : null,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: const [GroupedIntFormatter(maxDigits: 10)],
                    validator: Validators.amount,
                    onChanged: (_) {
                      if (_amountIsComputed) {
                        setState(() => _amountIsComputed = false);
                      }
                    },
                  ),
                  DateField(
                    key: const ValueKey('date'),
                    label: 'Sana *',
                    value: _date,
                    clearable: false,
                    firstDate: DateTime(2000),
                    // Kelajakdagi xarajat bo'lmaydi.
                    lastDate: today,
                    onChanged: (d) => setState(() => _date = d ?? _date),
                  ),
                  TextFormField(
                    key: const ValueKey('mileage'),
                    controller: _mileage,
                    decoration: InputDecoration(
                      labelText: category.requiresMileage
                          ? 'Probeg *'
                          : 'Probeg',
                      suffixText: 'km',
                      helperText: enteredKm != null && enteredKm > car.mileage
                          ? 'Mashina probegi ${formatKm(enteredKm)} ga '
                                'yangilanadi'
                          : 'Hozirgi: ${formatKm(car.mileage)}',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: const [GroupedIntFormatter(maxDigits: 7)],
                    validator: category.requiresMileage
                        ? Validators.mileage
                        : null,
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
              if (otherDetails.isNotEmpty) ...[
                const SizedBox(height: Gap.md),
                FormSection(
                  icon: Icons.tune_rounded,
                  title: 'Tafsilotlar',
                  subtitle: effect,
                  children: [for (final f in otherDetails) _detail(f)],
                ),
              ],
              const SizedBox(height: Gap.md),
              TextFormField(
                key: const ValueKey('note'),
                controller: _note,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Izoh',
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
                textCapitalization: TextCapitalization.sentences,
                minLines: 1,
                maxLines: 3,
                inputFormatters: [LengthLimitingTextInputFormatter(300)],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          Gap.lg,
          Gap.sm,
          Gap.lg,
          Gap.md + bottomInset,
        ),
        child: FilledButton.icon(
          key: const ValueKey('save'),
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check_rounded),
          label: const Text('Saqlash'),
        ),
      ),
    );
  }
}
