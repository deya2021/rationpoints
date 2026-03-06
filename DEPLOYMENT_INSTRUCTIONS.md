# 🚀 تعليمات نشر Firebase للإنتاج

## ✅ الملفات الجاهزة

جميع ملفات Firebase جاهزة للنشر:

```
✅ .firebaserc                      - تكوين المشروع
✅ firebase.json                    - تكوين النشر
✅ firestore_production.rules       - قواعد أمان Firestore
✅ firestore.indexes.json           - فهارس Firestore
✅ functions/index.js               - Cloud Functions (النسخة المحصنة)
✅ functions/package.json           - Dependencies
✅ functions/node_modules/          - مثبتة ✓
✅ functions/firebase-admin-sdk.json - مفتاح الإدارة
✅ android/app/google-services.json - تكوين Android
✅ lib/firebase/firebase_options.dart - تكوين Flutter
```

---

## 📋 خطوات النشر

### 1️⃣ تسجيل الدخول إلى Firebase CLI

```bash
# في Terminal على جهازك (داخل مجلد المشروع):
firebase login

# تأكيد المشروع النشط:
firebase use rationpoints-production

# التحقق من المشروع:
firebase projects:list
```

### 2️⃣ نشر Firestore Security Rules

```bash
firebase deploy --only firestore:rules
```

**النتيجة المتوقعة:**
```
✔  Deploy complete!

Project Console: https://console.firebase.google.com/project/rationpoints-production/firestore
```

### 3️⃣ نشر Cloud Functions

```bash
firebase deploy --only functions
```

**النتيجة المتوقعة:**
```
✔  functions[onOrderCreated(us-central1)]: Successful create operation.
✔  functions[awardBonusPoints(us-central1)]: Successful create operation.

Deploy complete!
Functions deployed:
- onOrderCreated: https://us-central1-rationpoints-production.cloudfunctions.net/onOrderCreated
- awardBonusPoints: https://us-central1-rationpoints-production.cloudfunctions.net/awardBonusPoints
```

### 4️⃣ نشر كل شيء معاً (اختياري)

```bash
firebase deploy
```

---

## 🔍 التحقق من النشر

### التحقق من Firestore Rules:

```bash
# عرض القواعد المنشورة
firebase firestore:rules:list

# أو في Firebase Console:
# https://console.firebase.google.com/project/rationpoints-production/firestore/rules
```

### التحقق من Cloud Functions:

```bash
# عرض Functions المنشورة
firebase functions:list

# عرض Logs
firebase functions:log

# أو في Firebase Console:
# https://console.firebase.google.com/project/rationpoints-production/functions
```

---

## ⚙️ إعدادات إضافية (مهمة)

### 1. تعيين Admin Users

يجب تعيين صلاحيات Admin للمستخدمين المخولين يدوياً:

```bash
# طريقة 1: استخدام Firebase Console
# 1. اذهب إلى: Authentication → Users
# 2. انسخ UID المستخدم الذي تريد جعله Admin
# 3. افتح Firestore → users → [UID]
# 4. أضف حقل: isAdmin = true

# طريقة 2: استخدام Firebase CLI
firebase functions:shell

# ثم في Shell:
const admin = require('firebase-admin');
admin.auth().setCustomUserClaims('USER_UID_HERE', { isAdmin: true });
```

### 2. تفعيل Firebase App Check (موصى به)

```bash
# في Firebase Console:
# 1. اذهب إلى: Build → App Check
# 2. فعّل للتطبيق: Android app
# 3. اختر: Play Integrity (للإنتاج) أو reCAPTCHA (للاختبار)
# 4. أضف SHA-256 للتطبيق في Project Settings
```

### 3. ضبط تنبيهات الميزانية

```bash
# في Firebase Console:
# 1. اذهب إلى: ⚙️ Project Settings → Usage and billing
# 2. اضبط: Budget alerts
#    مثال: تنبيه عند $10، $25، $50
# 3. اضبط: Daily spending limit (اختياري)
```

---

## 🧪 اختبار الإنتاج

### اختبار Phone Authentication:

1. افتح التطبيق
2. سجل دخول برقم حقيقي
3. أدخل OTP
4. أكمل الملف الشخصي
5. تأكد من إنشاء مستند في `users` collection

### اختبار Cloud Functions:

1. أنشئ طلب في التطبيق
2. تحقق من Firestore أن:
   - `total_points_earned` تم حسابه
   - `users/{uid}/pointsBalance` تم تحديثه
   - تم إنشاء `transactions` record
3. راجع Logs:
   ```bash
   firebase functions:log --only onOrderCreated
   ```

### اختبار Admin Panel:

1. سجل دخول بحساب Admin
2. تأكد من ظهور لوحة التحكم
3. جرّب إضافة منتج
4. جرّب تحديث حالة طلب
5. جرّب منح نقاط إضافية

---

## ⚠️ ملاحظات أمان مهمة

```
❌ لا تشارك firebase-admin-sdk.json مع أحد
❌ لا ترفع firebase-admin-sdk.json على GitHub
✅ احتفظ بنسخة احتياطية آمنة
✅ تأكد من .gitignore يحتوي على:
   functions/firebase-admin-sdk.json
   android/app/google-services.json (اختياري)
```

---

## 📊 مراقبة الاستخدام

### تحقق من Usage يومياً (أول أسبوع):

```
🔹 Firestore Reads/Writes
   Console → Firestore Database → Usage

🔹 Cloud Functions Invocations
   Console → Functions → Usage

🔹 Authentication Users
   Console → Authentication → Usage

🔹 Billing
   Console → Usage and billing
```

---

## 🆘 استكشاف الأخطاء

### خطأ: "Permission denied"

```bash
# تأكد من أنك مسجل الدخول:
firebase login --reauth

# تأكد من المشروع الصحيح:
firebase use rationpoints-production
```

### خطأ: "Functions deployment failed"

```bash
# تأكد من Dependencies مثبتة:
cd functions && npm install

# تأكد من Node.js 18:
node --version

# جرّب النشر بـ verbose:
firebase deploy --only functions --debug
```

### خطأ: "Firestore rules invalid"

```bash
# تحقق من صحة القواعد:
firebase firestore:rules:list

# جرّب النشر بـ verbose:
firebase deploy --only firestore:rules --debug
```

---

## ✅ تأكيد النشر الناجح

بعد النشر، تأكد من:

- [ ] Firestore Rules منشورة (تحقق في Console)
- [ ] Cloud Functions تعمل (تحقق في Console → Functions)
- [ ] التطبيق يتصل بالإنتاج (ليس Emulators)
- [ ] Phone Authentication يعمل
- [ ] إنشاء الطلبات يعمل
- [ ] حساب النقاط يعمل
- [ ] Admin Panel يعمل
- [ ] Logs نظيفة بدون أخطاء

---

**Project**: RationPoints Production  
**Firebase Project ID**: rationpoints-production  
**Last Updated**: December 2024
