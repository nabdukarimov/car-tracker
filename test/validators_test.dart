import 'package:car_tracker/utils/formatters.dart';
import 'package:car_tracker/utils/input_formatters.dart';
import 'package:car_tracker/utils/validators.dart';
import 'package:car_tracker/widgets/plate_badge.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators', () {
    test('majburiy maydon', () {
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('   '), isNotNull);
      expect(Validators.required('Kia'), isNull);
    });

    test('yil: 1950 … keyingi yil', () {
      final now = DateTime(2026, 12, 7);
      expect(Validators.year('2021', now: now), isNull);
      expect(Validators.year('2027', now: now), isNull);
      expect(Validators.year('2028', now: now), isNotNull);
      expect(Validators.year('1949', now: now), isNotNull);
      expect(Validators.year('', now: now), isNotNull);
    });

    test('davlat raqami', () {
      expect(Validators.plate('01A123BC'), isNull);
      expect(Validators.plate('01 A 123 BC'), isNull);
      expect(Validators.plate('01A1'), isNotNull);
      expect(Validators.plate(''), isNotNull);
    });

    test('VIN ixtiyoriy, kiritilsa 17 belgi va I/O/Q yo\'q', () {
      expect(Validators.vin(''), isNull);
      expect(Validators.vin('KNAGT41BBP5123456'), isNull);
      expect(Validators.vin('KNAGT41BBP512345'), isNotNull); // 16 ta
      expect(Validators.vin('KNAGT41BBP512345O'), isNotNull); // O harfi
    });

    test('dvigatel hajmi ixtiyoriy, vergul ham qabul qilinadi', () {
      expect(Validators.engineVolume(''), isNull);
      expect(Validators.engineVolume('1,5'), isNull);
      expect(Validators.engineVolume('1.6'), isNull);
      expect(Validators.engineVolume('0'), isNotNull);
      expect(Validators.engineVolume('15'), isNotNull);
    });

    test('moy oralig\'i va oxirgi moy probegi', () {
      expect(Validators.oilInterval('8 000'), isNull);
      expect(Validators.oilInterval('500'), isNotNull);
      expect(Validators.oilChangeMileage('', 85000), isNull);
      expect(Validators.oilChangeMileage('80 000', 85000), isNull);
      expect(Validators.oilChangeMileage('90 000', 85000), isNotNull);
    });
  });

  group('Formatlar', () {
    test('raqamlar minglarga ajratiladi va qayta o\'qiladi', () {
      expect(formatKm(85000), '85 000 km');
      expect(formatSum(1250000), '1 250 000 so\'m');
      expect(parseGroupedInt('1 250 000'), 1250000);
      expect(parseGroupedInt(''), isNull);
      expect(formatDate(DateTime(2026, 3, 7)), '07.03.2026');
    });

    test('kiritishda minglar avtomatik ajratiladi', () {
      const f = GroupedIntFormatter();
      final v = f.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '85000',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(v.text, '85 000');
      expect(v.selection.end, v.text.length);
    });

    test('davlat raqami chiroyli ko\'rinishda', () {
      expect(PlateBadge.pretty('01A123BC'), '01 A 123 BC');
      expect(PlateBadge.pretty('01123ABC'), '01 123 ABC');
      expect(PlateBadge.pretty('XYZ'), 'XYZ');
    });
  });
}
