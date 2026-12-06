# سَكينة | SAKINAH
**رفيقك إلى الطمأنينة والإيمان**

Package: `com.gumah.sakinah` • Version: `1.0.0+1` • Flutter / Dart • RTL Arabic

## الحالة الحالية (v1.0.0 — الإصدار الأول)
### ما هو منفَّذ
- Splash متحرك + Onboarding من 3 شاشات (زخارف هندسية متحركة، Glassmorphism).
- الرئيسية: التاريخ الهجري والميلادي، مواقيت الصلاة، الصلاة القادمة والعد التنازلي، آية اليوم، ذكر اليوم، متابعة القراءة.
- القرآن: 114 سورة بالرسم العثماني (AlQuran Cloud)، بحث، حجم الخط، حفظ موضع القراءة، نسخ الآية، تخزين دون اتصال بعد أول تحميل مع التحقق من عدد الآيات.
- الأذكار: مجموعة مختارة بمصادرها (صحيحة/حسنة) مع عدّاد وتقدّم يومي.
- المسبحة: خرزات، حلقة تقدّم، أهداف، تراجع، اهتزاز، إحصاء يومي، تعمل دون إنترنت.
- صدقة جارية ودعاء (نصوص قابلة للتعديل + أدعية مخصصة)، الإعدادات (مظهر، موقع، طريقة حساب)، حول التطبيق.

### غير منفَّذ بعد (لا توجد بيانات وهمية بدلاً منها)
التفسير، الصوتيات والقراء، الحديث، القصص، القبلة، الإشعارات والأذان، التنزيلات، المساعد الذكي (يحتاج Backend)، مصحف الصور، مشاركة الآيات كصور، الراديو، الإنجليزية. كل قسم يحتاج مصدر بيانات مرخّصاً ومُختبَراً قبل إضافته.

## التشغيل
```bash
bash tool/bootstrap_platforms.sh   # يولّد android/ و ios/ ويضبط com.gumah.sakinah والإذن INTERNET
flutter pub get
dart run flutter_launcher_icons
flutter run
```
> مجلدا `android/` و`ios/` يُولَّدان بقوالب Flutter الرسمية لأن المشروع سُلّم دون SDK. الـ Workflows تفعل ذلك تلقائياً.

## البناء
```bash
flutter build apk --release --split-per-abi   # arm64-v8a / armeabi-v7a / x86_64
flutter build apk --release                   # universal
flutter build appbundle --release             # AAB
flutter build ios --release --no-codesign     # iOS غير موقّع
```

## GitHub Actions (`.github/workflows`)
- `android-build.yml`: analyze + test + APK (arm64, armv7, universal) + AAB، رفع Artifacts، وRelease عند وسم `v*`.
- `ios-build.yml`: بناء iOS على macOS وإنتاج `sakinah-unsigned.ipa`.
- `quality-check.yml`: فحص الأسرار، analyze، test، بناء debug.

### التوقيع
- Android: البناء الحالي يستخدم مفتاح debug (صالح للتجربة فقط). للنشر في Google Play أضف keystore عبر GitHub Secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) وعدّل `android/app/build.gradle`.
- iOS: الـ IPA غير موقّع. التوزيع يتطلب حساب Apple Developer وشهادة وProvisioning Profile عبر Secrets.

## مصادر البيانات
AlQuran Cloud API (نص القرآن) • Aladhan API (المواقيت) • الأذكار: كتب السنة المذكورة في كل ذكر.

## الخصوصية
لا يجمع التطبيق بيانات شخصية. تُحفظ الإعدادات والتقدّم محلياً على الجهاز.

Developed with care by Gumah Alajaj.
