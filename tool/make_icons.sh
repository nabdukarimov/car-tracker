#!/bin/sh
# Ilova ikonkasini yaratib, Android va iOS papkalariga barcha o'lchamlarda
# joylaydi. Faqat Flutter va macOS'dagi `sips` kerak — qo'shimcha paket yo'q.
#
# Ishga tushirish (loyiha ildizidan): sh tool/make_icons.sh
set -e
cd "$(dirname "$0")/.."

flutter test tool/app_icon_test.dart
SRC=build/app_icon_1024.png

# iOS ikonkada shaffoflik (alpha) bo'lmasligi kerak — JPEG orqali olib tashlanadi.
OPAQUE=build/app_icon_opaque.jpg
sips -s format jpeg -s formatOptions 100 "$SRC" --out "$OPAQUE" >/dev/null

# Android: mipmap-<zichlik>/ic_launcher.png
for pair in mdpi:48 hdpi:72 xhdpi:96 xxhdpi:144 xxxhdpi:192; do
  dir=${pair%%:*}
  px=${pair##*:}
  sips -s format png -z "$px" "$px" "$OPAQUE" \
    --out "android/app/src/main/res/mipmap-$dir/ic_launcher.png" >/dev/null
done

# iOS: fayl nomidan o'lcham olinadi — Icon-App-20x20@3x.png → 60 px.
ICONS=ios/Runner/Assets.xcassets/AppIcon.appiconset
for f in "$ICONS"/Icon-App-*.png; do
  name=$(basename "$f" .png)
  points=${name#Icon-App-}
  points=${points%%x*}
  scale=${name##*@}
  scale=${scale%x}
  px=$(echo "$points * $scale" | bc | cut -d. -f1)
  sips -s format png -z "$px" "$px" "$OPAQUE" --out "$f" >/dev/null
done

echo "Ikonkalar yangilandi."
