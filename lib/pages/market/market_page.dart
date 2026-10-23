import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/pages/market/bonds/bond_categories_screen.dart';
import 'package:usa_gas_price/pages/market/crypto/crypto_categories.dart';
import 'package:usa_gas_price/pages/market/etf/etf_screen.dart';
import 'package:usa_gas_price/pages/market/forex/forex_screen.dart';
import 'package:usa_gas_price/pages/market/futures/futures_screen.dart';
import 'package:usa_gas_price/pages/market/indices/indices_screen.dart';
import 'package:usa_gas_price/pages/market/stock/stock_categories.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> with TickerProviderStateMixin {
  final Color primaryBlue = AppColors.brick;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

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
      curve: Curves.easeOutCubic,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    init();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> init() async {
    _animationController.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "USA Stock Markets",
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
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
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 6.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "CHOOSE A MARKET",
                    style: AppTextStyles.eyebrow(
                      color: AppColors.textMuted,
                      fontSize: 12.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildMarketOptions(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMarketOptions() {
    final markets = [
      {
        'title': 'Stock',
        'icon': Icons.show_chart_rounded,
        'color': const Color(0xFF34C759),
        'gradient': [const Color(0xFF5AC8FA), const Color(0xFF34C759)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const StockCategoriesScreen(),
            ),
      },
      {
        'title': 'Crypto',
        'icon': Icons.currency_bitcoin_rounded,
        'color': const Color(0xFFFF9500),
        'gradient': [const Color(0xFFFFB340), const Color(0xFFFF9500)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const CryptoCategoriesScreen(),
            ),
      },
      {
        'title': 'Indices',
        'icon': Icons.trending_up_rounded,
        'color': const Color(0xFF007AFF),
        'gradient': [const Color(0xFF4A90E2), const Color(0xFF007AFF)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const IndicesScreen(),
            ),
      },
      {
        'title': 'ETF',
        'icon': Icons.account_balance_wallet_rounded,
        'color': const Color(0xFFAF52DE),
        'gradient': [const Color(0xFFBF5AF2), const Color(0xFFAF52DE)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const EtfScreen(),
            ),
      },
      {
        'title': 'Futures',
        'icon': Icons.star_rounded,
        'color': const Color(0xFFFF3B30),
        'gradient': [const Color(0xFFFF6B6B), const Color(0xFFFF3B30)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const FuturesScreen(),
            ),
      },
      {
        'title': 'Bonds',
        'icon': Icons.account_balance_rounded,
        'color': const Color(0xFF5856D6),
        'gradient': [const Color(0xFF8E8FFA), const Color(0xFF5856D6)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const BondCategoriesScreen(),
            ),
      },
      {
        'title': 'Forex',
        'icon': Icons.currency_exchange,
        'color': const Color(0xFF5856D6),
        'gradient': [const Color(0xFF8E8FFA), const Color(0xFF5856D6)],
        'onTap': () => Get.find<GoogleAdsController>().navigateWithAd(
              nextPage: const ForexScreen(),
            ),
      },
    ];

    return Column(
      children: markets.asMap().entries.map((entry) {
        int index = entry.key;
        Map<String, dynamic> market = entry.value;

        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(
                  0, (1 - _animationController.value) * 20 * (index + 1)),
              child: Opacity(
                opacity: _animationController.value,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildEnhancedMarketCard(
                    market['title'],
                    market['icon'],
                    market['color'],
                    market['gradient'],
                    market['onTap'],
                  ),
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildEnhancedMarketCard(
    String title,
    IconData icon,
    Color color,
    List<Color> gradient,
    Function() onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        child: Container(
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.display(
                      color: AppColors.ink,
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.line, width: 1.0),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.ink,
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
