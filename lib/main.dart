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
      statusBarIconBrightness:
          initialThemeMode == ThemeMode.dark ? Brightness.light : Brightness.dark,
    ),
  );

  runApp(CarExpenseTrackerApp(initialThemeMode: initialThemeMode));
}

class CarExpenseTrackerApp extends StatelessWidget {
  final ThemeMode initialThemeMode;

  const CarExpenseTrackerApp({super.key, this.initialThemeMode = ThemeMode.system});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: AppFeedback.messengerKey,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: initialThemeMode,
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
    );
  }
}
