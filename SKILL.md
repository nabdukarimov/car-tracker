---
name: car-tracker
description: "Loyiha 1: Car tracker mobil ilova — loyihani bosqichma-bosqich qurish tartibi. Shu loyihada keyingi bosqichni boshlash, bosqichni yakunlash yoki holatni tekshirish so'ralganda ishlatiladi."
---

# Loyiha 1: Car tracker mobil ilova — ish tartibi

## Qanday ishlanadi

1. Pastdagi ro'yxatdan birinchi belgilanmagan bosqich topiladi.
2. Boshlashdan oldin bosqich rejasi qisqa aytiladi va unga tegishli bandlar (CLAUDE.md: «Kengaytirilgan talablar» va TZ) qayta o'qiladi.
3. Faqat shu bosqich bajariladi — keyingisiga o'tib ketilmaydi.
4. «Tayyor» mezoni amalda tekshiriladi (simulyatorda ishga tushirib, sinab ko'rib), taxmin bilan emas.
5. Natija va qanday tekshirilgani ko'rsatiladi; foydalanuvchi tasdiqlagach bosqich `[x]` qilinadi va commit taklif etiladi.
6. Foydalanuvchining asosiy promptlari `PROMPTS.md`ga qo'shib boriladi.

## Papka tuzilmasi

```
lib/
  main.dart
  models/    car.dart, expense.dart, expense_category.dart, fuel_type.dart
  data/      app_database.dart, car_repository.dart, expense_repository.dart
  state/     app_state.dart
  screens/   home/, expenses/, stats/, cars/, expense_form/
  widgets/   umumiy vidjetlar
  utils/     calculations.dart, formatters.dart, validators.dart
test/        calculations_test.dart
```

## Bosqichlar

- [x] **1. Tayyorgarlik va skelet**
  - Ish: `flutter create` (paket nomi `car_tracker`), paketlar (`sqflite`, `path`, `provider`, `intl`, `fl_chart`), Git repo, 4 bo'limli pastki menyu bo'sh sahifalar bilan.
  - Tayyor: Ilova simulyatorda ochiladi, 4 bo'lim orasida o'tish ishlaydi; birinchi commit.
- [x] **2. Modellar va baza**
  - Ish: `Car`, `Expense`, `ExpenseCategory` (14 ta), `FuelType` (6 ta); SQLite jadvallari (`cars`, `expenses` + `details` JSON); repository'lar; `AppState` (mashinalar, tanlangan mashina, xarajatlar).
  - Tayyor: Kod orqali qo'shilgan mashina va xarajat ilova qayta ochilganda saqlanib qoladi.
- [x] **3. Mashinalar bo'limi**
  - Ish: Ro'yxat, bo'limlarga ajratilgan ro'yxatdan o'tkazish formasi (asosiy, yoqilg'i, probeg, motor moyi, balonlar, hujjatlar), validatsiya, tanlash, tahrirlash, o'chirish (tasdiq bilan). Elektr mashinada moy bo'limi yashiriladi.
  - Tayyor: Majburiy maydon bo'sh bo'lsa saqlanmaydi; bir nechta mashina saqlanadi va tanlash ishlaydi (US-1.1).
- [x] **4. Xarajat qo'shish**
  - Ish: Kategoriya tanlash, umumiy maydonlar + har kategoriyaga xos maydonlar, yoqilg'ida summani avtomatik hisoblash, saqlaganda mashina holatini yangilash (probeg, moy, balon, sug'urta, texosmotr).
  - Tayyor: 14 kategoriyaning har biri bo'yicha xarajat saqlanadi; summa/sana bo'sh bo'lsa saqlanmaydi; moy va sug'urta xarajati mashina ma'lumotini yangilaydi (US-1.2).
- [x] **5. Xarajatlar bo'limi**
  - Ish: Oylar bo'yicha guruhlangan ro'yxat (yangidan eskiga), kategoriya va davr filtri, filtrlangan jami, tahrirlash va o'chirish.
  - Tayyor: Filtr to'g'ri ishlaydi; tahrirlangan va o'chirilgan yozuv qayta ochilganda ham shunday qoladi (US-1.3, US-1.6).
- [x] **6. Asosiy oyna**
  - Ish: Tanlangan mashina kartasi va almashtirish, holat ko'rsatkichlari (probeg, moygacha km, sug'urta, texosmotr, balon, shu oy jami) ranglari bilan, xarajat qo'shish to'ri, mashina yo'q holati. Hisob-kitoblar `calculations.dart`da va unit testlari bilan.
  - Tayyor: Ko'rsatkichlar qo'lda hisoblangan natijaga mos; testlar yashil (US-1.4, US-1.5).
- [x] **7. Statistika bo'limi**
  - Ish: Davr tanlash (oy, yil, hammasi), jami va soni, kategoriyalar bo'yicha doiraviy diagramma va foizli ro'yxat, oxirgi 6 oy ustunli diagrammasi.
  - Tayyor: Diagrammadagi summalar Xarajatlar bo'limidagi jami bilan bir xil; ma'lumot yo'q holati ko'rsatiladi.
- [x] **8. Sayqal va to'liq tekshiruv**
  - Ish: Bo'sh holatlar, matnlar, kichik ekranlarda ko'rinish, ilova nomi va ikonkasi; 6 ta user story va kengaytirilgan talablarni boshidan oxirigacha qo'lda o'tkazish.
  - Tayyor: `flutter analyze` toza, testlar yashil, topilgan xatolar tuzatilgan.
- [ ] **9. Topshirish**
  - Ish: Release APK yig'ish, README (tavsif, skrinshotlar, ishga tushirish), `PROMPTS.md`, GitHub'ga push.
  - Tayyor: APK Android telefonga o'rnatiladi va ishlaydi; GitHub'da kamida 5 ta mazmunli commit.

## Yakuniy tekshiruv

Topshirishdan oldin CLAUDE.md'dagi «Topshirish» va «Baholash» bo'limlari band-band solishtiriladi; bajarilmagan band bo'lsa ochiq aytiladi.

## Qarorlar jurnali

Bosqichlar davomida qabul qilingan muhim tanlovlar shu yerga sana bilan yoziladi.

- 2026-12-07 — Saqlash uchun SQLite (`sqflite`), holat uchun `provider`, grafiklar uchun `fl_chart` tanlandi.
- 2026-12-07 — Loyiha egasi TZ'ni kengaytirdi: 4 bo'limli menyu, mashinaning to'liq kartasi, 14 ta xarajat kategoriyasi, statistika. Tafsiloti CLAUDE.md'da.
- 2026-12-07 — Kategoriyaga xos maydonlar alohida jadvallarda emas, `expenses.details` JSON ustunida saqlanadi: 14 ta jadval o'rniga bitta, statistika uchun kerakli maydonlar (summa, sana, kategoriya) baribir alohida ustunda.
- 2026-12-07 — Flutter JDK 17 ga yo'naltirildi (`flutter config --jdk-dir`), aks holda Android yig'ilmaydi.
- 2026-12-07 — Loyiha egasi dizaynni tasdiqladi: moy oralig'i standarti 8 000 km, ilova nomi «Car Tracker».
- 2026-12-07 — Zamonaviy dizayn so'raldi: Material 3, `#0F766E` asosiy rang, yorug'/qorong'i rejim; qoidalari CLAUDE.md «Dizayn tizimi» bo'limida, kodi `lib/theme/`da.
- 2026-12-07 — Interfeys o'zbekcha lokal (`flutter_localizations`, `uz`) — kalendar va sana formatlari o'zbekcha. Shu sababli `intl` versiyasi SDK'ga bog'langan (`intl: any`).
- 2026-12-07 — Sanalar bazada `yyyy-MM-dd` matni sifatida saqlanadi (`lib/models/db_date.dart`): SQL'da saralash va oraliq bo'yicha filtr to'g'ridan-to'g'ri ishlaydi.
- 2026-12-07 — `AppState` qoidasi: avval bazaga yoziladi, keyin xotiradagi ro'yxat yangilanadi. Tanlangan mashina `settings` jadvalida saqlanadi — ilova qayta ochilganda o'sha mashina tanlangan turadi.
- 2026-12-07 — Mashina o'chirilganda xarajatlarini baza o'zi o'chiradi (`ON DELETE CASCADE`, `PRAGMA foreign_keys = ON`).
- 2026-12-07 — Testlar uchun `sqflite_common_ffi` (faqat `dev_dependencies`, ilovaga kirmaydi) qo'shildi — bazani telefonsiz sinash uchun. Korporativ tarmoq GitHub release fayllarini bloklagani uchun `pubspec.yaml`da `hooks: sqlite3: source: system` — testlar kompyuterdagi SQLite'ni ishlatadi.
- 2026-12-07 — 3-bosqich: «Mashina qo'shish» tugmasi `FloatingActionButton` emas, sarlavhadagi `IconButton.filled` — suzuvchi menyu FAB'ni yopib qo'yardi. AppBar o'z `IconButtonTheme`i bilan ikonka rangini xiralashtirgani uchun tugma ranglari aniq beriladi.
- 2026-12-07 — Formada xatolar birinchi «Saqlash» bosilgandan keyin chiqadi (`AutovalidateMode` shu paytdan `always`); erkin matn maydonlarida `autocorrect: false` (iOS «Oq»ni «Oh»ga o'zgartirardi).
- 2026-12-07 — Suzuvchi menyu kengligi chegaralandi (uzun nom «…» bilan qisqaradi), bo'sh holat kichik ekranda aylantiriladi — 320 px ekran va 1.6× shriftda ham toshib chiqmaydi (testda tekshiriladi).
- 2026-12-07 — 4-bosqich: 14 kategoriya uchun 14 ta ekran emas, bitta `ExpenseFormScreen`. Har kategoriya o'z maydonlarini ro'yxat sifatida beradi (`lib/models/expense_fields.dart`: matn, son, tanlov, belgi, sana) — yangi maydon qo'shish bitta qator.
- 2026-12-07 — Xarajat mashina holatini o'zgartirish qoidalari sof funksiyada (`lib/utils/car_updates.dart`, unit testlar bilan). Qoidalar faqat «oldinga»: eski sanali xarajat yangiroq ma'lumotni orqaga qaytarmaydi. Xarajat va mashina o'zgarishi bitta tranzaksiyada yoziladi. Xarajat o'chirilganda mashina holati qaytarilmaydi (qaysi qiymat oldin bo'lganini bilib bo'lmaydi) — kerak bo'lsa mashina qo'lda tahrirlanadi.
- 2026-12-07 — `CarCard`dagi qatorlar `Wrap`ga o'tkazildi: 320 px ekran va 1.6× shriftda toshib chiqayotgan edi (yangi test topdi).
- 2026-12-07 — 5-bosqich: filtr, oylar bo'yicha guruhlash, jami va qatordagi qisqa tavsif sof funksiyalar (`lib/utils/expense_list.dart`) — ekrandan alohida unit test bilan tekshiriladi. «3 oy» = joriy oy va undan oldingi ikki oy.
- 2026-12-07 — 5-bosqich: o'chirish ikki yo'l bilan — ro'yxatda chapga surish va tahrirlash oynasidagi savat tugmasi; ikkalasida ham tasdiq so'raladi. Kategoriya filtrida faqat shu mashinada uchraydigan kategoriyalar ko'rinadi (14 ta chip emas).
- 2026-12-07 — 5-bosqich: pastki menyu ekran kengligi o'zgarganda (aylantirish) animatsiya paytida toshib chiqardi — tanlangan bandga qo'shimcha tashqi chegara qo'yildi (tor ekran testida topildi).
- 2026-12-07 — 6-bosqich: moy chegaralari ikki xil — ≤ 1 000 km «yaqinlashmoqda» (kengaytirilgan talab), < 500 km esa yuqorida alohida qizil ogohlantirish (TZ, US-1.5). Ikkala talab ham bajariladi.
- 2026-12-07 — 6-bosqich: balon uchun muddat qoidasi yo'q — ko'rsatkich faqat ma'lumot (rangsiz daraja). Kiritilmagan ko'rsatkich bosilsa mashina tahrirlash formasi ochiladi.
- 2026-12-07 — 6-bosqich: kunlar farqi UTC sanalarda hisoblanadi — yozgi/qishki vaqt o'tishida kun 23 yoki 25 soat bo'lib, natija bir kunga siljimasin.
- 2026-12-07 — 7-bosqich: Statistika davr filtri uchun Xarajatlar bo'limidagi `ExpenseFilter`dan foydalanadi — ikki bo'limdagi jami summa doim bir xil (widget test bilan tekshiriladi). Taqsimot, oxirgi 6 oy va qisqa summa formati — `lib/utils/statistics.dart`.
- 2026-12-07 — 7-bosqich: ustunli diagrammada o'q raqamlari o'rniga har ustun tepasida qisqa summa («495 ming», «1 mln»); joriy oy to'q rangda. Halqa o'rtasida kategoriyalar soni — jami summa yuqoridagi kartada.
- 2026-12-07 — 8-bosqich: ilova ikonkasi qo'shimcha paketsiz yasaladi — `tool/app_icon_test.dart` Flutter vidjetini 1024 px PNG'ga chizadi, `tool/make_icons.sh` (macOS `sips`) Android va iOS o'lchamlarini oladi. iOS talabi bo'yicha ikonkada shaffoflik yo'q. Ilova nomi ikkala platformada «Car Tracker».
- 2026-12-07 — 8-bosqich audit: yoqilg'i formasida qo'lda tuzatilgan summa maydonni bosganda qayta hisoblanib ketardi — endi faqat miqdor yoki narx o'zgarganda hisoblanadi (regressiya testi bor). Animatsiya egri chiziqlari `Motion`ga, raqam belgisi ranglari `PlateColors`ga ko'chirildi; mashina kartasidagi tanlov chizig'i olib tashlandi (urg'u fon rangi bilan); harakatni kamaytirish rejimi barcha animatsiyalarda hisobga olinadi; Statistika bo'sh holatiga «Xarajat qo'shish» tugmasi qo'shildi.
- 2026-12-07 — 8-bosqich: ataylab o'zgartirilmagan joylar — moy xarajatida probeg 0 bo'lsa mashina holati o'zgarmaydi (xato emas, «oldinga» qoidasi); xarajat tahrirlanganda avvalgi ta'sir qaytarilmaydi (4-bosqich qarori bilan bir xil sabab).
- 2026-12-07 — 9-bosqich: versiya 1.0.0. Release APK debug kalit bilan imzolanadi (Flutter shabloni) — Play Market'ga chiqarilmaydi, telefonga to'g'ridan-to'g'ri o'rnatish uchun yetarli. APK'da internet ruxsati yo'q (`aapt2 dump badging` bilan tekshirildi), minimal Android 7.0. APK repozitoriyga qo'shilmaydi (52 MB) — GitHub Releases orqali beriladi. Skrinshotlar `docs/screenshots/`da.
