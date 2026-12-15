import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'core/constants/app_constants.dart';
import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_feedback.dart';
import 'core/utils/formatters.dart';
import 'data/repositories/app_settings_repository.dart';
import 'data/services/notification_service.dart';
import 'routes/app_pages.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SQLite database
  await DatabaseHelper.instance.database;

  await Firebase.initializeApp();

  // Initialize local notifications & load persisted user preferences
  await NotificationService.instance.init();
  final appSettings = await AppSettingsRepository().loadSettings();
  AppFormatters.applySettings(appSettings);
  NotificationService.instance.applySettings(appSettings);

  final initialThemeMode = appSettings.themeMode == 'Dark'
      ? ThemeMode.dark
      : (appSettings.themeMode == 'Light' ? ThemeMode.light : ThemeMode.system);

  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: initialThemeMode == ThemeMode.dark
          ? Brightness.light
          : Brightness.dark,
    ),
  );

  runApp(CarExpenseTrackerApp(initialThemeMode: initialThemeMode));
}

class CarExpenseTrackerApp extends StatefulWidget {
  final ThemeMode initialThemeMode;

  const CarExpenseTrackerApp({
    super.key,
    this.initialThemeMode = ThemeMode.system,
  });

  @override
  State<CarExpenseTrackerApp> createState() => _CarExpenseTrackerAppState();
}

class _CarExpenseTrackerAppState extends State<CarExpenseTrackerApp> {
  final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

  @override
  void initState() {
    super.initState();
    // Enable Firebase Analytics auto-tracking (works immediately)
    FirebaseAnalyticsObserver(analytics: analytics);
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: AppFeedback.messengerKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: widget.initialThemeMode,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
    );
  }
}
