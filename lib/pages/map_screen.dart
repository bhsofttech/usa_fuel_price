import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:usa_gas_price/model/gas_info.dart';
import 'package:path_drawing/path_drawing.dart';
import 'package:usa_gas_price/controller/google_ads_controller.dart';
import 'package:usa_gas_price/pages/national_gas_price.dart';
import 'package:usa_gas_price/pages/garage/garage_hub_screen.dart';
import 'package:usa_gas_price/pages/onboarding/onboarding_screen.dart';
import 'package:usa_gas_price/pages/tools/gas_vs_ev_screen.dart';
import 'package:usa_gas_price/pages/tools/trip_calculator_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';
import 'package:usa_gas_price/time/time_setup_screen.dart';
import 'package:xml/xml.dart';

class GasMapHitTestApp extends StatefulWidget {
  const GasMapHitTestApp({super.key});

  @override
  State<GasMapHitTestApp> createState() => _GasMapHitTestAppState();
}

class _GasMapHitTestAppState extends State<GasMapHitTestApp> {
  final GasController _gasController = Get.find<GasController>();
  final Color primaryBlue = AppColors.brick;
  final Color darkBlue = AppColors.ink;
  Map<String, Path> statePaths = {};
  String? hoveredState = "TX";
  Offset tooltipPos = Offset.zero;

  // State abbreviation mapping
  final Map<String, String> fullStateNameToAbbrev = {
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

  @override
  void initState() {
    super.initState();
    _loadSvgPaths();
    _fetchGasPrices();
  }

  Future<void> _fetchGasPrices() async {
    try {
      await _gasController.fetchGasPrice(
          endPoint: "/state-gas-price-averages/");
      await _gasController.fetchGasPriceAvg(endPoint: "");
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load gas prices: $e'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadSvgPaths() async {
    try {
      final svgStr = await DefaultAssetBundle.of(context)
          .loadString('assets/images/us.svg');
      final doc = XmlDocument.parse(svgStr);
      final paths = doc.descendants
          .whereType<XmlElement>()
          .where((el) => el.name.local == 'path');

      for (var el in paths) {
        final id = el.getAttribute('id');
        final d = el.getAttribute('d');
        if (id != null && d != null) {
          final path = parseSvgPathData(d)..fillType = PathFillType.nonZero;
          statePaths[id] = path;
        }
      }
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load SVG: $e'),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Map<String, Gasinfo> get stateCodeToGas {
    final Map<String, Gasinfo> result = {};
    for (var g in _gasController.getGasInfo) {
      final key = g.city.trim().toUpperCase();
      if (fullStateNameToAbbrev.containsKey(key)) {
        result[fullStateNameToAbbrev[key]!] = g;
      } else if (fullStateNameToAbbrev.containsValue(key)) {
        result[key] = g;
      }
    }
    return result;
  }

  String getStateName(String code) {
    for (var entry in fullStateNameToAbbrev.entries) {
      if (entry.value == code) {
        final raw = entry.key;
        return raw.split(' ').map((word) {
          if (word.isEmpty) return word;
          return word[0].toUpperCase() + word.substring(1).toLowerCase();
        }).join(' ');
      }
    }
    return code;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        leadingWidth: 50,
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "USA Fuel Prices",
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.access_time_outlined,
                color: AppColors.goldTint),
            onPressed: () => Get.to(() => const TimeSetupScreen()),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const cardPadding =
                  EdgeInsets.symmetric(horizontal: 4, vertical: 8);
              final mapWidth =
                  constraints.maxWidth - (cardPadding.left + cardPadding.right);
              final mapHeight = mapWidth * 0.636;
              final mapSize = Size(mapWidth, mapHeight);

              return Obx(() {
                final gasData = stateCodeToGas;
                return _gasController.showGasLoading.value ||
                        _gasController.showGasLoadingAvg.value
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 40),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SpinKitFadingCircle(
                                  color: primaryBlue, size: 40.0),
                              const SizedBox(height: 16),
                              Text(
                                "Loading Fuel Prices...",
                                style: AppTextStyles.body(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Interactive Map",
                                    style: AppTextStyles.display(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  if (hoveredState != null)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.mapSelected
                                            .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.mapSelectedBorder
                                              .withValues(alpha: 0.35),
                                          width: 1.0,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: AppColors.mapSelected,
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: AppColors.mapSelectedBorder,
                                                width: 1.0,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            "${getStateName(hoveredState!)} ($hoveredState)",
                                            style: AppTextStyles.eyebrow(
                                              color: AppColors.ink,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppColors.gold.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppColors.gold.withValues(alpha: 0.35),
                                    width: 1.0,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.touch_app_rounded,
                                      size: 16,
                                      color: AppColors.brick,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: RichText(
                                        text: TextSpan(
                                          style: AppTextStyles.caption(
                                            fontSize: 11.5,
                                            color: AppColors.ink,
                                          ),
                                          children: const [
                                            TextSpan(
                                              text: "Select any state on the map ",
                                              style: TextStyle(
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.brick,
                                              ),
                                            ),
                                            TextSpan(
                                              text: "to view its gas & fuel prices below.",
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.line),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.03),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            padding: cardPadding,
                            child: Center(
                              child: GestureDetector(
                                onTapDown: (e) {
                                  Get.find<GoogleAdsController>()
                                      .navigateWithAd(onAction: () {
                                    tooltipPos = e.localPosition;
                                    _detectHit(e.localPosition, mapSize);
                                  });
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: CustomPaint(
                                    size: mapSize,
                                    painter: _MapPainter(
                                        statePaths, hoveredState, gasData),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (hoveredState != null) ...[
                            gasData.containsKey(hoveredState)
                                ? _buildGasInfoCard(
                                    gasData[hoveredState]!, hoveredState!)
                                : _buildStateNoDataCard(hoveredState!),
                          ] else ...[
                            _buildEmptyStateCard(),
                          ],
                          const SizedBox(height: 14),
                          _buildSmartToolsBanner(),
                          const SizedBox(height: 14),
                          // Visual Separation for the Next Section
                          Divider(color: Colors.grey.shade300, thickness: 1.5),
                          const SizedBox(height: 12),
                          Text(
                            "Averages Overview",
                            style: AppTextStyles.display(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const NationalGasPrice(),
                        ],
                      );
              });
            },
          ),
        ),
      ),
    );
  }

  void _detectHit(Offset pos, Size mapSize) {
    if (statePaths.isEmpty) return;
    String? hit;

    final bounds = statePaths.values.fold<Rect>(
      const Rect.fromLTRB(double.infinity, double.infinity,
          double.negativeInfinity, double.negativeInfinity),
      (previous, path) => previous.expandToInclude(path.getBounds()),
    );

    if (bounds.width <= 0 || bounds.height <= 0) return;

    final scaleX = mapSize.width / bounds.width;
    final scaleY = mapSize.height / bounds.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    final translateX =
        (mapSize.width - bounds.width * scale) / 2 - bounds.left * scale;
    final translateY =
        (mapSize.height - bounds.height * scale) / 2 - bounds.top * scale;

    final transformedPos = Offset(
      (pos.dx - translateX) / scale,
      (pos.dy - translateY) / scale,
    );

    statePaths.forEach((id, p) {
      if (p.contains(transformedPos)) {
        hit = id;
      }
    });

    // If no direct hit, check if the touch is close to small states (e.g. RI, DE, DC, NJ, CT)
    if (hit == null) {
      double minDistance = 16.0;
      statePaths.forEach((id, p) {
        final d = (p.getBounds().center - transformedPos).distance;
        if (d < minDistance) {
          minDistance = d;
          hit = id;
        }
      });
    }

    if (hit != null && hit != hoveredState) {
      setState(() => hoveredState = hit);
    }
  }

  Widget _buildSmartToolsBanner() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded,
                      size: 15, color: AppColors.brick),
                  const SizedBox(width: 6),
                  Text(
                    "SMART USA DRIVING TOOLS",
                    style: AppTextStyles.eyebrow(
                      fontSize: 11,
                      letterSpacing: 0.8,
                      color: AppColors.brick,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: () {
                  Get.to(() => const OnboardingScreen(isRevisit: true));
                },
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.help_outline_rounded,
                          size: 13, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        "Features Tour",
                        style: AppTextStyles.caption(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.find<GoogleAdsController>().navigateWithAd(
                      nextPage: const RouteTripCalculatorScreen(),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.route_rounded,
                            size: 18, color: AppColors.goldTint),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Trip Calculator",
                                style: AppTextStyles.body(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                "Fuel, tolls & split",
                                style: AppTextStyles.caption(
                                  color: AppColors.textOnInkMuted,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    Get.find<GoogleAdsController>().navigateWithAd(
                      nextPage: const GasVsEvComparisonScreen(),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E3A2F),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.sage.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.compare_arrows_rounded,
                            size: 18, color: AppColors.goldTint),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Gas vs. EV",
                                style: AppTextStyles.body(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                              Text(
                                "Compare savings",
                                style: AppTextStyles.caption(
                                  color:
                                      AppColors.goldTint.withValues(alpha: 0.7),
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Get.find<GoogleAdsController>().navigateWithAd(
                nextPage: const GarageHubScreen(),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.inkSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.directions_car_rounded,
                      size: 18, color: AppColors.navSelected),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Garage & Mileage Tracker",
                          style: AppTextStyles.body(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                        Text(
                          "Fuel economy, IRS tax deductions & multi-vehicle fleet",
                          style: AppTextStyles.caption(
                            color: AppColors.textOnInkSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 12, color: AppColors.goldTint),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGasInfoCard(Gasinfo gas, String stateCode) {
    final stateName = getStateName(stateCode);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.mapSelected,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                          color: AppColors.mapSelectedBorder, width: 1.4),
                    ),
                    child: Text(
                      stateCode,
                      style: AppTextStyles.eyebrow(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    gas.city.isNotEmpty ? gas.city : stateName,
                    style: AppTextStyles.display(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.mapSelected.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.mapSelectedBorder.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AppColors.mapSelected,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: AppColors.mapSelectedBorder, width: 0.8),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "Selected",
                      style: AppTextStyles.caption(
                        color: AppColors.mapSelected,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildPriceItem('Regular', gas.regular, AppColors.sage),
              _buildPriceItem('Mid-Grade', gas.midGrade, AppColors.gold),
              _buildPriceItem('Premium', gas.premium, AppColors.brick),
              _buildPriceItem('Diesel', gas.diesel, AppColors.brickDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStateNoDataCard(String stateCode) {
    final stateName = getStateName(stateCode);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.mapSelected,
              borderRadius: BorderRadius.circular(6),
              border:
                  Border.all(color: AppColors.mapSelectedBorder, width: 1.4),
            ),
            child: Text(
              stateCode,
              style: AppTextStyles.eyebrow(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stateName,
                  style: AppTextStyles.display(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Price details updating from AAA averages...",
                  style: AppTextStyles.caption(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceItem(String label, String price, Color color) {
    // Prevent double dollar signs if the API returns it
    final displayPrice = price.startsWith('\$') ? price : '\$$price';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.eyebrow(
                  fontSize: 12,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          displayPrice,
          style: AppTextStyles.tabularPrice(
              fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.ink),
        ),
      ],
    );
  }

  Widget _buildEmptyStateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.touch_app_outlined,
              size: 32, color: AppColors.mapSelected),
          const SizedBox(height: 10),
          Text(
            "Tap Any State on the Map",
            style: AppTextStyles.display(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            "The selected state highlights in vivid blue with a dark border.",
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
              fontSize: 13,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final Map<String, Path> paths;
  final String? highlight;
  final Map<String, Gasinfo> gasData;

  _MapPainter(this.paths, this.highlight, this.gasData);

  @override
  void paint(Canvas canvas, Size size) {
    if (paths.isEmpty) return;

    final bounds = paths.values.fold<Rect>(
      const Rect.fromLTRB(double.infinity, double.infinity,
          double.negativeInfinity, double.negativeInfinity),
      (previous, path) => previous.expandToInclude(path.getBounds()),
    );

    if (bounds.width <= 0 || bounds.height <= 0) return;

    final scaleX = size.width / bounds.width;
    final scaleY = size.height / bounds.height;
    final scale = scaleX < scaleY ? scaleX : scaleY;
    final translateX =
        (size.width - bounds.width * scale) / 2 - bounds.left * scale;
    final translateY =
        (size.height - bounds.height * scale) / 2 - bounds.top * scale;

    canvas.save();
    canvas.translate(translateX, translateY);
    canvas.scale(scale, scale);

    final unselectedStroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white
      ..strokeWidth = 0.6 / scale;

    Path? selectedPath;

    // PASS 1: Render all non-selected states first
    paths.forEach((id, path) {
      if (id == highlight) {
        selectedPath = path;
        return; // Deferred to Pass 2 so it is drawn on top of all neighbors
      }

      final gas = gasData[id];
      final price = gas != null
          ? (double.tryParse(gas.regular
                  .toString()
                  .replaceAll('\$', '')
                  .replaceAll(',', '')) ??
              0)
          : 0.0;

      final color = _getColorForPrice(price);
      canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.fill
            ..color = color);
      canvas.drawPath(path, unselectedStroke);
    });

    // PASS 2: Render selected state on top with eye-catching royal blue & dark border
    if (selectedPath != null) {
      // 1. Soft outer shadow halo for 3D depth and separation from neighbors
      canvas.drawPath(
        selectedPath!,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.mapSelectedBorder.withValues(alpha: 0.35)
          ..strokeWidth = 4.5 / scale
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

      // 2. Eye-catching, vivid royal blue fill
      canvas.drawPath(
        selectedPath!,
        Paint()
          ..style = PaintingStyle.fill
          ..color = AppColors.mapSelected,
      );

      // 3. Crisp, prominent dark border to clearly delineate the state
      canvas.drawPath(
        selectedPath!,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = AppColors.mapSelectedBorder
          ..strokeWidth = 2.4 / scale
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );

      // 4. Subtle inner highlight line for clean polished finish
      canvas.drawPath(
        selectedPath!,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = 0.75 / scale
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    canvas.restore();
  }

  Color _getColorForPrice(double price) {
    if (price <= 0) return AppColors.markerUnselected;
    if (price < 3.0) return AppColors.sage;
    if (price < 3.5) return AppColors.gold;
    if (price < 4.0) return const Color(0xFFD97736);
    return AppColors.brick;
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) {
    return old.highlight != highlight ||
        old.paths.length != paths.length ||
        old.gasData != gasData;
  }
}
