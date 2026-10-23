import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:html/dom.dart' as dom;
import 'package:usa_gas_price/time/time_setup_screen.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class CrudeOilPricesScreen extends StatefulWidget {
  const CrudeOilPricesScreen({super.key});

  @override
  State<CrudeOilPricesScreen> createState() => _CrudeOilPricesScreenState();
}

class _CrudeOilPricesScreenState extends State<CrudeOilPricesScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> crudeData = [];
  bool isLoading = true;
  String errorMessage = '';

  FirebaseAnalytics analytics = FirebaseAnalytics.instance;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final Color primaryBlue = AppColors.brick;
  final Color backgroundGray = AppColors.cream;
  final Color cardWhite = AppColors.card;
  final Color textPrimary = AppColors.ink;
  final Color textSecondary = AppColors.textMuted;

  @override
  void initState() {
    super.initState();
    analytics.logScreenView(screenName: "USA Crude Oil Prices Screen");

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
        parent: _animationController, curve: Curves.easeOutCubic));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fetchCrudeOilPrices();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchCrudeOilPrices() async {
    const url = 'https://www.oilmonster.com/crude-oil-prices/united-states/1';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Safari/537.36',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load data: ${response.statusCode}');
      }

      final document = parser.parse(response.body);
      final table = document.querySelector('table.gradelisttable') ??
          document.querySelector('table#catpricetable');

      if (table == null) throw Exception('Table not found');

      final rows = table.querySelectorAll('tbody tr');
      List<Map<String, dynamic>> data = [];
      String currentState = '';

      for (var row in rows) {
        final cells = row.querySelectorAll('td');

        if (row.classes.contains('statehead') || cells.length == 1) {
          final stateLink = row.querySelector('a');
          if (stateLink != null) {
            currentState = stateLink.text.trim();
          }
          continue;
        }

        if (cells.length >= 7) {
          final blendEl = cells[0].querySelector('a') ?? cells[0];
          final blend = blendEl.text.trim();

          final price = cells[1].text.trim();
          final change = cells[2].text.trim();
          final changePercent = cells[3].text.trim();
          final lowHighWeek = cells[4].text.trim();
          final lowHighMonth = cells[5].text.trim();
          final unit = cells[6].text.trim();
          final date = cells.length > 7 ? cells[7].text.trim() : '';

          data.add({
            'state': currentState,
            'blend': blend,
            'price': price,
            'change': change,
            'changePercent': changePercent,
            'lowHighWeek': lowHighWeek,
            'lowHighMonth': lowHighMonth,
            'unit': unit,
            'date': date,
          });
        }
      }

      if (mounted) {
        setState(() {
          crudeData = data;
          isLoading = false;
        });
        _animationController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Error: $e';
          isLoading = false;
        });
      }
    }
  }

  Color _getChangeColor(String change) {
    if (change.contains('+')) return AppColors.sage;
    if (change.contains('-')) return AppColors.brick;
    return AppColors.textMuted;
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
          "USA Crude Oil Prices",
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
          ).paddingOnly(bottom: 5, right: 4),
        ],
      ),
      body: SafeArea(
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(color: AppColors.brick),
              )
            : errorMessage.isNotEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        errorMessage,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.body(color: AppColors.textMuted),
                      ),
                    ),
                  )
                : FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: _slideAnimation,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6.0, vertical: 16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "REGIONAL CRUDE BLENDS",
                              style: AppTextStyles.eyebrow(
                                color: AppColors.textMuted,
                                fontSize: 12.0,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (crudeData.isEmpty)
                              Center(
                                  child: Text("No crude data found.",
                                      style: AppTextStyles.body(
                                          color: AppColors.textMuted)))
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: crudeData.length,
                                itemBuilder: (context, index) {
                                  final item = crudeData[index];
                                  return _buildStaggeredItem(
                                      index, _buildCrudeCard(item));
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildStaggeredItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, _) {
        return Transform.translate(
          offset: Offset(
              0, (1 - _animationController.value) * 20 * (index + 1) * 0.1),
          child: Opacity(
            opacity: _animationController.value,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: child,
            ),
          ),
        );
      },
    );
  }

  Widget _buildCrudeCard(Map<String, dynamic> item) {
    final changeColor = _getChangeColor(item['change']);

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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.brick.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.marker),
                  ),
                  child: const Icon(Icons.oil_barrel_rounded,
                      color: AppColors.brick, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${item['state']} - ${item['blend']}',
                    style: AppTextStyles.display(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CURRENT PRICE',
                        style: AppTextStyles.eyebrow(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5)),
                    const SizedBox(height: 4),
                    Text('\$${item['price']}',
                        style: AppTextStyles.displayTabular(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: changeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                            color: changeColor.withValues(alpha: 0.3),
                            width: 1.0),
                      ),
                      child: Text(
                        item['changePercent'],
                        style: AppTextStyles.tabularPrice(
                          color: changeColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('Trend: ${item['change']}',
                        style: AppTextStyles.body(
                            color: changeColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1.0, color: AppColors.line),
            _buildDetailRow('Unit', item['unit'] ?? ''),
            const SizedBox(height: 8),
            _buildDetailRow('Week Low/High', item['lowHighWeek'] ?? ''),
            const SizedBox(height: 8),
            _buildDetailRow('Month Low/High', item['lowHighMonth'] ?? ''),
            const SizedBox(height: 8),
            _buildDetailRow('Last Updated', item['date'] ?? ''),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: AppTextStyles.eyebrow(
                color: AppColors.textMuted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600)),
        Text(value,
            style: AppTextStyles.body(
                color: AppColors.ink,
                fontSize: 14.5,
                fontWeight: FontWeight.w600)),
      ],
    );
  }
}
