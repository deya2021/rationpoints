import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// The application name
  ///
  /// In ar, this message translates to:
  /// **'نقاط الحصص'**
  String get appName;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً'**
  String get welcome;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phone;

  /// No description provided for @phoneNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get phoneNumber;

  /// No description provided for @enterPhone.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم هاتفك'**
  String get enterPhone;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرمز'**
  String get sendCode;

  /// No description provided for @verifyCode.
  ///
  /// In ar, this message translates to:
  /// **'تحقق من الرمز'**
  String get verifyCode;

  /// No description provided for @enterCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز التحقق'**
  String get enterCode;

  /// No description provided for @verify.
  ///
  /// In ar, this message translates to:
  /// **'تحقق'**
  String get verify;

  /// No description provided for @resendCode.
  ///
  /// In ar, this message translates to:
  /// **'إعادة إرسال الرمز'**
  String get resendCode;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @city.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get city;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @householdSize.
  ///
  /// In ar, this message translates to:
  /// **'عدد أفراد الأسرة'**
  String get householdSize;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @catalog.
  ///
  /// In ar, this message translates to:
  /// **'المتجر'**
  String get catalog;

  /// No description provided for @products.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get products;

  /// No description provided for @productDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المنتج'**
  String get productDetails;

  /// No description provided for @price.
  ///
  /// In ar, this message translates to:
  /// **'السعر'**
  String get price;

  /// No description provided for @points.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get points;

  /// No description provided for @pointsPerUnit.
  ///
  /// In ar, this message translates to:
  /// **'نقاط لكل وحدة'**
  String get pointsPerUnit;

  /// No description provided for @addToCart.
  ///
  /// In ar, this message translates to:
  /// **'أضف إلى السلة'**
  String get addToCart;

  /// No description provided for @outOfStock.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get outOfStock;

  /// No description provided for @cart.
  ///
  /// In ar, this message translates to:
  /// **'السلة'**
  String get cart;

  /// No description provided for @emptyCart.
  ///
  /// In ar, this message translates to:
  /// **'السلة فارغة'**
  String get emptyCart;

  /// No description provided for @quantity.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get quantity;

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get remove;

  /// No description provided for @subtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get subtotal;

  /// No description provided for @discount.
  ///
  /// In ar, this message translates to:
  /// **'الخصم'**
  String get discount;

  /// No description provided for @total.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get total;

  /// No description provided for @checkout.
  ///
  /// In ar, this message translates to:
  /// **'الدفع'**
  String get checkout;

  /// No description provided for @placeOrder.
  ///
  /// In ar, this message translates to:
  /// **'تقديم الطلب'**
  String get placeOrder;

  /// No description provided for @orders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get orders;

  /// No description provided for @orderHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل الطلبات'**
  String get orderHistory;

  /// No description provided for @orderDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get orderDetails;

  /// No description provided for @orderNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get orderNumber;

  /// No description provided for @orderDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الطلب'**
  String get orderDate;

  /// No description provided for @orderStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب'**
  String get orderStatus;

  /// No description provided for @pending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get pending;

  /// No description provided for @preparing.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحضير'**
  String get preparing;

  /// No description provided for @outForDelivery.
  ///
  /// In ar, this message translates to:
  /// **'في طريق التسليم'**
  String get outForDelivery;

  /// No description provided for @completed.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get completed;

  /// No description provided for @cancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get cancelled;

  /// No description provided for @wallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get wallet;

  /// No description provided for @pointsBalance.
  ///
  /// In ar, this message translates to:
  /// **'رصيد النقاط'**
  String get pointsBalance;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalance;

  /// No description provided for @transactions.
  ///
  /// In ar, this message translates to:
  /// **'المعاملات'**
  String get transactions;

  /// No description provided for @transactionHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل المعاملات'**
  String get transactionHistory;

  /// No description provided for @earned.
  ///
  /// In ar, this message translates to:
  /// **'مكتسب'**
  String get earned;

  /// No description provided for @redeemed.
  ///
  /// In ar, this message translates to:
  /// **'مستبدل'**
  String get redeemed;

  /// No description provided for @pointsEarned.
  ///
  /// In ar, this message translates to:
  /// **'النقاط المكتسبة'**
  String get pointsEarned;

  /// No description provided for @pointsRedeemed.
  ///
  /// In ar, this message translates to:
  /// **'النقاط المستردة'**
  String get pointsRedeemed;

  /// No description provided for @redemption.
  ///
  /// In ar, this message translates to:
  /// **'الاستبدال'**
  String get redemption;

  /// No description provided for @redeemPoints.
  ///
  /// In ar, this message translates to:
  /// **'استبدال النقاط'**
  String get redeemPoints;

  /// No description provided for @minRedemption.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للاستبدال'**
  String get minRedemption;

  /// No description provided for @redeemAsDiscount.
  ///
  /// In ar, this message translates to:
  /// **'استبدال كخصم'**
  String get redeemAsDiscount;

  /// No description provided for @requestCashout.
  ///
  /// In ar, this message translates to:
  /// **'طلب صرف نقدي'**
  String get requestCashout;

  /// No description provided for @redemptionSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستبدال بنجاح'**
  String get redemptionSuccess;

  /// No description provided for @redemptionSuccessMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم استبدال نقاطك بنجاح'**
  String get redemptionSuccessMessage;

  /// No description provided for @redemptionConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستبدال'**
  String get redemptionConfirmation;

  /// No description provided for @redemptionInfo.
  ///
  /// In ar, this message translates to:
  /// **'معلومات الاستبدال'**
  String get redemptionInfo;

  /// No description provided for @insufficientPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط غير كافية'**
  String get insufficientPoints;

  /// No description provided for @needMorePoints.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج إلى'**
  String get needMorePoints;

  /// No description provided for @morePoints.
  ///
  /// In ar, this message translates to:
  /// **'نقطة إضافية'**
  String get morePoints;

  /// No description provided for @conversionRate.
  ///
  /// In ar, this message translates to:
  /// **'معدل التحويل'**
  String get conversionRate;

  /// No description provided for @selectAmount.
  ///
  /// In ar, this message translates to:
  /// **'اختر المبلغ'**
  String get selectAmount;

  /// No description provided for @youWillReceive.
  ///
  /// In ar, this message translates to:
  /// **'ستحصل على'**
  String get youWillReceive;

  /// No description provided for @confirmRedemption.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستبدال'**
  String get confirmRedemption;

  /// No description provided for @currencyReceived.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get currencyReceived;

  /// No description provided for @newBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الجديد'**
  String get newBalance;

  /// No description provided for @backToWallet.
  ///
  /// In ar, this message translates to:
  /// **'العودة إلى المحفظة'**
  String get backToWallet;

  /// No description provided for @balance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get balance;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @noTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد معاملات حتى الآن'**
  String get noTransactions;

  /// No description provided for @tapToViewOrder.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لعرض تفاصيل الطلب'**
  String get tapToViewOrder;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @french.
  ///
  /// In ar, this message translates to:
  /// **'الفرنسية'**
  String get french;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'الإنجليزية'**
  String get english;

  /// No description provided for @changeLanguage.
  ///
  /// In ar, this message translates to:
  /// **'تغيير اللغة'**
  String get changeLanguage;

  /// No description provided for @error.
  ///
  /// In ar, this message translates to:
  /// **'خطأ'**
  String get error;

  /// No description provided for @success.
  ///
  /// In ar, this message translates to:
  /// **'نجاح'**
  String get success;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جار التحميل...'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسناً'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In ar, this message translates to:
  /// **'نعم'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get no;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @deliveryAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان التسليم'**
  String get deliveryAddress;

  /// No description provided for @paymentMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get paymentMethod;

  /// No description provided for @cashOnDelivery.
  ///
  /// In ar, this message translates to:
  /// **'الدفع عند الاستلام'**
  String get cashOnDelivery;

  /// No description provided for @orderConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get orderConfirmation;

  /// No description provided for @orderPlacedSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم تقديم الطلب بنجاح'**
  String get orderPlacedSuccess;

  /// Points that will be earned
  ///
  /// In ar, this message translates to:
  /// **'ستكسب {points} نقطة'**
  String pointsWillEarn(int points);

  /// Currency amount
  ///
  /// In ar, this message translates to:
  /// **'{amount} وحدة'**
  String currency(num amount);

  /// Points value
  ///
  /// In ar, this message translates to:
  /// **'{points} نقطة'**
  String pointsValue(int points);

  /// No description provided for @searchProducts.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن المنتجات'**
  String get searchProducts;

  /// No description provided for @noProductsFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على منتجات'**
  String get noProductsFound;

  /// No description provided for @viewDetails.
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get viewDetails;

  /// No description provided for @unit.
  ///
  /// In ar, this message translates to:
  /// **'وحدة'**
  String get unit;

  /// Points to be earned
  ///
  /// In ar, this message translates to:
  /// **'ستكسب {points} نقطة'**
  String youWillEarn(int points);

  /// No description provided for @cartSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص السلة'**
  String get cartSummary;

  /// Number of items in cart
  ///
  /// In ar, this message translates to:
  /// **'{count} منتج في السلة'**
  String itemsInCart(int count);

  /// No description provided for @proceedToCheckout.
  ///
  /// In ar, this message translates to:
  /// **'متابعة إلى الدفع'**
  String get proceedToCheckout;

  /// No description provided for @continueShopping.
  ///
  /// In ar, this message translates to:
  /// **'متابعة التسوق'**
  String get continueShopping;

  /// No description provided for @removeFromCart.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من السلة'**
  String get removeFromCart;

  /// No description provided for @updateQuantity.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الكمية'**
  String get updateQuantity;

  /// Minimum order value message
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى للطلب {amount} {currency}'**
  String minOrderValue(num amount, String currency);

  /// Maximum items exceeded message
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت الحد الأقصى {max} منتج'**
  String maxItemsExceeded(int max);

  /// Total items count
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المنتجات: {count}'**
  String totalItems(int count);

  /// No description provided for @addedToCart.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإضافة إلى السلة'**
  String get addedToCart;

  /// No description provided for @removedFromCart.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإزالة من السلة'**
  String get removedFromCart;

  /// No description provided for @cartCleared.
  ///
  /// In ar, this message translates to:
  /// **'تم إفراغ السلة'**
  String get cartCleared;

  /// No description provided for @clearCart.
  ///
  /// In ar, this message translates to:
  /// **'إفراغ السلة'**
  String get clearCart;

  /// No description provided for @confirmClearCart.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد إفراغ السلة؟'**
  String get confirmClearCart;

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @checkoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'إتمام الطلب'**
  String get checkoutTitle;

  /// No description provided for @orderSummary.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الطلب'**
  String get orderSummary;

  /// No description provided for @editAddress.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العنوان'**
  String get editAddress;

  /// No description provided for @confirmOrder.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب'**
  String get confirmOrder;

  /// No description provided for @placingOrder.
  ///
  /// In ar, this message translates to:
  /// **'جار تقديم الطلب...'**
  String get placingOrder;

  /// No description provided for @orderCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الطلب بنجاح'**
  String get orderCreated;

  /// No description provided for @orderCreationFailed.
  ///
  /// In ar, this message translates to:
  /// **'فشل إنشاء الطلب'**
  String get orderCreationFailed;

  /// No description provided for @addressRequired.
  ///
  /// In ar, this message translates to:
  /// **'العنوان مطلوب'**
  String get addressRequired;

  /// No description provided for @minOrderNotMet.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم الوصول للحد الأدنى للطلب'**
  String get minOrderNotMet;

  /// No description provided for @maxQuantityExceeded.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت الحد الأقصى للكمية'**
  String get maxQuantityExceeded;

  /// Number of items
  ///
  /// In ar, this message translates to:
  /// **'{count} منتج'**
  String itemsCount(int count);

  /// No description provided for @orderConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد طلبك'**
  String get orderConfirmed;

  /// No description provided for @orderIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب'**
  String get orderIdLabel;

  /// No description provided for @pointsWillBeAdded.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إضافة النقاط قريباً'**
  String get pointsWillBeAdded;

  /// No description provided for @goToOrders.
  ///
  /// In ar, this message translates to:
  /// **'الذهاب إلى الطلبات'**
  String get goToOrders;

  /// No description provided for @thankYouForOrder.
  ///
  /// In ar, this message translates to:
  /// **'شكراً لطلبك!'**
  String get thankYouForOrder;

  /// No description provided for @myOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myOrders;

  /// No description provided for @noOrders.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get noOrders;

  /// No description provided for @noOrdersDescription.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك أي طلبات حتى الآن'**
  String get noOrdersDescription;

  /// No description provided for @startShopping.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ التسوق'**
  String get startShopping;

  /// No description provided for @orderCreatedAt.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإنشاء'**
  String get orderCreatedAt;

  /// No description provided for @orderTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلب'**
  String get orderTotal;

  /// No description provided for @orderPoints.
  ///
  /// In ar, this message translates to:
  /// **'النقاط المكتسبة'**
  String get orderPoints;

  /// No description provided for @itemsOrdered.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات المطلوبة'**
  String get itemsOrdered;

  /// No description provided for @unitPrice.
  ///
  /// In ar, this message translates to:
  /// **'سعر الوحدة'**
  String get unitPrice;

  /// No description provided for @lineTotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع'**
  String get lineTotal;

  /// Number of items in order
  ///
  /// In ar, this message translates to:
  /// **'{count} منتج'**
  String orderItemsCount(int count);

  /// No description provided for @pointsProcessing.
  ///
  /// In ar, this message translates to:
  /// **'جار معالجة النقاط...'**
  String get pointsProcessing;

  /// No description provided for @orderTotalPrice.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي السعر'**
  String get orderTotalPrice;

  /// No description provided for @orderTotalPoints.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي النقاط'**
  String get orderTotalPoints;

  /// No description provided for @adminDashboard.
  ///
  /// In ar, this message translates to:
  /// **'لوحة تحكم المسؤول'**
  String get adminDashboard;

  /// No description provided for @adminDashboardSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة نظام نقاط الحصص'**
  String get adminDashboardSubtitle;

  /// No description provided for @welcomeAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، مسؤول'**
  String get welcomeAdmin;

  /// No description provided for @adminFeatures.
  ///
  /// In ar, this message translates to:
  /// **'ميزات المسؤول'**
  String get adminFeatures;

  /// No description provided for @admin.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get admin;

  /// No description provided for @adminAccessRequired.
  ///
  /// In ar, this message translates to:
  /// **'يتطلب وصول المسؤول'**
  String get adminAccessRequired;

  /// No description provided for @accessDenied.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الوصول'**
  String get accessDenied;

  /// No description provided for @productManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المنتجات'**
  String get productManagement;

  /// No description provided for @manageProducts.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المنتجات'**
  String get manageProducts;

  /// No description provided for @addProduct.
  ///
  /// In ar, this message translates to:
  /// **'إضافة منتج'**
  String get addProduct;

  /// No description provided for @editProduct.
  ///
  /// In ar, this message translates to:
  /// **'تعديل منتج'**
  String get editProduct;

  /// No description provided for @productName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المنتج'**
  String get productName;

  /// No description provided for @productAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة المنتج بنجاح'**
  String get productAdded;

  /// No description provided for @productUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث المنتج بنجاح'**
  String get productUpdated;

  /// No description provided for @productDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المنتج بنجاح'**
  String get productDeleted;

  /// No description provided for @noProducts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد منتجات'**
  String get noProducts;

  /// No description provided for @addFirstProduct.
  ///
  /// In ar, this message translates to:
  /// **'أضف منتجك الأول'**
  String get addFirstProduct;

  /// No description provided for @confirmDelete.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحذف'**
  String get confirmDelete;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من حذف هذا المنتج؟'**
  String get deleteProductConfirm;

  /// No description provided for @fillRequiredFields.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء ملء جميع الحقول المطلوبة'**
  String get fillRequiredFields;

  /// No description provided for @showInactive.
  ///
  /// In ar, this message translates to:
  /// **'إظهار غير النشط'**
  String get showInactive;

  /// No description provided for @hideInactive.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء غير النشط'**
  String get hideInactive;

  /// No description provided for @stock.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get stock;

  /// No description provided for @imageUrl.
  ///
  /// In ar, this message translates to:
  /// **'رابط الصورة'**
  String get imageUrl;

  /// No description provided for @description.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get description;

  /// No description provided for @orderMonitoring.
  ///
  /// In ar, this message translates to:
  /// **'مراقبة الطلبات'**
  String get orderMonitoring;

  /// No description provided for @manageOrders.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الطلبات'**
  String get manageOrders;

  /// No description provided for @allOrders.
  ///
  /// In ar, this message translates to:
  /// **'جميع الطلبات'**
  String get allOrders;

  /// No description provided for @totalOrders.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلبات'**
  String get totalOrders;

  /// No description provided for @revenue.
  ///
  /// In ar, this message translates to:
  /// **'الإيرادات'**
  String get revenue;

  /// No description provided for @customer.
  ///
  /// In ar, this message translates to:
  /// **'العميل'**
  String get customer;

  /// No description provided for @startPreparing.
  ///
  /// In ar, this message translates to:
  /// **'بدء التحضير'**
  String get startPreparing;

  /// No description provided for @markCompleted.
  ///
  /// In ar, this message translates to:
  /// **'وضع علامة مكتمل'**
  String get markCompleted;

  /// No description provided for @confirmCancel.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الإلغاء'**
  String get confirmCancel;

  /// No description provided for @cancelOrderConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد من إلغاء هذا الطلب؟'**
  String get cancelOrderConfirm;

  /// No description provided for @statusUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث الحالة بنجاح'**
  String get statusUpdated;

  /// No description provided for @statusManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الحالة'**
  String get statusManagement;

  /// No description provided for @orderNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على الطلب'**
  String get orderNotFound;

  /// No description provided for @orderInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات الطلب'**
  String get orderInformation;

  /// No description provided for @customerInformation.
  ///
  /// In ar, this message translates to:
  /// **'معلومات العميل'**
  String get customerInformation;

  /// No description provided for @items.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get items;

  /// No description provided for @totalEarned.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المكتسب'**
  String get totalEarned;

  /// No description provided for @userManagement.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المستخدمين'**
  String get userManagement;

  /// No description provided for @manageUsers.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المستخدمين'**
  String get manageUsers;

  /// No description provided for @noUsers.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد مستخدمون'**
  String get noUsers;

  /// No description provided for @members.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء'**
  String get members;

  /// No description provided for @totalSpent.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المنفق'**
  String get totalSpent;

  /// No description provided for @awardBonusPoints.
  ///
  /// In ar, this message translates to:
  /// **'منح نقاط إضافية'**
  String get awardBonusPoints;

  /// No description provided for @awardPoints.
  ///
  /// In ar, this message translates to:
  /// **'منح نقاط'**
  String get awardPoints;

  /// No description provided for @pointsToAward.
  ///
  /// In ar, this message translates to:
  /// **'النقاط المراد منحها'**
  String get pointsToAward;

  /// No description provided for @enterPositiveNumber.
  ///
  /// In ar, this message translates to:
  /// **'الرجاء إدخال رقم موجب'**
  String get enterPositiveNumber;

  /// No description provided for @invalidPoints.
  ///
  /// In ar, this message translates to:
  /// **'قيمة نقاط غير صالحة'**
  String get invalidPoints;

  /// No description provided for @reason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get reason;

  /// No description provided for @reasonRequired.
  ///
  /// In ar, this message translates to:
  /// **'السبب مطلوب'**
  String get reasonRequired;

  /// No description provided for @award.
  ///
  /// In ar, this message translates to:
  /// **'منح'**
  String get award;

  /// No description provided for @viewTransactions.
  ///
  /// In ar, this message translates to:
  /// **'عرض المعاملات'**
  String get viewTransactions;

  /// No description provided for @userNotFound.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على المستخدم'**
  String get userNotFound;

  /// No description provided for @user.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم'**
  String get user;

  /// No description provided for @manageConfig.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get manageConfig;

  /// No description provided for @appConfiguration.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات التطبيق'**
  String get appConfiguration;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @analytics.
  ///
  /// In ar, this message translates to:
  /// **'التحليلات والتقارير'**
  String get analytics;

  /// No description provided for @viewAnalytics.
  ///
  /// In ar, this message translates to:
  /// **'عرض الإحصاءات والتقارير'**
  String get viewAnalytics;

  /// No description provided for @ordersOverTime.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات عبر الوقت'**
  String get ordersOverTime;

  /// No description provided for @revenueByDay.
  ///
  /// In ar, this message translates to:
  /// **'الإيرادات حسب اليوم'**
  String get revenueByDay;

  /// No description provided for @pointsEarnedVsRedeemed.
  ///
  /// In ar, this message translates to:
  /// **'النقاط: المكتسبة مقابل المستردة'**
  String get pointsEarnedVsRedeemed;

  /// No description provided for @topProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات الأكثر مبيعاً'**
  String get topProducts;

  /// No description provided for @activeRecently.
  ///
  /// In ar, this message translates to:
  /// **'نشط مؤخراً'**
  String get activeRecently;

  /// No description provided for @timeRange.
  ///
  /// In ar, this message translates to:
  /// **'النطاق الزمني'**
  String get timeRange;

  /// No description provided for @last7Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get last7Days;

  /// No description provided for @last30Days.
  ///
  /// In ar, this message translates to:
  /// **'آخر 30 يوماً'**
  String get last30Days;

  /// No description provided for @thisYear.
  ///
  /// In ar, this message translates to:
  /// **'هذا العام'**
  String get thisYear;

  /// No description provided for @refresh.
  ///
  /// In ar, this message translates to:
  /// **'تحديث'**
  String get refresh;

  /// No description provided for @totalUsers.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المستخدمين'**
  String get totalUsers;

  /// No description provided for @activeUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون النشطون'**
  String get activeUsers;

  /// No description provided for @completedOrdersPercent.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الطلبات المكتملة'**
  String get completedOrdersPercent;

  /// No description provided for @totalRevenue.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الإيرادات'**
  String get totalRevenue;

  /// No description provided for @totalPointsEarned.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي النقاط المكتسبة'**
  String get totalPointsEarned;

  /// No description provided for @totalPointsRedeemed.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي النقاط المستردة'**
  String get totalPointsRedeemed;

  /// No description provided for @bonusPointsAwarded.
  ///
  /// In ar, this message translates to:
  /// **'تم منح النقاط الإضافية بنجاح'**
  String get bonusPointsAwarded;

  /// No description provided for @days.
  ///
  /// In ar, this message translates to:
  /// **'أيام'**
  String get days;

  /// No description provided for @ordersCount.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get ordersCount;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
