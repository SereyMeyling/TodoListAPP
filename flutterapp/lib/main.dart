import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:demo_sccess_refresh_token_app/core/services/notification_service.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:demo_sccess_refresh_token_app/core/bindings/initial_binding.dart';
import 'package:demo_sccess_refresh_token_app/routes/app_pages.dart';
import 'package:demo_sccess_refresh_token_app/routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.initialize();

  // =========================
  // Firebase
  // =========================
  await Firebase.initializeApp();

  // =========================
  // Firebase Cloud Messaging
  // =========================
  final messaging = FirebaseMessaging.instance;

  try {
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print(
      '🔔 Notification permission: '
      '${settings.authorizationStatus}',
    );

    final token = await messaging.getToken();

    print('🔥 FCM TOKEN: $token');
  } catch (e) {
    print('⚠️ FCM setup failed: $e');
  }

  // =========================
  // Firebase Analytics
  // =========================
  final analytics = FirebaseAnalytics.instance;

  await analytics.logEvent(
    name: 'app_started',
    parameters: {'source': 'flutter_app'},
  );

  print('🔥 Firebase Analytics event: app_started SENT');

  // =========================
  // Firebase Crashlytics
  // =========================
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  print('🔥 Firebase Crashlytics initialized');

  // =========================
  // GetStorage
  // =========================
  await GetStorage.init();

  // =========================
  // Start App
  // =========================
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),

      initialRoute: AppRoutes.splash,

      initialBinding: InitialBinding(),

      getPages: AppPages.pages,
    );
  }
}
// kim@gmail.com
//123456789