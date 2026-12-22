<div dir="rtl">

# معاك – MA'AK (Flutter)

تطبيق معاك كامل: 43 شاشة، والتنقل بينها، والـ design system. دي الواجهة ببيانات تجريبية، ولسه مفيش سيرفر.

## التشغيل

محتاج Flutter 3.19 أو أحدث. افتح الـ terminal جوه الفولدر ده:

</div>

```
flutter create --project-name maak --org com.maak --platforms android,ios .
flutter pub get
flutter analyze
flutter test
flutter run
```

<div dir="rtl">

أول أمر بيضيف فولدرات `android` و `ios`، ومش بيغيّر الكود الموجود.

الكود اتكتب من غير ما يتجرب على Flutter SDK. عشان كده شغّل `flutter analyze` و `flutter test` قبل أي حاجة تانية.

## اللي لسه مش حقيقي

**زرار SOS مش بيبلّغ حد، و "Call Emergency Services" مش بيتصل بحد.** الاتنين في `lib/services/safety_service.dart` ولازم يتربطوا قبل ما أي حد يستخدم التطبيق.

| الجزء | بيعمل إيه دلوقتي | مكانه |
|---|---|---|
| تسجيل الدخول والحسابات | بيدخل على طول من غير تحقق | `screens/onboarding` |
| الخرايط والتتبع | رسومات ثابتة | `MapBackground` و `MapPreview` في `widgets/driver_info.dart` |
| الاتصال بالسواق | رسالة على الشاشة | `callDriver` في `widgets/driver_info.dart` |
| الدفع | بينقل لشاشة النجاح | `screens/payments` |
| رفع الملفات والصور | رسالة على الشاشة | `driver_register_screen.dart` و `report_screen.dart` |
| المساعد الصوتي والشات | محاكاة | `voice_screen.dart` و `chat_screen.dart` |
| إعدادات الوصول واللغة | الاختيار بيتغير في الشاشة بس ومش بيتحفظ | `screens/profile` |

## تنقلات بتحصل بالضغط لحد ما السيرفر يتربط

| الشاشة | اضغط على | بيفتح |
|---|---|---|
| Finding Your Driver | Searching for Drivers... | Your Driver |
| Your Driver is on the Way | العنوان اللي فوق | الرحلة |
| الرحلة | الخط الصغير أعلى اللوحة | Trip in Progress |
| Trip in Progress | ETA 10:35 AM | You've Arrived |
| Trip Receipt | Thank you for riding with MA'AK | التقييم |
| Choose Your Ride | السعر جنب Estimated Trip | Find Your Perfect Ride |
| Trusted Contacts | النقط الثلاثة عند Sara | Caregiver Mode |

شاشتين مالهمش زرار، لأنهم حالة "فاضي": `Routes.savedPlacesEmpty` و `Routes.notificationsEmpty`.

## تنظيم الكود

</div>

```
lib/
  main.dart
  routing/    routes.dart, app_router.dart
  theme/      app_colors.dart, app_theme.dart
  widgets/    shared widgets (import widgets.dart)
  services/   safety_service.dart
  screens/
    onboarding/  booking/  ride/  payments/  profile/  safety/  advanced/
assets/       images, illustrations (SVG), decor (SVG), fonts
test/         widget_test.dart
```
