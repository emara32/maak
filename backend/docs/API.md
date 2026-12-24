# دليل MA'AK API

154 endpoint. كل الأمثلة هنا ردود حقيقية طلعت من الاختبارات (القوائم مختصرة لأول عنصر).

## الأساسيات

- **العنوان:** `http://localhost:8000/api/v1/`
- **التوكن:** ابعت `Authorization: Bearer TOKEN` مع كل طلب، ماعدا الدخول والقوائم ورابط المشاركة.
- **اللغة:** `Accept-Language: ar` أو `en`. الرسائل والأسماء بترجع بنفس اللغة.
- **البيانات:** JSON، ماعدا رفع الملفات فهو `multipart/form-data`.
- **الرد الناجح:** النتيجة جوه `data`. القوائم الطويلة معاها `meta` للصفحات، واطلب `?page=2&per_page=20`.
- **الأوقات:** UTC بصيغة ISO 8601. حوّلها لوقت الموبايل عند العرض.
- **رفع ملف مع PATCH أو PUT** مش مستخدم. كل الرفع `POST`.

### الأخطاء

```json
{"message": "أنهِ رحلتك الحالية أولًا.", "error": "already_on_trip"}
```

اعرض `message` للمستخدم، واعتمد في الكود على `error` لأنه ثابت.

| الكود | معناه |
|---|---|
| 401 | مفيش توكن أو انتهى. افتح شاشة الدخول |
| 402 | الدفع فشل |
| 403 | مش مسموح، أو الحساب محتاج خطوة (موبايل مش متأكد، حساب موقوف) |
| 404 | مش موجود، أو مش بتاعك |
| 409 | الحالة اتغيرت: رحلة خلصت، أو طلب راح لحد تاني |
| 422 | بيانات ناقصة. التفاصيل في `errors` لكل خانة |
| 429 | طلبات كتير |
| 503 | خدمة لسه مش متوصلة، زي جوجل أو الدفع |

### مسار الرحلة

`searching` ← `accepted` ← `arrived` ← `boarding` ← `in_progress` ← `completed`

رحلة الميعاد بتبدأ `scheduled`. ولو مفيش سائق بتبقى `no_driver`، ولو اتلغت `cancelled`. لو السائق لغى بعد القبول، الرحلة بترجع `searching` لوحدها.

## الدخول والتسجيل

### `POST auth/register`

حساب جديد. بيرجّع التوكن، وبيبعت كود على الموبايل

**الطلب**

```json
{
  "name": "Ahmed Mohamed",
  "phone": "010 1234 5678",
  "email": "Ahmed@Example.com",
  "password": "secret-pass",
  "password_confirmation": "secret-pass",
  "role": "passenger",
  "device": {
    "app": "passenger",
    "platform": "android",
    "name": "Samsung A54",
    "app_version": "1.1.0",
    "push_token": "push-1"
  }
}
```

**الرد** `201`

```json
{
  "data": {
    "token": "1|abc...",
    "user": {
      "id": 1,
      "name": "Ahmed Mohamed",
      "username": null,
      "email": "ahmed@example.com",
      "email_verified": false,
      "phone": "+201012345678",
      "phone_verified": false,
      "avatar_url": null,
      "date_of_birth": null,
      "status": "active",
      "paused_until": null,
      "has_password": true,
      "google_linked": false,
      "two_factor": null,
      "is_passenger": true,
      "driver_status": null,
      "staff_role": null
    }
  }
}
```

### `POST auth/login`

الدخول بالموبايل أو الإيميل. لو التحقق بخطوتين شغال بيرجّع `challenge` بدل التوكن

**الطلب**

```json
{
  "login": "A@example.com",
  "password": "secret-pass",
  "device": {
    "app": "passenger",
    "platform": "android",
    "name": "Samsung A54",
    "app_version": "1.1.0",
    "push_token": "push-1"
  }
}
```

**الرد** `200`

```json
{
  "data": {
    "token": "1|abc...",
    "user": {
      "id": 1,
      "name": "Prof. Rolando Crist Jr.",
      "username": null,
      "email": "a@example.com",
      "email_verified": true,
      "phone": "+201000010002",
      "phone_verified": true,
      "avatar_url": null,
      "date_of_birth": null,
      "status": "active",
      "paused_until": null,
      "has_password": true,
      "google_linked": false,
      "two_factor": null,
      "is_passenger": true,
      "driver_status": null,
      "staff_role": null
    }
  }
}
```

### `POST auth/google`

الدخول بجوجل. ابعت الـ `id_token` اللي رجع من `google_sign_in`

**الطلب**

```json
{
  "id_token": "abc...",
  "role": "passenger",
  "device": {
    "app": "passenger",
    "platform": "android",
    "name": "Samsung A54",
    "app_version": "1.1.0",
    "push_token": "push-1"
  }
}
```

**الرد** `200`

```json
{
  "data": {
    "token": "1|abc...",
    "user": {
      "id": 1,
      "name": "Mona Ali",
      "username": null,
      "email": "mona@example.com",
      "email_verified": true,
      "phone": null,
      "phone_verified": false,
      "avatar_url": null,
      "date_of_birth": null,
      "status": "active",
      "paused_until": null,
      "has_password": false,
      "google_linked": true,
      "two_factor": null,
      "is_passenger": true,
      "driver_status": null,
      "staff_role": null
    }
  }
}
```

### `POST auth/two-factor`

الخطوة التانية: الكود أو كود احتياطي

**الطلب**

```json
{
  "challenge": "abc...",
  "code": "cqfq-sndd",
  "device": {
    "app": "passenger",
    "platform": "android",
    "name": "Samsung A54",
    "app_version": "1.1.0",
    "push_token": "push-1"
  }
}
```

**الرد** `200`

```json
{
  "data": {
    "token": "1|abc...",
    "user": {
      "id": 1,
      "name": "Mr. Isadore Aufderhar Jr.",
      "username": null,
      "email": "hackett.nedra@example.com",
      "email_verified": true,
      "phone": "+201000010004",
      "phone_verified": true,
      "avatar_url": null,
      "date_of_birth": null,
      "status": "active",
      "paused_until": null,
      "has_password": true,
      "google_linked": false,
      "two_factor": "sms",
      "is_passenger": true,
      "driver_status": null,
      "staff_role": null
    }
  }
}
```

### `POST auth/forgot-password`

كود لنسيان كلمة السر

**الطلب**

```json
{
  "login": "+201999999999"
}
```

**الرد** `200`

```json
{
  "message": "If this account exists, we sent a code."
}
```

### `POST auth/reset-password`

كلمة سر جديدة بالكود. بيخرّج كل الأجهزة

**الطلب**

```json
{
  "login": "+201000010005",
  "code": "989783",
  "password": "new-secret",
  "password_confirmation": "new-secret"
}
```

**الرد** `200`

```json
{
  "message": "Your password was changed. Sign in again."
}
```

### `POST auth/logout`

خروج من الجهاز ده

**الرد** `200`

```json
{
  "message": "You are signed out."
}
```

## القوائم والمحتوى

### `GET catalog`

كل القوائم في طلب واحد. اطلبه لما التطبيق يفتح

**الرد** `200`

```json
{
  "data": {
    "vehicle_types": [
      {
        "key": "standard",
        "name": "Standard Ride",
        "description": "Standard transportation",
        "passenger_seats": 4,
        "is_accessible": false,
        "is_bookable": true
      }
    ],
    "vehicle_features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp"
      }
    ],
    "accessibility_options": [
      {
        "key": "wheelchair_user",
        "name": "Wheelchair User",
        "category": "need"
      }
    ],
    "cancellation_reasons": {
      "passenger_cancel": [
        {
          "key": "changed_plans",
          "name": "Change of plans"
        }
      ],
      "driver_cancel": [
        {
          "key": "vehicle",
          "name": "Problem with my vehicle"
        }
      ],
      "driver_decline": [
        {
          "key": "too_far",
          "name": "Pickup is too far"
        }
      ]
    },
    "rating_tags": {
      "driver": [
        {
          "key": "on_time",
          "name": "On-Time Arrival"
        }
      ],
      "passenger": [
        {
          "key": "friendly",
          "name": "Friendly"
        }
      ]
    },
    "quick_messages": {
      "passenger": [
        "I am ready."
      ],
      "driver": [
        "I am outside"
      ]
    },
    "ticket_categories": {
      "trip_issue": [
        {
          "key": "driver",
          "name": "Driver Behavior",
          "audience": "passenger"
        }
      ],
      "problem": [
        {
          "key": "trip",
          "name": "A trip",
          "audience": "driver"
        }
      ],
      "incident": [
        {
          "key": "threat",
          "name": "Threat or harassment",
          "audience": "driver"
        }
      ],
      "passenger_concern": [
        {
          "key": "unwell",
          "name": "They seem unwell",
          "audience": "driver"
        }
      ],
      "passenger_report": [
        {
          "key": "rude",
          "name": "Disrespectful behavior",
          "audience": "driver"
        }
      ]
    },
    "banks": [
      {
        "id": 1,
        "name": "Bank Misr"
      }
    ],
    "service_areas": [
      {
        "id": 1,
        "name": "Nasr City",
        "city": "Cairo",
        "latitude": 30.0561,
        "longitude": 31.33,
        "radius_km": 3,
        "demand": "low",
        "demand_updated_at": null
      }
    ],
    "settings": {
      "emergency_numbers": {
        "ambulance": "123",
        "police": "122"
      },
      "free_waiting_minutes": 10,
      "maintenance": {
        "active": false,
        "back_at": null
      },
      "minimum_withdrawal": 50,
      "offer_seconds": 12,
      "service_fee_percent": 15,
      "support_email": null,
      "support_phone": null
    }
  }
}
```

### `GET faqs`

الأسئلة الشائعة

مثال: `?audience=driver`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 4,
      "topic": "requests",
      "question": "How do I get more requests?",
      "answer": "Stay online in busy areas, keep all your accessibility features up to date, and accept the needs you are trained for."
    }
  ]
}
```

### `GET safety-guides`

إرشادات السلامة للسائق

**الرد** `200`

```json
{
  "data": {
    "before": [
      {
        "title": "Check the ramp",
        "text": "Lower and raise it once"
      }
    ],
    "boarding": [
      {
        "title": "Ask how to help",
        "text": "Never move a wheelchair without permission"
      }
    ],
    "driving": [
      {
        "title": "Start and stop gently",
        "text": "Sudden braking can cause injury"
      }
    ]
  }
}
```

### `GET version`

هل لازم تحديث؟ وهل في صيانة؟

مثال: `?app=driver&platform=android&version=0.9`

**الرد** `200`

```json
{
  "data": {
    "latest": "1.1.0",
    "minimum": "1.0.0",
    "store_url": null,
    "must_update": true,
    "can_update": true,
    "maintenance": {
      "active": false,
      "back_at": null
    }
  }
}
```

### `GET legal/{type}`

الشروط أو الخصوصية أو اتفاقية السائق

مثال: `?audience=passenger`

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "terms",
    "version": "1.0",
    "body": "Terms",
    "published_at": "2026-12-23T15:47:59.000000Z"
  }
}
```

### `POST legal/{document}/accept`

الموافقة على نسخة

**الرد** `200`

```json
{
  "message": "Done."
}
```

## حسابي

### `GET me`

بياناتي

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Favian Armstrong",
    "username": null,
    "email": "melisa15@example.net",
    "email_verified": true,
    "phone": "+201000010007",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": null,
    "status": "active",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `PATCH me`

تعديل الاسم واسم المستخدم وتاريخ الميلاد

**الطلب**

```json
{
  "name": "Ahmed M.",
  "username": "ahmed_m",
  "date_of_birth": "1998-05-12",
  "staff_role": "admin"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Ahmed M.",
    "username": "ahmed_m",
    "email": "melisa15@example.net",
    "email_verified": true,
    "phone": "+201000010007",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": "1998-05-12",
    "status": "active",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `POST me/avatar`

صورة الحساب

**الطلب**

```json
{
  "photo": "(file)"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Ahmed M.",
    "username": "ahmed_m",
    "email": "melisa15@example.net",
    "email_verified": true,
    "phone": "+201000010007",
    "phone_verified": true,
    "avatar_url": "/storage/avatars/jrcTZPqvIg2LmrRtUNZVDTR8hweIeKNcL3c3sL6N.jpg",
    "date_of_birth": "1998-05-12",
    "status": "active",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `PUT me/password`

تغيير كلمة السر

**الطلب**

```json
{
  "current_password": "secret-pass",
  "password": "another-pass",
  "password_confirmation": "another-pass"
}
```

**الرد** `200`

```json
{
  "message": "Your password was changed."
}
```

### `POST me/code`

كود لتأكيد أو تغيير الموبايل أو الإيميل

**الطلب**

```json
{
  "channel": "phone",
  "value": "01055555555"
}
```

**الرد** `200`

```json
{
  "message": "We sent you a code."
}
```

### `POST me/code/confirm`

تأكيد الكود

**الطلب**

```json
{
  "channel": "phone",
  "value": "01055555555",
  "code": "603888"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Hailey Fritsch",
    "username": null,
    "email": "eladio.jacobson@example.com",
    "email_verified": true,
    "phone": "+201055555555",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": null,
    "status": "active",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `GET me/settings`

اللغة والمظهر وإعدادات سهولة الاستخدام

**الرد** `200`

```json
{
  "data": {
    "locale": "en",
    "theme": "system",
    "text_size": "default",
    "high_contrast": false,
    "reduce_animations": false,
    "screen_reader_support": false,
    "voice_guidance": false,
    "spoken_notifications": false,
    "visual_notifications": false,
    "voice_speed": "normal",
    "larger_touch_targets": false,
    "extended_interaction_time": false,
    "simplified_navigation": false,
    "communication_mode": null
  }
}
```

### `PATCH me/settings`

تعديل الإعدادات

**الطلب**

```json
{
  "locale": "ar",
  "theme": "dark",
  "text_size": "large",
  "high_contrast": true
}
```

**الرد** `200`

```json
{
  "data": {
    "locale": "ar",
    "theme": "dark",
    "text_size": "large",
    "high_contrast": true,
    "reduce_animations": false,
    "screen_reader_support": false,
    "voice_guidance": false,
    "spoken_notifications": false,
    "visual_notifications": false,
    "voice_speed": "normal",
    "larger_touch_targets": false,
    "extended_interaction_time": false,
    "simplified_navigation": false,
    "communication_mode": null
  }
}
```

### `GET me/notification-preferences`

أنواع الإشعارات

**الرد** `200`

```json
{
  "data": {
    "ride_requests": true,
    "booked_trips": true,
    "messages": true,
    "earnings": true,
    "payments": true,
    "verification": true,
    "offers": true,
    "accessibility_updates": true
  }
}
```

### `PUT me/notification-preferences`

فتح أو قفل نوع

**الطلب**

```json
{
  "topics": {
    "offers": false
  }
}
```

**الرد** `200`

```json
{
  "data": {
    "ride_requests": true,
    "booked_trips": true,
    "messages": true,
    "earnings": true,
    "payments": true,
    "verification": true,
    "offers": false,
    "accessibility_updates": true
  }
}
```

### `POST me/two-factor`

بدء تفعيل التحقق بخطوتين

**الطلب**

```json
{
  "method": "sms"
}
```

**الرد** `200`

```json
{
  "message": "We sent you a code."
}
```

### `POST me/two-factor/confirm`

تأكيد التفعيل، وبيرجّع الأكواد الاحتياطية مرة واحدة

**الطلب**

```json
{
  "method": "sms",
  "code": "722247"
}
```

**الرد** `200`

```json
{
  "data": {
    "two_factor": "sms",
    "backup_codes": [
      "cqfq-sndd"
    ]
  }
}
```

### `DELETE me/two-factor`

إيقافه

**الطلب**

```json
{
  "password": "secret-pass"
}
```

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET me/devices`

الأجهزة المسجلة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "name": "Samsung A54",
      "app": "passenger",
      "platform": "android",
      "last_active_at": "2026-12-24T15:47:59.000000Z",
      "is_current": false
    }
  ]
}
```

### `PATCH me/devices/current`

تحديث الـ push token

**الطلب**

```json
{
  "push_token": "push-2"
}
```

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `DELETE me/devices/{device}`

خروج من جهاز

**الرد** `200`

```json
{
  "message": "The device is signed out."
}
```

### `DELETE me/devices/others`

خروج من كل الأجهزة التانية

**الرد** `200`

```json
{
  "message": "All other devices are signed out."
}
```

### `POST me/pause`

إيقاف الحساب مؤقتًا

**الطلب**

```json
{
  "until": "2026-12-31T15:47:59+00:00"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Clifton Becker",
    "username": null,
    "email": "andreanne.mccullough@example.org",
    "email_verified": true,
    "phone": "+201000010008",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": null,
    "status": "paused",
    "paused_until": "2026-12-31T15:47:59.000000Z",
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `POST me/resume`

رجوع الحساب أو إلغاء طلب الحذف

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Clifton Becker",
    "username": null,
    "email": "andreanne.mccullough@example.org",
    "email_verified": true,
    "phone": "+201000010008",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": null,
    "status": "active",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `DELETE me`

طلب حذف الحساب (بيتمسح بعد 30 يوم)

**الطلب**

```json
{
  "password": "secret-pass",
  "reason": "other"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Clifton Becker",
    "username": null,
    "email": "andreanne.mccullough@example.org",
    "email_verified": true,
    "phone": "+201000010008",
    "phone_verified": true,
    "avatar_url": null,
    "date_of_birth": null,
    "status": "deletion_requested",
    "paused_until": null,
    "has_password": true,
    "google_linked": false,
    "two_factor": null,
    "is_passenger": true,
    "driver_status": null,
    "staff_role": null
  }
}
```

### `GET me/data`

تنزيل كل بياناتي

**الرد** `200`

```json
{
  "data": {
    "account": {
      "id": 1,
      "name": "Ahmed M.",
      "username": "ahmed_m",
      "email": "melisa15@example.net",
      "email_verified_at": "2026-12-24T15:47:59.000000Z",
      "phone": "+201000010007",
      "phone_verified_at": "2026-12-24T15:47:59.000000Z",
      "password_changed_at": "2026-12-24T15:47:59.000000Z",
      "avatar_path": "avatars/jrcTZPqvIg2LmrRtUNZVDTR8hweIeKNcL3c3sL6N.jpg",
      "date_of_birth": "1998-05-12T00:00:00.000000Z",
      "status": "active",
      "paused_until": null,
      "staff_role": null,
      "two_factor_method": null,
      "last_seen_at": "2026-12-24T15:47:59.000000Z",
      "created_at": "2026-12-24T15:47:59.000000Z",
      "updated_at": "2026-12-24T15:47:59.000000Z",
      "deleted_at": null,
      "settings": {
        "id": 1,
        "user_id": 1,
        "locale": "ar",
        "theme": "dark",
        "text_size": "large",
        "high_contrast": true,
        "reduce_animations": false,
        "screen_reader_support": false,
        "voice_guidance": false,
        "spoken_notifications": false,
        "visual_notifications": false,
        "voice_speed": "normal",
        "larger_touch_targets": false,
        "extended_interaction_time": false,
        "simplified_navigation": false,
        "communication_mode": null,
        "created_at": "2026-12-24T15:47:59.000000Z",
        "updated_at": "2026-12-24T15:47:59.000000Z"
      },
      "passenger_profile": {
        "id": 1,
        "user_id": 1,
        "accessibility_notes": null,
        "rating_average": null,
        "rating_count": 0,
        "trips_count": 0,
        "created_at": "2026-12-24T15:47:59.000000Z",
        "updated_at": "2026-12-24T15:47:59.000000Z",
        "accessibility_options": []
      },
      "saved_places": [],
      "trusted_contacts": [],
      "payment_methods": [],
      "driver": null,
      "support_tickets": [],
      "sos_alerts": [],
      "ratings_given": [],
      "devices": [
        {
          "id": 1,
          "user_id": 1,
          "access_token_id": 2,
          "app": "passenger",
          "platform": "android",
          "name": "Samsung A54",
          "app_version": "1.1.0",
          "push_token": null,
          "city": null,
          "last_active_at": "2026-12-24T15:47:59.000000Z",
          "signed_out_at": "2026-12-24T15:47:59.000000Z",
          "created_at": "2026-12-24T15:47:59.000000Z",
          "updated_at": "2026-12-24T15:47:59.000000Z"
        }
      ]
    },
    "trips": [],
    "exported_at": "2026-12-24T15:47:59.507538Z"
  }
}
```

## ملف الراكب

### `GET me/accessibility`

احتياجاتي

**الرد** `200`

```json
{
  "data": {
    "needs": [
      "wheelchair_user"
    ],
    "notes": "Folding wheelchair",
    "rating": null,
    "rating_count": 0,
    "trips_count": 0
  }
}
```

### `PUT me/accessibility`

تعديل الاحتياجات والملاحظات

**الطلب**

```json
{
  "needs": [
    "wheelchair_user"
  ],
  "notes": "Folding wheelchair"
}
```

**الرد** `200`

```json
{
  "data": {
    "needs": [
      "wheelchair_user"
    ],
    "notes": "Folding wheelchair",
    "rating": null,
    "rating_count": 0,
    "trips_count": 0
  }
}
```

### `GET me/places`

الأماكن المحفوظة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "home",
      "name": "My home",
      "address": "Nasr City",
      "latitude": 30.05,
      "longitude": 31.33
    }
  ]
}
```

### `POST me/places`

مكان جديد. بيت وشغل واحد بس

**الطلب**

```json
{
  "name": "New home",
  "type": "home",
  "address": "Nasr City",
  "latitude": 30.05,
  "longitude": 31.33
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "home",
    "name": "New home",
    "address": "Nasr City",
    "latitude": 30.05,
    "longitude": 31.33
  }
}
```

### `PATCH me/places/{place}`

تعديل مكان

**الطلب**

```json
{
  "name": "My home"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "home",
    "name": "My home",
    "address": "Nasr City",
    "latitude": 30.05,
    "longitude": 31.33
  }
}
```

### `DELETE me/places/{place}`

حذف مكان

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET me/places/recent`

آخر أماكن روحتها

**الرد** `200`

```json
{
  "data": [
    {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    }
  ]
}
```

### `GET me/contacts`

جهات الاتصال الموثوقة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "name": "Sara",
      "phone": "+201066666666",
      "relationship": null,
      "is_primary": false,
      "notify_on_sos": false,
      "notify_on_trip_start": false
    }
  ]
}
```

### `POST me/contacts`

إضافة

**الطلب**

```json
{
  "name": "Sara",
  "phone": "01066666666",
  "relationship": "Sister",
  "is_primary": true
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "name": "Sara",
    "phone": "+201066666666",
    "relationship": "Sister",
    "is_primary": true,
    "notify_on_sos": true,
    "notify_on_trip_start": false
  }
}
```

### `PATCH me/contacts/{contact}`

تعديل

**الطلب**

```json
{
  "notify_on_sos": false
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "name": "Sara",
    "phone": "+201066666666",
    "relationship": null,
    "is_primary": false,
    "notify_on_sos": false,
    "notify_on_trip_start": false
  }
}
```

### `DELETE me/contacts/{contact}`

حذف

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET me/payment-methods`

الكروت والمحافظ

**الرد** `200`

```json
{
  "data": [
    {
      "id": 2,
      "type": "wallet",
      "brand": "vodafone_cash",
      "last_four": "4242",
      "expiry_month": null,
      "expiry_year": null,
      "is_default": true
    }
  ]
}
```

### `POST me/payment-methods`

إضافة بالـ token بتاع شركة الدفع، مش رقم الكارت

**الطلب**

```json
{
  "type": "card",
  "token": "1|abc..."
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 2,
    "type": "card",
    "brand": "visa",
    "last_four": "4242",
    "expiry_month": 12,
    "expiry_year": 2030,
    "is_default": false
  }
}
```

### `PUT me/payment-methods/{method}/default`

الأساسي

**الرد** `200`

```json
{
  "data": [
    {
      "id": 2,
      "type": "wallet",
      "brand": "vodafone_cash",
      "last_four": "4242",
      "expiry_month": null,
      "expiry_year": null,
      "is_default": true
    }
  ]
}
```

### `DELETE me/payment-methods/{method}`

حذف

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET me/caregivers`

المرافقين، والناس اللي أنا مرافقهم

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "my_role": "caregiver",
      "person": {
        "id": 1,
        "name": "Dr. Rolando O'Kon PhD",
        "phone": "+201000010096"
      },
      "status": "active",
      "can_book": true,
      "can_track": true,
      "can_edit_preferences": false,
      "can_view_trips": false,
      "can_view_contacts": true,
      "accepted_at": "2026-12-24T15:48:03.000000Z"
    }
  ]
}
```

### `POST me/caregivers`

دعوة مرافق برقم موبايله

**الطلب**

```json
{
  "phone": "+201000010097",
  "can_book": true,
  "can_view_contacts": true
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "my_role": "passenger",
    "person": {
      "id": 2,
      "name": "Eric Hudson",
      "phone": "+201000010097"
    },
    "status": "pending",
    "can_book": true,
    "can_track": true,
    "can_edit_preferences": false,
    "can_view_trips": false,
    "can_view_contacts": true,
    "accepted_at": null
  }
}
```

### `PATCH me/caregivers/{link}`

المرافق يوافق، أو الراكب يغيّر الصلاحيات

**الطلب**

```json
{
  "accept": true,
  "can_view_trips": true
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "my_role": "caregiver",
    "person": {
      "id": 1,
      "name": "Dr. Rolando O'Kon PhD",
      "phone": "+201000010096"
    },
    "status": "active",
    "can_book": true,
    "can_track": true,
    "can_edit_preferences": false,
    "can_view_trips": false,
    "can_view_contacts": true,
    "accepted_at": "2026-12-24T15:48:03.000000Z"
  }
}
```

### `DELETE me/caregivers/{link}`

إنهاء المرافقة

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET passengers/{passenger}/accessibility`

المرافق يشوف احتياجات الراكب

**الرد** `200`

```json
{
  "data": {
    "needs": [
      "ramp"
    ],
    "notes": null,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0
  }
}
```

### `PUT passengers/{passenger}/accessibility`

المرافق يعدّلها

**الطلب**

```json
{
  "needs": [
    "ramp"
  ]
}
```

**الرد** `200`

```json
{
  "data": {
    "needs": [
      "visual"
    ],
    "notes": null,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0
  }
}
```

### `GET passengers/{passenger}/contacts`

المرافق يشوف جهات الاتصال

**الرد** `200`

```json
{
  "data": []
}
```

## رحلات الراكب

### `POST trips/estimate`

السعر لكل نوع قبل الحجز

**الطلب**

```json
{
  "pickup": {
    "latitude": 30.0561,
    "longitude": 31.33
  },
  "dropoff": {
    "latitude": 30.0276,
    "longitude": 31.2101
  }
}
```

**الرد** `200`

```json
{
  "data": {
    "km": 15.56,
    "minutes": 34,
    "options": [
      {
        "vehicle_type": "standard",
        "name": "Standard Ride",
        "description": "Standard transportation",
        "is_accessible": false,
        "fare": 85
      }
    ]
  }
}
```

### `POST trips`

حجز رحلة دلوقتي أو في ميعاد (`scheduled_at`)

**الطلب**

```json
{
  "scheduled_at": "2026-12-25T15:48:03+00:00",
  "pickup": {
    "name": "Nasr City",
    "address": "12 El Nasr Street",
    "latitude": 30.0561,
    "longitude": 31.33
  },
  "dropoff": {
    "name": "Cairo University",
    "address": "Main gate, Giza",
    "latitude": 30.0276,
    "longitude": 31.2101
  },
  "vehicle_type": "accessible_van",
  "payment_type": "cash"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "scheduled",
    "scheduled_at": "2026-12-25T15:48:03.000000Z",
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [],
    "instructions": null,
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": null,
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "passenger": {
      "id": 1,
      "name": "Adele Fay",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": null,
    "vehicle": null,
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:03.000000Z",
    "accepted_at": null,
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `GET trips`

رحلاتي. الفلتر: `upcoming` أو `completed` أو `cancelled`

مثال: `?filter=completed`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "MAK-2026-000001",
      "status": "completed",
      "scheduled_at": null,
      "vehicle_type": "accessible_van",
      "pickup": {
        "name": "Nasr City",
        "address": "12 El Nasr Street",
        "latitude": 30.0561,
        "longitude": 31.33
      },
      "dropoff": {
        "name": "Cairo University",
        "address": "Main gate, Giza",
        "latitude": 30.0276,
        "longitude": 31.2101
      },
      "needs": [
        {
          "key": "wheelchair_user",
          "category": "need",
          "name": "Wheelchair User",
          "driver_tip": []
        }
      ],
      "instructions": "I am at the gate",
      "with_companion": false,
      "with_caregiver": false,
      "estimated_km": 15.56,
      "estimated_minutes": 34,
      "estimated_fare": 129,
      "eta_at": "2026-12-24T16:22:01.000000Z",
      "payment_type": "cash",
      "payment_status": "paid",
      "total_fare": 129,
      "tip": 0,
      "passenger": {
        "id": 1,
        "name": "Kyle Bashirian",
        "rating": "4.00",
        "avatar_url": null
      },
      "booked_by": null,
      "driver": {
        "id": 1,
        "name": "Burdette Robel",
        "avatar_url": null,
        "phone": null,
        "rating": "5.00",
        "trips_count": 1,
        "languages": [
          "arabic"
        ],
        "location": null
      },
      "vehicle": {
        "make_model": "Toyota Hiace",
        "color": "White",
        "plate_number": "T 10046"
      },
      "checks": [
        "help_offered"
      ],
      "my_rating": 5,
      "is_no_show": false,
      "cancelled_by": null,
      "cancellation_reason": null,
      "created_at": "2026-12-24T15:48:01.000000Z",
      "accepted_at": "2026-12-24T15:48:01.000000Z",
      "arrived_at": "2026-12-24T15:48:01.000000Z",
      "started_at": "2026-12-24T15:48:01.000000Z",
      "completed_at": "2026-12-24T16:13:01.000000Z",
      "cancelled_at": null
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/trips?page=1",
    "last": "http://localhost:8000/api/v1/trips?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/trips",
    "per_page": 20,
    "to": 1,
    "total": 1
  }
}
```

### `GET trips/current`

الرحلة الشغالة دلوقتي

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "accepted",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": []
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.06,
        "longitude": 31.335,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `GET trips/{trip}`

تفاصيل الرحلة ومكان السائق. اطلبه كل 3 ثواني أثناء البحث والرحلة

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "accepted",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": []
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.058,
        "longitude": 31.332,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST trips/{trip}/cancel`

إلغاء

**الطلب**

```json
{
  "reason": "changed_plans"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "cancelled",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [],
    "instructions": null,
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:03.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "passenger": {
      "id": 1,
      "name": "Claude Jast",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Myron Gislason",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": null
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10086"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": "passenger",
    "cancellation_reason": "Change of plans",
    "created_at": "2026-12-24T15:48:02.000000Z",
    "accepted_at": "2026-12-24T15:48:03.000000Z",
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": "2026-12-24T15:48:03.000000Z"
  }
}
```

### `GET trips/{trip}/receipt`

الإيصال

**الرد** `200`

```json
{
  "data": {
    "trip_number": "MAK-2026-000001",
    "date": "2026-12-24T16:13:01.000000Z",
    "driver": "Burdette Robel",
    "pickup": "Nasr City",
    "dropoff": "Cairo University",
    "km": 15.56,
    "minutes": 25,
    "base_fare": 75,
    "distance_fare": 39,
    "time_fare": 0,
    "booking_fee": 15,
    "accessibility_fee": 0,
    "total_fare": 129,
    "tip": 0,
    "total_paid": 129,
    "currency": "EGP",
    "payment": {
      "type": "cash",
      "status": "paid",
      "brand": null,
      "last_four": null,
      "reference": null
    }
  }
}
```

### `POST trips/{trip}/pay`

دفع تاني لو الدفع فشل

**الطلب**

```json
{
  "payment_method_id": 1
}
```

**الرد** `200`

```json
{
  "data": {
    "trip_number": "MAK-2026-000002",
    "date": "2026-12-24T16:38:02.000000Z",
    "driver": "Melissa Kautzer",
    "pickup": "Nasr City",
    "dropoff": "Cairo University",
    "km": 15.56,
    "minutes": 25,
    "base_fare": 75,
    "distance_fare": 39,
    "time_fare": 0,
    "booking_fee": 15,
    "accessibility_fee": 0,
    "total_fare": 129,
    "tip": 0,
    "total_paid": 129,
    "currency": "EGP",
    "payment": {
      "type": "card",
      "status": "paid",
      "brand": "visa",
      "last_four": "4242",
      "reference": "test_kfmrlw66dxggwufv"
    }
  }
}
```

### `POST trips/{trip}/tip`

إكرامية

**الطلب**

```json
{
  "amount": 15,
  "payment_method_id": 1
}
```

**الرد** `200`

```json
{
  "data": {
    "trip_number": "MAK-2026-000001",
    "date": "2026-12-24T16:13:02.000000Z",
    "driver": "Melissa Kautzer",
    "pickup": "Nasr City",
    "dropoff": "Cairo University",
    "km": 15.56,
    "minutes": 25,
    "base_fare": 75,
    "distance_fare": 39,
    "time_fare": 0,
    "booking_fee": 15,
    "accessibility_fee": 0,
    "total_fare": 129,
    "tip": 15,
    "total_paid": 144,
    "currency": "EGP",
    "payment": {
      "type": "card",
      "status": "paid",
      "brand": "visa",
      "last_four": "4242",
      "reference": "test_e2nvlii49njyifjr"
    }
  }
}
```

### `POST trips/{trip}/rating`

التقييم، للراكب والسائق

**الطلب**

```json
{
  "stars": 5,
  "comment": "Very kind",
  "tags": [
    "helpful"
  ]
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "trip_id": 1,
    "stars": 5,
    "comment": "Very kind",
    "tags": [
      {
        "key": "helpful",
        "name": "Helpful Assistance"
      }
    ],
    "from": "Kyle",
    "reply": null,
    "replied_at": null,
    "created_at": "2026-12-24T16:13:01.000000Z"
  }
}
```

### `POST trips/{trip}/shares`

مشاركة رابط المتابعة

**الطلب**

```json
{
  "contact_ids": [
    1
  ],
  "minutes": 60
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "url": "http://localhost:8000/api/v1/shared/abc...",
    "expires_at": "2026-12-24T16:48:03.000000Z",
    "sent_to": [
      "Sara"
    ]
  }
}
```

### `DELETE trips/{trip}/shares/{share}`

إيقاف المشاركة

**الرد** `200`

```json
{
  "message": "Sharing stopped."
}
```

### `GET shared/{token}`

اللي بيفتح الرابط بيشوف ده، من غير حساب

**الرد** `200`

```json
{
  "data": {
    "status": "accepted",
    "ended": false,
    "shared_by": "Mr.",
    "driver": "Lauretta",
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10102"
    },
    "dropoff": {
      "name": "Cairo University",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "location": {
      "latitude": 30.06,
      "longitude": 31.335,
      "at": "2026-12-24T15:48:03.000000Z"
    },
    "eta_at": "2026-12-24T15:50:03.000000Z"
  }
}
```

### `GET trips/{trip}/messages`

رسائل الرحلة. `after` بيجيب الجديد بس

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "text",
      "body": "I am at the gate",
      "is_mine": false,
      "sender": "Mr.",
      "attachments": [],
      "read_at": "2026-12-24T15:48:03.000000Z",
      "created_at": "2026-12-24T15:48:03.000000Z"
    }
  ]
}
```

### `POST trips/{trip}/messages`

رسالة أو ملف أو تسجيل صوت

**الطلب**

```json
{
  "body": "I am at the gate"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "text",
    "body": "I am at the gate",
    "is_mine": true,
    "sender": "Mr.",
    "attachments": [],
    "read_at": null,
    "created_at": "2026-12-24T15:48:03.000000Z"
  }
}
```

## الإشعارات

### `GET notifications`

الإشعارات وعدد غير المقروء

**الرد** `200`

```json
{
  "data": [
    {
      "id": "0b6a2c34-cb96-41ea-a747-d22cb1d24439",
      "category": "account",
      "title": "A document needs to be uploaded again",
      "body": "The photo is blurry",
      "trip_id": null,
      "ticket_id": null,
      "read_at": null,
      "created_at": "2026-12-24T15:48:00.000000Z"
    }
  ],
  "meta": {
    "unread": 1,
    "current_page": 1,
    "last_page": 1
  }
}
```

### `POST notifications/{id}/read`

قراءة إشعار

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `POST notifications/read`

قراءة الكل

**الرد** `200`

```json
{
  "message": "Done."
}
```

## الأمان والدعم

### `POST sos`

SOS: بيبلّغ جهات الاتصال وفريق الأمان. **مابيتصلش بالشرطة ولا الإسعاف**

**الطلب**

```json
{
  "latitude": 30.05,
  "longitude": 31.33
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "number": "SOS-2026-0001",
    "status": "open",
    "trip_id": 1,
    "latitude": 30.05,
    "longitude": 31.33,
    "address": null,
    "contacts": [
      {
        "name": "Sara",
        "phone": "+201066666666",
        "notified_at": "2026-12-24T15:48:01.000000Z"
      }
    ],
    "emergency_numbers": {
      "ambulance": "123",
      "police": "122"
    },
    "answered_at": null,
    "safe_at": null,
    "resolved_at": null,
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET sos/{alert}`

حالة البلاغ

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "SOS-2026-0001",
    "status": "resolved",
    "trip_id": 1,
    "latitude": 30.06,
    "longitude": 31.33,
    "address": null,
    "contacts": [
      {
        "name": "Sara",
        "phone": "+201066666666",
        "notified_at": "2026-12-24T15:48:01.000000Z"
      }
    ],
    "emergency_numbers": {
      "ambulance": "123",
      "police": "122"
    },
    "answered_at": "2026-12-24T15:48:01.000000Z",
    "safe_at": "2026-12-24T15:48:01.000000Z",
    "resolved_at": "2026-12-24T15:48:01.000000Z",
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `POST sos/{alert}/safe`

أنا بخير

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "SOS-2026-0001",
    "status": "in_contact",
    "trip_id": 1,
    "latitude": 30.06,
    "longitude": 31.33,
    "address": null,
    "contacts": [
      {
        "name": "Sara",
        "phone": "+201066666666",
        "notified_at": "2026-12-24T15:48:01.000000Z"
      }
    ],
    "emergency_numbers": {
      "ambulance": "123",
      "police": "122"
    },
    "answered_at": "2026-12-24T15:48:01.000000Z",
    "safe_at": "2026-12-24T15:48:01.000000Z",
    "resolved_at": null,
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET tickets`

بلاغاتي وأسئلتي

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "RPT-2026-00001",
      "kind": "trip_issue",
      "category": "driver",
      "trip_id": 1,
      "description": "He did not help me",
      "contact_method": "phone",
      "occurred_at": null,
      "location": null,
      "is_urgent": false,
      "has_injury": null,
      "details": null,
      "status": "in_review",
      "attachments": [
        {
          "id": 1,
          "name": "a.jpg",
          "mime_type": "image/jpeg",
          "size_bytes": 695,
          "url": "http://localhost:8000/api/v1/files/attachments/1"
        }
      ],
      "created_at": "2026-12-24T15:48:01.000000Z"
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/tickets?page=1",
    "last": "http://localhost:8000/api/v1/tickets?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/tickets",
    "per_page": 20,
    "to": 1,
    "total": 1
  }
}
```

### `POST tickets`

سؤال أو مشكلة أو حادث أو بلاغ

**الطلب**

```json
{
  "kind": "accident",
  "description": "A car hit us from behind",
  "has_injury": false,
  "details": {
    "other_plate": "XYZ 1",
    "police_called": true
  },
  "occurred_at": "2026-12-24T14:48:01+00:00",
  "location": "Salah Salem"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 3,
    "number": "RPT-2026-00003",
    "kind": "accident",
    "category": null,
    "trip_id": null,
    "description": "A car hit us from behind",
    "contact_method": "app",
    "occurred_at": "2026-12-24T14:48:01.000000Z",
    "location": "Salah Salem",
    "is_urgent": true,
    "has_injury": false,
    "details": {
      "other_plate": "XYZ 1",
      "police_called": true
    },
    "status": "received",
    "attachments": [],
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET tickets/{ticket}`

التفاصيل

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "RPT-2026-00001",
    "kind": "trip_issue",
    "category": "driver",
    "trip_id": 1,
    "description": "He did not help me",
    "contact_method": "phone",
    "occurred_at": null,
    "location": null,
    "is_urgent": false,
    "has_injury": null,
    "details": null,
    "status": "answered",
    "attachments": [
      {
        "id": 1,
        "name": "a.jpg",
        "mime_type": "image/jpeg",
        "size_bytes": 695,
        "url": "http://localhost:8000/api/v1/files/attachments/1"
      }
    ],
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET tickets/{ticket}/messages`

الردود

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "text",
      "body": "We are sorry. We will call you today.",
      "is_mine": false,
      "sender": "Support",
      "attachments": [],
      "read_at": "2026-12-24T15:48:01.000000Z",
      "created_at": "2026-12-24T15:48:01.000000Z"
    }
  ]
}
```

### `POST tickets/{ticket}/messages`

رد جديد

**الطلب**

```json
{
  "body": "We are sorry. We will call you today."
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "text",
    "body": "We are sorry. We will call you today.",
    "is_mine": true,
    "sender": "Support",
    "attachments": [],
    "read_at": null,
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET files/attachments/{attachment}`

تنزيل ملف مرفق

**الرد** `200`

ملف للتنزيل.

## ملف السائق

### `POST driver`

إنشاء ملف سائق

**الطلب**

```json
{
  "national_id": "29805120101234",
  "bio": "Two years with accessible vans",
  "languages": [
    "arabic"
  ]
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "draft",
    "status_reason": null,
    "missing_documents": [
      "national_id"
    ],
    "has_national_id": true,
    "bio": "Two years with accessible vans",
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": null,
    "training_expires_on": null,
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": null
  }
}
```

### `GET driver`

ملف السائق والمستندات الناقصة

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "approved",
    "status_reason": null,
    "missing_documents": [
      "insurance"
    ],
    "has_national_id": true,
    "bio": null,
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": null,
    "training_expires_on": null,
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "White",
      "plate_number": "T 10017",
      "passenger_seats": 4,
      "status": "approved",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 0,
        "accepts_manual": false,
        "accepts_folding": false,
        "accepts_electric": false,
        "entry": null,
        "ramp_width_cm": null,
        "ramp_max_weight_kg": null
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "approved",
          "approved_until": "2027-12-24 00:00:00"
        }
      ],
      "photos": []
    }
  }
}
```

### `PATCH driver`

تعديل

**الطلب**

```json
{
  "bio": "Three years"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "draft",
    "status_reason": null,
    "missing_documents": [
      "national_id"
    ],
    "has_national_id": true,
    "bio": "Three years",
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": null,
    "training_expires_on": null,
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": null
  }
}
```

### `POST driver/submit`

إرسال الطلب للمراجعة

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "pending",
    "status_reason": null,
    "missing_documents": [],
    "has_national_id": true,
    "bio": "Three years",
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": null,
    "training_expires_on": null,
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "White",
      "plate_number": "ABC 1234",
      "passenger_seats": 4,
      "status": "pending",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 1,
        "accepts_manual": false,
        "accepts_folding": true,
        "accepts_electric": false,
        "entry": "rear",
        "ramp_width_cm": 80,
        "ramp_max_weight_kg": 250
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "pending",
          "approved_until": null
        }
      ],
      "photos": [
        {
          "id": 1,
          "position": "front",
          "status": "pending",
          "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
        }
      ]
    }
  }
}
```

### `POST driver/training/finish`

إنهاء التدريب

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "approved",
    "status_reason": null,
    "missing_documents": [],
    "has_national_id": true,
    "bio": "Three years",
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": "2026-12-24T15:48:00.000000Z",
    "training_expires_on": "2027-12-24",
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "White",
      "plate_number": "ABC 1234",
      "passenger_seats": 4,
      "status": "approved",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 1,
        "accepts_manual": false,
        "accepts_folding": true,
        "accepts_electric": false,
        "entry": "rear",
        "ramp_width_cm": 80,
        "ramp_max_weight_kg": 250
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "approved",
          "approved_until": "2027-12-24"
        }
      ],
      "photos": [
        {
          "id": 1,
          "position": "front",
          "status": "approved",
          "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
        }
      ]
    }
  }
}
```

### `GET driver/settings`

إعدادات السائق

**الرد** `200`

```json
{
  "data": {
    "max_pickup_km": 5,
    "short_trips": true,
    "long_trips": true,
    "booked_trips": true,
    "airport_trips": true,
    "auto_accept": false,
    "next_trip_early": true,
    "head_home": false,
    "accepts_cash": true,
    "accepts_card": true,
    "accepts_wallet": true,
    "payout_frequency": "weekly",
    "weekly_report_email": true,
    "show_fee_on_trips": true,
    "daily_goal": null,
    "remind_to_rest": true,
    "offline_when_hours_end": false,
    "remind_service": true,
    "remind_documents": true,
    "map_app": "maak",
    "route_type": "fastest",
    "avoid_tolls": false,
    "avoid_highways": false,
    "reroute_in_traffic": true,
    "voice_directions": true,
    "read_requests_aloud": false,
    "speed_alert": true,
    "keep_screen_on": true,
    "dark_map_at_night": true,
    "clock_24h": false,
    "sound": true,
    "vibration": true,
    "ring_until_answer": true,
    "request_volume": "loud",
    "show_photo": true,
    "show_reviews": true,
    "show_phone": false
  }
}
```

### `PATCH driver/settings`

تعديلها

**الطلب**

```json
{
  "max_pickup_km": 8,
  "auto_accept": false,
  "daily_goal": 600,
  "map_app": "phone"
}
```

**الرد** `200`

```json
{
  "data": {
    "max_pickup_km": 8,
    "short_trips": true,
    "long_trips": true,
    "booked_trips": true,
    "airport_trips": true,
    "auto_accept": false,
    "next_trip_early": true,
    "head_home": false,
    "accepts_cash": true,
    "accepts_card": true,
    "accepts_wallet": true,
    "payout_frequency": "weekly",
    "weekly_report_email": true,
    "show_fee_on_trips": true,
    "daily_goal": "600.00",
    "remind_to_rest": true,
    "offline_when_hours_end": false,
    "remind_service": true,
    "remind_documents": true,
    "map_app": "phone",
    "route_type": "fastest",
    "avoid_tolls": false,
    "avoid_highways": false,
    "reroute_in_traffic": true,
    "voice_directions": true,
    "read_requests_aloud": false,
    "speed_alert": true,
    "keep_screen_on": true,
    "dark_map_at_night": true,
    "clock_24h": false,
    "sound": true,
    "vibration": true,
    "ring_until_answer": true,
    "request_volume": "loud",
    "show_photo": true,
    "show_reviews": true,
    "show_phone": false
  }
}
```

### `GET driver/hours`

مواعيد الشغل

**الرد** `200`

```json
{
  "data": [
    {
      "weekday": 0,
      "is_working": true,
      "starts_at": "06:00",
      "ends_at": "14:00"
    }
  ]
}
```

### `PUT driver/hours`

تعديلها

**الطلب**

```json
{
  "days": [
    {
      "weekday": 0,
      "is_working": true,
      "starts_at": "06:00",
      "ends_at": "14:00"
    }
  ]
}
```

**الرد** `200`

```json
{
  "data": [
    {
      "weekday": 0,
      "is_working": true,
      "starts_at": "06:00",
      "ends_at": "14:00"
    }
  ]
}
```

### `PUT driver/areas`

المناطق المفضلة

**الطلب**

```json
{
  "area_ids": [
    1
  ]
}
```

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "name": "Nasr City",
      "city": "Cairo",
      "latitude": 30.0561,
      "longitude": 31.33,
      "radius_km": 3,
      "demand": "low",
      "demand_updated_at": null
    }
  ]
}
```

### `GET driver/demand`

المناطق الزحمة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "name": "Nasr City",
      "city": "Cairo",
      "latitude": 30.0561,
      "longitude": 31.33,
      "radius_km": 3,
      "demand": "low",
      "demand_updated_at": null
    }
  ]
}
```

### `GET driver/vehicles`

العربيات

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "White",
      "plate_number": "T 10019",
      "passenger_seats": 4,
      "status": "approved",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 0,
        "accepts_manual": false,
        "accepts_folding": false,
        "accepts_electric": false,
        "entry": null,
        "ramp_width_cm": null,
        "ramp_max_weight_kg": null
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "approved",
          "approved_until": "2027-12-24 00:00:00"
        }
      ],
      "photos": []
    }
  ]
}
```

### `POST driver/vehicles`

إضافة عربية

**الطلب**

```json
{
  "type": "accessible_van",
  "make_model": "Toyota Hiace",
  "model_year": 2024,
  "color": "White",
  "plate_number": "ABC 1234",
  "wheelchair_places": 1,
  "accepts_folding_wheelchair": true,
  "wheelchair_entry": "rear",
  "ramp_width_cm": 80,
  "ramp_max_weight_kg": 250,
  "features": [
    "ramp"
  ]
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "accessible_van",
    "make_model": "Toyota Hiace",
    "model_year": 2024,
    "color": "White",
    "plate_number": "ABC 1234",
    "passenger_seats": 4,
    "status": "pending",
    "is_active": true,
    "odometer_km": null,
    "wheelchair": {
      "places": 1,
      "accepts_manual": false,
      "accepts_folding": true,
      "accepts_electric": false,
      "entry": "rear",
      "ramp_width_cm": 80,
      "ramp_max_weight_kg": 250
    },
    "features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp",
        "is_enabled": true,
        "status": "pending",
        "approved_until": null
      }
    ],
    "photos": []
  }
}
```

### `PATCH driver/vehicles/{vehicle}`

تعديل. اللوحة والتجهيزات بترجع للمراجعة

**الطلب**

```json
{
  "plate_number": "XYZ 999"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "accessible_van",
    "make_model": "Toyota Hiace",
    "model_year": 2024,
    "color": "Silver",
    "plate_number": "XYZ 999",
    "passenger_seats": 4,
    "status": "pending",
    "is_active": true,
    "odometer_km": null,
    "wheelchair": {
      "places": 1,
      "accepts_manual": false,
      "accepts_folding": true,
      "accepts_electric": false,
      "entry": "rear",
      "ramp_width_cm": 80,
      "ramp_max_weight_kg": 250
    },
    "features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp",
        "is_enabled": true,
        "status": "approved",
        "approved_until": "2027-12-24"
      }
    ],
    "photos": [
      {
        "id": 1,
        "position": "front",
        "status": "approved",
        "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
      }
    ]
  }
}
```

### `PUT driver/vehicles/{vehicle}/active`

العربية المستخدمة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "White",
      "plate_number": "T 10019",
      "passenger_seats": 4,
      "status": "approved",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 0,
        "accepts_manual": false,
        "accepts_folding": false,
        "accepts_electric": false,
        "entry": null,
        "ramp_width_cm": null,
        "ramp_max_weight_kg": null
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "approved",
          "approved_until": "2027-12-24 00:00:00"
        }
      ],
      "photos": []
    }
  ]
}
```

### `PATCH driver/vehicles/{vehicle}/features/{feature}`

قفل أو فتح تجهيز، زي المنحدر

**الطلب**

```json
{
  "is_enabled": false
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "accessible_van",
    "make_model": "Toyota Hiace",
    "model_year": 2024,
    "color": "White",
    "plate_number": "T 10058",
    "passenger_seats": 4,
    "status": "approved",
    "is_active": true,
    "odometer_km": null,
    "wheelchair": {
      "places": 0,
      "accepts_manual": false,
      "accepts_folding": false,
      "accepts_electric": false,
      "entry": null,
      "ramp_width_cm": null,
      "ramp_max_weight_kg": null
    },
    "features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp",
        "is_enabled": false,
        "status": "approved",
        "approved_until": "2027-12-24 00:00:00"
      }
    ],
    "photos": []
  }
}
```

### `POST driver/vehicles/{vehicle}/photos`

صورة للعربية

**الطلب**

```json
{
  "position": "front",
  "photo": "(file)"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "accessible_van",
    "make_model": "Toyota Hiace",
    "model_year": 2024,
    "color": "White",
    "plate_number": "ABC 1234",
    "passenger_seats": 4,
    "status": "pending",
    "is_active": true,
    "odometer_km": null,
    "wheelchair": {
      "places": 1,
      "accepts_manual": false,
      "accepts_folding": true,
      "accepts_electric": false,
      "entry": "rear",
      "ramp_width_cm": 80,
      "ramp_max_weight_kg": 250
    },
    "features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp",
        "is_enabled": true,
        "status": "pending",
        "approved_until": null
      }
    ],
    "photos": [
      {
        "id": 1,
        "position": "front",
        "status": "pending",
        "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
      }
    ]
  }
}
```

### `GET driver/vehicles/{vehicle}/services`

الصيانة

**الرد** `200`

```json
{
  "data": {
    "coming_up": [],
    "history": [
      {
        "id": 1,
        "kind": "oil_change",
        "note": null,
        "due_at_km": 49000,
        "due_on": null,
        "done_at_km": 48900,
        "done_on": "2026-12-24"
      }
    ]
  }
}
```

### `POST driver/vehicles/{vehicle}/services`

إضافة صيانة

**الطلب**

```json
{
  "kind": "oil_change",
  "due_at_km": 49000
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "kind": "oil_change",
    "note": null,
    "due_at_km": 49000,
    "due_on": null,
    "done_at_km": null,
    "done_on": null
  }
}
```

### `PATCH driver/vehicles/{vehicle}/services/{service}`

تعديل

**الطلب**

```json
{
  "done_on": "2026-12-24",
  "done_at_km": 48900
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "kind": "oil_change",
    "note": null,
    "due_at_km": 49000,
    "due_on": null,
    "done_at_km": 48900,
    "done_on": "2026-12-24"
  }
}
```

### `DELETE driver/vehicles/{vehicle}/services/{service}`

حذف

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET driver/documents`

المستندات

**الرد** `200`

```json
{
  "data": [
    {
      "id": 7,
      "type": "insurance",
      "vehicle_id": 1,
      "status": "pending",
      "rejection_reason": null,
      "issued_on": null,
      "expires_on": "2027-12-24",
      "front_url": "http://localhost:8000/api/v1/files/documents/7/front",
      "back_url": null,
      "uploaded_at": "2026-12-24T15:48:00.000000Z"
    }
  ]
}
```

### `POST driver/documents`

رفع مستند

**الطلب**

```json
{
  "type": "vehicle_registration",
  "vehicle_id": 1,
  "expires_on": "2027-12-24",
  "front": "(file)"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 5,
    "type": "vehicle_registration",
    "vehicle_id": 1,
    "status": "pending",
    "rejection_reason": null,
    "issued_on": null,
    "expires_on": "2027-12-24",
    "front_url": "http://localhost:8000/api/v1/files/documents/5/front",
    "back_url": null,
    "uploaded_at": "2026-12-24T15:48:00.000000Z"
  }
}
```

### `GET files/documents/{document}/{side}`

تنزيل مستند

**الرد** `200`

ملف للتنزيل.

### `GET files/vehicle-photos/{photo}`

تنزيل صورة عربية

**الرد** `200`

ملف للتنزيل.

## شغل السائق

### `PUT driver/online`

أونلاين أو أوفلاين

**الطلب**

```json
{
  "online": true,
  "latitude": 30.05,
  "longitude": 31.33
}
```

**الرد** `200`

```json
{
  "data": {
    "is_online": true
  }
}
```

### `POST driver/location`

المكان. ابعته كل 4 ثواني، والرد فيه الطلب الجديد لو موجود

**الطلب**

```json
{
  "latitude": 30.058,
  "longitude": 31.332,
  "speed_kmh": 30,
  "eta_minutes": 2
}
```

**الرد** `200`

```json
{
  "data": {
    "is_online": true,
    "trip_id": 1,
    "offer": null
  }
}
```

### `GET driver/offer`

الطلب الحالي

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "status": "pending",
    "expires_at": "2026-12-24T15:48:13.000000Z",
    "seconds_left": 12,
    "match_percent": 100,
    "pickup_km": 0.84,
    "pickup_minutes": 2,
    "trip": {
      "id": 1,
      "pickup": {
        "name": "Nasr City",
        "address": "12 El Nasr Street",
        "latitude": 30.0561,
        "longitude": 31.33
      },
      "dropoff": {
        "name": "Cairo University",
        "address": "Main gate, Giza"
      },
      "km": 15.56,
      "minutes": 34,
      "fare": 129,
      "your_earnings": 109.65,
      "payment_type": "cash",
      "passenger": {
        "first_name": "Kyle",
        "rating": null
      },
      "needs": [
        {
          "key": "wheelchair_user",
          "name": "Wheelchair User",
          "driver_tip": "Ask, then help"
        }
      ],
      "with_companion": false,
      "with_caregiver": false
    }
  }
}
```

### `POST driver/offers/{offer}/accept`

قبول

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "accepted",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.06,
        "longitude": 31.335,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/offers/{offer}/decline`

رفض

**الطلب**

```json
{
  "reason": "too_far"
}
```

**الرد** `200`

```json
{
  "message": "Request declined."
}
```

### `GET driver/trips`

رحلات السائق. الفلتر: `completed` أو `cancelled` أو `booked`

مثال: `?filter=completed`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "MAK-2026-000001",
      "status": "completed",
      "scheduled_at": null,
      "vehicle_type": "accessible_van",
      "pickup": {
        "name": "Nasr City",
        "address": "12 El Nasr Street",
        "latitude": 30.0561,
        "longitude": 31.33
      },
      "dropoff": {
        "name": "Cairo University",
        "address": "Main gate, Giza",
        "latitude": 30.0276,
        "longitude": 31.2101
      },
      "needs": [
        {
          "key": "wheelchair_user",
          "category": "need",
          "name": "Wheelchair User",
          "driver_tip": "Ask, then help"
        }
      ],
      "instructions": "I am at the gate",
      "with_companion": false,
      "with_caregiver": false,
      "estimated_km": 15.56,
      "estimated_minutes": 34,
      "estimated_fare": 129,
      "eta_at": "2026-12-24T16:22:01.000000Z",
      "payment_type": "cash",
      "payment_status": "paid",
      "total_fare": 129,
      "tip": 0,
      "service_fee": 19.35,
      "driver_earnings": 109.65,
      "passenger": {
        "id": 1,
        "name": "Kyle Bashirian",
        "rating": "4.00",
        "avatar_url": null
      },
      "booked_by": null,
      "driver": {
        "id": 1,
        "name": "Burdette Robel",
        "avatar_url": null,
        "phone": null,
        "rating": "5.00",
        "trips_count": 1,
        "languages": [
          "arabic"
        ],
        "location": null
      },
      "vehicle": {
        "make_model": "Toyota Hiace",
        "color": "White",
        "plate_number": "T 10046"
      },
      "checks": [
        "help_offered"
      ],
      "my_rating": 4,
      "is_no_show": false,
      "cancelled_by": null,
      "cancellation_reason": null,
      "created_at": "2026-12-24T15:48:01.000000Z",
      "accepted_at": "2026-12-24T15:48:01.000000Z",
      "arrived_at": "2026-12-24T15:48:01.000000Z",
      "started_at": "2026-12-24T15:48:01.000000Z",
      "completed_at": "2026-12-24T16:13:01.000000Z",
      "cancelled_at": null
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/driver/trips?page=1",
    "last": "http://localhost:8000/api/v1/driver/trips?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/driver/trips",
    "per_page": 20,
    "to": 1,
    "total": 1
  }
}
```

### `GET driver/trips/current`

الرحلة الحالية

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "accepted",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.06,
        "longitude": 31.335,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/arrive`

1) وصلت

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "arrived",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.058,
        "longitude": 31.332,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": "2026-12-24T15:48:01.000000Z",
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/board`

2) بدأ الركوب

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "boarding",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.058,
        "longitude": 31.332,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": "2026-12-24T15:48:01.000000Z",
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/checks`

3) خطوات الأمان. لازم `help_offered` و`seat_belt`

**الطلب**

```json
{
  "step": "wheelchair_secured"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "boarding",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [],
    "instructions": null,
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T15:50:02.000000Z",
    "payment_type": "card",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Enrico Emmerich",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Melissa Kautzer",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.06,
        "longitude": 31.335,
        "at": "2026-12-24T15:48:02.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10052"
    },
    "checks": [
      "help_offered"
    ],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:02.000000Z",
    "accepted_at": "2026-12-24T15:48:02.000000Z",
    "arrived_at": "2026-12-24T15:48:02.000000Z",
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/start`

4) بداية الرحلة

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "in_progress",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T16:22:01.000000Z",
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": {
        "latitude": 30.058,
        "longitude": 31.332,
        "at": "2026-12-24T15:48:01.000000Z"
      }
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [
      "help_offered"
    ],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": "2026-12-24T15:48:01.000000Z",
    "started_at": "2026-12-24T15:48:01.000000Z",
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/complete`

5) نهاية الرحلة والحساب

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "completed",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T16:22:01.000000Z",
    "payment_type": "cash",
    "payment_status": "pending",
    "total_fare": 129,
    "tip": 0,
    "service_fee": 19.35,
    "driver_earnings": 109.65,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 1,
      "languages": [
        "arabic"
      ],
      "location": null
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [
      "help_offered"
    ],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": "2026-12-24T15:48:01.000000Z",
    "started_at": "2026-12-24T15:48:01.000000Z",
    "completed_at": "2026-12-24T16:13:01.000000Z",
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/cash-received`

6) استلمت الكاش

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "completed",
    "scheduled_at": null,
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [
      {
        "key": "wheelchair_user",
        "category": "need",
        "name": "Wheelchair User",
        "driver_tip": "Ask, then help"
      }
    ],
    "instructions": "I am at the gate",
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": "2026-12-24T16:22:01.000000Z",
    "payment_type": "cash",
    "payment_status": "paid",
    "total_fare": 129,
    "tip": 0,
    "service_fee": 19.35,
    "driver_earnings": 109.65,
    "passenger": {
      "id": 1,
      "name": "Kyle Bashirian",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Burdette Robel",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 1,
      "languages": [
        "arabic"
      ],
      "location": null
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10046"
    },
    "checks": [
      "help_offered"
    ],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:01.000000Z",
    "accepted_at": "2026-12-24T15:48:01.000000Z",
    "arrived_at": "2026-12-24T15:48:01.000000Z",
    "started_at": "2026-12-24T15:48:01.000000Z",
    "completed_at": "2026-12-24T16:13:01.000000Z",
    "cancelled_at": null
  }
}
```

### `POST driver/trips/{trip}/cancel`

إلغاء. السبب `no_show` بعد وقت الانتظار

**الطلب**

```json
{
  "reason": "ramp",
  "note": "Stuck"
}
```

**الرد** `200`

```json
{
  "message": "The trip was cancelled."
}
```

### `GET driver/booked`

رحلات محجوزة متاحة

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "MAK-2026-000001",
      "scheduled_at": "2026-12-25T15:48:03.000000Z",
      "pickup": {
        "name": "Nasr City",
        "latitude": 30.0561,
        "longitude": 31.33
      },
      "dropoff": {
        "name": "Cairo University"
      },
      "km": 15.56,
      "minutes": 34,
      "fare": 129,
      "payment_type": "cash",
      "needs": []
    }
  ]
}
```

### `POST driver/booked/{trip}/claim`

أخد رحلة محجوزة

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "MAK-2026-000001",
    "status": "scheduled",
    "scheduled_at": "2026-12-25T15:48:03.000000Z",
    "vehicle_type": "accessible_van",
    "pickup": {
      "name": "Nasr City",
      "address": "12 El Nasr Street",
      "latitude": 30.0561,
      "longitude": 31.33
    },
    "dropoff": {
      "name": "Cairo University",
      "address": "Main gate, Giza",
      "latitude": 30.0276,
      "longitude": 31.2101
    },
    "needs": [],
    "instructions": null,
    "with_companion": false,
    "with_caregiver": false,
    "estimated_km": 15.56,
    "estimated_minutes": 34,
    "estimated_fare": 129,
    "eta_at": null,
    "payment_type": "cash",
    "payment_status": null,
    "total_fare": null,
    "tip": 0,
    "service_fee": null,
    "driver_earnings": null,
    "passenger": {
      "id": 1,
      "name": "Adele Fay",
      "rating": null,
      "avatar_url": null
    },
    "booked_by": null,
    "driver": {
      "id": 1,
      "name": "Florida Mann",
      "avatar_url": null,
      "phone": null,
      "rating": null,
      "trips_count": 0,
      "languages": [
        "arabic"
      ],
      "location": null
    },
    "vehicle": {
      "make_model": "Toyota Hiace",
      "color": "White",
      "plate_number": "T 10089"
    },
    "checks": [],
    "my_rating": null,
    "is_no_show": false,
    "cancelled_by": null,
    "cancellation_reason": null,
    "created_at": "2026-12-24T15:48:03.000000Z",
    "accepted_at": null,
    "arrived_at": null,
    "started_at": null,
    "completed_at": null,
    "cancelled_at": null
  }
}
```

### `POST driver/booked/{trip}/release`

إرجاعها

**الرد** `200`

```json
{
  "message": "You gave this trip back."
}
```

### `PUT driver/booked/{trip}/reminder`

تذكير

**الطلب**

```json
{
  "minutes_before": 60
}
```

**الرد** `200`

```json
{
  "data": {
    "driver_reminder_at": "2026-12-25T14:48:03.000000Z"
  }
}
```

## فلوس السائق

### `GET driver/earnings`

الأرباح. `period`: `day` أو `week` أو `month`

مثال: `?period=day`

**الرد** `200`

```json
{
  "data": {
    "period": "day",
    "from": "2026-12-30",
    "to": "2026-12-30",
    "earnings": 136,
    "fares": 160,
    "service_fees": 24,
    "tips": 0,
    "trips": 2,
    "online_hours": 1,
    "average_per_trip": 68,
    "daily_goal": null,
    "days": [
      {
        "date": "2026-12-30",
        "earnings": 136,
        "trips": 2
      }
    ]
  }
}
```

### `GET driver/wallet`

الرصيد والحركات

**الرد** `200`

```json
{
  "data": {
    "balance": 500,
    "currency": "EGP",
    "transactions": [
      {
        "id": 3,
        "type": "payout_returned",
        "amount": 300,
        "balance_after": 500,
        "note": null,
        "trip": null,
        "payout_number": "WDR-2026-000001",
        "created_at": "2026-12-24T15:48:00.000000Z"
      }
    ]
  },
  "meta": {
    "current_page": 1,
    "last_page": 1
  }
}
```

### `GET driver/payout-accounts`

حسابات التحويل

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "bank",
      "bank": "Bank Misr",
      "account_name": "Khaled Hassan",
      "last_four": "0002",
      "status": "approved",
      "is_main": true
    }
  ]
}
```

### `POST driver/payout-accounts`

إضافة حساب بنك أو محفظة

**الطلب**

```json
{
  "type": "bank",
  "bank_id": 1,
  "account_name": "Khaled Hassan",
  "account_number": "EG38 0019 0005 0000 0000 2631 8000 2"
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "type": "bank",
    "bank": "Bank Misr",
    "account_name": "Khaled Hassan",
    "last_four": "0002",
    "status": "pending",
    "is_main": true
  }
}
```

### `PUT driver/payout-accounts/{account}/main`

الأساسي

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "bank",
      "bank": "Bank Misr",
      "account_name": "Khaled Hassan",
      "last_four": "0002",
      "status": "approved",
      "is_main": true
    }
  ]
}
```

### `DELETE driver/payout-accounts/{account}`

حذف

**الرد** `200`

```json
{
  "message": "Done."
}
```

### `GET driver/payouts`

التحويلات

**الرد** `200`

```json
{
  "data": [
    {
      "id": 2,
      "number": "PAY-2026-000002",
      "kind": "automatic",
      "amount": 500,
      "status": "requested",
      "failure_reason": null,
      "account": {
        "id": 1,
        "type": "bank",
        "bank": "Bank Misr",
        "account_name": "Khaled Hassan",
        "last_four": "0002",
        "status": "approved",
        "is_main": true
      },
      "period_start": "2026-12-20",
      "period_end": "2026-12-26",
      "expected_on": "2026-12-29",
      "requested_at": "2026-12-27T01:15:00.000000Z",
      "processing_at": null,
      "received_at": null,
      "failed_at": null
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/driver/payouts?page=1",
    "last": "http://localhost:8000/api/v1/driver/payouts?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/driver/payouts",
    "per_page": 20,
    "to": 2,
    "total": 2
  }
}
```

### `POST driver/payouts`

سحب رصيد

**الطلب**

```json
{
  "amount": 300
}
```

**الرد** `201`

```json
{
  "data": {
    "id": 1,
    "number": "WDR-2026-000001",
    "kind": "withdrawal",
    "amount": 300,
    "status": "requested",
    "failure_reason": null,
    "account": {
      "id": 1,
      "type": "bank",
      "bank": "Bank Misr",
      "account_name": "Khaled Hassan",
      "last_four": "0002",
      "status": "approved",
      "is_main": true
    },
    "period_start": null,
    "period_end": null,
    "expected_on": "2026-12-28",
    "requested_at": "2026-12-24T15:48:00.000000Z",
    "processing_at": null,
    "received_at": null,
    "failed_at": null
  }
}
```

### `GET driver/ratings`

التقييمات

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "trip_id": 1,
      "stars": 2,
      "comment": "Late",
      "tags": [],
      "from": "Mariam",
      "reply": null,
      "replied_at": null,
      "created_at": "2026-12-30T10:00:00.000000Z"
    }
  ],
  "summary": {
    "average": null,
    "count": 0,
    "stars": {
      "5": 0,
      "4": 0,
      "3": 0,
      "2": 1,
      "1": 0
    }
  },
  "meta": {
    "current_page": 1,
    "last_page": 1
  }
}
```

### `POST driver/ratings/{rating}/reply`

الرد على تقييم

**الطلب**

```json
{
  "reply": "Sorry, the road was closed."
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "trip_id": 1,
    "stars": 2,
    "comment": "Late",
    "tags": [],
    "from": "Mariam",
    "reply": "Sorry, the road was closed.",
    "replied_at": "2026-12-30T10:00:00.000000Z",
    "created_at": "2026-12-30T10:00:00.000000Z"
  }
}
```

## الموظفين

### `GET staff/summary`

أرقام سريعة

**الرد** `200`

```json
{
  "data": {
    "open_sos": 1,
    "open_tickets": 0,
    "urgent_tickets": 0,
    "drivers_waiting": 0,
    "documents_waiting": 0,
    "payouts_waiting": 0,
    "drivers_online": 1,
    "trips_now": 1,
    "trips_searching": 0
  }
}
```

### `GET staff/drivers`

السائقين

مثال: `?status=pending`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "DRV-20001",
      "name": "Kaylee Nitzsche",
      "phone": "+201000010012",
      "status": "pending",
      "submitted_at": "2026-12-24T15:48:00.000000Z"
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "total": 1
  }
}
```

### `GET staff/drivers/{driver}`

ملف سائق كامل

**الرد** `200`

```json
{
  "data": {
    "driver": {
      "id": 1,
      "number": "DRV-20001",
      "status": "pending",
      "status_reason": null,
      "missing_documents": [],
      "has_national_id": true,
      "bio": "Three years",
      "languages": [
        "arabic"
      ],
      "areas": [],
      "is_online": false,
      "rating": null,
      "rating_count": 0,
      "trips_count": 0,
      "acceptance_rate": null,
      "training_completed_at": null,
      "training_expires_on": null,
      "joined_at": "2026-12-24T15:48:00.000000Z",
      "active_vehicle": {
        "id": 1,
        "type": "accessible_van",
        "make_model": "Toyota Hiace",
        "model_year": 2024,
        "color": "White",
        "plate_number": "ABC 1234",
        "passenger_seats": 4,
        "status": "pending",
        "is_active": true,
        "odometer_km": null,
        "wheelchair": {
          "places": 1,
          "accepts_manual": false,
          "accepts_folding": true,
          "accepts_electric": false,
          "entry": "rear",
          "ramp_width_cm": 80,
          "ramp_max_weight_kg": 250
        },
        "features": [
          {
            "key": "ramp",
            "name": "Wheelchair ramp",
            "is_enabled": true,
            "status": "pending",
            "approved_until": null
          }
        ],
        "photos": [
          {
            "id": 1,
            "position": "front",
            "status": "pending",
            "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
          }
        ]
      }
    },
    "person": {
      "id": 1,
      "name": "Kaylee Nitzsche",
      "phone": "+201000010012",
      "email": "glockman@example.com"
    },
    "national_id": "29805120101234",
    "vehicles": [
      {
        "id": 1,
        "type": "accessible_van",
        "make_model": "Toyota Hiace",
        "model_year": 2024,
        "color": "White",
        "plate_number": "ABC 1234",
        "passenger_seats": 4,
        "status": "pending",
        "is_active": true,
        "odometer_km": null,
        "wheelchair": {
          "places": 1,
          "accepts_manual": false,
          "accepts_folding": true,
          "accepts_electric": false,
          "entry": "rear",
          "ramp_width_cm": 80,
          "ramp_max_weight_kg": 250
        },
        "features": [
          {
            "key": "ramp",
            "name": "Wheelchair ramp",
            "is_enabled": true,
            "status": "pending",
            "approved_until": null
          }
        ],
        "photos": [
          {
            "id": 1,
            "position": "front",
            "status": "pending",
            "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
          }
        ]
      }
    ],
    "documents": [
      {
        "id": 7,
        "type": "insurance",
        "vehicle_id": 1,
        "status": "pending",
        "rejection_reason": null,
        "issued_on": null,
        "expires_on": "2027-12-24",
        "front_url": "http://localhost:8000/api/v1/files/documents/7/front",
        "back_url": null,
        "uploaded_at": "2026-12-24T15:48:00.000000Z"
      }
    ],
    "payout_accounts": []
  }
}
```

### `POST staff/drivers/{driver}/status`

اعتماد أو رفض أو إيقاف

**الطلب**

```json
{
  "status": "on_hold",
  "reason": "Safety check"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "DRV-20001",
    "status": "on_hold",
    "status_reason": "Safety check",
    "missing_documents": [],
    "has_national_id": true,
    "bio": "Three years",
    "languages": [
      "arabic"
    ],
    "areas": [],
    "is_online": false,
    "rating": null,
    "rating_count": 0,
    "trips_count": 0,
    "acceptance_rate": null,
    "training_completed_at": "2026-12-24T15:48:00.000000Z",
    "training_expires_on": "2027-12-24",
    "joined_at": "2026-12-24T15:48:00.000000Z",
    "active_vehicle": {
      "id": 1,
      "type": "accessible_van",
      "make_model": "Toyota Hiace",
      "model_year": 2024,
      "color": "Silver",
      "plate_number": "XYZ 999",
      "passenger_seats": 4,
      "status": "pending",
      "is_active": true,
      "odometer_km": null,
      "wheelchair": {
        "places": 1,
        "accepts_manual": false,
        "accepts_folding": true,
        "accepts_electric": false,
        "entry": "rear",
        "ramp_width_cm": 80,
        "ramp_max_weight_kg": 250
      },
      "features": [
        {
          "key": "ramp",
          "name": "Wheelchair ramp",
          "is_enabled": true,
          "status": "approved",
          "approved_until": "2027-12-24"
        }
      ],
      "photos": [
        {
          "id": 1,
          "position": "front",
          "status": "approved",
          "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
        }
      ]
    }
  }
}
```

### `GET staff/documents`

مستندات مستنية

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "type": "national_id",
      "vehicle_id": null,
      "status": "pending",
      "rejection_reason": null,
      "issued_on": null,
      "expires_on": "2027-12-24",
      "front_url": "http://localhost:8000/api/v1/files/documents/1/front",
      "back_url": null,
      "uploaded_at": "2026-12-24T15:48:00.000000Z",
      "driver": {
        "id": 1,
        "number": "DRV-20001",
        "name": "Kaylee Nitzsche"
      }
    }
  ],
  "meta": {
    "current_page": 1,
    "last_page": 1,
    "total": 7
  }
}
```

### `POST staff/documents/{document}/review`

مراجعة مستند

**الطلب**

```json
{
  "status": "rejected",
  "reason": "The photo is blurry"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "national_id",
    "vehicle_id": null,
    "status": "rejected",
    "rejection_reason": "The photo is blurry",
    "issued_on": null,
    "expires_on": "2027-12-24",
    "front_url": "http://localhost:8000/api/v1/files/documents/1/front",
    "back_url": null,
    "uploaded_at": "2026-12-24T15:48:00.000000Z"
  }
}
```

### `POST staff/vehicles/{vehicle}/review`

مراجعة عربية وتجهيزاتها

**الطلب**

```json
{
  "status": "approved",
  "features": [
    {
      "key": "ramp",
      "status": "approved",
      "approved_until": "2027-12-24"
    }
  ]
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "accessible_van",
    "make_model": "Toyota Hiace",
    "model_year": 2024,
    "color": "White",
    "plate_number": "ABC 1234",
    "passenger_seats": 4,
    "status": "approved",
    "is_active": true,
    "odometer_km": null,
    "wheelchair": {
      "places": 1,
      "accepts_manual": false,
      "accepts_folding": true,
      "accepts_electric": false,
      "entry": "rear",
      "ramp_width_cm": 80,
      "ramp_max_weight_kg": 250
    },
    "features": [
      {
        "key": "ramp",
        "name": "Wheelchair ramp",
        "is_enabled": true,
        "status": "approved",
        "approved_until": "2027-12-24"
      }
    ],
    "photos": [
      {
        "id": 1,
        "position": "front",
        "status": "approved",
        "url": "http://localhost:8000/api/v1/files/vehicle-photos/1"
      }
    ]
  }
}
```

### `POST staff/payout-accounts/{account}/review`

تأكيد حساب تحويل

**الطلب**

```json
{
  "status": "approved"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "type": "bank",
    "bank": "Bank Misr",
    "account_name": "Khaled Hassan",
    "last_four": "0002",
    "status": "approved",
    "is_main": true
  }
}
```

### `GET staff/sos`

بلاغات SOS

مثال: `?status=open`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "SOS-2026-0001",
      "status": "open",
      "trip_id": 1,
      "latitude": 30.06,
      "longitude": 31.33,
      "address": null,
      "contacts": [
        {
          "name": "Sara",
          "phone": "+201066666666",
          "notified_at": "2026-12-24T15:48:01.000000Z"
        }
      ],
      "emergency_numbers": {
        "ambulance": "123",
        "police": "122"
      },
      "user": {
        "id": 1,
        "name": "Ahmed Mohamed",
        "phone": "+201000010030"
      },
      "staff_note": null,
      "answered_at": null,
      "safe_at": null,
      "resolved_at": null,
      "created_at": "2026-12-24T15:48:01.000000Z"
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/staff/sos?page=1",
    "last": "http://localhost:8000/api/v1/staff/sos?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/staff/sos",
    "per_page": 20,
    "to": 1,
    "total": 1
  }
}
```

### `POST staff/sos/{alert}/status`

متابعتها

**الطلب**

```json
{
  "status": "resolved",
  "note": "She is home"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "SOS-2026-0001",
    "status": "resolved",
    "trip_id": 1,
    "latitude": 30.06,
    "longitude": 31.33,
    "address": null,
    "contacts": [
      {
        "name": "Sara",
        "phone": "+201066666666",
        "notified_at": "2026-12-24T15:48:01.000000Z"
      }
    ],
    "emergency_numbers": {
      "ambulance": "123",
      "police": "122"
    },
    "user": {
      "id": 1,
      "name": "Ahmed Mohamed",
      "phone": "+201000010030"
    },
    "staff_note": "She is home",
    "answered_at": "2026-12-24T15:48:01.000000Z",
    "safe_at": "2026-12-24T15:48:01.000000Z",
    "resolved_at": "2026-12-24T15:48:01.000000Z",
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET staff/tickets`

البلاغات

**الرد** `200`

```json
{
  "data": [
    {
      "id": 2,
      "number": "RPT-2026-00002",
      "kind": "passenger_concern",
      "category": "unwell",
      "trip_id": 1,
      "description": null,
      "contact_method": "app",
      "occurred_at": null,
      "location": null,
      "is_urgent": true,
      "has_injury": null,
      "details": null,
      "status": "received",
      "attachments": [],
      "user": {
        "id": 2,
        "name": "Clyde Howe",
        "phone": "+201000010036"
      },
      "about_user": {
        "id": 1,
        "name": "Myrtle Weber"
      },
      "assigned_to": null,
      "created_at": "2026-12-24T15:48:01.000000Z"
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/staff/tickets?page=1",
    "last": "http://localhost:8000/api/v1/staff/tickets?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/staff/tickets",
    "per_page": 20,
    "to": 3,
    "total": 3
  }
}
```

### `PATCH staff/tickets/{ticket}`

تعديل الحالة أو المسؤول

**الطلب**

```json
{
  "status": "in_review",
  "assigned_to": 4
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 1,
    "number": "RPT-2026-00001",
    "kind": "trip_issue",
    "category": "driver",
    "trip_id": 1,
    "description": "He did not help me",
    "contact_method": "phone",
    "occurred_at": null,
    "location": null,
    "is_urgent": false,
    "has_injury": null,
    "details": null,
    "status": "in_review",
    "attachments": [
      {
        "id": 1,
        "name": "a.jpg",
        "mime_type": "image/jpeg",
        "size_bytes": 695,
        "url": "http://localhost:8000/api/v1/files/attachments/1"
      }
    ],
    "user": {
      "id": 1,
      "name": "Myrtle Weber",
      "phone": "+201000010035"
    },
    "about_user": {
      "id": 2,
      "name": "Clyde Howe"
    },
    "assigned_to": 4,
    "created_at": "2026-12-24T15:48:01.000000Z"
  }
}
```

### `GET staff/payouts`

التحويلات

مثال: `?status=requested`

**الرد** `200`

```json
{
  "data": [
    {
      "id": 1,
      "number": "WDR-2026-000001",
      "kind": "withdrawal",
      "amount": 300,
      "status": "requested",
      "failure_reason": null,
      "account": {
        "id": 1,
        "type": "bank",
        "bank": "Bank Misr",
        "account_name": "Khaled Hassan",
        "last_four": "0002",
        "status": "approved",
        "is_main": true
      },
      "period_start": null,
      "period_end": null,
      "expected_on": "2026-12-28",
      "driver": {
        "id": 1,
        "number": "DRV-20001",
        "name": "Prof. Kallie Eichmann Jr."
      },
      "requested_at": "2026-12-24T15:48:00.000000Z",
      "processing_at": null,
      "received_at": null,
      "failed_at": null
    }
  ],
  "links": {
    "first": "http://localhost:8000/api/v1/staff/payouts?page=1",
    "last": "http://localhost:8000/api/v1/staff/payouts?page=1",
    "prev": null,
    "next": null
  },
  "meta": {
    "current_page": 1,
    "from": 1,
    "last_page": 1,
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "page": null,
        "active": false
      }
    ],
    "path": "http://localhost:8000/api/v1/staff/payouts",
    "per_page": 20,
    "to": 1,
    "total": 1
  }
}
```

### `POST staff/payouts/{payout}/status`

تحديث تحويل

**الطلب**

```json
{
  "status": "received",
  "bank_reference": "BM-1"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 2,
    "number": "PAY-2026-000002",
    "kind": "automatic",
    "amount": 500,
    "status": "received",
    "failure_reason": null,
    "account": {
      "id": 1,
      "type": "bank",
      "bank": "Bank Misr",
      "account_name": "Khaled Hassan",
      "last_four": "0002",
      "status": "approved",
      "is_main": true
    },
    "period_start": "2026-12-20",
    "period_end": "2026-12-26",
    "expected_on": "2026-12-29",
    "driver": {
      "id": 1,
      "number": "DRV-20001",
      "name": "Prof. Kallie Eichmann Jr."
    },
    "requested_at": "2026-12-27T01:15:00.000000Z",
    "processing_at": null,
    "received_at": "2026-12-27T01:15:00.000000Z",
    "failed_at": null
  }
}
```

### `POST staff/payments/{payment}/refund`

رد فلوس لراكب

**الطلب**

```json
{
  "amount": 20,
  "reason": "Late arrival"
}
```

**الرد** `200`

```json
{
  "data": {
    "payment_id": 3,
    "status": "partly_refunded",
    "refunded": 20
  }
}
```

### `POST staff/users/{user}/status`

إيقاف أو إرجاع حساب

**الطلب**

```json
{
  "status": "suspended",
  "reason": "Dangerous driving"
}
```

**الرد** `200`

```json
{
  "data": {
    "id": 3,
    "status": "suspended"
  }
}
```

### `GET staff/settings`

إعدادات النظام

**الرد** `200`

```json
{
  "data": [
    {
      "key": "service_fee_percent",
      "value": 15,
      "description": "Taken from each trip fare. Not from tips or waiting fees"
    }
  ]
}
```

### `PUT staff/settings/{setting}`

تعديل إعداد

**الطلب**

```json
{
  "value": 12
}
```

**الرد** `200`

```json
{
  "data": {
    "key": "service_fee_percent",
    "value": 12,
    "description": "Taken from each trip fare. Not from tips or waiting fees"
  }
}
```

