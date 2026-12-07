import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/car.dart';
import '../../models/db_date.dart';
import '../../models/fuel_type.dart';
import '../../state/app_state.dart';
import '../../theme/app_tokens.dart';
import '../../utils/formatters.dart';
import '../../utils/input_formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/date_field.dart';
import '../../widgets/form_section.dart';

/// Mashinani ro'yxatdan o'tkazish yoki tahrirlash formasi.
///
/// [car] berilsa — tahrirlash, aks holda yangi mashina.
class CarFormScreen extends StatefulWidget {
  const CarFormScreen({super.key, this.car});

  final Car? car;

  static Future<void> open(BuildContext context, {Car? car}) =>
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: car == null,
          builder: (_) => CarFormScreen(car: car),
        ),
      );

  @override
  State<CarFormScreen> createState() => _CarFormScreenState();
}

class _CarFormScreenState extends State<CarFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _brand = TextEditingController(text: widget.car?.brand);
  late final _model = TextEditingController(text: widget.car?.model);
  late final _year = TextEditingController(text: widget.car?.year.toString());
  late final _plate = TextEditingController(text: widget.car?.plateNumber);
  late final _color = TextEditingController(text: widget.car?.color);
  late final _engine = TextEditingController(
    text: widget.car?.engineVolume?.toString(),
  );
  late final _vin = TextEditingController(text: widget.car?.vin);
  late final _mileage = TextEditingController(text: _num(widget.car?.mileage));
  late final _oilMileage = TextEditingController(
    text: _num(widget.car?.oilChangeMileage),
  );
  late final _oilInterval = TextEditingController(
    text: _num(widget.car?.oilChangeInterval ?? Car.defaultOilInterval),
  );

  late FuelType _fuel = widget.car?.fuelType ?? FuelType.petrol;
  late DateTime? _oilDate = widget.car?.oilChangeDate;
  late DateTime? _tiresDate = widget.car?.tiresInstalledDate;
  late DateTime? _insuranceUntil = widget.car?.insuranceUntil;
  late DateTime? _inspectionUntil = widget.car?.inspectionUntil;

  bool _saving = false;

  /// Xatolar faqat birinchi «Saqlash» urinishidan keyin ko'rsatiladi —
  /// foydalanuvchi hali to'ldirmagan maydonlar oldindan qizarmaydi.
  bool _submitted = false;

  bool get _isEdit => widget.car != null;

  static String? _num(int? v) => v == null ? null : formatNumber(v);

  @override
  void dispose() {
    for (final c in [
      _brand,
      _model,
      _year,
      _plate,
      _color,
      _engine,
      _vin,
      _mileage,
      _oilMileage,
      _oilInterval,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _optional(TextEditingController c) {
    final v = c.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _save() async {
    if (!_submitted) setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) {
      HapticFeedback.heavyImpact();
      return;
    }
    setState(() => _saving = true);

    final mileage = parseGroupedInt(_mileage.text)!;
    final hasOil = _fuel.hasEngineOil;
    final car = Car(
      id: widget.car?.id,
      brand: _brand.text.trim(),
      model: _model.text.trim(),
      year: int.parse(_year.text.trim()),
      plateNumber: _plate.text.replaceAll(RegExp(r'\s'), ''),
      color: _optional(_color),
      engineVolume: hasOil ? parseDecimal(_engine.text) : null,
      vin: _optional(_vin),
      fuelType: _fuel,
      mileage: mileage,
      // Oxirgi moy probegi kiritilmasa — hisob hozirgi probegdan boshlanadi.
      oilChangeMileage: hasOil
          ? (parseGroupedInt(_oilMileage.text) ?? mileage)
          : null,
      oilChangeDate: hasOil ? _oilDate : null,
      oilChangeInterval: hasOil
          ? parseGroupedInt(_oilInterval.text)!
          : Car.defaultOilInterval,
      tiresInstalledDate: _tiresDate,
      insuranceUntil: _insuranceUntil,
      inspectionUntil: _inspectionUntil,
    );

    final state = context.read<AppState>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      if (_isEdit) {
        await state.updateCar(car);
      } else {
        await state.addCar(car);
      }
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? '${car.title} yangilandi'
                : '${car.title} qo\'shildi va tanlandi',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Saqlab bo\'lmadi. Qayta urinib ko\'ring.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = dateOnly(now);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Tahrirlash' : 'Yangi mashina')),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.always
            : AutovalidateMode.disabled,
        // ListView emas: ListView ekrandan chiqqan maydonlarni o'chiradi va
        // ular `validate()`da tekshirilmay qoladi. Forma qisqa — hammasi
        // bir vaqtda quriladi.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.sm, Gap.lg, Gap.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FormSection(
                icon: Icons.directions_car_rounded,
                title: 'Asosiy ma\'lumotlar',
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: const ValueKey('brand'),
                          autocorrect: false,
                          enableSuggestions: false,
                          controller: _brand,
                          decoration: const InputDecoration(
                            labelText: 'Marka *',
                            hintText: 'Chevrolet',
                          ),
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: Validators.required,
                        ),
                      ),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: TextFormField(
                          key: const ValueKey('model'),
                          autocorrect: false,
                          enableSuggestions: false,
                          controller: _model,
                          decoration: const InputDecoration(
                            labelText: 'Model *',
                            hintText: 'Cobalt',
                          ),
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: Validators.required,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: const ValueKey('year'),
                          controller: _year,
                          decoration: const InputDecoration(
                            labelText: 'Yili *',
                            hintText: '2021',
                          ),
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(4),
                          ],
                          textInputAction: TextInputAction.next,
                          validator: Validators.year,
                        ),
                      ),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: TextFormField(
                          key: const ValueKey('color'),
                          autocorrect: false,
                          enableSuggestions: false,
                          controller: _color,
                          decoration: const InputDecoration(
                            labelText: 'Rangi',
                            hintText: 'Oq',
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.next,
                        ),
                      ),
                    ],
                  ),
                  TextFormField(
                    key: const ValueKey('plate'),
                    autocorrect: false,
                    enableSuggestions: false,
                    controller: _plate,
                    decoration: const InputDecoration(
                      labelText: 'Davlat raqami *',
                      hintText: '01A123BC',
                      prefixIcon: Icon(Icons.pin_rounded),
                    ),
                    inputFormatters: [
                      const UpperCaseFormatter(),
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[A-Za-z0-9 ]'),
                      ),
                      LengthLimitingTextInputFormatter(12),
                    ],
                    textInputAction: TextInputAction.next,
                    validator: Validators.plate,
                  ),
                  if (_fuel.hasEngineOil)
                    TextFormField(
                      key: const ValueKey('engine'),
                      controller: _engine,
                      decoration: const InputDecoration(
                        labelText: 'Dvigatel hajmi',
                        hintText: '1.5',
                        suffixText: 'litr',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                        LengthLimitingTextInputFormatter(4),
                      ],
                      textInputAction: TextInputAction.next,
                      validator: Validators.engineVolume,
                    ),
                  TextFormField(
                    key: const ValueKey('vin'),
                    autocorrect: false,
                    enableSuggestions: false,
                    controller: _vin,
                    decoration: const InputDecoration(
                      labelText: 'VIN',
                      hintText: '17 belgi',
                      prefixIcon: Icon(Icons.qr_code_rounded),
                    ),
                    inputFormatters: [
                      const UpperCaseFormatter(),
                      FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
                      LengthLimitingTextInputFormatter(17),
                    ],
                    validator: Validators.vin,
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              FormSection(
                icon: Icons.local_gas_station_rounded,
                title: 'Yoqilg\'i turi *',
                children: [
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final f in FuelType.values)
                        ChoiceChip(
                          key: ValueKey('fuel-${f.name}'),
                          label: Text(f.label),
                          selected: _fuel == f,
                          onSelected: (_) => setState(() => _fuel = f),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              FormSection(
                icon: Icons.speed_rounded,
                title: 'Probeg',
                children: [
                  TextFormField(
                    key: const ValueKey('mileage'),
                    controller: _mileage,
                    decoration: const InputDecoration(
                      labelText: 'Hozirgi probeg *',
                      hintText: '85 000',
                      suffixText: 'km',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: const [GroupedIntFormatter(maxDigits: 7)],
                    validator: Validators.mileage,
                    // Moy probegi tekshiruvi hozirgi probegga bog'liq.
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
              // Elektr mashinada motor moyi yo'q — bo'lim silliq yashiriladi.
              AnimatedSize(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : Motion.medium,
                curve: Motion.emphasized,
                alignment: Alignment.topCenter,
                child: _fuel.hasEngineOil
                    ? Padding(
                        padding: const EdgeInsets.only(top: Gap.md),
                        child: FormSection(
                          icon: Icons.oil_barrel_rounded,
                          title: 'Motor moyi',
                          subtitle:
                              'Moy almashtirishgacha qolgan km shundan '
                              'hisoblanadi',
                          children: [
                            TextFormField(
                              key: const ValueKey('oilInterval'),
                              controller: _oilInterval,
                              decoration: const InputDecoration(
                                labelText: 'Har necha km da almashtiriladi *',
                                suffixText: 'km',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: const [
                                GroupedIntFormatter(maxDigits: 5),
                              ],
                              validator: Validators.oilInterval,
                            ),
                            TextFormField(
                              key: const ValueKey('oilMileage'),
                              controller: _oilMileage,
                              decoration: const InputDecoration(
                                labelText: 'Oxirgi almashtirilgan probeg',
                                helperText: 'Bo\'sh qolsa — hozirgi probeg',
                                suffixText: 'km',
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: const [
                                GroupedIntFormatter(maxDigits: 7),
                              ],
                              validator: (v) => Validators.oilChangeMileage(
                                v,
                                parseGroupedInt(_mileage.text),
                              ),
                            ),
                            DateField(
                              label: 'Oxirgi almashtirilgan sana',
                              value: _oilDate,
                              firstDate: DateTime(1990),
                              lastDate: today,
                              onChanged: (d) => setState(() => _oilDate = d),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              const SizedBox(height: Gap.md),
              FormSection(
                icon: Icons.tire_repair_rounded,
                title: 'Balonlar',
                children: [
                  DateField(
                    label: 'Hozirgi balon qo\'yilgan sana',
                    value: _tiresDate,
                    firstDate: DateTime(1990),
                    lastDate: today,
                    onChanged: (d) => setState(() => _tiresDate = d),
                  ),
                ],
              ),
              const SizedBox(height: Gap.md),
              FormSection(
                icon: Icons.description_rounded,
                title: 'Hujjatlar',
                subtitle:
                    'Muddati yaqinlashganda Asosiy oynada ogohlantiriladi',
                children: [
                  DateField(
                    label: 'Sug\'urta tugash sanasi',
                    icon: Icons.verified_user_rounded,
                    value: _insuranceUntil,
                    firstDate: DateTime(now.year - 5),
                    lastDate: DateTime(now.year + 10),
                    onChanged: (d) => setState(() => _insuranceUntil = d),
                  ),
                  DateField(
                    label: 'Texosmotr tugash sanasi',
                    icon: Icons.fact_check_rounded,
                    value: _inspectionUntil,
                    firstDate: DateTime(now.year - 5),
                    lastDate: DateTime(now.year + 10),
                    onChanged: (d) => setState(() => _inspectionUntil = d),
                  ),
                ],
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
          label: Text(_isEdit ? 'Saqlash' : 'Mashinani qo\'shish'),
        ),
      ),
    );
  }
}
