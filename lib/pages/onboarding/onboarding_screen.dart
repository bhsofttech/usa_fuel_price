import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usa_gas_price/pages/home_setup_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Key used to persist whether user has seen the first-time onboarding screen
const String kHasCompletedOnboardingKey = 'has_completed_onboarding';

/// A 3-step modern onboarding experience introducing:
/// 1. Real-Time USA Fuel & EV Prices (Heatmap, 50 States, Energy Markets)
/// 2. Smart Route Trip Calculator (29,700+ Offline US Cities, Distance & Tolls)
/// 3. Garage Tracker & Gas vs. EV Ownership Compare (Fleet, IRS Mileage, TCO)
class OnboardingScreen extends StatefulWidget {
  final bool isRevisit;
  final VoidCallback? onCompleted;
  const OnboardingScreen({
    super.key,
    this.isRevisit = false,
    this.onCompleted,
  });

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingStepData> _steps = const [
    OnboardingStepData(
      stepNumber: 1,
      stepBadge: 'STEP 1 OF 3 • USA FUEL INTELLIGENCE',
      headline: 'USA Fuel &\nEV Energy Prices',
      subtitle:
          'Track prices for Regular, Mid-Grade, Premium, Diesel, and EV charging across all 50 US States and major cities.',
      themeColor: AppColors.brick,
      accentColor: AppColors.gold,
      cardType: OnboardingCardType.fuelPrices,
      featureHighlights: [
        'Regular, Mid-Grade, Premium & Diesel Prices',
        'All 50 US States Heatmap & City Rankings',
        'EV Charging Stations & Crude Oil Market Data',
      ],
    ),
    OnboardingStepData(
      stepNumber: 2,
      stepBadge: 'STEP 2 OF 3 • ROUTE TRIP CALCULATOR',
      headline: 'Plan Road Trips &\nPredict Fuel Costs',
      subtitle:
          '29,700+ instant offline US cities with high-precision route distance, fuel consumption, and toll budgets.',
      themeColor: AppColors.mapSelected,
      accentColor: AppColors.gold,
      cardType: OnboardingCardType.tripPlanner,
      featureHighlights: [
        '29,700+ US Cities Offline Search Database',
        'Accurate Vehicle MPG & EV Consumption Math',
        'Tolls, Detours & Per-Person Cost Splitting',
      ],
    ),
    OnboardingStepData(
      stepNumber: 3,
      stepBadge: 'STEP 3 OF 3 • SMART DRIVING TOOLS',
      headline: 'Garage Tracker &\nGas vs. EV Compare',
      subtitle:
          'Manage your personal fleet, log fill-ups & IRS tax deductions, and compare Gas vs. EV ownership side-by-side.',
      themeColor: AppColors.sage,
      accentColor: AppColors.gold,
      cardType: OnboardingCardType.garageAndCompare,
      featureHighlights: [
        'Multi-Vehicle Fleet (Gas, Hybrid, EV, Diesel)',
        'Fuel Fill-Up & EV Charging Session Logs',
        'IRS Standard Mileage Deduction & Gas vs. EV TCO',
      ],
    ),
  ];

  Future<void> _finishOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(kHasCompletedOnboardingKey, true);
    } catch (_) {}

    if (widget.onCompleted != null) {
      widget.onCompleted!();
      return;
    }

    if (widget.isRevisit) {
      if (mounted) Navigator.pop(context);
    } else {
      Get.offAll(() => const HomeSetupScreen());
    }
  }

  void _nextPage() {
    if (_currentPage < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.ink,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.local_gas_station_rounded,
                          color: AppColors.gold,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'USA FUEL',
                        style: AppTextStyles.display(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      backgroundColor: AppColors.card,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: const BorderSide(color: AppColors.line),
                      ),
                    ),
                    child: Text(
                      widget.isRevisit ? 'Close' : 'Skip Tour',
                      style: AppTextStyles.caption(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Page View
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (idx) {
                  setState(() {
                    _currentPage = idx;
                  });
                },
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        // Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: step.themeColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: step.themeColor.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Text(
                            step.stepBadge,
                            style: AppTextStyles.eyebrow(
                              fontSize: 10,
                              color: step.themeColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Headline
                        Text(
                          step.headline,
                          style: AppTextStyles.display(
                            fontSize: 26,
                            height: 1.15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Subtitle
                        Text(
                          step.subtitle,
                          style: AppTextStyles.body(
                            fontSize: 13,
                            height: 1.45,
                            color: AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Interactive Mockup Feature Card
                        _buildFeatureMockupCard(step),

                        const SizedBox(height: 16),

                        // Feature bullet chips
                        ...step.featureHighlights.map((feat) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: 2),
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: step.themeColor
                                          .withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: step.themeColor,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      feat,
                                      style: AppTextStyles.body(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        const SizedBox(height: 16),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom Navigation Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: AppColors.cream,
                border: Border(
                  top: BorderSide(color: AppColors.line, width: 1),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Smooth Dots Indicator
                  Row(
                    children: List.generate(_steps.length, (index) {
                      final isActive = index == _currentPage;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 6),
                        height: 7,
                        width: isActive ? 26 : 7,
                        decoration: BoxDecoration(
                          color: isActive
                              ? _steps[_currentPage].themeColor
                              : AppColors.inkSoft.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      );
                    }),
                  ),

                  // Action Button
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentPage == _steps.length - 1
                          ? AppColors.brick
                          : AppColors.ink,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 22, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _currentPage == _steps.length - 1
                              ? 'Get Started'
                              : 'Continue',
                          style: AppTextStyles.body(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          _currentPage == _steps.length - 1
                              ? Icons.rocket_launch_rounded
                              : Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppColors.white,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureMockupCard(OnboardingStepData step) {
    switch (step.cardType) {
      case OnboardingCardType.fuelPrices:
        return _buildFuelPricesMockup();
      case OnboardingCardType.tripPlanner:
        return _buildTripPlannerMockup();
      case OnboardingCardType.garageAndCompare:
        return _buildGarageAndCompareMockup();
    }
  }

  // --- Step 1 Mockup: Fuel & EV Prices Card ---
  Widget _buildFuelPricesMockup() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.brick.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.public_rounded,
                          size: 16, color: AppColors.brick),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'USA National Fuel Average',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(
                            fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _buildPriceStatBadge(
                  label: 'Regular Gas',
                  price: '\$3.48',
                  unit: '/gal',
                  trend: '▲ +0.02',
                  trendUp: true,
                  color: AppColors.sage),
              const SizedBox(width: 6),
              _buildPriceStatBadge(
                  label: 'Mid-Grade',
                  price: '\$3.86',
                  unit: '/gal',
                  trend: '▲ +0.01',
                  trendUp: true,
                  color: AppColors.gold),
              const SizedBox(width: 6),
              _buildPriceStatBadge(
                  label: 'Premium',
                  price: '\$4.18',
                  unit: '/gal',
                  trend: '▼ -0.01',
                  trendUp: false,
                  color: AppColors.brick),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _buildPriceStatBadge(
                  label: 'Diesel Fuel',
                  price: '\$3.94',
                  unit: '/gal',
                  trend: '▼ -0.01',
                  trendUp: false,
                  color: AppColors.ink),
              const SizedBox(width: 6),
              _buildPriceStatBadge(
                  label: 'EV Charging',
                  price: '\$0.16',
                  unit: '/kWh',
                  trend: 'Level 2 AC',
                  trendUp: false,
                  color: AppColors.sage),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(Icons.map_outlined,
                          size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'Lowest: Texas (\$2.89)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                              fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    'Highest: Calif. (\$4.68)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brick),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceStatBadge({
    required String label,
    required String price,
    required String unit,
    required String trend,
    required bool trendUp,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: AppTextStyles.caption(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(price,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.display(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: color)),
                ),
                Text(unit,
                    style: AppTextStyles.caption(
                        fontSize: 8, color: AppColors.textMuted)),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              trend,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: trendUp ? AppColors.brick : AppColors.sage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Step 2 Mockup: Route Trip Calculator ---
  Widget _buildTripPlannerMockup() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.mapSelected.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.alt_route_rounded,
                          size: 16, color: AppColors.mapSelected),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Austin, TX  ➔  Denver, CO',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(
                            fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.mapSelected.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '924 MILES',
                  style: AppTextStyles.eyebrow(
                      fontSize: 9, color: AppColors.mapSelected),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _buildTripStatCol('Fuel Required', '37.0 Gal',
                      Icons.local_gas_station_outlined),
                ),
                Container(height: 24, width: 1, color: AppColors.line),
                Expanded(
                  child: _buildTripStatCol(
                      'Est. Fuel Cost', '\$128.50', Icons.attach_money_rounded),
                ),
                Container(height: 24, width: 1, color: AppColors.line),
                Expanded(
                  child: _buildTripStatCol(
                      'Est. Tolls', '\$14.00', Icons.toll_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.mapSelected.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.sync_alt_rounded,
                          size: 13, color: AppColors.mapSelected),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Round-Trip Mode',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mapSelected),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.people_outline_rounded,
                          size: 13, color: AppColors.ink),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Split: \$35.60/rider',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.caption(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripStatCol(String title, String value, IconData icon) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: AppColors.textMuted),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(
                    fontSize: 9.5, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink),
        ),
      ],
    );
  }

  // --- Step 3 Mockup: Garage Tracker & Gas vs. EV Compare ---
  Widget _buildGarageAndCompareMockup() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vehicle Row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.sage.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.directions_car_rounded,
                    size: 16, color: AppColors.sage),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('2024 Ford F-150 vs. Tesla Model Y',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body(
                            fontSize: 12.5, fontWeight: FontWeight.w700)),
                    Text('Head-to-head ownership cost comparison',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption(
                            fontSize: 10, color: AppColors.textMuted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'TCO COMPARED',
                  style:
                      AppTextStyles.eyebrow(fontSize: 9, color: AppColors.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.brick.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.brick.withValues(alpha: 0.2)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gas F-150 (22 MPG)',
                          style: AppTextStyles.caption(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brick)),
                      const SizedBox(height: 3),
                      Text('\$2,840 / yr',
                          style: AppTextStyles.display(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink)),
                      Text('Annual fuel expense',
                          style: AppTextStyles.caption(
                              fontSize: 8.5, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.sage.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.sage.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Model Y (28 kWh)',
                          style: AppTextStyles.caption(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sage)),
                      const SizedBox(height: 3),
                      Text('\$860 / yr',
                          style: AppTextStyles.display(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.sage)),
                      Text('Save \$1,980/yr in energy',
                          style: AppTextStyles.caption(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.sage)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                const Icon(Icons.receipt_long_rounded,
                    size: 14, color: AppColors.ink),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'IRS Mileage Deduction: \$0.67/mi business rate',
                    style: AppTextStyles.caption(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink),
                  ),
                ),
                const Icon(Icons.check_circle_rounded,
                    size: 14, color: AppColors.sage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum OnboardingCardType {
  fuelPrices,
  tripPlanner,
  garageAndCompare,
}

class OnboardingStepData {
  final int stepNumber;
  final String stepBadge;
  final String headline;
  final String subtitle;
  final Color themeColor;
  final Color accentColor;
  final OnboardingCardType cardType;
  final List<String> featureHighlights;

  const OnboardingStepData({
    required this.stepNumber,
    required this.stepBadge,
    required this.headline,
    required this.subtitle,
    required this.themeColor,
    required this.accentColor,
    required this.cardType,
    required this.featureHighlights,
  });
}
