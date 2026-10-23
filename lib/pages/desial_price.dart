import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';

import '../widgets/data_widget.dart';

class DesialPrice extends StatefulWidget {
  final bool showAppBar;
  const DesialPrice({super.key, this.showAppBar = true});

  @override
  State<DesialPrice> createState() => _DesialPriceState();
}

class _DesialPriceState extends State<DesialPrice>
    with TickerProviderStateMixin {
  final GasController _gasController = Get.find();

  // Palette Tokens matching app design system
  final Color primaryBlue = AppColors.brick;
  final Color darkBlue = AppColors.brickDark;
  final Color lightBlue = AppColors.gold;
  final Color backgroundGray = AppColors.cream;
  final Color cardWhite = AppColors.card;
  final Color textPrimary = AppColors.ink;
  final Color textSecondary = AppColors.textMuted;
  final Color separatorGray = AppColors.line;
  final Color dieselOrange = AppColors.brick;
  final Color dieselPurple = AppColors.inkSoft;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      callApi();
    });
  }

  Future<void> callApi() async {
    if (_gasController.gasInfo.isNotEmpty) {
      _animationController.forward();
      return;
    }
    await _gasController.fetchGasPrice(endPoint: "/state-gas-price-averages/");
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: widget.showAppBar ? _buildAppBar() : null,
      body: SafeArea(
        top: widget.showAppBar,
        child: Container(
          color: backgroundGray,
          child: Obx(
            () => (_gasController.showGasLoading.value &&
                    _gasController.gasInfo.isEmpty)
                ? _buildLoadingState()
                : _buildDieselPriceContent(),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leadingWidth: 50,
      backgroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: true,
      title: Text(
        "USA State Diesel Prices",
        style: AppTextStyles.display(
          color: Colors.white,
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.access_time_outlined,
            color: AppColors.goldTint,
          ),
          onPressed: () {
            Get.to(() => const TimeSetupScreen());
          },
        ).paddingOnly(bottom: 5),
      ],
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SpinKitFadingCircle(
            color: primaryBlue,
            size: 36.0,
          ),
          const SizedBox(height: 16),
          Text(
            "Loading Diesel Prices...",
            style: AppTextStyles.body(
              color: textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDieselPriceContent() {
    return Column(
      children: [
        _buildHeaderStats(),
        Expanded(
          child: _buildDieselPriceList(),
        ),
      ],
    );
  }

  Widget _buildHeaderStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        color: AppColors.card,
        border: Border.all(color: AppColors.line, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryBlue, darkBlue],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Diesel Fuel Prices",
                  style: AppTextStyles.display(
                    color: AppColors.ink,
                    fontSize: 18.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                const DateTimeWidget(),
                const SizedBox(height: 4),
                Text(
                  "${_gasController.gasInfo.length} states available",
                  style: AppTextStyles.body(
                    color: AppColors.textMuted,
                    fontSize: 13.0,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDieselPriceList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        itemCount: _gasController.gasInfo.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return _buildDieselPriceCard(index);
        },
      ),
    );
  }

  static const Map<String, String> _stateNameToAbbrev = {
    'ALABAMA': 'AL',
    'ALASKA': 'AK',
    'ARIZONA': 'AZ',
    'ARKANSAS': 'AR',
    'CALIFORNIA': 'CA',
    'COLORADO': 'CO',
    'CONNECTICUT': 'CT',
    'DELAWARE': 'DE',
    'FLORIDA': 'FL',
    'GEORGIA': 'GA',
    'HAWAII': 'HI',
    'IDAHO': 'ID',
    'ILLINOIS': 'IL',
    'INDIANA': 'IN',
    'IOWA': 'IA',
    'KANSAS': 'KS',
    'KENTUCKY': 'KY',
    'LOUISIANA': 'LA',
    'MAINE': 'ME',
    'MARYLAND': 'MD',
    'MASSACHUSETTS': 'MA',
    'MICHIGAN': 'MI',
    'MINNESOTA': 'MN',
    'MISSISSIPPI': 'MS',
    'MISSOURI': 'MO',
    'MONTANA': 'MT',
    'NEBRASKA': 'NE',
    'NEVADA': 'NV',
    'NEW HAMPSHIRE': 'NH',
    'NEW JERSEY': 'NJ',
    'NEW MEXICO': 'NM',
    'NEW YORK': 'NY',
    'NORTH CAROLINA': 'NC',
    'NORTH DAKOTA': 'ND',
    'OHIO': 'OH',
    'OKLAHOMA': 'OK',
    'OREGON': 'OR',
    'PENNSYLVANIA': 'PA',
    'RHODE ISLAND': 'RI',
    'SOUTH CAROLINA': 'SC',
    'SOUTH DAKOTA': 'SD',
    'TENNESSEE': 'TN',
    'TEXAS': 'TX',
    'UTAH': 'UT',
    'VERMONT': 'VT',
    'VIRGINIA': 'VA',
    'WASHINGTON': 'WA',
    'WEST VIRGINIA': 'WV',
    'WISCONSIN': 'WI',
    'WYOMING': 'WY',
    'DISTRICT OF COLUMBIA': 'DC',
  };

  String? _getStateAbbrev(String city) {
    final upper = city.trim().toUpperCase();
    if (_stateNameToAbbrev.containsKey(upper)) return _stateNameToAbbrev[upper];
    if (_stateNameToAbbrev.containsValue(upper)) return upper;
    return null;
  }

  Widget _buildDieselPriceCard(int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        color: AppColors.card,
        border: Border.all(color: AppColors.line, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.05),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              _buildStateInfo(index),
              const SizedBox(width: 12),
              _buildPriceSection(index),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateInfo(int index) {
    final city = _gasController.gasInfo[index].city;
    final stateCode = _getStateAbbrev(city);

    return Expanded(
      flex: 2,
      child: Row(
        children: [
          if (stateCode != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                stateCode,
                style: AppTextStyles.eyebrow(
                  color: Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.display(
                    color: AppColors.ink,
                    fontSize: 17.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "STATE DIESEL RATE",
                  style: AppTextStyles.eyebrow(
                    color: AppColors.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(int index) {
    final rawPrice = _gasController.gasInfo[index].diesel;
    final displayPrice = rawPrice.startsWith('\$') ? rawPrice : '\$$rawPrice';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.brickDark.withValues(alpha: 0.06),
        border: Border.all(
          color: AppColors.brickDark.withValues(alpha: 0.28),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              displayPrice,
              style: AppTextStyles.tabularPrice(
                color: AppColors.ink,
                fontSize: 18.0,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            "Per Gallon",
            style: AppTextStyles.eyebrow(
              color: AppColors.brickDark,
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// Legacy buildPrice function preserved for compatibility
Widget buildPrice({
  required String price,
  required Color color,
}) {
  return Text(
    price,
    style: AppTextStyles.body(
      color: color,
      fontSize: 14.0,
      fontWeight: FontWeight.w600,
    ),
  );
}
