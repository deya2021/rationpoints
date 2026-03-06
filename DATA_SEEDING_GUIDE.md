# 📊 دليل رفع البيانات التجريبية - RationPoints

**آخر تحديث**: ديسمبر 2024

---

## 📋 نظرة عامة

هذا الدليل يشرح كيفية رفع بيانات المنتجات التجريبية وإعدادات التطبيق إلى Firestore للإنتاج.

---

## 🎯 ما سيتم رفعه

### 1. **20 منتجاً تجريبياً**
البيانات تتضمن منتجات متنوعة:
- أرز، زيوت، سكر، دقيق
- معكرونة، طماطم مركزة، حليب
- بقوليات (عدس، حمص، فول)
- مشروبات (شاي، قهوة)
- معلبات (تونة، فول مدمس)
- منتجات أخرى (عسل، زيتون، بهارات)

**لكل منتج:**
- ✅ الاسم بالعربية والفرنسية
- ✅ الوصف بالعربية والفرنسية
- ✅ السعر (بالسنت)
- ✅ النقاط لكل وحدة
- ✅ رابط صورة (من Unsplash)
- ✅ الفئة والكمية المتاحة

### 2. **Configuration Document**
الإعدادات الأساسية للتطبيق:
- ✅ الحد الأدنى للطلب: 500 DZD
- ✅ الحد الأقصى للعناصر: 50 عنصر
- ✅ نسبة النقاط: 1 نقطة لكل 1 DZD
- ✅ تحويل النقاط: 100 نقطة = 1 DZD
- ✅ الحد الأدنى للاستبدال: 1,000 نقطة
- ✅ الخصم الأقصى: 50%
- ✅ صلاحية النقاط: 365 يوم

---

## 🚀 المتطلبات الأولية

### 1. تأكد من Firebase Setup
```bash
# تحقق من وجود ملف firebase-admin-sdk.json
ls -la functions/firebase-admin-sdk.json

# يجب أن ترى:
# -rw-r--r-- 1 user user 2409 Dec XX XX:XX functions/firebase-admin-sdk.json
```

### 2. تثبيت firebase-admin (إذا لم يكن مثبتاً)
```bash
pip install firebase-admin==7.1.0
```

### 3. تسجيل الدخول إلى Firebase (اختياري للتحقق)
```bash
firebase login
firebase use rationpoints-production
```

---

## 📦 طريقة الاستخدام

### الطريقة 1: تشغيل مباشر (موصى به)

```bash
# من مجلد المشروع الرئيسي:
python3 seed_products.py
```

**النتيجة المتوقعة:**
```
======================================================================
  🔥 RationPoints - Data Seeding Script
  📊 رفع بيانات المنتجات والإعدادات إلى Firestore
======================================================================
✅ تم الاتصال بـ Firebase بنجاح

📦 بدء رفع المنتجات...
  ✅ أرز بسمتي (prod_001)
  ✅ زيت زيتون (prod_002)
  ✅ سكر أبيض (prod_003)
  ...
  ✅ بهارات مشكلة (prod_020)

📊 النتيجة: 20 نجح، 0 فشل

⚙️ بدء رفع Configuration...
  ✅ Configuration تم رفعها بنجاح

======================================================================
  📊 ملخص النتائج:
  ✅ المنتجات: 20/20
  ✅ Configuration: نجح

  🎉 تم رفع جميع البيانات بنجاح!
  💡 يمكنك الآن استخدام التطبيق مع البيانات التجريبية
======================================================================
```

### الطريقة 2: تشغيل بصلاحيات Python3

```bash
./seed_products.py
```

---

## 🔍 التحقق من النجاح

### في Firebase Console:

1. **التحقق من المنتجات:**
   ```
   https://console.firebase.google.com/project/rationpoints-production/firestore
   
   ↪️ اذهب إلى: Firestore Database
   ↪️ Collection: products
   ↪️ يجب أن ترى 20 منتجاً:
      - prod_001 (أرز بسمتي)
      - prod_002 (زيت زيتون)
      - ...
      - prod_020 (بهارات مشكلة)
   ```

2. **التحقق من Configuration:**
   ```
   ↪️ Collection: configuration
   ↪️ Document: app_config
   ↪️ يجب أن ترى جميع الإعدادات:
      - min_order_value_cents: 50000
      - max_items_per_order: 50
      - points_per_currency_unit: 1
      - ...
   ```

### في التطبيق:

1. افتح التطبيق
2. سجّل دخول
3. اذهب إلى صفحة المنتجات
4. ✅ يجب أن ترى 20 منتجاً مع الصور والأوصاف

---

## ⚠️ استكشاف الأخطاء

### خطأ: "firebase-admin غير مثبت"
```bash
# الحل:
pip install firebase-admin==7.1.0
```

### خطأ: "firebase-admin-sdk.json غير موجود"
```bash
# تحقق من المسار:
ls -la functions/firebase-admin-sdk.json

# إذا كان غير موجود:
# 1. تأكد من أنك رفعت الملف في خطوة Firebase Setup
# 2. تأكد من اسم الملف الصحيح
```

### خطأ: "فشل الاتصال بـ Firebase"
```bash
# الأسباب المحتملة:
1. مشكلة في الاتصال بالإنترنت
2. ملف firebase-admin-sdk.json غير صحيح
3. Project ID غير صحيح

# الحل:
# راجع ملف firebase-admin-sdk.json وتأكد من:
# - project_id: "rationpoints-production"
# - private_key موجود
```

### خطأ: "Permission denied"
```bash
# تأكد من صلاحيات firebase-admin-sdk.json:
# يجب أن يكون لديه صلاحيات Firebase Admin

# راجع في Firebase Console:
# Project Settings → Service Accounts
# تأكد من أن Service Account نشط
```

---

## 🔄 إعادة الرفع (إذا لزم الأمر)

إذا كنت تريد تحديث البيانات أو إعادة رفعها:

```bash
# سيُستبدل كل المنتجات الموجودة بالبيانات الجديدة
python3 seed_products.py
```

**ملاحظة:** Script يستخدم `set()` الذي يستبدل البيانات الموجودة.

---

## 🎨 تخصيص البيانات

### إضافة منتجات جديدة:

1. افتح `seed_products.py`
2. أضف منتجاً جديداً في قائمة `PRODUCTS`:

```python
{
    "id": "prod_021",
    "name_ar": "اسم المنتج بالعربية",
    "name_fr": "Nom du produit",
    "description_ar": "وصف المنتج بالعربية",
    "description_fr": "Description du produit",
    "price_cents": 50000,  # 500 DZD
    "unit_label_ar": "كيس 5 كغ",
    "unit_label_fr": "Sac 5kg",
    "points_per_unit": 50,
    "image_url": "https://images.unsplash.com/photo-xxxxx?w=400",
    "category": "grains",
    "is_active": True,
    "stock_quantity": 100,
    "created_at": firestore.SERVER_TIMESTAMP,
    "updated_at": firestore.SERVER_TIMESTAMP
}
```

3. احفظ الملف وأعد تشغيل Script

### تعديل Configuration:

1. افتح `seed_products.py`
2. عدّل قيم `CONFIGURATION` حسب الحاجة
3. أعد تشغيل Script

---

## 📊 البيانات المتاحة

### الفئات (Categories):
- `grains` - حبوب (أرز، دقيق، كسكس)
- `oils` - زيوت (زيتون، عباد الشمس)
- `sugars` - سكريات
- `pasta` - معكرونة
- `canned` - معلبات
- `dairy` - ألبان
- `legumes` - بقوليات
- `beverages` - مشروبات
- `pickles` - مخللات
- `sauces` - صلصات
- `spices` - بهارات
- `sweeteners` - محليات طبيعية

### نطاق الأسعار:
- أرخص: 180 DZD (معكرونة)
- أغلى: 750 DZD (عسل طبيعي)
- متوسط: ~420 DZD

### النقاط:
- 18 - 75 نقطة لكل منتج
- تعتمد على السعر (1 نقطة لكل 10 DZD)

---

## 💡 نصائح

### استخدام الصور:
- الصور الحالية من Unsplash (مجانية)
- يمكنك استبدالها بصور منتجاتك الفعلية
- رفع الصور على Firebase Storage
- تحديث `image_url` في البيانات

### إدارة المخزون:
- `stock_quantity` تُحدّث تلقائياً عند الطلب
- يمكنك تعديل الكميات يدوياً في Firestore
- أو إضافة منتجات جديدة

### تعطيل/تفعيل المنتجات:
```javascript
// في Firestore Console:
products/prod_001/is_active = false  // إخفاء المنتج
products/prod_001/is_active = true   // إظهار المنتج
```

---

## 📁 الملفات ذات الصلة

```
flutter_app/
├── seed_products.py              # Script الرفع الرئيسي
├── seed_data_products.json       # بيانات JSON قديمة (مرجع)
├── seed_data_configuration.json  # Configuration قديمة (مرجع)
├── functions/
│   └── firebase-admin-sdk.json   # مفتاح Firebase Admin (مطلوب)
└── DATA_SEEDING_GUIDE.md         # هذا الملف
```

---

## 🚀 الخطوات التالية

بعد رفع البيانات التجريبية:

1. ✅ اختبر التطبيق مع البيانات الجديدة
2. ✅ تحقق من عرض المنتجات بشكل صحيح
3. ✅ اختبر إضافة منتجات للعربة
4. ✅ اختبر إنشاء طلب وحساب النقاط
5. ✅ راجع Admin Panel للتأكد من البيانات

---

## ❓ الدعم

إذا واجهت أي مشاكل:
- راجع قسم "استكشاف الأخطاء" أعلاه
- تحقق من Firebase Console Logs
- تأكد من صلاحيات Firebase Admin SDK

---

**Project**: RationPoints  
**Firebase Project**: rationpoints-production  
**Status**: ✅ Ready for Data Seeding

---

© 2024 RationPoints. جميع الحقوق محفوظة.
