// Ilova ikonkasini yaratadi (qo'shimcha paketsiz): Flutter vidjetini
// 1024×1024 PNG'ga chizadi, so'ng `tool/make_icons.sh` undan Android va
// iOS uchun barcha o'lchamlarni oladi.
//
// Ishga tushirish: sh tool/make_icons.sh
import 'dart:io';
import 'dart:ui' as ui;

import 'package:car_tracker/theme/app_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024.0;

/// Flutter SDK ichidagi Material ikonkalar shrifti.
File _materialIconsFont() {
  // flutter_tester: <sdk>/bin/cache/artifacts/engine/<platform>/flutter_tester
  final cache = File(Platform.resolvedExecutable).parent.parent.parent.parent;
  return File('${cache.path}/artifacts/material_fonts/MaterialIcons-Regular.otf');
}

void main() {
  testWidgets('ilova ikonkasini chizish', (tester) async {
    await tester.runAsync(() async {
      final bytes = await _materialIconsFont().readAsBytes();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(bytes)));
      await loader.load();
    });

    tester.view.physicalSize = const Size(_size, _size);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Container(
          // Burchaklarni telefon o'zi yumaloqlaydi — fon to'liq kvadrat.
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF14958A), seedColor],
            ),
          ),
          alignment: Alignment.center,
          child: const Icon(
            Icons.directions_car_filled_rounded,
            size: 600,
            color: Color(0xFFFFFFFF),
            textDirection: TextDirection.ltr,
          ),
        ),
      ),
    );

    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      final out = File('build/app_icon_1024.png')..createSync(recursive: true);
      out.writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
