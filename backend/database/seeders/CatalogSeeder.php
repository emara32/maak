<?php

namespace Database\Seeders;

use App\Models\AccessibilityOption;
use App\Models\AppSetting;
use App\Models\AppVersion;
use App\Models\Bank;
use App\Models\CancellationReason;
use App\Models\Faq;
use App\Models\QuickMessage;
use App\Models\RatingTag;
use App\Models\SafetyGuide;
use App\Models\ServiceArea;
use App\Models\TicketCategory;
use App\Models\VehicleFeature;
use App\Models\VehicleType;
use Illuminate\Database\Seeder;

/**
 * The lists that the app needs to work, in English and Arabic.
 * Safe to run again: rows that already exist are left as they are.
 */
class CatalogSeeder extends Seeder
{
    public function run(): void
    {
        // Prices are examples. Set the real ones before launch.
        $this->put(VehicleType::class, ['key'], [
            ['key' => 'standard', 'name_en' => 'Standard Ride', 'name_ar' => 'رحلة عادية', 'description_en' => 'Standard transportation', 'description_ar' => 'تنقل عادي', 'passenger_seats' => 4, 'is_accessible' => false, 'is_bookable' => true, 'base_fare' => 52, 'per_km_fare' => 1.5, 'booking_fee' => 10, 'sort_order' => 1],
            ['key' => 'comfort', 'name_en' => 'Comfort Ride', 'name_ar' => 'رحلة مريحة', 'description_en' => 'Extra comfortable seating', 'description_ar' => 'مقاعد أكثر راحة', 'passenger_seats' => 4, 'is_accessible' => false, 'is_bookable' => true, 'base_fare' => 58, 'per_km_fare' => 2, 'booking_fee' => 13, 'sort_order' => 2],
            ['key' => 'accessible_van', 'name_en' => 'Accessible Van', 'name_ar' => 'فان مهيأة', 'description_en' => 'Wheelchair ramp available', 'description_ar' => 'بها منحدر للكرسي المتحرك', 'passenger_seats' => 4, 'is_accessible' => true, 'is_bookable' => true, 'base_fare' => 75, 'per_km_fare' => 2.5, 'booking_fee' => 15, 'sort_order' => 3],
            ['key' => 'accessible_mpv', 'name_en' => 'Accessible MPV', 'name_ar' => 'سيارة عائلية مهيأة', 'description_en' => null, 'description_ar' => null, 'passenger_seats' => 4, 'is_accessible' => true, 'is_bookable' => false, 'base_fare' => 72, 'per_km_fare' => 2, 'booking_fee' => 15, 'sort_order' => 4],
        ]);

        $this->put(VehicleFeature::class, ['key'], [
            ['key' => 'ramp', 'name_en' => 'Wheelchair ramp', 'name_ar' => 'منحدر كراسي متحركة', 'needs_inspection' => true, 'sort_order' => 1],
            ['key' => 'lift', 'name_en' => 'Wheelchair lift', 'name_ar' => 'رافعة للكرسي المتحرك', 'needs_inspection' => true, 'sort_order' => 2],
            ['key' => 'extra_space', 'name_en' => 'Extra interior space', 'name_ar' => 'مساحة داخلية إضافية', 'needs_inspection' => false, 'sort_order' => 3],
            ['key' => 'straps', 'name_en' => 'Securement straps', 'name_ar' => 'أحزمة تثبيت الكرسي', 'needs_inspection' => true, 'sort_order' => 4],
            ['key' => 'low_step', 'name_en' => 'Low entry step', 'name_ar' => 'درجة دخول منخفضة', 'needs_inspection' => false, 'sort_order' => 5],
            ['key' => 'grab_handles', 'name_en' => 'Grab handles', 'name_ar' => 'مقابض إمساك', 'needs_inspection' => false, 'sort_order' => 6],
        ]);

        $feature = VehicleFeature::pluck('id', 'key');

        $this->put(AccessibilityOption::class, ['key'], [
            ['key' => 'wheelchair_user', 'category' => 'need', 'name_en' => 'Wheelchair User', 'name_ar' => 'مستخدم كرسي متحرك', 'vehicle_feature_id' => $feature['straps'], 'driver_tip_en' => 'Ask, then help', 'driver_tip_ar' => 'اسأل ثم ساعد', 'sort_order' => 1],
            ['key' => 'mobility', 'category' => 'need', 'name_en' => 'Mobility Assistance', 'name_ar' => 'مساعدة في الحركة', 'vehicle_feature_id' => $feature['low_step'], 'driver_tip_en' => 'Offer your arm, do not pull', 'driver_tip_ar' => 'قدّم ذراعك ولا تسحبهم', 'sort_order' => 2],
            ['key' => 'visual', 'category' => 'need', 'name_en' => 'Visual Impairment', 'name_ar' => 'إعاقة بصرية', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Say your name when you arrive', 'driver_tip_ar' => 'قل اسمك عند الوصول', 'sort_order' => 3],
            ['key' => 'hearing', 'category' => 'need', 'name_en' => 'Hearing Impairment', 'name_ar' => 'إعاقة سمعية', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Write, do not call', 'driver_tip_ar' => 'اكتب ولا تتصل', 'sort_order' => 4],
            ['key' => 'motor', 'category' => 'need', 'name_en' => 'Limited Motor Control', 'name_ar' => 'تحكم حركي محدود', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 5],
            ['key' => 'elderly', 'category' => 'need', 'name_en' => 'Elderly Assistance', 'name_ar' => 'مساعدة كبار السن', 'vehicle_feature_id' => $feature['low_step'], 'driver_tip_en' => 'Give people time', 'driver_tip_ar' => 'امنح الناس وقتًا', 'sort_order' => 6],
            ['key' => 'other', 'category' => 'need', 'name_en' => 'Other Needs', 'name_ar' => 'احتياجات أخرى', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 7],
            ['key' => 'ramp', 'category' => 'boarding', 'name_en' => 'Wheelchair Ramp', 'name_ar' => 'منحدر للكرسي المتحرك', 'vehicle_feature_id' => $feature['ramp'], 'driver_tip_en' => 'Use the rear ramp', 'driver_tip_ar' => 'استخدم المنحدر الخلفي', 'sort_order' => 8],
            ['key' => 'lift', 'category' => 'boarding', 'name_en' => 'Wheelchair Lift', 'name_ar' => 'رافعة للكرسي المتحرك', 'vehicle_feature_id' => $feature['lift'], 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 9],
            ['key' => 'extra_space', 'category' => 'boarding', 'name_en' => 'Extra Space for Mobility Equipment', 'name_ar' => 'مساحة إضافية لمعدات الحركة', 'vehicle_feature_id' => $feature['extra_space'], 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 10],
            ['key' => 'easy_entry', 'category' => 'boarding', 'name_en' => 'Easy Vehicle Entry', 'name_ar' => 'دخول سهل إلى السيارة', 'vehicle_feature_id' => $feature['low_step'], 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 11],
            ['key' => 'help_pickup', 'category' => 'assistance', 'name_en' => 'Assistance During Pickup', 'name_ar' => 'مساعدة عند الالتقاء', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Offer your help first', 'driver_tip_ar' => 'اعرض المساعدة أولًا', 'sort_order' => 12],
            ['key' => 'help_in_out', 'category' => 'assistance', 'name_en' => 'Assistance Getting In and Out', 'name_ar' => 'مساعدة في الصعود والنزول', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Do not rush boarding.', 'driver_tip_ar' => 'لا تستعجل الصعود.', 'sort_order' => 13],
            ['key' => 'help_dropoff', 'category' => 'assistance', 'name_en' => 'Assistance During Drop-off', 'name_ar' => 'مساعدة عند الوصول', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Walk with them to the entrance', 'driver_tip_ar' => 'رافقهم حتى المدخل', 'sort_order' => 14],
            ['key' => 'caregiver_support', 'category' => 'assistance', 'name_en' => 'Caregiver Support', 'name_ar' => 'دعم المرافق', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 15],
            ['key' => 'written', 'category' => 'communication', 'name_en' => 'Written Communication', 'name_ar' => 'تواصل كتابي', 'vehicle_feature_id' => null, 'driver_tip_en' => 'Write, do not call', 'driver_tip_ar' => 'اكتب ولا تتصل', 'sort_order' => 16],
            ['key' => 'sign_language', 'category' => 'communication', 'name_en' => 'Sign Language Support', 'name_ar' => 'دعم لغة الإشارة', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 17],
            ['key' => 'voice', 'category' => 'communication', 'name_en' => 'Voice Instructions', 'name_ar' => 'تعليمات صوتية', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 18],
            ['key' => 'simple_verbal', 'category' => 'communication', 'name_en' => 'Simple Verbal Instructions', 'name_ar' => 'تعليمات شفهية بسيطة', 'vehicle_feature_id' => null, 'driver_tip_en' => null, 'driver_tip_ar' => null, 'sort_order' => 19],
        ]);

        // Centres are approximate.
        $this->put(ServiceArea::class, ['name_en'], [
            ['name_en' => 'Nasr City', 'name_ar' => 'مدينة نصر', 'city_en' => 'Cairo', 'city_ar' => 'القاهرة', 'latitude' => 30.0561, 'longitude' => 31.33],
            ['name_en' => 'Heliopolis', 'name_ar' => 'مصر الجديدة', 'city_en' => 'Cairo', 'city_ar' => 'القاهرة', 'latitude' => 30.0911, 'longitude' => 31.3225],
            ['name_en' => 'New Cairo', 'name_ar' => 'القاهرة الجديدة', 'city_en' => 'Cairo', 'city_ar' => 'القاهرة', 'latitude' => 30.03, 'longitude' => 31.47],
            ['name_en' => 'Giza', 'name_ar' => 'الجيزة', 'city_en' => 'Giza', 'city_ar' => 'الجيزة', 'latitude' => 30.0131, 'longitude' => 31.2089],
        ]);

        $this->put(CancellationReason::class, ['audience', 'key'], [
            ['audience' => 'passenger_cancel', 'key' => 'changed_plans', 'name_en' => 'Change of plans', 'name_ar' => 'تغيّرت الخطط', 'takes_driver_offline' => false, 'sort_order' => 1],
            ['audience' => 'passenger_cancel', 'key' => 'long_wait', 'name_en' => 'Expected a shorter wait', 'name_ar' => 'الانتظار أطول من المتوقع', 'takes_driver_offline' => false, 'sort_order' => 2],
            ['audience' => 'passenger_cancel', 'key' => 'wrong_place', 'name_en' => 'I chose the wrong place', 'name_ar' => 'اخترت مكانًا خاطئًا', 'takes_driver_offline' => false, 'sort_order' => 3],
            ['audience' => 'passenger_cancel', 'key' => 'other', 'name_en' => 'Another reason', 'name_ar' => 'سبب آخر', 'takes_driver_offline' => false, 'sort_order' => 4],
            ['audience' => 'driver_cancel', 'key' => 'vehicle', 'name_en' => 'Problem with my vehicle', 'name_ar' => 'مشكلة في سيارتي', 'takes_driver_offline' => true, 'sort_order' => 1],
            ['audience' => 'driver_cancel', 'key' => 'ramp', 'name_en' => 'Ramp is not working', 'name_ar' => 'المنحدر لا يعمل', 'takes_driver_offline' => true, 'sort_order' => 2],
            ['audience' => 'driver_cancel', 'key' => 'unsafe', 'name_en' => 'I do not feel safe', 'name_ar' => 'لا أشعر بالأمان', 'takes_driver_offline' => false, 'sort_order' => 3],
            ['audience' => 'driver_cancel', 'key' => 'road', 'name_en' => 'Road is closed or blocked', 'name_ar' => 'الطريق مغلق أو مسدود', 'takes_driver_offline' => false, 'sort_order' => 4],
            ['audience' => 'driver_cancel', 'key' => 'no_show', 'name_en' => 'No-show', 'name_ar' => 'عدم حضور', 'takes_driver_offline' => false, 'sort_order' => 5],
            ['audience' => 'driver_cancel', 'key' => 'other', 'name_en' => 'Another reason', 'name_ar' => 'سبب آخر', 'takes_driver_offline' => false, 'sort_order' => 6],
            ['audience' => 'driver_decline', 'key' => 'too_far', 'name_en' => 'Pickup is too far', 'name_ar' => 'نقطة الالتقاء بعيدة جدًا', 'takes_driver_offline' => false, 'sort_order' => 1],
            ['audience' => 'driver_decline', 'key' => 'break', 'name_en' => 'I am taking a break', 'name_ar' => 'سآخذ استراحة', 'takes_driver_offline' => false, 'sort_order' => 2],
            ['audience' => 'driver_decline', 'key' => 'equipment', 'name_en' => 'My ramp is not working', 'name_ar' => 'المنحدر لا يعمل', 'takes_driver_offline' => true, 'sort_order' => 3],
            ['audience' => 'driver_decline', 'key' => 'other', 'name_en' => 'Another reason', 'name_ar' => 'سبب آخر', 'takes_driver_offline' => false, 'sort_order' => 4],
        ]);

        $this->put(RatingTag::class, ['about', 'key'], [
            ['about' => 'driver', 'key' => 'on_time', 'name_en' => 'On-Time Arrival', 'name_ar' => 'وصول في الموعد', 'sort_order' => 1],
            ['about' => 'driver', 'key' => 'helpful', 'name_en' => 'Helpful Assistance', 'name_ar' => 'مساعدة مفيدة', 'sort_order' => 2],
            ['about' => 'driver', 'key' => 'safe', 'name_en' => 'Safe Driving', 'name_ar' => 'قيادة آمنة', 'sort_order' => 3],
            ['about' => 'driver', 'key' => 'clean', 'name_en' => 'Clean Vehicle', 'name_ar' => 'سيارة نظيفة', 'sort_order' => 4],
            ['about' => 'driver', 'key' => 'friendly', 'name_en' => 'Friendly Driver', 'name_ar' => 'سائق ودود', 'sort_order' => 5],
            ['about' => 'driver', 'key' => 'comfortable', 'name_en' => 'Comfortable Ride', 'name_ar' => 'رحلة مريحة', 'sort_order' => 6],
            ['about' => 'passenger', 'key' => 'friendly', 'name_en' => 'Friendly', 'name_ar' => 'ودود', 'sort_order' => 1],
            ['about' => 'passenger', 'key' => 'ready', 'name_en' => 'Ready on time', 'name_ar' => 'جاهز في الموعد', 'sort_order' => 2],
            ['about' => 'passenger', 'key' => 'clear', 'name_en' => 'Clear instructions', 'name_ar' => 'تعليمات واضحة', 'sort_order' => 3],
            ['about' => 'passenger', 'key' => 'respectful', 'name_en' => 'Respectful', 'name_ar' => 'محترم', 'sort_order' => 4],
        ]);

        $this->put(QuickMessage::class, ['sender', 'text_en'], [
            ['sender' => 'passenger', 'text_en' => 'I am ready.', 'text_ar' => 'أنا جاهز.', 'sort_order' => 1],
            ['sender' => 'passenger', 'text_en' => 'I need assistance.', 'text_ar' => 'أحتاج إلى مساعدة.', 'sort_order' => 2],
            ['sender' => 'passenger', 'text_en' => 'I prefer written communication.', 'text_ar' => 'أفضّل التواصل كتابةً.', 'sort_order' => 3],
            ['sender' => 'passenger', 'text_en' => 'Please speak slowly.', 'text_ar' => 'من فضلك تحدث ببطء.', 'sort_order' => 4],
            ['sender' => 'passenger', 'text_en' => 'Please stop here.', 'text_ar' => 'من فضلك توقف هنا.', 'sort_order' => 5],
            ['sender' => 'passenger', 'text_en' => 'Please use the ramp.', 'text_ar' => 'من فضلك استخدم المنحدر.', 'sort_order' => 6],
            ['sender' => 'passenger', 'text_en' => 'Please wait for me.', 'text_ar' => 'من فضلك انتظرني.', 'sort_order' => 7],
            ['sender' => 'driver', 'text_en' => 'I am outside', 'text_ar' => 'أنا بالخارج', 'sort_order' => 1],
            ['sender' => 'driver', 'text_en' => 'The ramp is ready', 'text_ar' => 'المنحدر جاهز', 'sort_order' => 2],
            ['sender' => 'driver', 'text_en' => 'I am 2 minutes away', 'text_ar' => 'سأصل خلال دقيقتين', 'sort_order' => 3],
        ]);

        $this->put(TicketCategory::class, ['kind', 'audience', 'key'], [
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'driver', 'name_en' => 'Driver Behavior', 'name_ar' => 'سلوك السائق', 'sort_order' => 1],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'accessibility', 'name_en' => 'Vehicle Accessibility', 'name_ar' => 'تجهيزات السيارة', 'sort_order' => 2],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'payment', 'name_en' => 'Payment Problem', 'name_ar' => 'مشكلة في الدفع', 'sort_order' => 3],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'safety', 'name_en' => 'Safety Concern', 'name_ar' => 'مشكلة أمان', 'sort_order' => 4],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'booking', 'name_en' => 'Booking Problem', 'name_ar' => 'مشكلة في الحجز', 'sort_order' => 5],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'communication', 'name_en' => 'Communication Difficulty', 'name_ar' => 'صعوبة في التواصل', 'sort_order' => 6],
            ['kind' => 'trip_issue', 'audience' => 'passenger', 'key' => 'other', 'name_en' => 'Other Issue', 'name_ar' => 'مشكلة أخرى', 'sort_order' => 7],
            ['kind' => 'problem', 'audience' => 'driver', 'key' => 'trip', 'name_en' => 'A trip', 'name_ar' => 'رحلة', 'sort_order' => 1],
            ['kind' => 'problem', 'audience' => 'driver', 'key' => 'payment', 'name_en' => 'Payment or fee', 'name_ar' => 'الدفع أو الرسوم', 'sort_order' => 2],
            ['kind' => 'problem', 'audience' => 'driver', 'key' => 'vehicle', 'name_en' => 'My vehicle or ramp', 'name_ar' => 'سيارتي أو المنحدر', 'sort_order' => 3],
            ['kind' => 'problem', 'audience' => 'driver', 'key' => 'app', 'name_en' => 'The app', 'name_ar' => 'التطبيق', 'sort_order' => 4],
            ['kind' => 'incident', 'audience' => 'driver', 'key' => 'threat', 'name_en' => 'Threat or harassment', 'name_ar' => 'تهديد أو مضايقة', 'sort_order' => 1],
            ['kind' => 'incident', 'audience' => 'driver', 'key' => 'fall', 'name_en' => 'A fall or injury', 'name_ar' => 'سقوط أو إصابة', 'sort_order' => 2],
            ['kind' => 'incident', 'audience' => 'driver', 'key' => 'equipment', 'name_en' => 'Ramp or strap failure', 'name_ar' => 'عطل في المنحدر أو الأحزمة', 'sort_order' => 3],
            ['kind' => 'incident', 'audience' => 'driver', 'key' => 'theft', 'name_en' => 'Theft or lost item', 'name_ar' => 'سرقة أو مفقودات', 'sort_order' => 4],
            ['kind' => 'passenger_concern', 'audience' => 'driver', 'key' => 'unwell', 'name_en' => 'They seem unwell', 'name_ar' => 'يبدو متعبًا', 'sort_order' => 1],
            ['kind' => 'passenger_concern', 'audience' => 'driver', 'key' => 'neglect', 'name_en' => 'Signs of harm or neglect', 'name_ar' => 'علامات أذى أو إهمال', 'sort_order' => 2],
            ['kind' => 'passenger_concern', 'audience' => 'driver', 'key' => 'alone', 'name_en' => 'They were left alone', 'name_ar' => 'تُرك وحده', 'sort_order' => 3],
            ['kind' => 'passenger_concern', 'audience' => 'driver', 'key' => 'not_met', 'name_en' => 'No one came to meet them', 'name_ar' => 'لم يحضر أحد لاستقباله', 'sort_order' => 4],
            ['kind' => 'passenger_concern', 'audience' => 'driver', 'key' => 'confused', 'name_en' => 'They seem confused or lost', 'name_ar' => 'يبدو مرتبكًا أو تائهًا', 'sort_order' => 5],
            ['kind' => 'passenger_report', 'audience' => 'driver', 'key' => 'rude', 'name_en' => 'Disrespectful behavior', 'name_ar' => 'سلوك غير محترم', 'sort_order' => 1],
            ['kind' => 'passenger_report', 'audience' => 'driver', 'key' => 'damage', 'name_en' => 'Damage to my vehicle', 'name_ar' => 'تلف في سيارتي', 'sort_order' => 2],
            ['kind' => 'passenger_report', 'audience' => 'driver', 'key' => 'refused_to_pay', 'name_en' => 'Refused to pay', 'name_ar' => 'رفض الدفع', 'sort_order' => 3],
            ['kind' => 'passenger_report', 'audience' => 'driver', 'key' => 'unsafe', 'name_en' => 'I felt unsafe', 'name_ar' => 'شعرت بعدم الأمان', 'sort_order' => 4],
        ]);

        $this->put(Bank::class, ['name_en'], [
            ['name_en' => 'Bank Misr', 'name_ar' => 'بنك مصر'],
            ['name_en' => 'National Bank of Egypt', 'name_ar' => 'البنك الأهلي المصري'],
            ['name_en' => 'Banque du Caire', 'name_ar' => 'بنك القاهرة'],
            ['name_en' => 'CIB', 'name_ar' => 'البنك التجاري الدولي'],
            ['name_en' => 'QNB', 'name_ar' => 'بنك قطر الوطني'],
        ]);

        $this->put(Faq::class, ['audience', 'question_en'], [
            ['audience' => 'passenger', 'topic' => 'booking', 'question_en' => 'How do I book an accessible ride?', 'question_ar' => 'كيف أحجز رحلة مهيأة؟', 'answer_en' => 'On the Home screen, tap “Where are you going?”, choose your destination, then select Accessible Van on the ride options screen.', 'answer_ar' => 'من الشاشة الرئيسية اضغط «إلى أين تذهب؟» واختر وجهتك، ثم اختر «فان مهيأة» من شاشة خيارات الرحلة.', 'sort_order' => 1],
            ['audience' => 'passenger', 'topic' => 'accessibility', 'question_en' => 'How can I update my accessibility preferences?', 'question_ar' => 'كيف أحدّث تفضيلات الإتاحة؟', 'answer_en' => 'Go to Profile, open Accessibility Profile, update your needs and preferences, then tap Save Changes.', 'answer_ar' => 'اذهب إلى حسابي، وافتح ملف الإتاحة، وحدّث احتياجاتك وتفضيلاتك، ثم اضغط حفظ التغييرات.', 'sort_order' => 2],
            ['audience' => 'passenger', 'topic' => 'trips', 'question_en' => 'How can I contact my driver?', 'question_ar' => 'كيف أتواصل مع السائق؟', 'answer_en' => 'Once a driver is assigned, use the Call or Message buttons on your trip screen.', 'answer_ar' => 'بعد تحديد السائق، استخدم زر اتصال أو رسالة في شاشة رحلتك.', 'sort_order' => 3],
            ['audience' => 'driver', 'topic' => 'requests', 'question_en' => 'How do I get more requests?', 'question_ar' => 'كيف أحصل على طلبات أكثر؟', 'answer_en' => 'Stay online in busy areas, keep all your accessibility features up to date, and accept the needs you are trained for.', 'answer_ar' => 'ابقَ متصلًا في المناطق المزدحمة، وحدّث تجهيزات سيارتك، واقبل الاحتياجات التي تدربت عليها.', 'sort_order' => 4],
            ['audience' => 'driver', 'topic' => 'vehicle', 'question_en' => 'What if my ramp stops working?', 'question_ar' => 'ماذا لو تعطل المنحدر؟', 'answer_en' => 'Turn off “Wheelchair ramp” in Accessibility Features. We pause ramp requests until you turn it on again.', 'answer_ar' => 'أوقف «منحدر كراسي متحركة» في تجهيزات الإتاحة. نوقف طلبات المنحدر حتى تعيد تشغيله.', 'sort_order' => 5],
            ['audience' => 'driver', 'topic' => 'payments', 'question_en' => 'When do I get paid?', 'question_ar' => 'متى أستلم أرباحي؟', 'answer_en' => 'Every Sunday to your main account. You can also withdraw at any time.', 'answer_ar' => 'كل يوم أحد إلى حسابك الرئيسي. ويمكنك السحب في أي وقت.', 'sort_order' => 6],
            ['audience' => 'driver', 'topic' => 'trips', 'question_en' => 'Can a companion travel for free?', 'question_ar' => 'هل يسافر المرافق مجانًا؟', 'answer_en' => 'Yes. One caregiver or companion travels at no extra cost.', 'answer_ar' => 'نعم. يسافر مرافق واحد دون تكلفة إضافية.', 'sort_order' => 7],
            ['audience' => 'driver', 'topic' => 'trips', 'question_en' => 'What about service animals?', 'question_ar' => 'ماذا عن حيوانات الخدمة؟', 'answer_en' => 'Service animals are always welcome in every vehicle.', 'answer_ar' => 'حيوانات الخدمة مرحب بها دائمًا في كل سيارة.', 'sort_order' => 8],
        ]);

        $this->put(SafetyGuide::class, ['stage', 'title_en'], [
            ['stage' => 'before', 'title_en' => 'Check the ramp', 'title_ar' => 'افحص المنحدر', 'text_en' => 'Lower and raise it once', 'text_ar' => 'أنزله وارفعه مرة', 'sort_order' => 1],
            ['stage' => 'before', 'title_en' => 'Check all four straps', 'title_ar' => 'افحص الأحزمة الأربعة', 'text_en' => 'No cuts, and the locks click', 'text_ar' => 'بلا قطع، والأقفال تُغلق جيدًا', 'sort_order' => 2],
            ['stage' => 'before', 'title_en' => 'Read the passenger needs', 'title_ar' => 'اقرأ احتياجات الراكب', 'text_en' => 'Prepare before you arrive', 'text_ar' => 'استعد قبل الوصول', 'sort_order' => 3],
            ['stage' => 'before', 'title_en' => 'Park on flat ground', 'title_ar' => 'اركن على أرض مستوية', 'text_en' => 'Handbrake on, hazard lights on', 'text_ar' => 'فرامل اليد مشدودة وإشارات الانتظار تعمل', 'sort_order' => 4],
            ['stage' => 'boarding', 'title_en' => 'Ask how to help', 'title_ar' => 'اسأل كيف تساعد', 'text_en' => 'Never move a wheelchair without permission', 'text_ar' => 'لا تحرّك كرسيًا متحركًا دون إذن', 'sort_order' => 5],
            ['stage' => 'boarding', 'title_en' => 'Guide the wheelchair up the ramp', 'title_ar' => 'وجّه الكرسي المتحرك على المنحدر', 'text_en' => 'Slowly, and stay behind it', 'text_ar' => 'ببطء، وابقَ خلفه', 'sort_order' => 6],
            ['stage' => 'boarding', 'title_en' => 'Fix the four straps', 'title_ar' => 'ثبّت الأحزمة الأربعة', 'text_en' => 'Two at the front, two at the back', 'text_ar' => 'اثنان في الأمام واثنان في الخلف', 'sort_order' => 7],
            ['stage' => 'boarding', 'title_en' => 'Fasten the seat belt', 'title_ar' => 'اربط حزام الأمان', 'text_en' => 'Across the hips and shoulder', 'text_ar' => 'على الحوض والكتف', 'sort_order' => 8],
            ['stage' => 'driving', 'title_en' => 'Start and stop gently', 'title_ar' => 'ابدأ وتوقف برفق', 'text_en' => 'Sudden braking can cause injury', 'text_ar' => 'الفرملة المفاجئة قد تسبب إصابة', 'sort_order' => 9],
            ['stage' => 'driving', 'title_en' => 'Talk before you turn', 'title_ar' => 'تحدث قبل أن تلفّ', 'text_en' => 'It helps passengers who are blind', 'text_ar' => 'يساعد الركاب المكفوفين', 'sort_order' => 10],
            ['stage' => 'driving', 'title_en' => 'Never use your phone', 'title_ar' => 'لا تستخدم هاتفك أبدًا', 'text_en' => 'Stop safely to read messages', 'text_ar' => 'توقف بأمان لقراءة الرسائل', 'sort_order' => 11],
            ['stage' => 'driving', 'title_en' => 'If someone feels unwell', 'title_ar' => 'إذا شعر أحد بالتعب', 'text_en' => 'Stop safely and call 123', 'text_ar' => 'توقف بأمان واتصل بـ 123', 'sort_order' => 12],
        ]);

        $this->put(AppVersion::class, ['app', 'platform'], [
            ['app' => 'passenger', 'platform' => 'android', 'latest_version' => '1.1.0', 'minimum_version' => '1.0.0'],
            ['app' => 'passenger', 'platform' => 'ios', 'latest_version' => '1.1.0', 'minimum_version' => '1.0.0'],
            ['app' => 'driver', 'platform' => 'android', 'latest_version' => '1.1.0', 'minimum_version' => '1.0.0'],
            ['app' => 'driver', 'platform' => 'ios', 'latest_version' => '1.1.0', 'minimum_version' => '1.0.0'],
        ]);

        // Values staff already changed are kept.
        foreach ([
            ['service_fee_percent', 15, 'Taken from each trip fare. Not from tips or waiting fees'],
            ['search_minutes', 5, 'How long to look for a driver before giving up'],
            ['offer_seconds', 12, 'Time a driver has to answer a request'],
            ['free_waiting_minutes', 10, 'Before a driver can cancel as no-show'],
            ['no_show_fee', 20, 'Paid to the driver, EGP'],
            ['booked_trip_reminder_minutes', 30, null],
            ['payout_weekday', 0, '0 = Sunday'],
            ['minimum_withdrawal', 50, 'EGP'],
            ['emergency_numbers', ['ambulance' => '123', 'police' => '122'], null],
            ['support_phone', null, 'Set before launch'],
            ['support_email', null, 'Set before launch'],
            ['maintenance', ['active' => false, 'back_at' => null], null],
        ] as [$key, $value, $description]) {
            AppSetting::firstOrCreate(['key' => $key], ['value' => $value, 'description' => $description]);
        }
    }

    private function put(string $model, array $keys, array $rows): void
    {
        foreach ($rows as $row) {
            $match = array_intersect_key($row, array_flip($keys));
            $model::firstOrCreate($match, $row);
        }
    }
}
