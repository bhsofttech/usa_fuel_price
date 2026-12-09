import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/app_settings_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;
  bool _notificationsEnabled = true;
  bool _maintReminders = true;
  bool _insuranceReminders = true;
  bool _regReminders = true;
  bool _loanReminders = true;
  bool _leaseReminders = true;
  bool _budgetAlerts = true;

  NotificationService._init();

  bool get isNotificationsEnabled => _notificationsEnabled;
  bool get maintRemindersEnabled => _notificationsEnabled && _maintReminders;
  bool get insuranceRemindersEnabled => _notificationsEnabled && _insuranceReminders;
  bool get regRemindersEnabled => _notificationsEnabled && _regReminders;
  bool get loanRemindersEnabled => _notificationsEnabled && _loanReminders;
  bool get leaseRemindersEnabled => _notificationsEnabled && _leaseReminders;
  bool get budgetAlertsEnabled => _notificationsEnabled && _budgetAlerts;

  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
  }

  void applySettings(ApplicationSettingsModel settings) {
    _notificationsEnabled = settings.notificationsEnabled;
    _maintReminders = settings.maintReminders;
    _insuranceReminders = settings.insuranceReminders;
    _regReminders = settings.regReminders;
    _loanReminders = settings.loanReminders;
    _leaseReminders = settings.leaseReminders;
    _budgetAlerts = settings.budgetAlerts;
  }

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      const LinuxInitializationSettings linuxSettings = LinuxInitializationSettings(
        defaultActionName: 'Open notification',
      );

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
        linux: linuxSettings,
      );

      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isLinux)) {
        await _notificationsPlugin.initialize(
          settings: settings,
          onDidReceiveNotificationResponse: (NotificationResponse response) {
            debugPrint('Notification clicked: ${response.payload}');
          },
        );
      }
      _isInitialized = true;
    } catch (e) {
      debugPrint('NotificationService init warning: $e');
    }
  }

  Future<void> requestPermissions() async {
    try {
      if (!kIsWeb && Platform.isAndroid) {
        final androidImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.requestNotificationsPermission();
      } else if (!kIsWeb && Platform.isIOS) {
        final iosImpl = _notificationsPlugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);
      }
    } catch (e) {
      debugPrint('Error requesting notification permissions: $e');
    }
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    if (!_notificationsEnabled) return;

    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        'car_maintenance_channel',
        'Vehicle Maintenance Reminders',
        channelDescription: 'Notifications for upcoming vehicle service, tire rotation and maintenance reminders',
        importance: Importance.high,
        priority: Priority.high,
      );
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

      const NotificationDetails details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
        linux: LinuxNotificationDetails(),
      );

      // Show or trigger notification across supported desktop & mobile platforms
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isLinux)) {
        await _notificationsPlugin.show(
          id: id,
          title: title,
          body: body,
          notificationDetails: details,
          payload: payload,
        );
      }
    } catch (e) {
      debugPrint('Error scheduling notification: $e');
    }
  }

  Future<void> cancelNotification(int id) async {
    try {
      await _notificationsPlugin.cancel(id: id);
    } catch (e) {
      debugPrint('Error canceling notification: $e');
    }
  }

  Future<void> cancelAllNotifications() async {
    try {
      await _notificationsPlugin.cancelAll();
    } catch (e) {
      debugPrint('Error canceling all notifications: $e');
    }
  }
}
