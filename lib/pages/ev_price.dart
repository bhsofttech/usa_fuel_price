import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/pages/gas_state_wise_price.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';
import 'package:usa_gas_price/widgets/data_widget.dart';

class EvPrice extends StatefulWidget {
  const EvPrice({super.key});

  @override
  State<EvPrice> createState() => _EvPriceState();
}

class _EvPriceState extends State<EvPrice> with TickerProviderStateMixin {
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
  final Color electricGreen = AppColors.sage;
  final Color electricPurple = AppColors.inkSoft;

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
    await _gasController.fetchGasPrice(endPoint: "/ev-charging-prices/");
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
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Container(
          color: backgroundGray,
          child: Obx(
            () => _gasController.showGasLoading.value
                ? _buildLoadingState()
                : _buildEvPriceContent(),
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
        "USA EV Charging Prices",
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
            "Loading EV Charging Prices...",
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

  Widget _buildEvPriceContent() {
    return Column(
      children: [
        _buildHeaderStats(),
        Expanded(
          child: _buildEvPriceList(),
        ),
      ],
    );
  }

  Widget _buildHeaderStats() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
              Icons.electric_car_outlined,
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
                  "EV Charging Prices",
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

  Widget _buildEvPriceList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _gasController.gasInfo.length,
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          return _buildEvPriceCard(index);
        },
      ),
    );
  }

  Widget _buildEvPriceCard(int index) {
    return Container(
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
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildStateInfo(index),
              const SizedBox(width: 8),
              _buildPriceSection(index),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStateInfo(int index) {
    return Expanded(
      flex: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.brick,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _gasController.gasInfo[index].city,
                  style: AppTextStyles.display(
                    color: AppColors.ink,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 14),
            child: Text(
              "STATE EV RATE",
              style: AppTextStyles.eyebrow(
                color: AppColors.textMuted,
                fontSize: 12.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection(int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.cream.withValues(alpha: 0.6),
        border: Border.all(
          color: AppColors.line,
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _gasController.gasInfo[index].midGrade,
                style: AppTextStyles.tabularPrice(
                  color: AppColors.brick,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Cost/kWh",
                style: AppTextStyles.eyebrow(
                  color: AppColors.textMuted,
                  fontSize: 12.0,
                ),
              ),
            ],
          ),
          const SizedBox(width: 10),
          Container(
            width: 1,
            height: 26,
            color: AppColors.line,
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _gasController.gasInfo[index].regular,
                style: AppTextStyles.tabularPrice(
                  color: AppColors.sage,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                "Chargers",
                style: AppTextStyles.eyebrow(
                  color: AppColors.textMuted,
                  fontSize: 12.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
