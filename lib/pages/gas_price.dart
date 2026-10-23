import 'dart:async';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/pages/gas_state_wise_price.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';
import 'package:usa_gas_price/widgets/data_widget.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class GasPrice extends StatefulWidget {
  const GasPrice({super.key});

  @override
  State<GasPrice> createState() => _GasPriceState();
}

class _GasPriceState extends State<GasPrice> {
  final GasController _gasController = Get.find();

  // Mockup Palette Tokens
  final Color primaryBlue = AppColors.brick;
  final Color darkBlue = AppColors.brickDark;
  final Color lightBlue = AppColors.gold;
  final Color backgroundGray = AppColors.cream;
  final Color cardWhite = AppColors.card;
  final Color textPrimary = AppColors.ink;
  final Color textSecondary = AppColors.textMuted;
  final Color separatorGray = AppColors.line;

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

  String? _getStateAbbreviation(String cityName) {
    final upper = cityName.trim().toUpperCase();
    if (_stateNameToAbbrev.containsKey(upper)) {
      return _stateNameToAbbrev[upper];
    }
    if (_stateNameToAbbrev.containsValue(upper)) {
      return upper;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      callApi();
    });
  }

  Future<void> callApi() async {
    await _gasController.fetchGasPrice(endPoint: "/state-gas-price-averages/");
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: AppBar(
        leadingWidth: 50,
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "USA State Gas Price",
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
      ),
      body: SafeArea(
        child: Container(
          color: backgroundGray,
          child: Obx(
            () => _gasController.showGasLoading.value
                ? _buildLoadingState()
                : _buildGasPriceList(),
          ),
        ),
      ),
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
            "Loading Gas Prices...",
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

  Widget _buildGasPriceList() {
    return Column(
      children: [
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const DateTimeWidget(),
              Text(
                "${_gasController.gasInfo.length} States Tracked",
                style: AppTextStyles.eyebrow(
                  color: AppColors.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            itemCount: _gasController.gasInfo.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              return _buildGasPriceCard(index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGasPriceCard(int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        color: AppColors.card,
        border: Border.all(
          color: const Color(0xFFD4C8B5),
          width: 1.2,
        ),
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
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.cardLarge),
          onTap: () => Get.find<GoogleAdsController>().navigateWithAd(
            nextPage: GasStateWisePrice(
              gasinfo: _gasController.gasInfo[index],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(index),
                const SizedBox(height: 12),
                _buildPriceContainer(index),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(int index) {
    final city = _gasController.gasInfo[index].city;
    final stateCode = _getStateAbbreviation(city);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              if (stateCode != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                        fontSize: 18.0,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      "STATE GAS PRICES",
                      style: AppTextStyles.eyebrow(
                        color: AppColors.textMuted,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.cream,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFD4C8B5), width: 1.0),
          ),
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            color: AppColors.brick,
            size: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildPriceContainer(int index) {
    final info = _gasController.gasInfo[index];
    return Row(
      children: [
        _buildFuelTile(
          label: "Regular",
          price: info.regular,
          accentColor: AppColors.sage,
          icon: Icons.local_gas_station_rounded,
        ),
        const SizedBox(width: 8),
        _buildFuelTile(
          label: "Mid-Grade",
          price: info.midGrade,
          accentColor: AppColors.gold,
          icon: Icons.local_gas_station_rounded,
        ),
        const SizedBox(width: 8),
        _buildFuelTile(
          label: "Premium",
          price: info.premium,
          accentColor: AppColors.brick,
          icon: Icons.local_gas_station_rounded,
        ),
      ],
    );
  }

  Widget _buildFuelTile({
    required String label,
    required String price,
    required Color accentColor,
    required IconData icon,
  }) {
    final displayPrice = price.startsWith('\$') ? price : '\$$price';
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: BoxDecoration(
          color: accentColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: accentColor.withValues(alpha: 0.28),
            width: 1.2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 12,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.eyebrow(
                      color: AppColors.textMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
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
            const SizedBox(height: 6),
            Container(
              width: 22,
              height: 2.5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
