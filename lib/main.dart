import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:usa_gas_price/google_ads_controller.dart';

import 'core/constants/app_constants.dart';
import 'core/database/database_helper.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_feedback.dart';
import 'core/utils/formatters.dart';
import 'data/repositories/app_settings_repository.dart';
import 'data/services/notification_service.dart';
import 'modules/main_nav/controllers/main_nav_controller.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

const bool isTestMode = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();

  // Initialize Firebase before database/settings setup so startup issues elsewhere cannot block analytics
  await Firebase.initializeApp();

  try {
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    await FirebaseAnalytics.instance.logAppOpen();
  } catch (e) {
    debugPrint('Firebase Analytics init warning: $e');
  }

  // Initialize SQLite database
  await DatabaseHelper.instance.database;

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
  late final List<NavigatorObserver> _navigatorObservers;

  final GoogleAdsController googleAdsController = Get.put(
    GoogleAdsController(),
  );
  @override
  void initState() {
    super.initState();
    _navigatorObservers = Firebase.apps.isNotEmpty
        ? <NavigatorObserver>[
            FirebaseAnalyticsObserver(
              analytics: FirebaseAnalytics.instance,
              nameExtractor: _extractScreenName,
            ),
          ]
        : const <NavigatorObserver>[];
  }

  String? _extractScreenName(RouteSettings settings) {
    if (settings.name == AppRoutes.main) {
      return Get.isRegistered<MainNavController>()
          ? Get.find<MainNavController>().currentScreenName
          : AppRoutes.dashboard;
    }
    return settings.name;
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
      navigatorObservers: _navigatorObservers,
      defaultTransition: Transition.cupertino,
    );
  }
}
