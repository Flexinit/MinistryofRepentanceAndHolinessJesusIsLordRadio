import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'screens/landing_screen.dart';
import 'constants/app_colors.dart';
import 'constants/app_strings.dart';
import 'audio_handler.dart';
import 'services/firebase_service.dart';

late MyAudioHandler audioHandler;

final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
GlobalKey<ScaffoldMessengerState>();

/// 🔥 Background FCM handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  debugPrint("Handling background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await FirebaseService().init();

  audioHandler = await initAudioService();

  runApp(const RepentAndPrepareApp());
}

class RepentAndPrepareApp extends StatefulWidget {
  const RepentAndPrepareApp({super.key});

  @override
  State<RepentAndPrepareApp> createState() => _RepentAndPrepareAppState();
}

class _RepentAndPrepareAppState extends State<RepentAndPrepareApp> {
  late StreamSubscription<List<ConnectivityResult>> _subscription;

  bool _wasPlayingBeforeDisconnect = false;

  @override
  void initState() {
    super.initState();
    //_startNetworkListener();
  }

  /// ✅ REAL internet check
  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void _startNetworkListener() {
    _subscription = Connectivity().onConnectivityChanged.listen(
          (List<ConnectivityResult> results) async {
        final result = results.first;

        if (result == ConnectivityResult.none || !(await hasInternet())) {
          _onDisconnected();
        } else {
          _onReconnected();
        }
      },
    );
  }

  void _onDisconnected() {
    debugPrint("❌ Network lost");

    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text("Please check your internet connection")),
    );

    if (audioHandler.playbackState.value.playing) {
      _wasPlayingBeforeDisconnect = true;
      audioHandler.pause();
    }
  }

  void _onReconnected() {
    debugPrint("✅ Network restored");

    scaffoldMessengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text("Back online")),
    );

    if (_wasPlayingBeforeDisconnect) {
      audioHandler.play();
      _wasPlayingBeforeDisconnect = false;
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: scaffoldMessengerKey,
      theme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'Arial', // <-- Global Arial Bold applied
        textTheme: const TextTheme(
          bodySmall: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          titleSmall: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          titleMedium: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          labelSmall: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          labelMedium: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
          labelLarge: TextStyle(fontFamily: 'Arial', fontWeight: FontWeight.bold),
        ),
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primaryBlue,
          brightness: Brightness.dark,
        ),
      ),
      home: const LandingScreen(),
    );
  }
}