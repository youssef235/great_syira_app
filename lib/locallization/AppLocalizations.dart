import 'package:flutter/material.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations? _current;

  static AppLocalizations get current {
    if (_current == null) {
      debugPrint('Warning: AppLocalizations accessed before initialization, defaulting to Arabic');
      _current = AppLocalizations(const Locale('ar'));
    }
    return _current!;
  }

  static void setCurrent(Locale locale) {
    _current = AppLocalizations(locale);
  }

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  Map<String, String> get _localizedValues {
    switch (locale.languageCode) {
      case 'ar':
        return {
          'register': 'تسجيل',
          'login': 'تسجيل الدخول',
          'hello' : 'مرحباً بعودتك، سجل دخولك للمتابعة',
          'customer' : 'عميل',
          'driver' : 'سائق',
          'SP' : 'مزود خدمة',
          'start' : 'أنشئ حسابك لتبدأ الآن',
          'home': 'الرئيسية',
          'welcome': 'مرحبا',
          'fullName': 'الاسم الكامل',
          'phoneNumber': 'رقم الهاتف',
          'password': 'كلمة المرور',
          'preferredLanguage': 'اللغة المفضلة',
          'userType': 'نوع المستخدم',
          'logout': 'تسجيل الخروج',
          'required': 'مطلوب',
          'vehicleType': 'نوع المركبة',
          'vehicleModel': 'موديل المركبة',
          'vehicleBrand': 'ماركة المركبة',
          'vehicleColor': 'لون المركبة',
          'carColor': 'لون السيارة',
          'selectCarType': 'اختر نوع السيارة',
          'noCarTypesAvailable': 'لا يوجد أنواع سيارات متاحة',
          'idDocument': 'صورة الهوية',
          'failedToLoadCarTypes': 'فشل في تحميل أنواع السيارات: %s',
          'failedToLoadServices': 'فشل في تحميل الخدمات: %s',
          'failedToPickFile': 'فشل في اختيار الملف: %s',
          'locationPermissionDenied': 'تم رفض إذن الموقع',
          'failedToGetLocation': 'فشل في الحصول على الموقع: %s',
          'failedToGetPlaceName': 'فشل في جلب اسم الموقع: %s',
          'unknownLocation': 'موقع غير معروف',
          'locationSelectedMessage': 'تم تحديد الموقع: %s',
          'selectUserType': 'يرجى اختيار نوع المستخدم',
          'enterFullName': 'يرجى إدخال الاسم الكامل',
          'enterPhoneNumber': 'يرجى إدخال رقم الهاتف',
          'enterPassword': 'يرجى إدخال كلمة المرور',
          'selectServiceType': 'يرجى اختيار نوع الخدمة',
          'selectCarTypeError': 'يرجى اختيار نوع السيارة',
          'enterCarMake': 'يرجى إدخال ماركة السيارة',
          'enterCarModel': 'يرجى إدخال موديل السيارة',
          'enterCarYear': 'يرجى إدخال سنة السيارة',
          'enterLicensePlate': 'يرجى إدخال رقم لوحة السيارة',
          'enterCarColor': 'يرجى إدخال لون السيارة',
          'uploadProfileImage': 'يرجى رفع صورة الملف الشخصي',
          'uploadIdDocument': 'يرجى رفع صورة الهوية',
          'uploadNoCriminalRecord': 'يرجى رفع شهادة لا حكم عليه',
          'uploadDriverLicense': 'يرجى رفع رخصة القيادة',
          'uploadCarDocument': 'يرجى رفع وثيقة السيارة',
          'uploadCarFrontImage': 'يرجى رفع صورة السيارة الأمامية',
          'uploadCarBackImage': 'يرجى رفع صورة السيارة الخلفية',
          'uploadCarSideImage': 'يرجى رفع صورة السيارة الجانبية',
          'selectLocationError': 'يرجى تحديد الموقع',
          'idDocumentSelected': 'تم اختيار صورة الهوية',
          'noCriminalRecord': 'شهادة لا حكم عليه',
          'noCriminalRecordSelected': 'تم اختيار شهادة لا حكم عليه',
          'driverLicense': 'رخصة القيادة',
          'driverLicenseSelected': 'تم اختيار رخصة القيادة',
          'carFrontImage': 'صورة السيارة (أمامية)',
          'carFrontImageSelected': 'تم اختيار صورة السيارة الأمامية',
          'carBackImage': 'صورة السيارة (خلفية)',
          'carBackImageSelected': 'تم اختيار صورة السيارة الخلفية',
          'carSideImage': 'صورة السيارة (جانبية)',
          'carSideImageSelected': 'تم اختيار صورة السيارة الجانبية',
          'locationSelected': 'تم اختيار الموقع',
          'requiredFields': 'حقول مطلوبة',
          'fillRequiredFields': 'يرجى ملء جميع الحقول المطلوبة للمتابعة',
          'ok': 'حسنا',
          'accountCreated': 'تم إنشاء الحساب',
          'invalidNameFormat': 'تنسيق الاسم غير صالح',
          'noServicesAvailable': 'لا توجد خدمات متاحة',
          'storeOrServiceName': 'اسم المتجر/الخدمة',
          'serviceType': 'نوع الخدمة',
          'profile': 'الملف',
          'enterOTP': 'أدخل رمز OTP المرسل إلى',
          'invalidOTP': 'يرجى إدخال رمز OTP مكون من 6 أرقام',
          'accountPending': 'حسابك في انتظار التفعيل. سيتم إعلامك عند التفعيل.',
          'settings': 'الإعدادات',
          'requestCar': 'طلب سيارة',
          'foodDelivery': 'توصيل طعام',
          'carRental': 'تأجير سيارات',
          'maintenance': 'خدمة صيانة',
          'delivery': 'خدمة التوصيل',
          'store': 'المتجر الإلكتروني',
          'selectLocation': 'اختر موقعك',
          'latitude': 'خط العرض',
          'longitude': 'خط الطول',
          'language_arabic': 'العربية',
          'language_english': 'الإنجليزية',
          'language_kurdish': 'الكردية',
          'drag_or_upload': 'سحب أو رفع',
          'useCurrentLocation': 'استخدام الموقع الحالي',
          'findProviders': 'البحث عن مقدمي الخدمات',
          'distance': 'المسافة',
          'noProviders': 'لم يتم العثور على مقدمي خدمات',
          'invalidCoordinates': 'إحداثيات غير صالحة',
          'history': 'سجل الطلبات',
          'wallet': 'الأقرب',
          'selectService': 'اختر الخدمة',
          'chooseService': 'اختر الخدمة المناسبة',
          'pickupLocation': 'موقع الاستلام',
          'destination': 'الوجهة',
          'confirmRequest': 'تأكيد الطلب',
          'currency': 'د.ع',
          'completed': 'مكتمل',
          'cancelled': 'ملغى',
          'verifyOTP': 'التحقق من رمز OTP',
          'otp': 'رمز OTP',
          'verify': 'تحقق',
          'resendOTP': 'إعادة إرسال رمز OTP',
          'promoTitle': 'عروض خاصة',
          'promoSubtitle': 'استفد من خصوماتنا الحصرية اليوم!',
          'serviceDetails': 'تفاصيل الخدمة',
          'fillServiceDetails': 'املأ تفاصيل الخدمة المطلوبة',
          'couponCode': 'كود الخصم',
          'requestSubmitted': 'تم إرسال الطلب بنجاح',
          'needHelp': 'هل تحتاج مساعدة؟',
          'contactSupport': 'تواصل مع فريق الدعم لدينا',
          'standard': 'عادي',
          'premium': 'ممتاز',
          'suv': 'دفع رباعي',
          'van': 'فان',
          'date': 'التاريخ',
          'status': 'الحالة',
          'amount': 'المبلغ',
          'manageOrders': 'إدارة طلباتك',
          'manageOrdersSubtitle': 'تحقق من حالة طلباتك أو أعد طلباتك السابقة',
          'currentBalance': 'الرصيد الحالي',
          'amountToAdd': 'المبلغ المراد إضافته',
          'addFunds': 'إضافة أموال',
          'balanceUpdated': 'تم تحديث الرصيد',
          'manageFunds': 'إدارة الأموال',
          'manageFundsSubtitle': 'أضف الأموال أو تابع معاملاتك بسهولة',
          'email': 'البريد الإلكتروني',
          'emailOptional': 'البريد الإلكتروني',
          'uploadImage': 'تحميل الصورة',
          'imageSelected': 'تم اختيار الصورة',
          'uploadDocuments': 'تحميل المستندات',
          'documentsSelected': 'تم اختيار المستندات',
          'vehicleNumber': 'رقم المركبة',
          'selectServiceType': 'اختر نوع الخدمة',
          'invalidPhoneFormat': 'تنسيق رقم الهاتف غير صالح',
          'invalidEmailFormat': 'تنسيق البريد الإلكتروني غير صالح',
          'passwordMinLength': 'يجب أن تكون كلمة المرور 6 أحرف على الأقل',
          'carMake': 'ماركة السيارة',
          'carModel': 'موديل السيارة',
          'carYear': 'سنة السيارة',
          'licensePlate': 'لوحة الترخيص',
          'uploadCarDocument': 'تحميل وثيقة السيارة',
          'carDocumentSelected': 'تم اختيار وثيقة السيارة',
          'invalidCarYear': 'أدخل سنة صالحة (1900 إلى السنة الحالية)',
          'editProfileImage': 'تعديل صورة الملف الشخصي',
          'unknownUser': 'مستخدم غير معروف',
          'tryAgain': 'حاول مرة أخرى',
          'noDataAvailable': 'لا توجد بيانات متاحة',
          'forgetPass' : 'نسيت كلمة المرور ؟'
        };
      case 'en':
        return {
          'register': 'Register',
          'login': 'Login',
          'hello' : 'Welcome back, please log in to continue',
          'customer' : 'Customer',
          'driver' : 'Driver',
          'SP' : 'Service Provider',
          'start' : 'Create your account to get started',
          'carColor': 'Car Color',
          'selectCarType': 'Select Car Type',
          'noCarTypesAvailable': 'No car types available',
          'idDocument': 'ID Document',
          'idDocumentSelected': 'ID Document Selected',
          'language_arabic': 'Arabic',
          'language_english': 'English',
          'language_kurdish': 'Kurdish',
          'drag_or_upload': 'Drag or Upload',
          'noCriminalRecord': 'No Criminal Record Certificate',
          'noCriminalRecordSelected': 'No Criminal Record Certificate Selected',
          'driverLicense': 'Driver\'s License',
          'driverLicenseSelected': 'Driver\'s License Selected',
          'carFrontImage': 'Car Image (Front)',
          'carFrontImageSelected': 'Car Front Image Selected',
          'carBackImage': 'Car Image (Rear)',
          'carBackImageSelected': 'Car Rear Image Selected',
          'carSideImage': 'Car Image (Side)',
          'carSideImageSelected': 'Car Side Image Selected',
          'locationSelected': 'Location Selected',
          'requiredFields': 'Required Fields',
          'fillRequiredFields': 'Please fill in all required fields to proceed',
          'ok': 'OK',
          'failedToLoadCarTypes': 'Failed to load car types: %s',
          'failedToLoadServices': 'Failed to load services: %s',
          'failedToPickFile': 'Failed to pick file: %s',
          'locationPermissionDenied': 'Location permission denied',
          'failedToGetLocation': 'Failed to get location: %s',
          'failedToGetPlaceName': 'Failed to get place name: %s',
          'unknownLocation': 'Unknown location',
          'locationSelectedMessage': 'Location selected: %s',
          'selectUserType': 'Please select user type',
          'enterFullName': 'Please enter full name',
          'enterPhoneNumber': 'Please enter phone number',
          'enterPassword': 'Please enter password',
          'selectServiceType': 'Please select service type',
          'selectCarTypeError': 'Please select car type',
          'enterCarMake': 'Please enter car make',
          'enterCarModel': 'Please enter car model',
          'enterCarYear': 'Please enter car year',
          'enterLicensePlate': 'Please enter license plate',
          'enterCarColor': 'Please enter car color',
          'uploadProfileImage': 'Please upload profile image',
          'uploadIdDocument': 'Please upload ID document',
          'uploadNoCriminalRecord': 'Please upload no criminal record certificate',
          'uploadDriverLicense': 'Please upload driver\'s license',
          'uploadCarDocument': 'Please upload car document',
          'uploadCarFrontImage': 'Please upload car front image',
          'uploadCarBackImage': 'Please upload car rear image',
          'uploadCarSideImage': 'Please upload car side image',
          'selectLocationError': 'Please select location',
          'accountCreated': 'Account Created',
          'invalidNameFormat': 'Invalid name format',
          'noServicesAvailable': 'No services available',
          'home': 'Home',
          'welcome': 'Welcome',
          'fullName': 'Phone Number',
          'phoneNumber': 'Phone Number',
          'password': 'Password',
          'preferredLanguage': 'Preferred Language',
          'userType': 'User Type',
          'logout': 'Logout',
          'required': 'Required',
          'vehicleType': 'Vehicle Type',
          'vehicleModel': 'Vehicle Model',
          'vehicleBrand': 'Vehicle Brand',
          'vehicleColor': 'Vehicle Color',
          'storeOrServiceName': 'Store/Service Name',
          'serviceType': 'Service Type',
          'profile': 'Profile',
          'enterOTP': 'Enter the OTP code sent to',
          'invalidOTP': 'Please enter a 6-digit OTP',
          'accountPending': 'Your account is pending activation. You\'ll be notified once activated.',
          'settings': 'Settings',
          'requestCar': 'Request Car',
          'foodDelivery': 'Car',
          'carRental': 'Delivery Service',
          'delivery': 'Delivery Service',
          'store': 'delivery',
          'selectLocation': 'Select Your Location',
          'latitude': 'Latitude',
          'longitude': 'Longitude',
          'useCurrentLocation': 'Use Current Location',
          'findProviders': 'Find Providers',
          'distance': 'Distance',
          'noProviders': 'No providers found',
          'invalidCoordinates': 'Invalid coordinates',
          'history': 'Order History',
          'wallet': 'Nearby',
          'selectService': 'Select Service',
          'chooseService': 'Choose Your Service',
          'pickupLocation': 'Pickup Location',
          'destination': 'Destination',
          'confirmRequest': 'Confirm Request',
          'currency': 'IQD',
          'completed': 'Completed',
          'cancelled': 'Cancelled',
          'verifyOTP': 'Verify OTP',
          'otp': 'OTP',
          'verify': 'Verify',
          'resendOTP': 'Resend OTP',
          'promoTitle': 'Special Offers',
          'promoSubtitle': 'Take advantage of our exclusive discounts today!',
          'serviceDetails': 'Service Details',
          'fillServiceDetails': 'Fill in the required service details',
          'couponCode': 'Coupon Code',
          'requestSubmitted': 'Request submitted successfully',
          'needHelp': 'Need Help?',
          'contactSupport': 'Contact our support team',
          'standard': 'Standard',
          'premium': 'Premium',
          'suv': 'SUV',
          'van': 'Van',
          'date': 'Date',
          'status': 'Status',
          'amount': 'Amount',
          'manageOrders': 'Manage Your Orders',
          'manageOrdersSubtitle': 'Check your order status or reorder past services',
          'currentBalance': 'Current Balance',
          'amountToAdd': 'Amount to Add',
          'addFunds': 'Add Funds',
          'balanceUpdated': 'Balance Updated',
          'manageFunds': 'Manage Funds',
          'manageFundsSubtitle': 'Add funds or track your transactions easily',
          'email': 'Email',
          'emailOptional': 'Email (Optional)',
          'uploadImage': 'Upload Image',
          'imageSelected': 'Image Selected',
          'uploadDocuments': 'Upload Documents',
          'documentsSelected': 'Documents Selected',
          'vehicleNumber': 'Vehicle Number',
          'selectServiceType': 'Select Service Type',
          'invalidPhoneFormat': 'Invalid phone number format',
          'invalidEmailFormat': 'Invalid email format',
          'passwordMinLength': 'Password must be at least 6 characters',
          'carMake': 'Car Make',

          'carModel': 'Car Model',
          'carYear': 'Car Year',
          'licensePlate': 'License Plate',
          'uploadCarDocument': 'Upload Car Document',
          'carDocumentSelected': 'Car Document Selected',
          'invalidCarYear': 'Enter a valid year (1900 to current year)',
          'editProfileImage': 'Edit Profile Image',
          'unknownUser': 'Unknown User',
          'tryAgain': 'Try Again',
          'noDataAvailable': 'No Data Available',
          'forgetPass' : '? Forgot password'

        };
      case 'ku':
        return {
          'register': 'توماربكه',
          'login': 'چوونه‌ژوور',
          'hello' : 'بەخێربێن، تکایە بچۆرە ژوورەوە بۆ بەردەوامبوون',
          'customer' : 'کڕیار',
          'driver' : 'شۆفێر',
          'SP' : 'پێشکەشکاری خزمەتگوزاری',
          'start' : 'بۆ دەستپێکردن ئەکاونتەکەت دروست بکە',
          'home': 'ماڵپه‌ڕ',
          'welcome': 'به‌خێربێیت',
          'fullName': 'ناوی ته‌واو',
          'phoneNumber': 'ژماره‌ی ته‌له‌فون',
          'password': 'وشه‌ی نهێنی',
          'preferredLanguage': 'زمانی پسندكراو',
          'userType': 'جۆری به‌كارهێنه‌ر',
          'logout': 'ده‌رچوون',
          'language_arabic': 'عربي',
          'language_english': 'ئینگلیزی',
          'language_kurdish': 'کوردی',
          'drag_or_upload': 'کێشان یان بار کردن',
          'required': 'پێویسته‌',
          'vehicleType': 'جۆری وه‌سایته‌',
          'carColor': 'رەنگی ئۆتۆمبێل',
          'selectCarType': 'جۆری ئۆتۆمبێل هەڵبژێرە',
          'noCarTypesAvailable': 'هیچ جۆرە ئۆتۆمبێلەک بەردەست نییە',
          'idDocument': 'بەڵگەی ناسنامە',
          'idDocumentSelected': 'بەڵگەی ناسنامە هەڵبژێردرا',
          'noCriminalRecord': 'بەڵگەنامەی بێ تاوان',
          'noCriminalRecordSelected': 'بەڵگەنامەی بێ تاوان هەڵبژێردرا',
          'driverLicense': 'مۆڵەتی شۆفێری',
          'driverLicenseSelected': 'مۆڵەتی شۆفێری هەڵبژێردرا',
          'carFrontImage': 'وێنەی ئۆتۆمبێل (پێشەوە)',
          'carFrontImageSelected': 'وێنەی پێشەوەی ئۆتۆمبێل هەڵبژێردرا',
          'carBackImage': 'وێنەی ئۆتۆمبێل (پاشەوە)',
          'carBackImageSelected': 'وێنەی پاشەوەی ئۆتۆمبێل هەڵبژێردرا',
          'carSideImage': 'وێنەی ئۆتۆمبێل (لایەکی)',
          'carSideImageSelected': 'وێنەی لایەکی ئۆتۆمبێل هەڵبژێردرا',
          'locationSelected': 'شوێن هەڵبژێردرا',
          'requiredFields': 'خانەکانی پێویست',
          'fillRequiredFields': 'تکایە هەموو خانەکانی پێویست پڕبکەرەوە بۆ بەردەوامبوون',
          'ok': 'باشە',
          'accountCreated': 'هەژمار دروستکرا',
          'invalidNameFormat': 'فۆرماتی ناو نادروستە',
          'noServicesAvailable': 'هیچ خزمەتگوزارییەک بەردەست نییە',
          'vehicleModel': 'مۆدێلی وه‌سایته‌',
          'vehicleBrand': 'ماركه‌ی وه‌سایته‌',
          'vehicleColor': 'ڕه‌نگی وه‌سایته‌',
          'storeOrServiceName': 'ناوی دوكان/خزمه‌تگوزاری',
          'serviceType': 'جۆری خزمه‌تگوزاری',
          'profile': 'پرۆفایل',
          'enterOTP': 'كۆدی OTP كه‌ بۆ نێردراوه‌، تێبكه‌',
          'invalidOTP': 'تكایه‌ كۆدی OTP ی ٦ ژماره‌یی تێبكه‌',
          'accountPending': 'هه‌ژماره‌كه‌ت له‌ چاوه‌ڕوانی چالاككردندایه‌. كاتێك چالاك بوو، ئاگاداردەكرێیته‌وه‌.',
          'settings': 'ڕێكخستنه‌كان',
          'requestCar': 'داوای ئۆتۆمبێل',
          'foodDelivery': 'گواستنه‌وه‌ی خواردن',
          'carRental': 'كرێكردنی ئۆتۆمبێل',
          'maintenance': 'خزمه‌تگوزاری چاككردنه‌وه‌',
          'delivery': 'خزمه‌تگوزاری گواستنه‌وه‌',
          'store': 'دوكانی ئه‌لیكترۆنی',
          'selectLocation': 'شوێنی خۆت هه‌ڵبژێره‌',
          'latitude': 'پانی',
          'longitude': 'درێژی',
          'useCurrentLocation': 'شوێنی ئێستا به‌كاربهێنه‌',
          'findProviders': 'پێشكه‌وه‌كانی خزمه‌تگوزاری بدۆزه‌ره‌وه‌',
          'distance': 'دووری',
          'noProviders': 'هیچ پێشكه‌وه‌كانی خزمه‌تگوزاری نه‌دۆزرایه‌وه‌',
          'invalidCoordinates': 'كۆئۆردیناته‌كان نادروستن',
          'history': 'مێژووی داواكاریه‌كان',
          'wallet': 'نزیكه‌كان',
          'selectService': 'خزمه‌تگوزاری هه‌ڵبژێره‌',
          'chooseService': 'خزمه‌تگوزاریه‌كه‌ت هه‌ڵبژێره‌',
          'pickupLocation': 'شوێنی وه‌رگرتن',
          'destination': 'ئامانج',
          'confirmRequest': 'داواکاریه‌كه‌ په‌سندبكه‌',
          'currency': 'د.ع',
          'completed': 'ته‌واوكراوه‌',
          'cancelled': 'هه‌ڵوه‌شاوه‌',
          'verifyOTP': 'په‌سندكردنی OTP',
          'otp': 'OTP',
          'verify': 'په‌سندبكه‌',
          'resendOTP': 'OTP دووباره‌ بنێره‌',
          'promoTitle': 'پێشنیاره‌ تایبه‌ته‌كان',
          'promoSubtitle': 'ئه‌مشەو له‌ دابەشكردنه‌ تایبه‌ته‌كانمان سوود وه‌ربگره‌!',
          'serviceDetails': 'وردەكاریه‌كانی خزمه‌تگوزاری',
          'fillServiceDetails': 'وردەكاریه‌كانی خزمه‌تگوزاری پێویست پڕبكه‌',
          'couponCode': 'كۆدی كۆپن',
          'requestSubmitted': 'داواکاریه‌كه‌ به‌سه‌رکه‌وتوویی نێردرا',
          'needHelp': 'پێویستت به‌ یارمه‌تیه‌؟',
          'contactSupport': 'په‌یوه‌ندی به‌ تیمی پاڵپشتیه‌وه‌ بكه‌',
          'standard': 'ستاندارد',
          'premium': 'پریمیوم',
          'suv': 'SUV',
          'van': 'ڤان',
          'date': 'رێكه‌وت',
          'status': 'دۆخ',
          'amount': 'بڕ',
          'manageOrders': 'داواکاریه‌كانت به‌ڕێوه‌به‌',
          'manageOrdersSubtitle': 'دۆخی داواکاریه‌كانت بزانە یان خزمه‌تگوزاریه‌كانی پێشوو دووباره‌ داوابكه‌',
          'currentBalance': 'هاوسه‌نگی ئێستا',
          'amountToAdd': 'بڕی كه‌ دەبێت زیادبكرێت',
          'addFunds': 'پاره‌ زیادبكه‌',
          'balanceUpdated': 'هاوسه‌نگی نوێكراوه‌',
          'manageFunds': 'پاره‌كان به‌ڕێوه‌به‌',
          'manageFundsSubtitle': 'پاره‌ زیادبكه‌ یان مامەڵەكانت به‌ ئاسانی بكه‌',
          'email': 'ئیمه‌یڵ',
          'emailOptional': 'ئیمه‌یڵ (ئاره‌زوومه‌ندانه‌)',
          'uploadImage': 'وێنه‌ باربكه‌',
          'imageSelected': 'وێنه‌ هه‌ڵبژێردرا',
          'uploadDocuments': 'به‌ڵگه‌كان باربكه‌',
          'documentsSelected': 'به‌ڵگه‌كان هه‌ڵبژێردران',
          'vehicleNumber': 'ژماره‌ی وه‌سایته‌',
          'selectServiceType': 'جۆری خزمه‌تگوزاری هه‌ڵبژێره‌',
          'invalidPhoneFormat': 'فۆرماتی ژماره‌ی ته‌له‌فون نادروسته‌',
          'invalidEmailFormat': 'فۆرماتی ئیمه‌یڵ نادروسته‌',
          'passwordMinLength': 'وشه‌ی نهێنی دەبێت لانیكه‌م ٦ پیت بێت',
          'carMake': 'ماركه‌ی ئۆتۆمبێل',
          'carModel': 'مۆدێلی ئۆتۆمبێل',
          'carYear': 'ساڵی ئۆتۆمبێل',
          'licensePlate': 'پلاكه‌ی مۆڵه‌ت',
          'uploadCarDocument': 'به‌ڵگه‌ی ئۆتۆمبێل باربكه‌',
          'carDocumentSelected': 'به‌ڵگه‌ی ئۆتۆمبێل هه‌ڵبژێردرا',
          'invalidCarYear': 'ساڵێكی دروست تێبكه‌ (١٩٠٠ تا ساڵی ئێستا)',
          'editProfileImage': 'وێنه‌ی پرۆفایل بگۆڕه‌',
          'unknownUser': 'به‌كارهێنه‌ری نەناسراو',
          'tryAgain': 'دووباره‌ هه‌وڵبده‌',
          'noDataAvailable': 'هیچ داتایەك به‌رده‌ست نیه‌',
          'forgetPass': 'وشه‌ی نهێنی له‌بیركردووه‌؟',
          'failedToLoadCarTypes': 'سەرکەوتوو نەبوو لە بارکردنی جۆرەکانی ئۆتۆمبێل: %s',
          'failedToLoadServices': 'سەرکەوتوو نەبوو لە بارکردنی خزمەتگوزارییەکان: %s',
          'failedToPickFile': 'سەرکەوتوو نەبوو لە هەڵبژاردنی پەڕگە: %s',
          'locationPermissionDenied': 'مۆڵەتی شوێن رەتکرایەوە',
          'failedToGetLocation': 'سەرکەوتوو نەبوو لە وەرگرتنی شوێن: %s',
          'failedToGetPlaceName': 'سەرکەوتوو نەبوو لە وەرگرتنی ناوی شوێن: %s',
          'unknownLocation': 'شوێنی نەناسراو',
          'locationSelectedMessage': 'شوێن هەڵبژێردرا: %s',
          'selectUserType': 'تکایە جۆری بەکارهێنەر هەڵبژێرە',
          'enterFullName': 'تکایە ناوی تەواو بنووسە',
          'enterPhoneNumber': 'تکایە ژمارەی تەلەفۆن بنووسە',
          'enterPassword': 'تکایە وشەی نهێنی بنووسە',
          'selectServiceType': 'تکایە جۆری خزمەتگوزاری هەڵبژێرە',
          'selectCarTypeError': 'تکایە جۆری ئۆتۆمبێل هەڵبژێرە',
          'enterCarMake': 'تکایە جۆری ئۆتۆمبێل بنووسە',
          'enterCarModel': 'تکایە مۆدێلی ئۆتۆمبێل بنووسە',
          'enterCarYear': 'تکایە ساڵی ئۆتۆمبێل بنووسە',
          'enterLicensePlate': 'تکایە ژمارەی پلەی ئۆتۆمبێل بنووسە',
          'enterCarColor': 'تکایە رەنگی ئۆتۆمبێل بنووسە',
          'uploadProfileImage': 'تکایە وێنەی پرۆفایل باربکە',
          'uploadIdDocument': 'تکایە بەڵگەی ناسنامە باربکە',
          'uploadNoCriminalRecord': 'تکایە بەڵگەنامەی بێ تاوان باربکە',
          'uploadDriverLicense': 'تکایە مۆڵەتی شۆفێری باربکە',
          'uploadCarDocument': 'تکایە بەڵگەنامەی ئۆتۆمبێل باربکە',
          'uploadCarFrontImage': 'تکایە وێنەی پێشەوەی ئۆتۆمبێل باربکە',
          'uploadCarBackImage': 'تکایە وێنەی پاشەوەی ئۆتۆمبێل باربکە',
          'uploadCarSideImage': 'تکایە وێنەی لایەکی ئۆتۆمبێل باربکە',
          'selectLocationError': 'تکایە شوێن هەڵبژێرە',

    };
      default:
        return {
          'register': 'Register',
          'login': 'Login',
          'home': 'Home',
          'welcome': 'Welcome',
          'fullName': 'Full Name',
          'phoneNumber': 'Phone Number',
          'password': 'Password',
          'preferredLanguage': 'Preferred Language',
          'userType': 'User Type',
          'logout': 'Logout',
          'required': 'Required',
          'vehicleType': 'Vehicle Type',
          'vehicleModel': 'Vehicle Model',
          'vehicleBrand': 'Vehicle Brand',
          'language_arabic': 'Arabic',
          'language_english': 'English',
          'language_kurdish': 'Kurdish',
          'drag_or_upload': 'Drag or Upload',
          'vehicleColor': 'Vehicle Color',
          'storeOrServiceName': 'Store/Service Name',
          'serviceType': 'Service Type',
          'profile': 'Profile',
          'enterOTP': 'Enter the OTP code sent to',
          'invalidOTP': 'Please enter a 6-digit OTP',
          'accountPending': 'Your account is pending activation. You\'ll be notified once activated.',
          'settings': 'Settings',
          'requestCar': 'Request Car',
          'foodDelivery': 'Food Delivery',
          'carRental': 'Car Rental',
          'maintenance': 'Maintenance Service',
          'delivery': 'Delivery Service',
          'store': 'Online Store',
          'selectLocation': 'Select Your Location',
          'latitude': 'Latitude',
          'longitude': 'Longitude',
          'useCurrentLocation': 'Use Current Location',
          'findProviders': 'Find Providers',
          'distance': 'Distance',
          'noProviders': 'No providers found',
          'invalidCoordinates': 'Invalid coordinates',
          'history': 'Order History',
          'wallet': 'Nearby',
          'selectService': 'Select Service',
          'chooseService': 'Choose Your Service',
          'pickupLocation': 'Pickup Location',
          'destination': 'Destination',
          'confirmRequest': 'Confirm Request',
          'currency': 'IQD',
          'completed': 'Completed',
          'cancelled': 'Cancelled',
          'verifyOTP': 'Verify OTP',
          'otp': 'OTP',
          'verify': 'Verify',
          'resendOTP': 'Resend OTP',
          'promoTitle': 'Special Offers',
          'promoSubtitle': 'Take advantage of our exclusive discounts today!',
          'serviceDetails': 'Service Details',
          'fillServiceDetails': 'Fill in the required service details',
          'couponCode': 'Coupon Code',
          'requestSubmitted': 'Request submitted successfully',
          'needHelp': 'Need Help?',
          'contactSupport': 'Contact our support team',
          'standard': 'Standard',
          'premium': 'Premium',
          'suv': 'SUV',
          'van': 'Van',
          'date': 'Date',
          'status': 'Status',
          'amount': 'Amount',
          'manageOrders': 'Manage Your Orders',
          'manageOrdersSubtitle': 'Check your order status or reorder past services',
          'currentBalance': 'Current Balance',
          'amountToAdd': 'Amount to Add',
          'addFunds': 'Add Funds',
          'balanceUpdated': 'Balance Updated',
          'manageFunds': 'Manage Funds',
          'manageFundsSubtitle': 'Add funds or track your transactions easily',
          'email': 'Email',
          'emailOptional': 'Email (Optional)',
          'uploadImage': 'Upload Image',
          'imageSelected': 'Image Selected',
          'uploadDocuments': 'Upload Documents',
          'documentsSelected': 'Documents Selected',
          'vehicleNumber': 'Vehicle Number',
          'selectServiceType': 'Select Service Type',
          'invalidPhoneFormat': 'Invalid phone number format',
          'invalidEmailFormat': 'Invalid email format',
          'passwordMinLength': 'Password must be at least 6 characters',
          'carMake': 'Car Make',
          'carModel': 'Car Model',
          'carYear': 'Car Year',
          'licensePlate': 'License Plate',
          'uploadCarDocument': 'Upload Car Document',
          'carDocumentSelected': 'Car Document Selected',
          'invalidCarYear': 'Enter a valid year (1900 to current year)',
          'editProfileImage': 'Edit Profile Image',
          'unknownUser': 'Unknown User',
          'tryAgain': 'Try Again',
          'noDataAvailable': 'No Data Available',
        };
    }
  }

  String get register => _localizedValues['register'] ?? 'Register';
  String get login => _localizedValues['login'] ?? 'Login';
  String get hello => _localizedValues['hello'] ?? 'hello';
  String get customer => _localizedValues['customer'] ?? 'customer';
  String get driver => _localizedValues['driver'] ?? 'driver';
  String get sp => _localizedValues['SP'] ?? 'SP';
  String get start => _localizedValues['start'] ?? 'start';


  String get carColor => _localizedValues['carColor'] ?? 'Car Color';
  String get selectCarType => _localizedValues['selectCarType'] ?? 'Select Car Type';
  String get noCarTypesAvailable => _localizedValues['noCarTypesAvailable'] ?? 'No car types available';
  String get idDocument => _localizedValues['idDocument'] ?? 'ID Document';
  String get idDocumentSelected => _localizedValues['idDocumentSelected'] ?? 'ID Document Selected';
  String get noCriminalRecord => _localizedValues['noCriminalRecord'] ?? 'No Criminal Record Certificate';
  String get noCriminalRecordSelected => _localizedValues['noCriminalRecordSelected'] ?? 'No Criminal Record Certificate Selected';
  String get driverLicense => _localizedValues['driverLicense'] ?? 'Driver\'s License';
  String get driverLicenseSelected => _localizedValues['driverLicenseSelected'] ?? 'Driver\'s License Selected';
  String get carFrontImage => _localizedValues['carFrontImage'] ?? 'Car Image (Front)';
  String get carFrontImageSelected => _localizedValues['carFrontImageSelected'] ?? 'Car Front Image Selected';
  String get carBackImage => _localizedValues['carBackImage'] ?? 'Car Image (Rear)';
  String get carBackImageSelected => _localizedValues['carBackImageSelected'] ?? 'Car Rear Image Selected';
  String get carSideImage => _localizedValues['carSideImage'] ?? 'Car Image (Side)';
  String get carSideImageSelected => _localizedValues['carSideImageSelected'] ?? 'Car Side Image Selected';
  String get locationSelected => _localizedValues['locationSelected'] ?? 'Location Selected';
  String get requiredFields => _localizedValues['requiredFields'] ?? 'Required Fields';
  String get fillRequiredFields => _localizedValues['fillRequiredFields'] ?? 'Please fill in all required fields to proceed';
  String get ok => _localizedValues['ok'] ?? 'OK';
  String get accountCreated => _localizedValues['accountCreated'] ?? 'Account Created';
  String get invalidNameFormat => _localizedValues['invalidNameFormat'] ?? 'Invalid name format';
  String get noServicesAvailable => _localizedValues['noServicesAvailable'] ?? 'No services available';



  String get forgetPass => _localizedValues['forgetPass'] ?? 'forgetPass';
  String get home => _localizedValues['home'] ?? 'Home';
  String get welcome => _localizedValues['welcome'] ?? 'Welcome';
  String get fullName => _localizedValues['fullName'] ?? 'Full Name';
  String get phoneNumber => _localizedValues['phoneNumber'] ?? 'Phone Number';
  String get password => _localizedValues['password'] ?? 'Password';
  String get preferredLanguage => _localizedValues['preferredLanguage'] ?? 'Preferred Language';
  String get userType => _localizedValues['userType'] ?? 'User Type';
  String get logout => _localizedValues['logout'] ?? 'Logout';
  String get required => _localizedValues['required'] ?? 'Required';
  String get vehicleType => _localizedValues['vehicleType'] ?? 'Vehicle Type';
  String get vehicleModel => _localizedValues['vehicleModel'] ?? 'Vehicle Model';
  String get vehicleBrand => _localizedValues['vehicleBrand'] ?? 'Vehicle Brand';
  String get vehicleColor => _localizedValues['vehicleColor'] ?? 'Vehicle Color';
  String get storeOrServiceName => _localizedValues['storeOrServiceName'] ?? 'Store/Service Name';
  String get serviceType => _localizedValues['serviceType'] ?? 'Service Type';
  String get profile => _localizedValues['profile'] ?? 'Profile';
  String get enterOTP => _localizedValues['enterOTP'] ?? 'Enter the OTP code sent to';
  String get invalidOTP => _localizedValues['invalidOTP'] ?? 'Please enter a 6-digit OTP';
  String get accountPending => _localizedValues['accountPending'] ?? 'Your account is pending activation. You\'ll be notified once activated.';
  String get settings => _localizedValues['settings'] ?? 'Settings';
  String get requestCar => _localizedValues['requestCar'] ?? 'Request Car';
  String get foodDelivery => _localizedValues['foodDelivery'] ?? 'Food Delivery';
  String get carRental => _localizedValues['carRental'] ?? 'Car Rental';
  String get maintenance => _localizedValues['maintenance'] ?? 'Maintenance Service';
  String get delivery => _localizedValues['delivery'] ?? 'Delivery Service';
  String get store => _localizedValues['store'] ?? 'Online Store';
  String get selectLocation => _localizedValues['selectLocation'] ?? 'Select Your Location';
  String get latitude => _localizedValues['latitude'] ?? 'Latitude';
  String get longitude => _localizedValues['longitude'] ?? 'Longitude';
  String get useCurrentLocation => _localizedValues['useCurrentLocation'] ?? 'Use Current Location';
  String get findProviders => _localizedValues['findProviders'] ?? 'Find Providers';
  String get distance => _localizedValues['distance'] ?? 'Distance';
  String get noProviders => _localizedValues['noProviders'] ?? 'No providers found';
  String get invalidCoordinates => _localizedValues['invalidCoordinates'] ?? 'Invalid coordinates';
  String get history => _localizedValues['history'] ?? 'Order History';
  String get wallet => _localizedValues['wallet'] ?? 'Wallet';
  String get selectService => _localizedValues['selectService'] ?? 'Select Service';
  String get chooseService => _localizedValues['chooseService'] ?? 'Choose Your Service';
  String get pickupLocation => _localizedValues['pickupLocation'] ?? 'Pickup Location';
  String get destination => _localizedValues['destination'] ?? 'Destination';
  String get confirmRequest => _localizedValues['confirmRequest'] ?? 'Confirm Request';
  String get currency => _localizedValues['currency'] ?? 'IQD';
  String get completed => _localizedValues['completed'] ?? 'Completed';
  String get cancelled => _localizedValues['cancelled'] ?? 'Cancelled';
  String get verifyOTP => _localizedValues['verifyOTP'] ?? 'Verify OTP';
  String get otp => _localizedValues['otp'] ?? 'OTP';
  String get verify => _localizedValues['verify'] ?? 'Verify';
  String get resendOTP => _localizedValues['resendOTP'] ?? 'Resend OTP';
  String get promoTitle => _localizedValues['promoTitle'] ?? 'Special Offers';
  String get promoSubtitle => _localizedValues['promoSubtitle'] ?? 'Take advantage of our exclusive discounts today!';
  String get serviceDetails => _localizedValues['serviceDetails'] ?? 'Service Details';
  String get fillServiceDetails => _localizedValues['fillServiceDetails'] ?? 'Fill in the required service details';
  String get couponCode => _localizedValues['couponCode'] ?? 'Coupon Code';
  String get requestSubmitted => _localizedValues['requestSubmitted'] ?? 'Request submitted successfully';
  String get needHelp => _localizedValues['needHelp'] ?? 'Need Help?';
  String get contactSupport => _localizedValues['contactSupport'] ?? 'Contact our support team';
  String get standard => _localizedValues['standard'] ?? 'Standard';
  String get premium => _localizedValues['premium'] ?? 'Premium';
  String get suv => _localizedValues['suv'] ?? 'SUV';
  String get languageArabic => _localizedValues['language_arabic'] ?? 'Arabic';
  String get languageEnglish => _localizedValues['language_english'] ?? 'English';
  String get languageKurdish => _localizedValues['language_kurdish'] ?? 'Kurdish';
  String get dragOrUpload => _localizedValues['drag_or_upload'] ?? 'Drag or Upload';
  String get van => _localizedValues['van'] ?? 'Van';
  String get date => _localizedValues['date'] ?? 'Date';
  String get status => _localizedValues['status'] ?? 'Status';
  String get amount => _localizedValues['amount'] ?? 'Amount';
  String get manageOrders => _localizedValues['manageOrders'] ?? 'Manage Your Orders';
  String get manageOrdersSubtitle => _localizedValues['manageOrdersSubtitle'] ?? 'Check your order status or reorder past services';
  String get currentBalance => _localizedValues['currentBalance'] ?? 'Current Balance';
  String get amountToAdd => _localizedValues['amountToAdd'] ?? 'Amount to Add';
  String get addFunds => _localizedValues['addFunds'] ?? 'Add Funds';
  String get balanceUpdated => _localizedValues['balanceUpdated'] ?? 'Balance Updated';
  String get manageFunds => _localizedValues['manageFunds'] ?? 'Manage Funds';
  String get manageFundsSubtitle => _localizedValues['manageFundsSubtitle'] ?? 'Add funds or track your transactions easily';
  String get email => _localizedValues['email'] ?? 'Email';
  String get emailOptional => _localizedValues['emailOptional'] ?? 'Email (Optional)';
  String get uploadImage => _localizedValues['uploadImage'] ?? 'Upload Image';
  String get imageSelected => _localizedValues['imageSelected'] ?? 'Image Selected';
  String get uploadDocuments => _localizedValues['uploadDocuments'] ?? 'Upload Documents';
  String get documentsSelected => _localizedValues['documentsSelected'] ?? 'Documents Selected';
  String get vehicleNumber => _localizedValues['vehicleNumber'] ?? 'Vehicle Number';
  String get selectServiceType => _localizedValues['selectServiceType'] ?? 'Select Service Type';
  String get invalidPhoneFormat => _localizedValues['invalidPhoneFormat'] ?? 'Invalid phone number format';
  String get invalidEmailFormat => _localizedValues['invalidEmailFormat'] ?? 'Invalid email format';
  String get passwordMinLength => _localizedValues['passwordMinLength'] ?? 'Password must be at least 6 characters';
  String get carMake => _localizedValues['carMake'] ?? 'Car Make';
  String get carModel => _localizedValues['carModel'] ?? 'Car Model';
  String get carYear => _localizedValues['carYear'] ?? 'Car Year';

  String get failedToLoadCarTypes => _localizedValues['failedToLoadCarTypes'] ?? 'Failed to load car types: %s';
  String get failedToLoadServices => _localizedValues['failedToLoadServices'] ?? 'Failed to load services: %s';
  String get failedToPickFile => _localizedValues['failedToPickFile'] ?? 'Failed to pick file: %s';
  String get locationPermissionDenied => _localizedValues['locationPermissionDenied'] ?? 'Location permission denied';
  String get failedToGetLocation => _localizedValues['failedToGetLocation'] ?? 'Failed to get location: %s';
  String get failedToGetPlaceName => _localizedValues['failedToGetPlaceName'] ?? 'Failed to get place name: %s';
  String get unknownLocation => _localizedValues['unknownLocation'] ?? 'Unknown location';
  String get locationSelectedMessage => _localizedValues['locationSelectedMessage'] ?? 'Location selected: %s';
  String get selectUserType => _localizedValues['selectUserType'] ?? 'Please select user type';
  String get enterFullName => _localizedValues['enterFullName'] ?? 'Please enter full name';
  String get enterPhoneNumber => _localizedValues['enterPhoneNumber'] ?? 'Please enter phone number';
  String get enterPassword => _localizedValues['enterPassword'] ?? 'Please enter password';
  String get selectCarTypeError => _localizedValues['selectCarTypeError'] ?? 'Please select car type';
  String get enterCarMake => _localizedValues['enterCarMake'] ?? 'Please enter car make';
  String get enterCarModel => _localizedValues['enterCarModel'] ?? 'Please enter car model';
  String get enterCarYear => _localizedValues['enterCarYear'] ?? 'Please enter car year';
  String get enterLicensePlate => _localizedValues['enterLicensePlate'] ?? 'Please enter license plate';
  String get enterCarColor => _localizedValues['enterCarColor'] ?? 'Please enter car color';
  String get uploadProfileImage => _localizedValues['uploadProfileImage'] ?? 'Please upload profile image';
  String get uploadIdDocument => _localizedValues['uploadIdDocument'] ?? 'Please upload ID document';
  String get uploadNoCriminalRecord => _localizedValues['uploadNoCriminalRecord'] ?? 'Please upload no criminal record certificate';
  String get uploadDriverLicense => _localizedValues['uploadDriverLicense'] ?? 'Please upload driver\'s license';
  String get uploadCarFrontImage => _localizedValues['uploadCarFrontImage'] ?? 'Please upload car front image';
  String get uploadCarBackImage => _localizedValues['uploadCarBackImage'] ?? 'Please upload car rear image';
  String get uploadCarSideImage => _localizedValues['uploadCarSideImage'] ?? 'Please upload car side image';
  String get selectLocationError => _localizedValues['selectLocationError'] ?? 'Please select location';
  String get licensePlate => _localizedValues['licensePlate'] ?? 'License Plate';
  String get uploadCarDocument => _localizedValues['uploadCarDocument'] ?? 'Upload Car Document';
  String get carDocumentSelected => _localizedValues['carDocumentSelected'] ?? 'Car Document Selected';
  String get invalidCarYear => _localizedValues['invalidCarYear'] ?? 'Enter a valid year (1900 to current year)';
  String get editProfileImage => _localizedValues['editProfileImage'] ?? 'Edit Profile Image';
  String get unknownUser => _localizedValues['unknownUser'] ?? 'Unknown User';
  String get tryAgain => _localizedValues['tryAgain'] ?? 'Try Again';
  String get noDataAvailable => _localizedValues['noDataAvailable'] ?? 'No Data Available';
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['ar', 'en', 'ku'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    final localizations = AppLocalizations(locale);
    AppLocalizations.setCurrent(locale);
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => true;
}