import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:login_firebase/api/api_service.dart';
import 'package:login_firebase/firebase_options.dart';
import 'package:login_firebase/screens/notification_detail_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('[FCM] Pesan BACKGROUND: ${message.messageId}');
  debugPrint('[FCM] Data: ${message.data}');
}

class NotificationService {
  NotificationService._();

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotif =
      FlutterLocalNotificationsPlugin();

  static final StreamController<RemoteMessage> _foregroundController =
      StreamController<RemoteMessage>.broadcast();
  static Stream<RemoteMessage> get onForegroundMessage =>
      _foregroundController.stream;

  static Future<String?> getToken() async {
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
    } catch (e) {
      debugPrint('[FCM] Gagal mengambil token: $e');
      return null;
    }
  }

  static const String topicKelas = 'kelas';

  /// VAPID Key untuk Web (dari Firebase Console).
  static const String _webVapidKey =
      'BLEpU0nHH0hGHtu1VZcW9KlM4VL-M6hAli2XBg3PxbnIYhr1GD9aZj4RyNDkjHovj1GtCB5jrz5oPN9t5zjjHDw';

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'high_importance_channel', // id
    'Notifikasi Penting', // nama yang terlihat di pengaturan HP
    description: 'Channel untuk notifikasi dari Firebase Cloud Messaging',
    importance: Importance.max,
  );

  static Future<void> init() async {
    // 1. Minta izin notifikasi (Android 13+ akan muncul dialog izin)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('[FCM] Status izin: ${settings.authorizationStatus}');

    // 2. Inisialisasi flutter_local_notifications + buat channel
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _localNotif.initialize(
      settings: const InitializationSettings(android: androidInit),
      // Dipanggil saat notifikasi LOKAL (foreground) di-klik
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          _openDetail(jsonDecode(response.payload!) as Map<String, dynamic>);
        }
      },
    );
    await _localNotif
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // 3. Ambil FCM Token (alamat tujuan notifikasi untuk device ini)
    try {
      // ignore: deprecated_member_use
      final token = await _messaging.getToken(
        vapidKey: kIsWeb ? _webVapidKey : null,
      );
      debugPrint('[FCM] TOKEN: $token');
    } catch (e) {
      debugPrint('[FCM] Gagal mengambil token: $e');
    }

    // ignore: deprecated_member_use
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('[FCM] TOKEN BARU: $newToken');
      // Token berganti → beri tahu backend (jika sedang login)
      if (FirebaseAuth.instance.currentUser != null) {
        try {
          await ApiService.registerDevice(newToken);
        } on ApiException catch (e) {
          debugPrint('[API] Gagal memperbarui token: $e');
        }
      }
    });

    // 4. Subscribe awal ke topic "kelas" (hanya untuk Android/iOS, bukan Web)
    if (!kIsWeb) {
      await _messaging.subscribeToTopic(topicKelas);
    }

    // 5. FOREGROUND: pesan masuk saat aplikasi sedang dibuka
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // 6. BACKGROUND -> klik notifikasi -> aplikasi kembali terbuka
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('[FCM] Dibuka dari BACKGROUND');
      _openDetail(_messageToMap(message));
    });

    // 7. TERMINATED -> klik notifikasi -> aplikasi dijalankan dari awal
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('[FCM] Dibuka dari kondisi MATI (terminated)');
      _openDetail(_messageToMap(initialMessage));
    }

    // 8. (Tambahan) Aplikasi dibuka dari notifikasi LOKAL saat app sudah mati
    final launchDetails = await _localNotif.getNotificationAppLaunchDetails();
    final payload = launchDetails?.notificationResponse?.payload;
    if ((launchDetails?.didNotificationLaunchApp ?? false) && payload != null) {
      _openDetail(jsonDecode(payload) as Map<String, dynamic>);
    }
  }

  /// Subscribe ke topic "kelas".
  static Future<void> subscribeKelas() async {
    if (kIsWeb) {
      throw UnsupportedError('Topic FCM di Flutter didukung di Android/iOS.');
    }
    await _messaging.subscribeToTopic(topicKelas);
    debugPrint('[FCM] Subscribe topic: $topicKelas');
  }

  /// Unsubscribe dari topic "kelas".
  static Future<void> unsubscribeKelas() async {
    if (kIsWeb) {
      throw UnsupportedError('Topic FCM di Flutter didukung di Android/iOS.');
    }
    await _messaging.unsubscribeFromTopic(topicKelas);
    debugPrint('[FCM] Unsubscribe topic: $topicKelas');
  }

  static Future<void> _showForegroundNotification(RemoteMessage message) async {
    debugPrint('[FCM] Pesan FOREGROUND: ${message.notification?.title}');
    _foregroundController.add(message);
    final notification = message.notification;
    if (notification == null) return;

    var androidDetails = AndroidNotificationDetails(
      _channel.id,
      _channel.name,
      channelDescription: _channel.description,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    // Ada gambar? Unduh dan tampilkan sebagai Big Picture.
    final imageUrl = notification.android?.imageUrl;
    if (imageUrl != null) {
      try {
        final response = await http
            .get(Uri.parse(imageUrl))
            .timeout(const Duration(seconds: 5));
        if (response.statusCode == 200) {
          final bitmap = ByteArrayAndroidBitmap(response.bodyBytes);
          androidDetails = AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.max,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            largeIcon: bitmap,
            styleInformation: BigPictureStyleInformation(
              bitmap,
              largeIcon: bitmap,
              contentTitle: notification.title,
              summaryText: notification.body,
            ),
          );
        }
      } catch (e) {
        debugPrint('[FCM] Gagal mengunduh gambar notifikasi: $e');
      }
    }

    await _localNotif.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: jsonEncode(_messageToMap(message)),
    );
  }

  /// Gabungkan title, body, gambar, dan data menjadi satu Map.
  static Map<String, dynamic> _messageToMap(RemoteMessage message) {
    final imageUrl = message.notification?.android?.imageUrl ??
        message.notification?.apple?.imageUrl;
    return {
      'title': message.notification?.title ?? '-',
      'body': message.notification?.body ?? '-',
      ...message.data,
     'image_url': ?imageUrl,
    };
  }

  /// Buka halaman detail notifikasi.
  static void _openDetail(Map<String, dynamic> data) {
    void push() {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => NotificationDetailScreen(data: data),
        ),
      );
    }

   
    if (navigatorKey.currentState != null) {
      push();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => push());
    }
  }
}