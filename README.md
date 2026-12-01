# 🛒 E-Commerce Flutter ilovasi

`https://ecommercev01.pythonanywhere.com` test API'si bilan ishlaydigan onlayn do'kon ilovasi.

## ✨ Imkoniyatlar

- **Katalog:** kategoriyalar bo'yicha saralash va nom bo'yicha qidirish
- **Mahsulot sahifasi:** rasmlar, narx va chegirma, rang/o'lcham tanlash
- **Sharhlar:** o'qish va yulduzli baho bilan yozish
- **Istaklar ro'yxati:** qo'shish va o'chirish
- **Savat:** qo'shish, o'chirish, umumiy summa
- **Buyurtma:** rasmiylashtirish, buyurtmalar tarixi va tafsiloti
- **Akkaunt:** ro'yxatdan o'tish, kirish, profilni tahrirlash, parolni o'zgartirish
- Mehmon rejimi, yorug' va qorong'i mavzu

## 🧰 Texnologiyalar

| Vazifa | Paket |
|---|---|
| Tarmoq so'rovlari | [`dio`](https://pub.dev/packages/dio) |
| Holat boshqaruvi | [`provider`](https://pub.dev/packages/provider) |
| Tokenlarni saqlash | [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) |
| Rasm keshi | [`cached_network_image`](https://pub.dev/packages/cached_network_image) |

## 🚀 Ishga tushirish

Talab: Flutter 3.47 yoki yangiroq (Dart 3.13+).

1. Repozitoriyani klonlang va papkaga kiring.
2. Android Studio → **File → Open** → loyiha papkasini tanlang.
3. Qurilma tanlang (emulyator, USB orqali ulangan telefon yoki Chrome) va **Run** bosing.

Terminal orqali:

```bash
flutter pub get
flutter run
```

## 📁 Loyiha tuzilmasi

```text
lib/
├── core/        # Dio klient, token saqlash va yangilash, xatolar
├── models/      # JSON modellari
├── services/    # Endpointlar (user, product, action, order)
├── providers/   # Holat: auth, savat, istaklar
├── screens/     # Ekranlar
├── widgets/     # Umumiy widgetlar
├── app.dart     # Provider'lar va mavzu
└── main.dart    # Kirish nuqtasi
```

## 🔐 Autentifikatsiya

Kirgandan keyin `access` va `refresh` tokenlar himoyalangan xotirada saqlanadi.
Har bir so'rovga `Authorization: Bearer <access>` qo'shiladi. Server `401`
qaytarsa, token avtomatik yangilanadi va so'rov takrorlanadi. `refresh` token ham
eskirgan bo'lsa, foydalanuvchi tizimdan chiqariladi.

## 🔌 API endpointlari

| Metod | Manzil | Ilovada |
|---|---|---|
| POST | `/user/register/` | Ro'yxatdan o'tish |
| POST | `/user/token/` | Kirish |
| POST | `/user/token-refresh/` | Tokenni avtomatik yangilash |
| GET | `/user/detail/` | Profil |
| PUT | `/user/update-profile/` | Profil tahriri (barcha maydon to'ldirilsa) |
| PATCH | `/user/update-profile/` | Profil tahriri (qisman), parol |
| GET | `/product/categories/` | Kategoriyalar |
| GET | `/product/list/` | Katalog |
| GET | `/product/detail/` | Mahsulot sahifasi |
| GET | `/action/my-wishlist/` | Istaklar |
| POST | `/action/add-to-wishlist/` | Istaklarga qo'shish |
| DELETE | `/action/remove-from-wishlist/` | Istaklardan o'chirish |
| GET | `/action/product-reviews/` | Sharhlar |
| POST | `/action/submit-review/` | Sharh yozish |
| GET | `/order/cart-items/` | Savat |
| POST | `/order/add-to-cart/` | Savatga qo'shish |
| DELETE | `/order/remove-from-cart` | Savatdan o'chirish |
| POST | `/order/create/` | Buyurtma berish |
| GET | `/order/list/` | Buyurtmalarim |
| GET | `/order/detail/` | Buyurtma tafsiloti |

## ⚠️ Ma'lum cheklovlar

Tizimga kirishni talab qiladigan so'rovlar haqiqiy serverda hali sinalmagan.
Swagger'da quyidagilar aniq ko'rsatilmagan, farq chiqsa shu fayllarni moslang:

- **Savat, istaklar va token javoblari** sxemasi yo'q yoki noaniq:
  `lib/models/cart_item.dart`, `lib/services/action_service.dart`,
  `lib/services/user_service.dart`.
- **To'lov turi** qiymatlari (`cash`, `card`) taxminiy:
  `lib/screens/checkout_screen.dart`.
- **Savatdagi sonni o'zgartirish** endpointi yo'q, faqat qo'shish va o'chirish bor.

## 🧪 Test

```bash
flutter analyze
flutter test
```
