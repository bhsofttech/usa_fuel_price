import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/google_ads_controller.dart';

import '../../../routes/app_routes.dart';

class _TabScreenMeta {
  final String screenName;
  final String screenClass;
  const _TabScreenMeta(this.screenName, this.screenClass);
}

class MainNavController extends GetxController {
  static const List<_TabScreenMeta> _tabScreens = [
    _TabScreenMeta(AppRoutes.dashboard, 'DashboardView'),
    _TabScreenMeta(AppRoutes.vehicleList, 'VehicleListView'),
    _TabScreenMeta(AppRoutes.fuelList, 'FuelListView'),
    _TabScreenMeta(AppRoutes.expenseList, 'ExpenseListView'),
    _TabScreenMeta(AppRoutes.settings, 'SettingsView'),
  ];

  final RxInt currentIndex = 0.obs;

  String get currentScreenName => _tabScreens[currentIndex.value].screenName;

  void changeTab(int index) {
    if (index < 0 ||
        index >= _tabScreens.length ||
        currentIndex.value == index) {
      return;
    }
    Get.find<GoogleAdsController>().navigateWithAd(
      onAction: () {
        currentIndex.value = index;
        _logTabScreenView(index);
      },
    );
  }

  Future<void> _logTabScreenView(int index) async {
    if (Firebase.apps.isEmpty) return;
    final meta = _tabScreens[index];
    try {
      await FirebaseAnalytics.instance.logScreenView(
        screenName: meta.screenName,
        screenClass: meta.screenClass,
      );
    } catch (e) {
      debugPrint('Analytics logScreenView error: $e');
    }
  }
}
