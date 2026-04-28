import 'dart:async';
import 'dart:ui';
import 'package:eat_plus/l10n/app_localizations.dart';
import 'package:eat_plus/screens/auth/auth_check_screen.dart';
import 'package:eat_plus/screens/auth/login_screen.dart';
import 'package:eat_plus/utils/language_provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:provider/provider.dart';
import 'network/api_service.dart';
import 'package:eat_plus/utils/util_functions.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';



import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      if (kDebugMode) {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          false,
        );
      } else {
        await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
          true,
        );
      }

      FirebaseMessaging.onBackgroundMessage(
        _firebaseMessagingBackgroundHandler,
      );

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinInit = DarwinInitializationSettings();
      final initSettings = InitializationSettings(
        android: androidInit,
        iOS: darwinInit,
      );
      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: (response) {},
      );

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);
        FirebaseCrashlytics.instance.recordFlutterFatalError(details);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };

      runApp(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ],
          child: const FoodDeliveryApp(),
        ),
      );
    },
    (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    },
  );
}

class FoodDeliveryApp extends StatefulWidget {
  const FoodDeliveryApp({super.key});

  @override
  State<FoodDeliveryApp> createState() => _FoodDeliveryAppState();
}

class _FoodDeliveryAppState extends State<FoodDeliveryApp> {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _checkForForceUpdate();
    _requestPermissionsAndInitFCM();
    _listenForMessages();
    _listenTokenRefresh();
  }

  Future<void> _requestPermissionsAndInitFCM() async {
    // Request permissions (especially for iOS and android )
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    // On iOS show banners in foreground:
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );

    // Get token and send to server (optionally store on client)
    final token = await _messaging.getToken();
    if (token != null) {
      // printToConsole('FCM token: $token');
      // You will likely send this when user logs in. It's OK to send now too.
      // await _apiService.sendFcmTokenToServer(token: token);
    }
  }

  void _listenTokenRefresh() {
    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      debugPrintToConsole('FCM token refreshed: $newToken');
      final user = await _apiService.getSavedUser();
      if (user != null) {
        await _apiService.sendFcmTokenToServer(
          token: newToken,
          personId: user.personId ?? 0,
        );
      }
    });
  }

  void _listenForMessages() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrintToConsole('Foreground message: ${message.messageId}');
      _showLocalNotification(message);
    });

    // When a user taps a notification and app opens from background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrintToConsole('Notification caused app open: ${message.data}');
    });

    // When app launched from terminated state via a notification
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        debugPrintToConsole('Initial message (cold start): ${message.data}');
        // handle navigation / logic here
      }
    });
  }

  Future<void> _checkForForceUpdate() async {
    try {
      final info = await InAppUpdate.checkForUpdate();

      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
      }
    } catch (e) {
      // ignore or log
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    final androidDetails = AndroidNotificationDetails(
      'default_channel',
      'Default',
      importance: Importance.max,
      priority: Priority.high,
      icon: 'ic_notification',
    );
    final platform = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      n.hashCode,
      n.title,
      n.body,
      platform,
      payload: message.data.isNotEmpty ? message.data.toString() : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    const primaryColor = Color(0xFFF26C11);

    return MaterialApp(
      navigatorKey: navigatorKey,
      locale: languageProvider.appLocale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      title: 'Food Delivery',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'BeVietnamPro',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
        ),

        // appBarTheme: const AppBarTheme(
        //   backgroundColor: primaryColor,
        //   foregroundColor: Colors.white,
        // ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
      ),
      home: AuthCheckScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        // '/home': (context) => const HomeScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
