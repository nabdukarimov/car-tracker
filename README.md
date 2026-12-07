# Car Tracker

Mashina egasi uchun xarajat va probegni kuzatadigan mobil ilova. Ilova faqat telefonda ishlaydi: internet, server va login yo'q — barcha ma'lumot telefon ichidagi SQLite bazasida saqlanadi.

PDP «AI full course» — 1-modul loyihasi.

<p>
  <img src="docs/screenshots/01-home.png" width="200" alt="Asosiy oyna">
  <img src="docs/screenshots/02-expenses.png" width="200" alt="Xarajatlar">
  <img src="docs/screenshots/03-stats.png" width="200" alt="Statistika">
  <img src="docs/screenshots/07-dark.png" width="200" alt="Qorong'i rejim">
</p>

## Ilova nima qiladi

- **Mashinalar.** Bir nechta mashina qo'shish, tahrirlash, o'chirish va ular orasida tanlash. Mashina kartasi: marka, model, yil, davlat raqami, rang, dvigatel hajmi, VIN, yoqilg'i turi, probeg, motor moyi, balonlar, sug'urta va texosmotr.
- **Asosiy oyna.** Tanlangan mashina holati: probeg, moy almashtirishgacha qolgan km, sug'urta va texosmotr tugashigacha qolgan kun, balon qo'yilganiga qancha bo'lgani va shu oydagi jami xarajat. Holat rang va matn bilan ko'rsatiladi (yaxshi / yaqinlashmoqda / muddati o'tgan). Moygacha 500 km dan kam qolsa ogohlantirish chiqadi.
- **Xarajat qo'shish.** 14 ta kategoriya (yoqilg'i, moy, balon, ta'mir, qism, moyka, sug'urta, texosmotr, jarima, avtoturargoh, soliq, akkumulyator, aksessuar, boshqa), har birining o'z maydonlari bor. Summa va sana majburiy; summa nol yoki manfiy bo'lsa saqlanmaydi. Yoqilg'ida miqdor × narx summani o'zi hisoblaydi. Moy, balon, sug'urta va texosmotr xarajatlari mashina holatini avtomatik yangilaydi.
- **Xarajatlar ro'yxati.** Yangidan eskiga, oylar bo'yicha guruhlangan; davr va kategoriya bo'yicha filtr, filtrlangan jami summa. Xarajatni ochib tahrirlash yoki o'chirish (o'chirishdan oldin tasdiq so'raladi).
- **Statistika.** Shu oy / shu yil / hammasi: jami summa, xarajatlar soni, kategoriyalar bo'yicha doiraviy diagramma va foizli ro'yxat, oxirgi 6 oy ustunli diagrammasi.
- Yorug' va qorong'i rejim, o'zbekcha sana va summa formati, kichik ekran va katta shriftga moslashgan.

<p>
  <img src="docs/screenshots/04-stats-months.png" width="200" alt="Oxirgi 6 oy">
  <img src="docs/screenshots/06-categories.png" width="200" alt="Xarajat kategoriyalari">
  <img src="docs/screenshots/05-car-form.png" width="200" alt="Mashina qo'shish">
</p>

## Telefonga o'rnatish (APK)

1. GitHub'dagi **Releases** bo'limidan `car-tracker-1.0.0.apk` faylini telefonga yuklab oling.
2. Faylni oching. Telefon «noma'lum manbadan o'rnatish»ga ruxsat so'rasa, shu fayl uchun ruxsat bering.
3. «Car Tracker» ilovasini oching. Android 7.0 va undan yangi versiyalarda ishlaydi.

## Kodni ishga tushirish

Kerak: [Flutter](https://docs.flutter.dev/get-started/install) 3.41 (Dart 3.11), Android uchun Android SDK va JDK 17.

```bash
git clone https://github.com/nabdukarimov/car-tracker.git
cd car-tracker
flutter pub get
flutter run                 # ulangan telefon yoki emulyatorda
```

APK yig'ish:

```bash
flutter build apk --release
# natija: build/app/outputs/flutter-apk/app-release.apk
```

Tekshiruv:

```bash
flutter analyze
flutter test
```

Testlar bazani telefonsiz, kompyuterdagi SQLite orqali sinaydi (`sqflite_common_ffi`). macOS'da SQLite tizimda bor; Linux'da `libsqlite3-dev` kerak bo'ladi.

## Texnologiyalar

| Vazifa | Tanlov |
|---|---|
| Ilova | Flutter (Dart), Material 3 |
| Saqlash | SQLite — `sqflite` |
| Holat | `provider` |
| Sana va summa formati | `intl` (o'zbekcha) |
| Diagrammalar | `fl_chart` |

## Kod tuzilmasi

```
lib/
  data/      SQLite baza va repozitoriylar (mashina, xarajat, sozlama)
  models/    Car, Expense, 14 kategoriya va ularning maydonlari
  state/     AppState — ekranlar va baza orasidagi yagona holat
  screens/   Asosiy, Xarajatlar, Statistika, Mashinalar va formalar
  widgets/   Qayta ishlatiladigan vidjetlar (pastki menyu, kartalar ...)
  theme/     Dizayn tizimi: ranglar, radiuslar, bo'shliqlar, animatsiya
  utils/     Hisob-kitoblar — sof funksiyalar, unit testlar bilan
test/        Unit va widget testlar
tool/        Ilova ikonkasini yasash skripti
```

Muhim qoidalar:

- **Moygacha qolgan km** = oxirgi moy almashtirilgan probeg + oraliq − hozirgi probeg (`lib/utils/calculations.dart`).
- **Shu oydagi jami** = joriy kalendar oyidagi barcha xarajatlar yig'indisi.
- `AppState` avval bazaga yozadi, keyin ekrandagi ro'yxatni yangilaydi — ilova yopib ochilganda ma'lumot yo'qolmaydi.
- Mashina o'chirilsa, uning xarajatlarini baza o'zi o'chiradi (`ON DELETE CASCADE`).

Loyiha qarorlari va sabablari — [SKILL.md](SKILL.md) «Qarorlar jurnali»da, talablar — [CLAUDE.md](CLAUDE.md)da, ishlatilgan promptlar — [PROMPTS.md](PROMPTS.md)da.
