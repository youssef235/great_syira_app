import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:platform/platform.dart' as platform;

import '../setup/app.dart';

class PushNotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  String? _fcmToken; // متغير لتخزين FCM Token
  static final PushNotificationService _instance = PushNotificationService._internal();

  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  String? get fcmToken => _fcmToken; // Getter للوصول إلى FCM Token

  // الحصول على نوع الجهاز
  String getDeviceType() {
    const localPlatform = platform.LocalPlatform();
    print('Platform: ${localPlatform.isAndroid ? "Android" : localPlatform.isIOS ? "iOS" : "Unknown"}');
    if (localPlatform.isAndroid) return 'android';
    if (localPlatform.isIOS) return 'ios';
    return 'unknown';
  }

  Future<void> init() async {
    // تهيئة Firebase إذا لم يتم تهيئتها
    await Firebase.initializeApp();

    // الحصول على FCM Token
    _fcmToken = await _fcm.getToken();
    print("🔑 FCM Token: $_fcmToken");

    // استماع لتحديثات التوكن
    _fcm.onTokenRefresh.listen((newToken) {
      _fcmToken = newToken;
      print("🔄 FCM Token Refreshed: $newToken");
      // يمكنك إرسال التوكن الجديد إلى الباك إند هنا إذا لزم الأمر
    });

    // إذن الإشعارات
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('🔔 المستخدم وافق على الإشعارات');
    }

    // استماع للرسائل أثناء فتح التطبيق
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📥 رسالة أثناء استخدام التطبيق: ${message.notification?.title}');
      // يمكنك إضافة SnackBar أو Dialog هنا
    });

    // عند فتح الإشعار من الخلفية
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('🟢 تم فتح الإشعار من الخلفية: ${message.data}');
      // انتقل لصفحة معينة بناءً على البيانات
      if (message.data['type'] == 'new_chat_message') {
        final chatId = message.data['chat_id'];
        final apiUserId = message.data['api_user_id'];
        navigatorKey.currentState?.pushNamed(
          '/chat-detail',
          arguments: {
            'chatId': chatId,
            'apiUserId': apiUserId,
          },
        );
      }
    });

    // التعامل مع الإشعار عند فتح التطبيق من حالة مغلقة
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      print('🟢 تم فتح التطبيق من إشعار: ${initialMessage.data}');
      if (initialMessage.data['type'] == 'new_chat_message') {
        final chatId = initialMessage.data['chat_id'];
        final apiUserId = initialMessage.data['api_user_id'];
        navigatorKey.currentState?.pushNamed(
          '/chat-detail',
          arguments: {
            'chatId': chatId,
            'apiUserId': apiUserId,
          },
        );
      }
    }

    // التعامل مع الإشعارات في الخلفية
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  // دالة معالجة الإشعارات في الخلفية
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    await Firebase.initializeApp();
    print("🔔 رسالة واردة في الخلفية: ${message.messageId}");
  }
}