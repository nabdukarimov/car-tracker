# Ishlatilgan asosiy promptlar

Loyiha davomida AI'ga berilgan asosiy topshiriqlar (TZ talabi).

1. **Loyihalashtirish** — «1-loyihani tanishib chiq. Eng optimal yechimlar orqali projectni loyihalashtir. Qilinadigan ishlarni ketma-ketlikda tuzib chiq. Men tasdiqlaganimdan keyin kod yozishni boshlaysan.»
2. **Talablarni kengaytirish** — mashina kartasi (marka, model, yil, rang, davlat raqami, dvigatel hajmi, VIN, yoqilg'i turi, probeg, motor moyi, balonlar, sug'urta, texosmotr); 4 bo'limli menyu (Asosiy, Xarajatlar, Statistika, Mashinalar); 14 ta xarajat kategoriyasi va har biri uchun alohida forma. «claude.md va skill.md larni yangi qo'shilganlar bo'yicha yangila va qilinishi kerak bo'lgan ishlarni qayta loyihalashtir.»
3. **Dizayn** — «Tasdiqlayman. Mobile application dizaynini o'zing zamonaviy dizaynlardan foydalanib qil.»
4. **Menyu animatsiyasi** — «Dizaynda pastdagi menyulardan bir-biriga o'tganda yangicha dizaynda qilib ber, eng so'nggi dizaynda, animatsiyalar bilan.»
5. **Bosqichma-bosqich ishlash** — har bosqich oxirida natija ko'rsatildi (testlar, simulyator skrinshotlari), so'ng «Ha, commit va davom» bilan tasdiqlandi. Shu tarzda o'tilgan bosqichlar: mashinalar bo'limi, 14 kategoriyali xarajat formasi, xarajatlar ro'yxati va filtr, asosiy oyna holati, statistika, sayqal.
6. **Topshirish** — «https://github.com/nabdukarimov/car-tracker. Ha, commit va davom qil. dev branchga push qilib ber yig'ilgan commitlarni.» Release APK, README (tavsif, skrinshotlar, ishga tushirish) tayyorlandi.

## Ish uslubi

- Har bosqichning tayyorlik mezoni `SKILL.md`da oldindan yozilgan; AI bosqichni shu mezon bo'yicha tekshirib, keyin hisobot berdi.
- Muhim qarorlar va ularning sababi `SKILL.md` → «Qarorlar jurnali»da.
- Hisob-kitoblar sof funksiyalar va unit testlar bilan; ekranlar widget testlar bilan (tor ekran va katta shrift ham).
