# MA'AK Backend (Laravel 12)

الـ API وقاعدة البيانات بتوع تطبيق معاك: الراكب، والمرافق، والسائق، والموظفين. 154 endpoint.

- **دليل الـ API بالأمثلة:** [`docs/API.md`](docs/API.md)
- **ملف Postman:** [`docs/maak.postman_collection.json`](docs/maak.postman_collection.json)
- **قاعدة البيانات:** [`maak_database_guide.html`](maak_database_guide.html) و[`maak_erd.pdf`](maak_erd.pdf)

- **لوحة الموظفين:** `http://localhost:8000/staff/index.html`

## التشغيل السريع على ويندوز

نزّل [Laragon](https://laragon.org/download)، وشغّل `start_backend.bat` من الـ Terminal بتاعه. بيجهّز كل حاجة أول مرة بقاعدة SQLite من غير MySQL، ويفتح لوحة الموظفين.

## التشغيل خطوة بخطوة مع MySQL

محتاج PHP 8.2 أو أحدث، وComposer، وMySQL 8 (Laragon أو XAMPP فيهم كل ده).

1. اعمل قاعدة بيانات فاضية اسمها `maak`.
2. جوه فولدر `backend`:
   ```
   composer install
   copy .env.example .env
   php artisan key:generate
   php artisan storage:link
   ```
3. لو يوزر أو باسورد MySQL مختلف عن `root` من غير باسورد، عدّله في `.env`.
4. اعمل الجداول والبيانات، وشغّل السيرفر:
   ```
   php artisan migrate --seed
   php artisan serve
   ```
5. جرّب `http://localhost:8000/api/v1/catalog` في المتصفح.

عشان البحث عن سائق والرحلات المحجوزة يشتغلوا لوحدهم، افتح نافذتين كمان:
```
php artisan schedule:work
php artisan queue:work
```

### حسابات التجربة

كلمة السر `password`: `ahmed@example.com` (راكب)، `sara@example.com` (مرافقة)، `driver@example.com` (سائق)، `admin@example.com` (موظف). دي بتتعمل بس لما `APP_ENV=local`.

أكواد الموبايل والإيميل مابتتبعتش فعلاً على جهازك. هتلاقيها في `storage/logs/laravel.log`. كارت التجربة: ابعت `tok_ok`، وللكارت المرفوض `tok_declined`.

### من موبايل أو محاكي

- محاكي أندرويد: العنوان `http://10.0.2.2:8000/api/v1/`
- موبايل حقيقي على نفس الواي فاي: شغّل `php artisan serve --host=0.0.0.0` واستخدم IP الكمبيوتر.

## الاختبارات

```
composer test
```

## الكود

| المكان | فيه إيه |
|---|---|
| `routes/api.php` | كل المسارات |
| `app/Http/Controllers/Api` | الراكب والحساب، و`Driver` للسائق، و`Staff` للموظفين |
| `app/Services/Dispatcher.php` | اختيار السائق المناسب والأقرب |
| `app/Services/TripService.php` | خطوات الرحلة والحساب والإلغاء |
| `app/Services/PayoutService.php` | السحب والتحويلات |
| `app/Console/Commands` | الشغل اللي بيتعمل كل دقيقة وكل يوم |
| `lang/ar.json` | الرسائل بالعربي |

## لازم يتوصل قبل الإطلاق

كل خدمة خارجية ليها interface في `app/Contracts`. اعمل class للشركة اللي هتختارها، وبدّله في `AppServiceProvider`.

| الخدمة | دلوقتي | المطلوب |
|---|---|---|
| الرسائل SMS | بتتكتب في الـ log | شركة رسائل، وتنفيذ `SmsSender`. **من غيرها رسائل الـ SOS مش هتوصل لحد** |
| الدفع | تجريبي بـ `MAAK_FAKE_PAYMENTS` | شركة دفع، وتنفيذ `PaymentGateway` |
| إشعارات الموبايل | بتتكتب في الـ log | Firebase، وتنفيذ `PushSender` |
| الدخول بجوجل | الكود جاهز | حط الـ client IDs في `GOOGLE_CLIENT_IDS` |
| المسافة والوقت | تقدير بخط مستقيم × 1.3 | خدمة خرائط بدل `RouteEstimator` |
| الإيميل | بيتكتب في الـ log | بيانات SMTP في `.env` |

وعلى السيرفر:
- `APP_ENV=production` و`APP_DEBUG=false` و`MAAK_FAKE_PAYMENTS=false`، وHTTPS.
- شغّل القوائم بس: `php artisan db:seed --class=CatalogSeeder --force`
- سطر cron واحد: `* * * * * php /path/artisan schedule:run`، وqueue worker شغال على طول.
- احتفظ بنسخة من `APP_KEY`. من غيرها الرقم القومي وملاحظات الاحتياجات والحسابات البنكية مش هتتقري.
- راجع الأسعار ونسبة الخدمة في `app_settings` و`vehicle_types`، وضيف نص الشروط والخصوصية في `legal_documents`.
- SOS بيبلّغ جهات الاتصال وفريق الأمان، ومابيتصلش بالشرطة أو الإسعاف. لازم موظف يتابع `staff/sos` طول الوقت، والتطبيق يعرض أرقام الطوارئ.
