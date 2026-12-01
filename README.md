# HR System Mobile

تطبيق Flutter لنظام إدارة الموارد البشرية - يعمل على Android و iOS.

## المتطلبات

- **Flutter SDK** 3.19 أو أحدث — https://docs.flutter.dev/get-started/install/windows
- **Android Studio** (لـ Android SDK + Emulator) — https://developer.android.com/studio
- **VS Code** أو **Android Studio** كمحرر
- **خادم الـ Backend شغال** على `http://localhost:8000`

## التثبيت

### 1. تثبيت Flutter SDK

نزّل Flutter من الرابط أعلاه، فك الضغط في `C:\flutter` مثلاً، ثم ضيف `C:\flutter\bin` لمتغير `PATH`.

تحقق من التثبيت:
```powershell
flutter --version
flutter doctor
```

### 2. أكمل ملفات Flutter الناقصة

التطبيق يحتاج ملفات إعدادات Android/iOS اللي بيُنشئها Flutter تلقائياً. شغّل:
```powershell
cd E:\mohamed\hr_system\mobile
flutter create . --project-name hr_system_mobile --org com.hrsystem --platforms=android,ios
```

ده هيُنشئ:
- `android/` (ملفات Gradle و MainActivity)
- `ios/` (ملفات Xcode)

⚠️ **مهم**: بعد ما يخلص، انسخ `AndroidManifest.xml` اللي عندنا فوق ملف Flutter اللي اتعمل. ولـ iOS، انسخ محتوى `ios/Runner/Info.plist.additions` داخل `ios/Runner/Info.plist` (داخل tag `<dict>`).

### 3. تثبيت الحزم
```powershell
flutter pub get
```

### 4. تشغيل التطبيق

#### على Android Emulator
```powershell
flutter emulators --launch <emulator_id>
flutter run
```

#### على جهاز Android حقيقي
1. فعّل Developer Mode + USB Debugging
2. وصّل الجهاز بكابل USB
3. شغّل: `flutter run`

⚠️ **لو على جهاز حقيقي**: عدّل `lib/config/api.dart` وغيّر `baseUrl` لـ IP جهازك الذي يشغل Backend (مثلاً `http://192.168.1.10:8000`).

## بيانات الدخول

استخدم حساب الموظف الذي أنشأته من لوحة التحكم / الـ Backend. لا توجد بيانات دخول ثابتة داخل التطبيق.

## هيكل المشروع

```
mobile/
├── lib/
│   ├── main.dart              # نقطة البداية
│   ├── app.dart               # الـ MaterialApp + Routing
│   ├── config/
│   │   ├── api.dart           # عناوين الـ API
│   │   └── theme.dart         # الألوان والخطوط
│   ├── models/                # موديلات البيانات
│   │   ├── user.dart
│   │   ├── employee.dart
│   │   ├── task.dart
│   │   ├── attendance.dart
│   │   └── conversation.dart
│   ├── services/              # طبقة الـ API
│   │   ├── api_client.dart    # Dio + JWT
│   │   ├── auth_service.dart
│   │   ├── attendance_service.dart
│   │   ├── task_service.dart
│   │   ├── tracking_service.dart  # GPS
│   │   └── chat_service.dart
│   ├── providers/             # State Management
│   │   ├── auth_provider.dart
│   │   ├── task_provider.dart
│   │   └── attendance_provider.dart
│   └── screens/               # الشاشات
│       ├── splash_screen.dart
│       ├── login_screen.dart
│       ├── home_screen.dart        # الرئيسية + Bottom Nav
│       ├── attendance_screen.dart
│       ├── tasks_screen.dart
│       ├── task_detail_screen.dart # التايمر
│       ├── chat_list_screen.dart
│       └── profile_screen.dart
├── android/
│   └── app/src/main/AndroidManifest.xml  # الصلاحيات
└── ios/
    └── Runner/Info.plist.additions       # صلاحيات iOS
```

## الميزات الموجودة

- ✅ تسجيل الدخول بـ JWT + Auto-refresh
- ✅ شاشة رئيسية مع KPIs (ساعات اليوم، المهام)
- ✅ تسجيل حضور بـ GPS + Selfie (الـ Backend جاهز للسيلفي)
- ✅ قائمة المهام مع فلترة
- ✅ تفاصيل المهمة + التايمر شغال + Start/Pause/Complete
- ✅ قائمة المحادثات
- ✅ ملف شخصي + Logout
- ✅ تتبع GPS (foreground)
- ⚠️ تتبع GPS في الخلفية: محتاج إعدادات إضافية في `flutter_background_service` (راجع `services/tracking_service.dart`)

## الميزات الناقصة (هتنفذ بعد التثبيت)

- 📷 شاشة الكاميرا للسيلفي (موجودة في الـ Backend، محتاج تكاملها بـ image_picker)
- 🗺️ Google Maps الفعلية (محتاج Google Maps API key)
- 💬 شاشة المحادثة الفردية + WebSocket للـ real-time
- 🌴 شاشات الإجازات
- 🔔 Firebase Cloud Messaging للـ Push Notifications
- 🌍 تبديل اللغة عربي/إنجليزي

## Troubleshooting

**`Connection refused`**: تأكد إن الـ Backend شغال على `python manage.py runserver`.

**على Android Emulator**: لازم `baseUrl` يكون `http://10.0.2.2:8000` (مش `localhost`).

**Permissions على Android 13+**: التطبيق هيطلب صلاحيات الموقع والكاميرا أول مرة. لو رفضتها، شيلهم من إعدادات الجهاز > التطبيق.
