import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../constants/app_strings.dart';
import '../main.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  FirebaseRemoteConfig? _remoteConfig;
  bool _isInitialized = false;

  final FlutterLocalNotificationsPlugin _localNotificationsPlugin = 
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      
      _remoteConfig = FirebaseRemoteConfig.instance;
      
      await _initRemoteConfig();
      await _initLocalNotifications();
      await _initMessaging();
      
      _isInitialized = true;
      debugPrint("######Firebase services initialized successfully.");
    } catch (e) {
      debugPrint("Firebase init error: $e");
      _isInitialized = false;
    }
  }

  Future<void> _initLocalNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _localNotificationsPlugin.initialize(initializationSettings);
    await FirebaseMessaging.instance.subscribeToTopic("radio_users");
    debugPrint("✅ Subscribed to radio_users topic");

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    await _localNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  Future<void> _initRemoteConfig() async {
    if (_remoteConfig == null) return;
    
    try {
      await _remoteConfig!.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: const Duration(hours: 1),
      ));

      await _remoteConfig!.setDefaults({
        'radio_url': AppStrings.radioUrl,
        'share_message': AppStrings.shareMessage,
      });

      await _remoteConfig!.fetchAndActivate();
    } catch (e) {
      debugPrint("Remote Config error: $e");
    }
  }

  String get radioUrl {
    if (!_isInitialized || _remoteConfig == null) return AppStrings.radioUrl;
    try {
      final url = _remoteConfig!.getString('radio_url');
      return (url.isNotEmpty) ? url : AppStrings.radioUrl;
    } catch (e) {
      return AppStrings.radioUrl;
    }
  }

  Future<void> _initMessaging() async {
    try {
      FirebaseMessaging messaging = FirebaseMessaging.instance;
      
      NotificationSettings settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      debugPrint('User granted permission: ${settings.authorizationStatus}');

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint("#############Received foreground message: ${message.data}");
        
        // Show local notification if message has a notification body
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;

        if (notification != null && android != null) {
          _localNotificationsPlugin.show(
            notification.hashCode,
            notification.title,
            notification.body,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'high_importance_channel',
                'High Importance Notifications',
                icon: '@mipmap/ic_launcher',
              ),
            ),
          );
        }

        if (message.data['action'] == 'play') {
          audioHandler.play();
        }
      });

      // Handle notification clicks
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        if (message.data['action'] == 'play') {
          audioHandler.play();
        }
      });
    } catch (e) {
      debugPrint("#######Messaging init error: $e");
    }
  }
}
