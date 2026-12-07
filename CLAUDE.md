# Loyiha 1: Car tracker mobil ilova

PDP «AI full course» — 1-modul loyihasi (AI bilan tanishuv, Git va birinchi mobil ilova (APK)).

## Stack

- Flutter (Dart), interfeys o'zbek tilida.
- Saqlash: SQLite (`sqflite`) — ma'lumotlar faqat telefonda.
- Holat boshqaruvi: `provider`.
- Format: `intl` (sana, summa). Grafiklar: `fl_chart`.
- Summalar butun son (so'm) sifatida saqlanadi.
- Testlar uchun: `sqflite_common_ffi` (faqat `dev_dependencies`).
- Boshqa paket foydalanuvchi bilan kelishmasdan qo'shilmaydi.
- Tekshiruv: `flutter analyze` va `flutter test` har bosqich oxirida toza o'tishi shart.

## Talablar manbai

Ikki manba bor va ikkalasi ham bajariladi:

1. **Kurs TZ'si** (fayl oxirida) — baholash shu bo'yicha. Uning hech bir bandi buzilmaydi.
2. **Kengaytirilgan talablar** (quyida) — loyiha egasi 2026-12-07 da qo'shgan. TZ bilan farq qilgan joyda kengaytirilgan variant amal qiladi (masalan TZ'dagi 5 ta xarajat turi o'rniga 14 ta, «nomi» o'rniga marka + model).

## Bu loyihaning qat'iy qoidalari

- Server, login, internet va bulut YO'Q — bunday narsa taklif qilinmaydi va qo'shilmaydi.
- Dizayn zamonaviy, lekin tushunarli: pastdagi «Dizayn tizimi» bo'limiga amal qilinadi. Animatsiya faqat o'tish va holat o'zgarishini tushuntirish uchun; o'zini ko'rsatish uchun bezak yo'q.
- Summa va sana har qanday xarajatda majburiy — bo'sh maydon bilan saqlash mumkin emas.
- Ilova yopib ochilganda ma'lumot yo'qolmasligi har bosqichda tekshiriladi.
- Ishlatilgan asosiy promptlar `PROMPTS.md` fayliga yozib boriladi (topshirish talabi).

## Umumiy ish qoidalari

- Bosqichma-bosqich ishlanadi: bir vaqtda faqat bitta bosqich. Tartib va tayyorlik mezonlari — @SKILL.md.
- TZ va kengaytirilgan talablarda yo'q funksiya qo'shilmaydi; «Bu loyihada kerak emas» bo'limidagi narsalar taklif ham qilinmaydi.
- Bu o'quv loyiha va himoyada kodni tushuntirish kerak: har o'zgarishdan keyin nima va nega qilingani qisqa tushuntiriladi.
- Har bosqich oxirida mazmunli commit; commit faqat foydalanuvchi so'raganda yoki tasdiqlaganda qilinadi.
- Javoblar o'zbek tilida.

## Kengaytirilgan talablar

### Dizayn tizimi

- Material 3 (`useMaterial3: true`), rang sxemasi bitta asosiy rangdan (`ColorScheme.fromSeed`, chuqur ko'k-yashil `#0F766E`). Yorug' va qorong'i rejim tizim sozlamasiga qarab.
- Barcha ranglar, radiuslar va bo'shliqlar faqat `lib/theme/` dan olinadi — vidjet ichida qattiq yozilgan rang yo'q.
- Bo'shliqlar 4 ga karrali (4, 8, 12, 16, 24, 32). Kartalar radiusi 20, tugma va maydonlar 14.
- Kartalar soyasiz, `surfaceContainer` fonida; urg'u rang bilan, chiziq bilan emas.
- Holat ranglari: yaxshi — yashil, yaqinlashmoqda — sariq, muddati o'tgan — qizil; rang yonida doim matn ham bor (faqat rangga tayanilmaydi).
- Har xarajat kategoriyasining o'z ikonkasi va rangi bor (`ExpenseCategory`da belgilanadi), ro'yxat, forma va diagrammada bir xil.
- Raqamlar (summa, km) katta va qalin; yorliqlar kichik va xira.
- Pastki menyu — suzuvchi, xira shishasimon fonli kapsula (`lib/widgets/floating_nav_bar.dart`): tanlangan band kengayib nomini ko'rsatadi, qolganlari faqat ikonka. Kontent menyu ostidan o'tadi (`extendBody`), shuning uchun ro'yxatlarning pastki bo'shlig'iga `MediaQuery.paddingOf(context).bottom` qo'shiladi (menyu balandligi shu orqali keladi).
- Uzun ro'yxat bo'lmagan formalar `ListView` emas, `SingleChildScrollView` + `Column`da: aks holda ekrandan chiqqan maydonlar `validate()`da tekshirilmaydi.
- Bo'limlar orasida o'tish — Material 3 «shared axis X» (`lib/widgets/animated_tab_stack.dart`): eski bo'lim so'nadi, yangisi o'tish yo'nalishidan siljib chiqadi; bo'limlar holati saqlanadi.
- Animatsiya davomiyligi va egri chiziqlari faqat `Motion`dan (`lib/theme/app_tokens.dart`). Telefonda «harakatni kamaytirish» yoqilgan bo'lsa animatsiyalar o'chadi.
- Bo'lim ichida `FloatingActionButton` ishlatilmaydi — suzuvchi menyu ostida qolib ketadi. Qo'shish amali sarlavhadagi `IconButton.filled` (+) yoki Asosiy oynadagi kategoriyalar to'ri orqali.
- Xabarlar (`SnackBar`) suzuvchi, yumaloq burchakli (temada sozlangan).
- Erkin matn maydonlarida (marka, model, rang, raqam, VIN) `autocorrect: false` — iOS avtotuzatishi so'zlarni buzadi («Oq» → «Oh»).
- Formada xatolar birinchi «Saqlash» bosilgandan keyin ko'rsatiladi, oldin emas.
- Har ekranda bo'sh holat: ikonka, bir qator izoh va amal tugmasi.

### Navigatsiya

Pastki menyu, 4 bo'lim: **Asosiy**, **Xarajatlar**, **Statistika**, **Mashinalar**.
Butun ilovada bitta «tanlangan mashina» bor; Asosiy, Xarajatlar va Statistika shu mashina bo'yicha ishlaydi.

### Mashinani ro'yxatdan o'tkazish

Forma bo'limlarga ajratilgan. `*` — majburiy maydon.

| Bo'lim | Maydon | Majburiy | Izoh |
|---|---|---|---|
| Asosiy | Marka | * | |
| Asosiy | Model | * | |
| Asosiy | Ishlab chiqarilgan yil | * | 1950 … joriy yil + 1 |
| Asosiy | Davlat raqami | * | katta harfga o'tkaziladi |
| Asosiy | Rangi | | |
| Asosiy | Dvigatel hajmi (litr) | | elektr mashinada ko'rsatilmaydi |
| Asosiy | VIN | | kiritilsa aniq 17 belgi |
| Yoqilg'i | Yoqilg'i turi | * | benzin, dizel, elektr, gibrid, metan, propan |
| Probeg | Hozirgi probeg (km) | * | 0 yoki undan katta |
| Motor moyi | Oxirgi almashtirilgan probeg (km) | | bo'sh qolsa hozirgi probeg olinadi |
| Motor moyi | Oxirgi almashtirilgan sana | | |
| Motor moyi | Almashtirish oralig'i (km) | * | standart 8 000 |
| Balonlar | Hozirgi balon qo'yilgan sana | | |
| Hujjatlar | Sug'urta tugash sanasi | | |
| Hujjatlar | Texosmotr tugash sanasi | | |

Elektr mashinada «Motor moyi» bo'limi umuman ko'rsatilmaydi va moy holati hisoblanmaydi.

### Asosiy oyna

- Tanlangan mashina kartasi (marka, model, raqam) va mashinani almashtirish.
- **Holat**: probeg; moy almashtirishgacha qolgan km; sug'urta va texosmotr tugashigacha qolgan kun; balon qo'yilganiga qancha bo'lgani; shu oydagi jami xarajat.
- Holat ranglari: yaxshi / yaqinlashmoqda (moy ≤ 1 000 km, hujjat ≤ 30 kun) / muddati o'tgan. Kiritilmagan ma'lumot «kiritilmagan» deb ko'rsatiladi.
- **Xarajat qo'shish**: kategoriyalar to'ri, bosilganda shu kategoriya formasi ochiladi.
- Mashina yo'q bo'lsa — mashina qo'shishga taklif.

### Xarajat kategoriyalari va formalari

Har xarajatda umumiy maydonlar: **summa\***, **sana\*** (kelajak sana bo'lmaydi), probeg, izoh.
Kategoriyaga xos maydonlar:

| Kategoriya | Qo'shimcha maydonlar | Mashina holatiga ta'siri |
|---|---|---|
| Yoqilg'i | miqdor, birlik narxi (birlik yoqilg'i turiga qarab: litr / m³ / kVt·soat); ikkalasi kiritilsa summa avtomatik hisoblanadi | |
| Moy | probeg\*, moy nomi, filtr almashtirildimi | oxirgi moy almashtirish probegi va sanasi yangilanadi |
| Balon | soni, mavsumi (yozgi, qishki, universal), marka/o'lcham, «yangi balon qo'yildi» belgisi | belgi qo'yilsa balon sanasi yangilanadi |
| Ta'mir | bajarilgan ish\*, ustaxona | |
| Qism | qism nomi\*, soni | |
| Moyka | turi | |
| Sug'urta | turi (OSAGO, KASKO), tugash sanasi\* | sug'urta tugash sanasi yangilanadi |
| Texosmotr | keyingi texosmotr sanasi\* | texosmotr sanasi yangilanadi |
| Jarima | sababi | |
| Avtoturargoh | joyi | |
| Soliq | turi yoki davri | |
| Akkumulyator | marka, sig'imi (A·soat) | |
| Aksessuar | nomi\* | |
| Boshqa | nomi\* | |

- Xarajatda kiritilgan probeg mashinaning hozirgi probegidan katta bo'lsa, mashina probegi yangilanadi.
- Kategoriyaga xos maydonlar bazada bitta `details` (JSON) ustunida saqlanadi; summa, sana, kategoriya, probeg — alohida ustunlarda.

### Xarajatlar bo'limi

- Tanlangan mashina xarajatlari, yangidan eskiga, oylar bo'yicha guruhlangan.
- Kategoriya va davr bo'yicha filtr; filtrlangan jami summa.
- Xarajatni ochib tahrirlash va o'chirish (o'chirishda tasdiq).

### Statistika bo'limi

- Davr tanlash: shu oy, shu yil, hammasi.
- Jami summa va xarajatlar soni.
- Kategoriyalar bo'yicha taqsimot: doiraviy diagramma va foizli ro'yxat.
- Oxirgi 6 oy bo'yicha ustunli diagramma.

### Mashinalar bo'limi

- Ro'yxatdan o'tgan mashinalar ro'yxati; tanlangan mashina belgilangan.
- Qo'shish, tahrirlash, o'chirish. O'chirishda tasdiq so'raladi va mashinaning barcha xarajatlari ham o'chadi.

### Hisob-kitob qoidalari

- **Moygacha qolgan km** = oxirgi moy almashtirilgan probeg + oraliq − hozirgi probeg.
- **Shu oydagi jami** = joriy kalendar oyidagi barcha xarajatlar yig'indisi.
- Hisob-kitoblar `lib/utils/calculations.dart`da sof funksiyalar sifatida yoziladi va unit test bilan qoplanadi.

## Texnik topshiriq (TZ)

Manba: kurs dasturi. Quyidagi matn TZ'ning o'zi — o'zgartirilmaydi.

### Loyiha 1 — Car tracker mobil ilova

- **Daraja:** Boshlang‘ich (1/6)
- **Ish shakli:** individual

#### Loyiha haqida

- Mashina egasi uchun xarajat va probegni kuzatadigan oddiy mobil ilova.
- Ilova faqat telefonda ishlaydi: internet, server va login kerak emas.
- Maqsad — AI bilan birinchi to‘liq ilovani yaratish va telefonga o‘rnatish.

#### Foydalanuvchilar

- Haydovchi — ilovaning yagona foydalanuvchisi.

#### Asosiy funksiyalar

- Mashina qo‘shish: nomi, davlat raqami, ishlab chiqarilgan yili va joriy probegi.
- Bir nechta mashinani saqlash va ular orasida tanlash.
- Xarajat qo‘shish: turi (yoqilg‘i, ta’mirlash, moy almashtirish, yuvish, boshqa), summasi, sanasi va izohi.
- Tanlangan mashina xarajatlarini yangidan eskiga ro‘yxatda ko‘rish.
- Shu oydagi jami xarajatni ko‘rsatish.
- Keyingi moy almashtirishgacha qolgan kilometrni ko‘rsatish.
- Mashina va xarajatni tahrirlash yoki o‘chirish.

#### Texnik talablar

- Flutter’da yoziladi, ma’lumotlar telefonning o‘zida saqlanadi.
- Kamida 3 ta ekran: mashinalar, xarajatlar ro‘yxati, xarajat qo‘shish.
- Ilova yopib qayta ochilganda ma’lumotlar yo‘qolmaydi.
- Bo‘sh maydon bilan saqlab bo‘lmaydi: summa va sana majburiy.
- Kod GitHub’da, kamida 5 ta mazmunli commit bilan.

#### Bu loyihada kerak emas

- Login, server, internet va bulutga saqlash.
- Murakkab dizayn — oddiy va tushunarli ko‘rinish yetarli.

#### Topshirish

- GitHub repository havolasi.
- Telefonga o‘rnatiladigan APK fayli.
- README: ilova nima qiladi, skrinshotlar, qanday ishga tushiriladi.
- Ishlatilgan asosiy promptlar ro‘yxati.

#### Baholash

- Asosiy funksiyalar ishlashi — 40 ball.
- Ma’lumotlarning saqlanib qolishi — 20 ball.
- Git va commitlar sifati — 15 ball.
- README va APK — 15 ball.
- Himoya: kodni tushuntirib bera olish — 10 ball.

#### User story’lar

- **US-1.1.** Haydovchi sifatida men mashinamni ilovaga qo‘shishni xohlayman, toki uning xarajatlarini alohida kuzata olay.
  - Nomi, raqami, yili va probegi kiritiladi.
  - Saqlangandan so‘ng mashina ro‘yxatda darhol ko‘rinadi.
- **US-1.2.** Haydovchi sifatida men xarajat qo‘shishni xohlayman, toki pulim nimaga ketayotganini bilay.
  - Turi, summasi va sanasi majburiy, izoh ixtiyoriy.
  - Summa nol yoki manfiy bo‘lsa saqlanmaydi.
- **US-1.3.** Haydovchi sifatida men xarajatlar ro‘yxatini ko‘rishni xohlayman, toki oxirgi xarajatlarimni eslay olay.
  - Ro‘yxat yangidan eskiga tartiblangan.
  - Har qatorda turi, summasi va sanasi ko‘rinadi.
- **US-1.4.** Haydovchi sifatida men shu oydagi jami xarajatni ko‘rishni xohlayman, toki oylik byudjetimni nazorat qilay.
  - Faqat joriy oy xarajatlari qo‘shiladi.
  - Yangi xarajat qo‘shilganda jami darhol yangilanadi.
- **US-1.5.** Haydovchi sifatida men moy almashtirish vaqtini bilishni xohlayman, toki dvigatelni buzib qo‘ymay.
  - Oxirgi moy almashtirishdan beri yurilgan km asosida qolgan km ko‘rsatiladi.
  - Qolgan masofa 500 km dan kam bo‘lsa ogohlantirish chiqadi.
- **US-1.6.** Haydovchi sifatida men xato kiritilgan yozuvni tahrirlash yoki o‘chirishni xohlayman, toki ma’lumotlarim to‘g‘ri bo‘lsin.
  - O‘chirishdan oldin tasdiqlash so‘raladi.
  - Ilova qayta ochilganda o‘zgarishlar saqlangan bo‘ladi.
