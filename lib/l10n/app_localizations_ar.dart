// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'توصيل الطعام';

  @override
  String get hello => 'مرحباً';

  @override
  String get welcomeTo => 'أهلاً بك في،';

  @override
  String get phoneLabel => 'رقم الهاتف';

  @override
  String get phoneHint => 'أدخل رقم الجوال';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get signInMobile => 'الدخول بواسطة الجوال';

  @override
  String get noAccount => 'ليس لديك حساب؟ سجل الآن';

  @override
  String get errorEmptyPhone => 'يرجى إدخال رقم الجوال';

  @override
  String get errorInvalidPhone => 'يرجى إدخال رقم جوال صحيح من 10 أرقام';

  @override
  String get errorEmptyPassword => 'يرجى إدخال كلمة المرور';

  @override
  String get errorPasswordLength => 'يجب أن تكون كلمة المرور 4 أحرف على الأقل';

  @override
  String get errorUserNotFound => 'المستخدم غير موجود';

  @override
  String get errorLoginFailed => 'فشل تسجيل الدخول. يرجى المحاولة مرة أخرى';

  @override
  String get mobileSignInTitle => 'الدخول بواسطة الجوال';

  @override
  String get enterOtpTitle => 'أدخل رمز التحقق';

  @override
  String get whatsYourNameTitle => 'ما هو اسمك؟';

  @override
  String get sendCodeSubtitle => 'سوف نرسل رمزاً لهاتفك';

  @override
  String get failedAccountCreateMsg => 'فشل إنشاء الحساب';

  @override
  String get checkSmsSubtitle => 'يرجى التحقق من الرسائل';

  @override
  String get oneMoreStepSubtitle => 'خطوة واحدة أخيرة!';

  @override
  String get invalidOTP => 'رمز التحقق غير صحيح';

  @override
  String get cancel => 'إلغاء';

  @override
  String get countryCodeLabel => 'رمز الدولة';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get sendOtpButton => 'إرسال الرمز';

  @override
  String get verifyOtpButton => 'تحقق من الرمز';

  @override
  String get continueButton => 'متابعة';

  @override
  String get errorValidMobile => 'أدخل رقم جوال صحيح';

  @override
  String get errorValidOtp => 'أدخل الرمز المكون من 4 أرقام';

  @override
  String get errorValidName => 'أدخل اسمك الكامل';

  @override
  String otpSentMessage(String mobile) {
    return 'تم إرسال الرمز إلى $mobile';
  }

  @override
  String get operationFailed => 'حدث خطأ ما، يرجى المحاولة مرة أخرى!';

  @override
  String get home => 'الرئيسية';

  @override
  String get offers => 'العروض';

  @override
  String get orders => 'الطلبات';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get settings => 'الإعدادات';

  @override
  String get noLocationSelected => 'لم يتم اختيار موقع';

  @override
  String get locationUpdateError => 'خطأ في تحديث الموقع';

  @override
  String locationUpdated(String address) {
    return 'تم تحديث الموقع: $address';
  }

  @override
  String get confirmLogout => 'تأكيد تسجيل الخروج';

  @override
  String get logoutMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get shoppingCart => 'سلة التسوق';

  @override
  String get cartEmpty => 'سلة التسوق فارغة';

  @override
  String get continueShopping => 'مواصلة التسوق';

  @override
  String itemCount(int count) {
    return '$count عناصر';
  }

  @override
  String get totalItemsPrice => 'إجمالي سعر المنتجات';

  @override
  String get deliveryFee => 'رسوم التوصيل';

  @override
  String get payableAmount => 'المبلغ المستحق';

  @override
  String get proceedToCheckout => 'إتمام عملية الشراء';

  @override
  String get unknown => 'غير معروف';

  @override
  String get deliveryDetails => 'تفاصيل التوصيل';

  @override
  String get noContactInfo => 'لا توجد معلومات اتصال';

  @override
  String get tapToSelectLocation => 'اضغط لاختيار موقع التوصيل';

  @override
  String get orderForSomeoneElse => 'الطلب لشخص آخر';

  @override
  String get recipientNameLabel => 'اسم المستلم *';

  @override
  String get recipientPhoneLabel => 'رقم هاتف المستلم *';

  @override
  String get nameRequired => 'الاسم مطلوب';

  @override
  String get phoneRequired => 'رقم الهاتف مطلوب';

  @override
  String get instructions => 'تعليمات';

  @override
  String get instructionsHint => 'أدخل أي تعليمات طهي مرغوبة';

  @override
  String get chooseChef => 'اختر طباخاً (اختياري)';

  @override
  String get tapToSelectChef => 'اضغط لاختيار طباخ (اختياري)';

  @override
  String selectedChef(String name) {
    return 'تم اختيار: $name';
  }

  @override
  String get paymentType => 'طريقة الدفع';

  @override
  String get onlinePayment => 'دفع إلكتروني';

  @override
  String get onlinePaymentSub => 'بطاقات مدى، فيزا، ماستركارد';

  @override
  String get cashOnDelivery => 'الدفع عند الاستلام';

  @override
  String get totalAmount => 'المبلغ الإجمالي';

  @override
  String get orderSuccessTitle => 'تم تقديم الطلب بنجاح!';

  @override
  String get orderSuccessMsg => 'تم تأكيد طلبك.';

  @override
  String get orderFailedTitle => 'فشل الطلب';

  @override
  String get connectionErrorTitle => 'خطأ في الاتصال';

  @override
  String get connectionErrorMsg => 'تعذر الاتصال بالخادم. يرجى التحقق من الإنترنت.';

  @override
  String get retryMsg => 'أعد المحاولة ';

  @override
  String get selectChef => 'اختر طباخاً';

  @override
  String get noChefs => 'لا يوجد طباخين متاحين حالياً';

  @override
  String get clearSelection => 'مسح الاختيار';

  @override
  String get close => 'إغلاق';

  @override
  String get ok => 'حسناً';

  @override
  String sar(String amount) {
    return '$amount ر.س';
  }

  @override
  String get user => 'مستخدم';

  @override
  String get restaurants => 'مطاعم';

  @override
  String get myOrdersBilling => 'طلباتي وفواتيري';

  @override
  String get myOrdersBillingSub => 'الطلبات، الفواتير، والإيصالات';

  @override
  String get cart => 'السلة';

  @override
  String get language => 'اللغة';

  @override
  String get termsConditions => 'الشروط والأحكام';

  @override
  String get helpSupport => 'المساعدة والدعم';

  @override
  String get contactUs => 'اتصل بنا';

  @override
  String get rateUs => 'قيمنا';

  @override
  String get orderHistory => 'سجل الطلبات';

  @override
  String get failedLoadOrders => 'فشل تحميل الطلبات';

  @override
  String get noOrdersYet => 'لا توجد طلبات بعد';

  @override
  String get historyWillAppear => 'سيظهر سجل طلباتك هنا';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String daysAgo(int count) {
    return 'قبل $count أيام';
  }

  @override
  String get statusPlaced => 'تم تقديم الطلب';

  @override
  String get statusInProcess => 'الطلب قيد التنفيذ';

  @override
  String get statusDelivered => 'تم التوصيل';

  @override
  String get statusCancelled => 'ملغي';

  @override
  String get phoneAlreadyExists => 'رقم الهاتف موجود بالفعل.';

  @override
  String get emailAlreadyExists => 'البريد الإلكتروني موجود بالفعل';

  @override
  String get orderDetails => 'تفاصيل الطلب';

  @override
  String get receiverDetails => 'تفاصيل المستلم';

  @override
  String get orderId => 'رقم الطلب';

  @override
  String get orderStatus => 'حالة الطلب';

  @override
  String get otp => 'رمز التحقق (OTP)';

  @override
  String get liveTracking => 'تتبع مباشر';

  @override
  String get trackRiderLocation => 'تتبع موقع السائق';

  @override
  String get orderDeliveredMsg => 'تم توصيل الطلب. شكراً لتعاملك معنا!';

  @override
  String get chefDetails => 'تفاصيل الطباخ';

  @override
  String get chefName => 'اسم الطباخ';

  @override
  String get contact => 'اتصال';

  @override
  String get changeChef => 'تغيير الطباخ';

  @override
  String get paymentDetails => 'تفاصيل الدفع';

  @override
  String get items => 'الأصناف';

  @override
  String get sNo => 'م.';

  @override
  String get itemName => 'اسم الصنف';

  @override
  String get qty => 'الكمية';

  @override
  String get total => 'المجموع';

  @override
  String get noItemsFound => 'لم يتم العثور على أصناف.';

  @override
  String get noAppAvailable => 'لا يوجد تطبيق متاح لإجراء المكالمة';

  @override
  String get videoCall => 'مكالمة فيديو';

  @override
  String get failedLoadChefs => 'فشل تحميل قائمة الطباخين';

  @override
  String chefUpdatedSuccess(String name) {
    return 'تم تحديث الطباخ إلى $name بنجاح!';
  }

  @override
  String get failedUpdateChef => 'فشل تحديث الطباخ. يرجى المحاولة مرة أخرى.';

  @override
  String get connectionErrorCheck => 'خطأ في الاتصال. يرجى التحقق من الإنترنت.';

  @override
  String get statusRiderAssigned => 'تم تعيين السائق';

  @override
  String get statusPicked => 'تم الاستلام من قبل السائق';

  @override
  String get helpSupportTitle => 'المساعدة والدعم';

  @override
  String get supportHeader => 'نحن هنا لمساعدتك!';

  @override
  String get supportSubtitle => 'أخبرنا بمشكلتك وسنقوم بالرد عليك في أقرب وقت ممكن.';

  @override
  String get subjectLabel => 'الموضوع';

  @override
  String get subjectHint => 'أدخل الموضوع';

  @override
  String get messageLabel => 'رسالتك';

  @override
  String get messageHint => 'صف مشكلتك أو سؤالك...';

  @override
  String get sendMessage => 'إرسال الرسالة';

  @override
  String get errorSubjectRequired => 'يرجى إدخال الموضوع';

  @override
  String get errorMessageRequired => 'يرجى كتابة رسالتك';

  @override
  String get errorMessageTooShort => 'يجب أن تكون الرسالة 10 أحرف على الأقل';

  @override
  String get messageSentSuccess => 'شكراً لك! تم إرسال رسالتك بنجاح.';

  @override
  String get snackMessageSuccess => 'تم إرسال الرسالة بنجاح!';

  @override
  String get errorFailedSendMessage => 'فشل إرسال الرسالة. يرجى المحاولة مرة أخرى.';

  @override
  String get errorServer => 'لم يتم العثور على شيء في هذا القسم';

  @override
  String get errorNoInternet => 'لا يوجد اتصال بالإنترنت أو تعذر الوصول إلى الخادم.';

  @override
  String get footerNote => 'نقوم عادةً بالرد خلال ساعات قليلة خلال أيام العمل.';

  @override
  String get searchHint => 'ابحث عن المنتجات والفئات...';

  @override
  String get searchInitialText => 'اكتب للبحث عن المنتجات أو الفئات';

  @override
  String get noResultsFound => 'لم يتم العثور على نتائج';

  @override
  String get searchFailed => 'فشل البحث: ';

  @override
  String get addedToCart => 'تمت الإضافة إلى السلة';

  @override
  String get unknownProduct => 'منتج غير معروف';

  @override
  String get unknownCategory => 'فئة غير معروفة';

  @override
  String get category => 'فئة';

  @override
  String get add => 'إضافة';

  @override
  String get openLabel => 'يفتح';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get joinToday => 'انضم إلى eat.PLUS اليوم!';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل بريدك الإلكتروني';

  @override
  String get errorInvalidEmail => 'أدخل بريداً إلكترونياً صحيحاً';

  @override
  String get errorNameTooShort => 'يجب أن يكون الاسم 3 أحرف على الأقل';

  @override
  String get errorValidSaudiMobile => 'أدخل رقم جوال سعودي صحيح من 10 أرقام';

  @override
  String get registrationFailed => 'فشل التسجيل. حاول مرة أخرى.';

  @override
  String get accountCreatedSuccess => 'تم إنشاء الحساب بنجاح!';

  @override
  String get alreadyHaveAccount => 'لديك حساب بالفعل؟ ';

  @override
  String get topSelling => 'الأكثر مبيعا';

  @override
  String get address => 'عنوان';

  @override
  String get onlyOneRestaurantAllowed => 'لا يمكن إضافة أصناف من مطاعم مختلفة، يرجى اختيار أصناف من نفس المطعم!';

  @override
  String get orderCancelledMsg => 'تم إلغاء الطلب بنجاح';

  @override
  String get cancelFailedMsg => 'فشل إلغاء الطلب';

  @override
  String get cancelOrderBtn => 'إلغاء الطلب';

  @override
  String get no => 'لا';

  @override
  String get cancelConfirmMessage => 'هل أنت متأكد أنك تريد إلغاء هذا الطلب؟\nلا يمكن التراجع عن هذا الإجراء.';

  @override
  String get yesCancel => 'نعم، إلغاء';

  @override
  String get cannotPlaceOrderMsg => 'لا يمكن إتمام الطلب، يوجد لديك طلب قيد التنفيذ حالياً';

  @override
  String get signInEmail => 'تسجيل الدخول عبر البريد الإلكتروني';

  @override
  String get yourLocation => 'موقعك';

  @override
  String get riderOnTheWay => 'الراكب في الطريق';

  @override
  String get riderScreenHeader => 'تتبع الطلب';

  @override
  String get errorEnterFullName => 'يرجى إدخال اسمك الكامل';

  @override
  String get riderName => 'اسم السائق';

  @override
  String get pickLocation => 'اختر الموقع';

  @override
  String get selectThisLocation => 'تأكيد هذا الموقع';

  @override
  String get unknownLocation => 'موقع غير معروف';

  @override
  String get failedToGetAddress => 'فشل الحصول على العنوان';

  @override
  String get verifyEmail => 'التحقق من البريد الإلكتروني';

  @override
  String get emailSignIn => 'تسجيل الدخول بالبريد';

  @override
  String get errorEmailOtpRequest => 'خطأ، تعذر إكمال الطلب';

  @override
  String get errorMobileNotFound => 'رقم الجوال غير موجود، يرجى التسجيل للمتابعة';

  @override
  String get errorUserNotFoundRegister => 'تعذر العثور على المستخدم، يرجى التسجيل للمتابعة';

  @override
  String get errorEnterOtp => 'أدخل الرمز المكون من 4 أرقام';

  @override
  String get savedAddress => 'العناوين المحفوظة';

  @override
  String get addNew => 'إضافة جديد';

  @override
  String get noAddressSaved => 'لا توجد عناوين محفوظة';

  @override
  String get errorSelectPayment => 'يرجى اختيار طريقة الدفع';

  @override
  String get errorSelectLocation => 'يرجى اختيار موقع التوصيل للمتابعة';

  @override
  String get loading => 'جارٍ التحميل...';

  @override
  String sarAmount(Object amount) {
    return '$amount ر.س';
  }

  @override
  String get subtotal => 'المجموع الفرعي';

  @override
  String get vat => 'ضريبة القيمة المضافة (15%)';

  @override
  String get orderedAt => 'تم الطلب في';

  @override
  String get statusPrepared => 'Order Is Prepared';

  @override
  String get preparationStatus => 'Chef Status';

  @override
  String get statusChefAccepted => 'Chef Accepted Order';

  @override
  String get viewInvoice => 'عرض الفاتورة';

  @override
  String get invoice => 'الفاتورة';

  @override
  String get failedLoadInvoice => 'فشل تحميل الفاتورة';

  @override
  String get noInvoiceAvailable => 'لا توجد فاتورة';

  @override
  String get orderAgain => 'Order Again';

  @override
  String get loginToSelectLocation => 'تسجيل الدخول لاختيار الموقع';

  @override
  String get loginToCheckout => 'تسجيل الدخول لإتمام الشراء';

  @override
  String get mustLoginBeforeCheckout => 'يجب تسجيل الدخول قبل المتابعة لإتمام الشراء';

  @override
  String get loginNow => 'سجل دخولك الآن';

  @override
  String get continueAsBrowse => 'الاستمرار في التصفح';

  @override
  String get notLoggedIn => 'غير مسجل الدخول';

  @override
  String get browseAsGuest => 'التصفح كضيف';

  @override
  String get signInProfile => 'تسجيل الدخول إلى حسابك';

  @override
  String get noProfile => 'يرجى تسجيل الدخول لعرض ملفك الشخصي';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get logoutConfirmTitle => 'تأكيد تسجيل الخروج';

  @override
  String get logoutConfirmMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get yes => 'نعم';

  @override
  String get logoutSuccess => 'تم تسجيل الخروج بنجاح';

  @override
  String get householdLabel => 'أسرة';

  @override
  String get restaurantLabel => 'مطعم';

  @override
  String get searchSectionProducts => 'منتجات';

  @override
  String get unknownLabel => 'غير معروف';

  @override
  String get statusSupplierProcessing => 'قيد المعالجة من قبل المورد';

  @override
  String get statusSupplierDispatched => 'تم الشحن من قبل المورد';

  @override
  String get food => 'طعام';

  @override
  String get essentials => 'الضروريات';

  @override
  String get essentialsTagline => 'تسوق البقالة والإلكترونيات والمزيد من الموردين المحليين';

  @override
  String get categories => 'الفئات';

  @override
  String get suppliers => 'الموردون';

  @override
  String get supplierLabel => 'المورد';

  @override
  String get noSuppliersAvailable => 'لا يوجد موردون متاحون في الوقت الحالي';

  @override
  String get shareYourExperience => 'شاركنا تجربتك';

  @override
  String get helpUsImproveService => 'ساعدنا في تحسين خدمتنا';

  @override
  String get overallRating => 'التقييم العام';

  @override
  String get rateItems => 'تقييم الأصناف';

  @override
  String get suggestion => 'اقتراح (اختياري)';

  @override
  String get shareYourSuggestion => 'شاركنا مقترحاتك...';

  @override
  String get submitFeedback => 'إرسال التقييم';

  @override
  String get feedbackSubmittedSuccess => 'شكراً لك! تم إرسال التقييم بنجاح';

  @override
  String get feedbackSubmitFailed => 'فشل إرسال التقييم';

  @override
  String get pleaseRateOrder => 'يرجى تقييم طلبك';

  @override
  String get feedbackAlreadyProvided => 'تم تقديم التعليقات. يمكنك إعادة التقديم إذا أردت.';

  @override
  String get editFeedback => 'تحرير التعليقات';

  @override
  String get provideFeedback => 'تقديم التعليقات';
}
