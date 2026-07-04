# 📱 Kanisati — كنيستي
## وثيقة المشروع الكاملة | Project Brief

---

## 🎯 اسم المشروع
**Kanisati** — *كنيستي*
> اسم مشتق من الكلمة القبطية "كنيسة" + ياء الملكية، يعني "كنيستي"
> معبّر، ديني، شخصي، وسهل النطق بالعربي والإنجليزي

---

## 💡 فكرة المشروع
تطبيق موبايل مجاني 100% يساعد المسيحيين في القاهرة والجيزة على:
- اكتشاف أقرب كنيسة ليهم
- معرفة تفاصيل كل كنيسة (طائفة، تاريخ، معجزات، أوقات قداس)
- التنقل إليها بسهولة عبر الخريطة
- تصفح الكنائس الأثرية والمميزة

---

## 🏗️ Architecture
```
Clean Architecture + Feature-First Structure
State Management: Flutter Bloc (Cubit)
```

### هيكل المجلدات:
```
lib/
├── core/
│   ├── constants/
│   │   ├── app_colors.dart
│   │   ├── app_strings.dart
│   │   └── app_dimensions.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── theme_cubit.dart
│   ├── localization/
│   │   ├── app_localizations.dart
│   │   ├── ar.json
│   │   └── en.json
│   ├── router/
│   │   └── app_router.dart
│   ├── utils/
│   │   ├── responsive_helper.dart
│   │   └── location_helper.dart
│   └── widgets/
│       ├── custom_app_bar.dart
│       ├── loading_widget.dart
│       └── error_widget.dart
│
├── features/
│   ├── splash/
│   │   └── presentation/
│   │       └── splash_screen.dart
│   │
│   ├── home/
│   │   ├── data/
│   │   │   ├── models/church_model.dart
│   │   │   └── repositories/church_repository.dart
│   │   ├── domain/
│   │   │   └── entities/church_entity.dart
│   │   └── presentation/
│   │       ├── cubit/home_cubit.dart
│   │       ├── cubit/home_state.dart
│   │       ├── screens/home_screen.dart
│   │       └── widgets/
│   │           ├── church_card.dart
│   │           ├── filter_bar.dart
│   │           └── featured_banner.dart
│   │
│   ├── map/
│   │   └── presentation/
│   │       ├── cubit/map_cubit.dart
│   │       ├── cubit/map_state.dart
│   │       ├── screens/map_screen.dart
│   │       └── widgets/
│   │           ├── church_marker.dart
│   │           └── map_bottom_sheet.dart
│   │
│   ├── church_details/
│   │   └── presentation/
│   │       ├── screens/church_details_screen.dart
│   │       └── widgets/
│   │           ├── details_header.dart
│   │           ├── info_section.dart
│   │           ├── miracles_section.dart
│   │           └── gallery_section.dart
│   │
│   └── settings/
│       └── presentation/
│           ├── cubit/settings_cubit.dart
│           ├── cubit/settings_state.dart
│           ├── screens/settings_screen.dart
│           └── widgets/
│               ├── language_selector.dart
│               └── theme_selector.dart
│
└── main.dart
```

---

## 📦 Dependencies (pubspec.yaml)
```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_bloc: ^8.1.4
  equatable: ^2.0.5

  # Maps (مجاني 100%)
  flutter_map: ^6.1.0
  latlong2: ^0.9.0

  # Location
  geolocator: ^11.0.0
  permission_handler: ^11.3.0

  # Firebase (مجاني)
  firebase_core: ^2.27.0
  cloud_firestore: ^4.15.0
  firebase_storage: ^11.6.0

  # Localization
  flutter_localizations:
    sdk: flutter
  intl: ^0.19.0

  # UI
  cached_network_image: ^3.3.1
  shimmer: ^3.0.0
  smooth_page_indicator: ^1.1.0
  flutter_svg: ^2.0.10
  url_launcher: ^6.2.5
  lottie: ^3.1.0

  # Utils
  shared_preferences: ^2.2.3
  get_it: ^7.7.0
```

---

## 🎨 Design System

### الألوان الأساسية:
```dart
// Primary
primaryBlue     = #1A3A6B   // أزرق ملكي عميق
primaryGold     = #C9A84C   // ذهبي كنسي

// Secondary
lightBlue       = #2E5FA3   // أزرق فاتح
darkGold        = #A07830   // ذهبي داكن

// Neutral
backgroundLight = #F8F5EE   // كريمي دافئ
backgroundDark  = #0F1F3D   // أزرق ليلي
cardLight       = #FFFFFF
cardDark        = #1A2D4F

// Accent
successGreen    = #2E7D4F
errorRed        = #C62828
```

### Typography:
- العربي: Amiri (تراثي جميل)
- الإنجليزي: Cinzel (كلاسيكي روحاني)
- Body: Cairo (عصري وسهل)

---

## 📱 الشاشات

### 1. Splash Screen
- شعار التطبيق متحرك (Lottie)
- صليب قبطي مضيء
- انتقال سلس للـ Home

### 2. Home Screen
- Header بتحية حسب الوقت "صباح النور / مساء النور"
- Featured Banner: كنيسة مميزة اليوم
- Filter Bar: (الكل / أرثوذكسية / كاثوليكية / إنجيلية / أثرية)
- Church Cards: صورة + اسم + طائفة + مسافة + تقييم
- FAB: زر الخريطة

### 3. Map Screen
- OpenStreetMap كاملة
- Markers ملونة حسب الطائفة
- Bottom Sheet بتفاصيل الكنيسة عند الضغط
- زر "اقرب كنيسة"

### 4. Church Details Screen
- Hero Image
- اسم الكنيسة + الطائفة + badge أثرية
- معلومات: عنوان، تليفون، أوقات قداس
- قسم التاريخ والوصف
- قسم المعجزات (لو فيه)
- معرض الصور
- زر "اتجاهات"

### 5. Settings Screen
- تغيير اللغة (عربي/إنجليزي)
- تغيير الثيم (فاتح/داكن)
- تغيير اللون الأساسي (5 خيارات)
- عن التطبيق

---

## 🗄️ بيانات الكنائس (Firebase Structure)

```json
{
  "churches": [
    {
      "id": "church_001",
      "name_ar": "كنيسة السيدة العذراء مريم",
      "name_en": "Virgin Mary Church",
      "denomination": "orthodox",
      "area_ar": "الزيتون - القاهرة",
      "area_en": "Zeitoun - Cairo",
      "address_ar": "شارع كلوت بك، الزيتون",
      "phone": "0222585xxx",
      "latitude": 30.1234,
      "longitude": 31.3456,
      "description_ar": "...",
      "description_en": "...",
      "is_historic": true,
      "has_miracles": true,
      "miracles_ar": "ظهور السيدة العذراء عام 1968...",
      "mass_times": ["6:00 AM", "8:00 AM"],
      "images": ["url1", "url2"],
      "rating": 4.8
    }
  ]
}
```

---

## 🌍 Localization Keys

```json
{
  "app_name": "Kanisati / كنيستي",
  "home_greeting_morning": "صباح النور / Good Morning",
  "home_featured": "كنيسة اليوم / Church of the Day",
  "filter_all": "الكل / All",
  "filter_orthodox": "أرثوذكسية / Orthodox",
  "filter_catholic": "كاثوليكية / Catholic",
  "filter_evangelical": "إنجيلية / Evangelical",
  "filter_historic": "أثرية / Historic",
  "details_mass_times": "أوقات القداس / Mass Times",
  "details_miracles": "المعجزات / Miracles",
  "details_directions": "اتجاهات / Directions",
  "settings_language": "اللغة / Language",
  "settings_theme": "المظهر / Theme",
  "settings_color": "اللون / Color"
}
```

---

## 📅 خطة التنفيذ (12 يوم)

| اليوم | المهمة |
|-------|--------|
| 1 | Setup: Flutter project + Firebase + Dependencies |
| 2 | Core: Theme + Colors + Localization + Router |
| 3 | Data: Church Model + Firebase + 20 كنيسة |
| 4 | Home Screen + Church Card Widget |
| 5 | Map Screen + OpenStreetMap + Markers |
| 6 | Church Details Screen |
| 7 | Settings Screen + Theme Switcher + Language |
| 8 | Splash Screen + Animations |
| 9 | Responsive Design + Tablet Support |
| 10 | UI Polish + Shimmer Loading + Error States |
| 11 | Testing + Bug Fixes |
| 12 | Final APK + Presentation |

---

## ✅ Checklist قبل التسليم
- [ ] يشتغل على أندرويد (API 21+)
- [ ] RTL للعربي + LTR للإنجليزي
- [ ] Dark/Light Mode
- [ ] 5 ألوان قابلة للتغيير
- [ ] بيانات 20+ كنيسة في القاهرة والجيزة
- [ ] الثلاث طوائف موجودة
- [ ] فلتر الطوائف شغال
- [ ] الخريطة بتحدد موقعك
- [ ] شاشة التفاصيل كاملة
- [ ] APK يشتغل بدون إنترنت (بيانات cached)

---

*وثيقة أعدها: Claude | للمسابقة: الكرازة المرقسية 2026*
