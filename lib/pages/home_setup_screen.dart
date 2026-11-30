import 'dart:async';
// ignore_for_file: unused_field

import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/controller/stock_controller.dart';
import 'package:usa_gas_price/controller/update_controller.dart';
import 'package:usa_gas_price/time/world_clock_screen.dart';
import 'package:usa_gas_price/pages/garage/garage_hub_screen.dart';
import 'package:usa_gas_price/pages/desial_price.dart';
import 'package:usa_gas_price/pages/ev_price.dart';
import 'package:usa_gas_price/pages/gas_price.dart';
import 'package:usa_gas_price/pages/map_screen.dart';
import 'package:usa_gas_price/pages/market/market_page.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/controller/reward_ads_controller.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class HomeSetupScreen extends StatefulWidget {
  const HomeSetupScreen({super.key});

  @override
  HomeSetupScreenState createState() => HomeSetupScreenState();
}

class HomeSetupScreenState extends State<HomeSetupScreen> {
  final GasController _gasController = Get.put(GasController());
  final StockController stockConroller = Get.put(StockController());
  final GoogleAdsController googleAdsController =
      Get.put(GoogleAdsController());
  final UpdateController updateController = Get.put(UpdateController());
  final RewardAdsController _rewardAdsController =
      Get.put(RewardAdsController());

  final Color primaryBlue = AppColors.brick;
  final Color darkBlue = AppColors.brickDark;

  int _selectedIndex = 0;

  // Unlock status for tabs: Gas (index 2) and Stock (index 4)
  bool _isGasUnlocked = false;
  bool _isStockUnlocked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _loadUnlockStatus();
    });
  }

  Future<void> _loadUnlockStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;

    // Check Gas (index 2)
    final gasUnlockTime = prefs.getInt('gas_unlock_time') ?? 0;
    final gasUnlocked = now < gasUnlockTime;

    // Check Stock (index 4)
    final stockUnlockTime = prefs.getInt('stock_unlock_time') ?? 0;
    final stockUnlocked = now < stockUnlockTime;

    if (mounted) {
      setState(() {
        _isGasUnlocked = gasUnlocked;
        _isStockUnlocked = stockUnlocked;
      });
    }

    if (gasUnlocked) {
      _scheduleAutoLock(2, Duration(milliseconds: gasUnlockTime - now));
    }
    if (stockUnlocked) {
      _scheduleAutoLock(4, Duration(milliseconds: stockUnlockTime - now));
    }
  }

  Future<void> _unlockTab(int tabIndex) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final unlockUntil = now + (24 * 60 * 60 * 1000); // 24 hours in milliseconds

    if (tabIndex == 2) {
      await prefs.setInt('gas_unlock_time', unlockUntil);
      if (mounted) {
        setState(() {
          _isGasUnlocked = true;
        });
      }
      _scheduleAutoLock(2, const Duration(hours: 24));
    } else if (tabIndex == 4) {
      await prefs.setInt('stock_unlock_time', unlockUntil);
      if (mounted) {
        setState(() {
          _isStockUnlocked = true;
        });
      }
      _scheduleAutoLock(4, const Duration(hours: 24));
    }
  }

  Timer? _gasLockTimer;
  Timer? _stockLockTimer;

  void _scheduleAutoLock(int tabIndex, Duration duration) {
    if (duration.isNegative) duration = Duration.zero;
    if (tabIndex == 2) {
      _gasLockTimer?.cancel();
      _gasLockTimer = Timer(duration, () {
        if (mounted) {
          setState(() {
            _isGasUnlocked = false;
          });
        }
      });
    } else if (tabIndex == 4) {
      _stockLockTimer?.cancel();
      _stockLockTimer = Timer(duration, () {
        if (mounted) {
          setState(() {
            _isStockUnlocked = false;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _gasLockTimer?.cancel();
    _stockLockTimer?.cancel();
    super.dispose();
  }

  Future<void> handleTabTap(int index) async {
    // Check internet connection first
    final hasInternet = await _checkInternetConnection();

    if (!hasInternet) {
      _showNoInternetToast();
      return;
    }

    // Check if Gas (2) or Stock (4) are locked
    if ((index == 2 && !_isGasUnlocked) || (index == 4 && !_isStockUnlocked)) {
      _showUnlockDialog(index);
      return;
    }

    if (mounted) {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _showUnlockDialog(int tabIndex) {
    final tabName = tabIndex == 2 ? 'Gas' : 'Stock';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.brick.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.lock_rounded, color: AppColors.brick, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Unlock $tabName',
                style: AppTextStyles.display(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Watch a short video ad to unlock $tabName.',
          style: AppTextStyles.body(
            fontSize: 14,
            color: AppColors.textMuted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: const TextStyle(
                fontFamily: 'SF Pro Text',
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.brick,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            onPressed: () {
              Navigator.pop(context);
              _showLoadingAndAd(tabIndex);
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.play_circle_fill_rounded, size: 18, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  'Watch',
                  style: const TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLoadingAndAd(int tabIndex) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          backgroundColor: AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.brick),
              ),
              const SizedBox(height: 16),
              Text(
                'Loading ad...',
                style: AppTextStyles.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    _rewardAdsController.loadAndShowRewardedAd(
      onAdLoaded: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
      },
      onRewardEarned: () async {
        await _unlockTab(tabIndex);
        if (mounted) {
          setState(() {
            _selectedIndex = tabIndex;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${tabIndex == 2 ? 'Gas' : 'Stock'} unlocked!',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor: AppColors.brick,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      },
      onAdSkipped: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Watch the video ad to unlock this feature.',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.orange.shade800,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      },
      onAdFailedToLoad: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'Failed to load video ad. Please try again later.',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.red.withValues(alpha: 0.9),
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        }
      },
    );
  }

  Future<bool> _checkInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity().timeout(const Duration(seconds: 2));
      return !connectivityResult.contains(ConnectivityResult.none);
    } catch (_) {
      return true;
    }
  }

  void _showNoInternetToast() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.wifi_off, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
                child: Text(
                    'Please check your internet connection and try again',
                    style: TextStyle(color: Colors.white))),
          ],
        ),
        backgroundColor: Colors.red.withValues(alpha: 0.9),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Scaffold(
        backgroundColor: AppColors.cream, // App cream background
        extendBody: true,
        bottomNavigationBar: _buildIOSNavBar(),
        body: Container(
          color: AppColors.cream,
          child: Column(children: [
            _selectedIndex == 0
                ? const Expanded(child: GasMapHitTestApp())
                : _selectedIndex == 1
                    ? const Expanded(child: WorldClockScreen())
                    : _selectedIndex == 2
                        ? const Expanded(child: GasPrice())
                        : _selectedIndex == 3
                            ? const Expanded(child: EvPrice())
                            : _selectedIndex == 4
                                ? const Expanded(child: MarketPage())
                                : _selectedIndex == 5
                                    ? const Expanded(child: DesialPrice())
                                    : const Expanded(
                                        child: GarageHubScreen(showBackButton: false))
          ]),
        ),
      ),
    );
  }

  Widget _buildIOSNavBar() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            color: AppColors.ink,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 12,
                spreadRadius: 2,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: BottomNavigationBar(
              backgroundColor: AppColors.ink,
              selectedItemColor: AppColors.navSelected,
              unselectedItemColor: AppColors.navUnselected,
              selectedLabelStyle: AppTextStyles.navLabel(isSelected: true),
              unselectedLabelStyle: AppTextStyles.navLabel(isSelected: false),
              elevation: 0,
              currentIndex: _selectedIndex,
              onTap: handleTabTap,
              type: BottomNavigationBarType.fixed,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              items: [
                _buildNavItem(
                  icon: Icons.map_outlined,
                  activeIcon: Icons.map,
                  label: 'Avg',
                  index: 0,
                ),
                _buildNavItem(
                  icon: Icons.access_time_outlined,
                  activeIcon: Icons.access_time_filled,
                  label: 'Clock',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.local_gas_station_outlined,
                  activeIcon: Icons.local_gas_station,
                  label: 'Gas',
                  index: 2,
                ),
                _buildNavItem(
                  icon: Icons.ev_station_outlined,
                  activeIcon: Icons.ev_station,
                  label: 'EV',
                  index: 3,
                ),
                _buildNavItem(
                  icon: Icons.bar_chart_rounded,
                  activeIcon: Icons.bar_chart_rounded,
                  label: 'Stock',
                  index: 4,
                ),
                _buildNavItem(
                  icon: Icons.oil_barrel_outlined,
                  activeIcon: Icons.oil_barrel,
                  label: 'Diesel',
                  index: 5,
                ),
                _buildNavItem(
                  icon: Icons.garage_outlined,
                  activeIcon: Icons.garage,
                  label: 'Garage',
                  index: 6,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required int index,
  }) {
    final isLocked = (index == 2 && !_isGasUnlocked) ||
        (index == 4 && !_isStockUnlocked);

    return BottomNavigationBarItem(
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Icon(icon, size: 22, color: AppColors.navUnselected),
          ),
          if (isLocked)
            Positioned(
              top: -2,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF9500),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 9,
                ),
              ),
            ),
        ],
      ),
      activeIcon: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.navSelected.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(activeIcon, size: 22, color: AppColors.navSelected),
          ),
          if (isLocked)
            Positioned(
              top: -2,
              right: -4,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: Color(0xFFFF9500),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 9,
                ),
              ),
            ),
        ],
      ),
      label: label,
    );
  }
}


// // ignore_for_file: unused_field

// import 'package:usa_gas_price/controller/airlines_controller.dart';
// import 'package:usa_gas_price/controller/eu_fule_controller.dart';
// import 'package:usa_gas_price/controller/gas_controller.dart';
// import 'package:usa_gas_price/controller/google_ads_controller.dart';
// import 'package:usa_gas_price/controller/stock_controller.dart';
// import 'package:usa_gas_price/controller/time_controller.dart';
// import 'package:usa_gas_price/controller/update_controller.dart';
// import 'package:usa_gas_price/controller/weather_controller.dart';
// import 'package:usa_gas_price/flight/home_setup_screen.dart';
// import 'package:usa_gas_price/pages/europe/eu_service_screen.dart';
// import 'package:usa_gas_price/pages/market/market_page.dart';
// import 'package:usa_gas_price/pages/service_page.dart';
// import 'package:usa_gas_price/pages/desial_price.dart';
// import 'package:usa_gas_price/pages/ev_price.dart';
// import 'package:usa_gas_price/pages/gas_price.dart';
// import 'package:usa_gas_price/pages/map_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:usa_gas_price/pages/weather_screen.dart';

// class HomeSetupScreen extends StatefulWidget {
//   const HomeSetupScreen({super.key});

//   @override
//   _HomeSetupScreenState createState() => _HomeSetupScreenState();
// }

// class _HomeSetupScreenState extends State<HomeSetupScreen> {
//   final GasController _gasController = Get.put(GasController());
//   final TimeController _timeController = Get.put(TimeController());
//   final UpdateController _updateController = Get.put(UpdateController());
//   final EUFuelController _euFuelController = Get.put(EUFuelController());
//   final StockController stockConroller = Get.put(StockController());
//   final WeatherController weatherController = Get.put(WeatherController());
//   final AirlinesController _airlinesController = Get.put(AirlinesController());
//   final Color primaryBlue = const Color(0xFF007AFF); // iOS system blue
//   final Color darkBlue = const Color(0xFF0A4B9A); // Darker blue variant

//   int _selectedIndex = 0;

//   @override
//   void initState() {
//     super.initState();
 
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       top: false,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF2F2F7), // iOS style background
//         extendBody: true,
//         bottomNavigationBar: _buildIOSNavBar(),
//         body: Container(
//           color: const Color(0xFFF2F2F7),
//           child: Column(children: [
//             _selectedIndex == 0
//                 ? const Expanded(child: GasMapHitTestApp())
//                 : _selectedIndex == 1
//                     ? const Expanded(child: GasPrice())
//                     : _selectedIndex == 2
//                         ? const Expanded(child: FlightHomeSetupScreen())
//                         : _selectedIndex == 3
//                             ? const Expanded(child: DesialPrice())
//                             : _selectedIndex == 4
//                                 ? const Expanded(child: EvPrice())
//                                 : _selectedIndex == 5
//                                     ? const Expanded(
//                                         child: MarketPage())
//                                     : _selectedIndex == 6
//                                         ? const Expanded(
//                                             child: EUServiceScreen())
//                                         : const Expanded(child: ServicePage())
//           ]),
//         ),
//       ),
//     );
//   }

//   Widget _buildIOSNavBar() {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(20),
//             color: Colors.red,
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 10,
//                 spreadRadius: 2,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(20),
//             child: BottomNavigationBar(
//               backgroundColor: Colors.white,
//               selectedItemColor: primaryBlue,
//               unselectedItemColor: const Color(0xFF8E8E93), // iOS gray
//               selectedLabelStyle: const TextStyle(
//                 fontFamily: "SF Pro Text",
//                 fontSize: 12.0,
//                 fontWeight: FontWeight.w500,
//                 height: 1.5,
//               ),
//               unselectedLabelStyle: const TextStyle(
//                 fontFamily: "SF Pro Text",
//                 fontSize: 12.0,
//                 fontWeight: FontWeight.w400,
//                 height: 1.5,
//               ),
//               elevation: 0,
//               currentIndex: _selectedIndex,
//               onTap: (index) {
//                 if (mounted) {
//                   setState(() {
//                     _selectedIndex = index;
//                   });
//                 }
//               },
//               type: BottomNavigationBarType.fixed,
//               showSelectedLabels: true,
//               showUnselectedLabels: true,
//               items: [
//                 _buildNavItem(
//                   icon: Icons.map_outlined,
//                   activeIcon: Icons.map,
//                   label: 'Map',
//                   index: 0,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.local_gas_station_outlined,
//                   activeIcon: Icons.local_gas_station,
//                   label: 'Gas',
//                   index: 1,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.flight,
//                   activeIcon: Icons.flight,
//                   label: 'Flights',
//                   index: 2,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.oil_barrel_outlined,
//                   activeIcon: Icons.oil_barrel,
//                   label: 'Diesel',
//                   index: 3,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.electric_bolt_outlined,
//                   activeIcon: Icons.electric_bolt,
//                   label: 'EV',
//                   index: 4,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.bar_chart_rounded,
//                   activeIcon: Icons.bar_chart_rounded,
//                   label: 'Stock',
//                   index: 5,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.directions_car_outlined,
//                   activeIcon: Icons.directions_car,
//                   label: 'Europe',
//                   index: 6,
//                 ),
//                 _buildNavItem(
//                   icon: Icons.more_horiz,
//                   activeIcon: Icons.more_horiz,
//                   label: 'More',
//                   index: 8,
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   BottomNavigationBarItem _buildNavItem({
//     required IconData icon,
//     required IconData activeIcon,
//     required String label,
//     required int index,
//   }) {
//     return BottomNavigationBarItem(
//       icon: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 2),
//         child: Icon(icon, size: 24),
//       ),
//       activeIcon: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 2),
//         child: Icon(activeIcon, size: 24),
//       ),
//       label: label,
//     );
//   }
// }
