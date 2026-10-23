import 'dart:async';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/model/gas_info.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class GasStateWisePrice extends StatefulWidget {
  final Gasinfo gasinfo;
  const GasStateWisePrice({super.key, required this.gasinfo});

  @override
  State<GasStateWisePrice> createState() => _GasStateWiseGasPriceState();
}

class _GasStateWiseGasPriceState extends State<GasStateWisePrice> {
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
  final Color successGreen = AppColors.sage;
  final Color warningOrange = AppColors.gold;
  final Color errorRed = AppColors.brick;
  final Color purpleAccent = AppColors.inkSoft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      callApi();
    });
  }

  Future<void> callApi() async {
    await _gasController.fetchGasDetailsPrice(endPoint: widget.gasinfo.link);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundGray,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Container(
          color: backgroundGray,
          child: Obx(
            () => _gasController.showGasDetailLoading.value
                ? _buildLoadingState()
                : _buildGasDetailsList(),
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
        "${widget.gasinfo.city} Gas Price",
        style: AppTextStyles.display(
          color: Colors.white,
          fontSize: 18.0,
          fontWeight: FontWeight.w600,
        ),
      ),
      iconTheme: const IconThemeData(color: Colors.white),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Column(
            children: [
              SpinKitFadingCircle(
                color: primaryBlue,
                size: 36.0, // Smaller spinner for balance
              ),
              const SizedBox(height: 12), // Tighter spacing
              Text(
                "Fetching Details",
                style: AppTextStyles.body(
                  color: textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGasDetailsList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(
          horizontal: 6, vertical: 16),
      itemCount: _gasController.getGasDetails.length,
      separatorBuilder: (context, index) =>
          const SizedBox(height: 10), // Reduced separator height
      itemBuilder: (context, index) {
        final isFirstItem = index == 0;
        return _buildGasDetailsCard(index, isFirstItem);
      },
    );
  }

  Widget _buildGasDetailsCard(int index, bool isFirstItem) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        color: cardWhite,
        border: Border.all(
          color: AppColors.line,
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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCardHeader(index, isFirstItem),
            const SizedBox(height: 12),
            _buildPriceGrid(index),
          ],
        ),
      ),
    );
  }

  Widget _buildCardHeader(int index, bool isFirstItem) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (isFirstItem) ...[
                    Container(
                      padding: const EdgeInsets.all(6), // Smaller padding
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryBlue, lightBlue],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.white,
                        size: 14, // Smaller icon
                      ),
                    ),
                    const SizedBox(width: 6), // Tighter spacing
                  ],
                  Expanded(
                    child: Text(
                      _gasController.getGasDetails[index].city,
                      style: AppTextStyles.display(
                        color: textPrimary,
                        fontSize: isFirstItem ? 18.0 : 16.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              if (isFirstItem) ...[
                const SizedBox(height: 4),
                Text(
                  "Current Gas Prices",
                  style: AppTextStyles.body(
                    color: textSecondary,
                    fontSize: 13.0,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (isFirstItem)
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 10, vertical: 5), // Smaller padding
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  successGreen.withOpacity(0.1),
                  successGreen.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10), // Smaller radius
              border: Border.all(
                color: successGreen.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.schedule,
                  color: successGreen,
                  size: 12, // Smaller icon
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat('MMM d, yyyy')
                      .format(DateTime.now().toUtc().toLocal()),
                  style: AppTextStyles.eyebrow(
                    color: successGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildFeaturedPrice(int index) {
    return Container(
      padding: const EdgeInsets.all(16), // Reduced padding
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryBlue.withOpacity(0.08),
            lightBlue.withOpacity(0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(10), // Smaller radius
        border: Border.all(
          color: primaryBlue.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6), // Smaller padding
                decoration: BoxDecoration(
                  color: successGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8), // Smaller radius
                ),
                child: Icon(
                  Icons.local_gas_station_outlined,
                  color: successGreen,
                  size: 16, // Smaller icon
                ),
              ),
              const SizedBox(width: 8), // Reduced spacing
              Text(
                "Regular Gas",
                style: AppTextStyles.body(
                  color: textSecondary,
                  fontSize: 14.0,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _gasController.getGasDetails[index].regular,
            style: AppTextStyles.displayTabular(
              color: primaryBlue,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceGrid(int index) {
    final detail = _gasController.getGasDetails[index];
    return Row(
      children: [
        _buildFuelTile(
          label: "Regular",
          price: detail.regular,
          accentColor: successGreen,
          icon: Icons.local_gas_station_rounded,
        ),
        const SizedBox(width: 8),
        _buildFuelTile(
          label: "Mid-Grade",
          price: detail.midGrade,
          accentColor: warningOrange,
          icon: Icons.local_gas_station_rounded,
        ),
        const SizedBox(width: 8),
        _buildFuelTile(
          label: "Premium",
          price: detail.premium,
          accentColor: errorRed,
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
        style: const TextStyle(
          color: Color(0xFF8E8E93),
          fontFamily: "SF Pro Text",
          fontSize: 11.0, // Reduced font size for consistency
          fontWeight: FontWeight.w500,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        price,
        style: TextStyle(
          color: color,
          fontFamily: "SF Pro Text",
          fontSize: 14.0, // Reduced font size
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}
