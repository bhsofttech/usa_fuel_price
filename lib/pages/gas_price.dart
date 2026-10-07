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
  final GoogleAdsController _googleAdsController = Get.find();

  // Mockup Palette Tokens
  final Color primaryBlue = AppColors.brick;
  final Color darkBlue = AppColors.brickDark;
  final Color lightBlue = AppColors.gold;
  final Color backgroundGray = AppColors.cream;
  final Color cardWhite = AppColors.card;
  final Color textPrimary = AppColors.ink;
  final Color textSecondary = AppColors.textMuted;
  final Color separatorGray = AppColors.line;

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
            size: 36.0, // Slightly smaller spinner for balance
          ),
          const SizedBox(height: 16), // Reduced spacing for tighter layout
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
        const SizedBox(height: 12),
        const DateTimeWidget(),
        Expanded(
            child: ListView.separated(
          padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 12), // Balanced padding
          itemCount: _gasController.gasInfo.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: 10), // Reduced separator height
          itemBuilder: (context, index) {
            return _buildGasPriceCard(index);
          },
        ))
      ],
    );
  }

  Widget _buildGasPriceCard(int index) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        color: AppColors.card,
        border: Border.all(color: AppColors.line, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => Get.find<GoogleAdsController>().navigateWithAd(
            nextPage: GasStateWisePrice(
              gasinfo: _gasController.gasInfo[index],
            ),
          ),
          child: Padding(
            padding:
                const EdgeInsets.all(16), // Reduced padding for compact card
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCardHeader(index),
                const SizedBox(
                    height: 16), // Reduced spacing for tighter layout
                _buildPriceContainer(index),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader(int index) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _gasController.gasInfo[index].city,
                style: AppTextStyles.display(
                  color: AppColors.ink,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "STATE GAS PRICES",
                style: AppTextStyles.eyebrow(
                  color: AppColors.textMuted,
                  fontSize: 12.0,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding:
              const EdgeInsets.all(6), // Smaller padding for icon container
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryBlue.withOpacity(0.1),
                lightBlue.withOpacity(0.08),
              ],
            ),
            borderRadius: BorderRadius.circular(10), // Smaller radius
          ),
          child: Icon(
            Icons.chevron_right_rounded,
            color: primaryBlue,
            size: 20, // Slightly smaller icon
          ),
        ),
      ],
    );
  }

  Widget _buildPriceContainer(int index) {
    return Container(
      padding: const EdgeInsets.all(12), // Reduced padding for compact layout
      decoration: BoxDecoration(
        borderRadius:
            BorderRadius.circular(10), // Smaller radius for modern look
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            backgroundGray,
            backgroundGray.withOpacity(0.8),
          ],
        ),
        border: Border.all(
          color: separatorGray.withOpacity(0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildEnhancedPrice(
            title: "Regular",
            price: _gasController.gasInfo[index].regular,
            color: AppColors.sage,
            icon: Icons.local_gas_station_outlined,
          ),
          Container(
            width: 1,
            height: 36,
            color: separatorGray.withOpacity(0.5),
          ),
          _buildEnhancedPrice(
            title: "MidGrade",
            price: _gasController.gasInfo[index].midGrade,
            color: AppColors.gold,
            icon: Icons.local_gas_station,
          ),
          Container(
            width: 1,
            height: 36,
            color: separatorGray.withOpacity(0.5),
          ),
          _buildEnhancedPrice(
            title: "Premium",
            price: _gasController.gasInfo[index].premium,
            color: AppColors.brick,
            icon: Icons.local_gas_station_sharp,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedPrice({
    required String title,
    required String price,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(6), // Smaller padding for icon
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8), // Smaller radius
            ),
            child: Icon(
              icon,
              color: color,
              size: 16, // Smaller icon for balance
            ),
          ),
          const SizedBox(height: 6), // Tighter spacing
          Text(
            title,
            style: AppTextStyles.eyebrow(
              color: textSecondary,
              fontSize: 12.0,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: AppTextStyles.tabularPrice(
              color: color,
              fontSize: 15.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Legacy buildPrice function preserved for compatibility
Widget buildPrice({
  required String title,
  required String price,
  required Color color,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        title,
        style: AppTextStyles.eyebrow(
          color: AppColors.textMuted,
          fontSize: 12.0,
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        price,
        style: AppTextStyles.tabularPrice(
          color: color,
          fontSize: 14.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
