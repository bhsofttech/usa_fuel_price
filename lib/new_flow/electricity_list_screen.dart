import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:usa_gas_price/theme/design_tokens.dart';

class ElectricityListScreen extends StatefulWidget {
  const ElectricityListScreen({super.key});

  @override
  State<ElectricityListScreen> createState() => _ElectricityListScreenState();
}

class _ElectricityListScreenState extends State<ElectricityListScreen> {
  List<Map<String, String>> electricityPrices = [];
  bool isLoading = true;
  String errorMessage = '';

  final Color primaryOrange = const Color(0xFFFF9500);
  final Color backgroundGray = const Color(0xFFF2F2F7);
  final Color cardWhite = const Color(0xFFFFFFFF);
  final Color textPrimary = const Color(0xFF1C1C1E);
  final Color textSecondary = const Color(0xFF8E8E93);

  @override
  void initState() {
    super.initState();
    _fetchElectricityPrices();
  }

  Future<void> _fetchElectricityPrices() async {
    const url = 'https://www.oilmonster.com/';
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/134.0.0.0 Safari/537.36',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load data');
      }

      final document = parser.parse(response.body);
      List<Map<String, String>> tempElectricity = [];

      // Find all tables with class gaselectricity
      final tables = document.querySelectorAll('table.gaselectricity');
      
      for (var table in tables) {
        // Check if this table is for Electricity by looking at the links
        final firstLink = table.querySelector('a');
        if (firstLink != null && firstLink.attributes['href']?.contains('electricity-price') == true) {
          final rows = table.querySelectorAll('tbody tr');
          for (var row in rows) {
            final cells = row.querySelectorAll('td');
            if (cells.length >= 3) {
              final location = cells[0].text.trim();
              final price = cells[1].text.trim();
              final change = cells[2].text.trim();

              tempElectricity.add({
                'location': location,
                'price': price,
                'change': change,
              });
            }
          }
          break; // Found the electricity table
        }
      }

      if (mounted) {
        setState(() {
          electricityPrices = tempElectricity;
          isLoading = false;
        });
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
          "USA Electricity Prices",
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Get.back(),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: isLoading
            ? const Center(child: CircularProgressIndicator(color: AppColors.brick))
            : errorMessage.isNotEmpty
                ? Center(child: Text(errorMessage))
                : electricityPrices.isEmpty
                    ? const Center(child: Text("No electricity data found."))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: electricityPrices.length,
                        itemBuilder: (context, index) {
                          final data = electricityPrices[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildElectricityCard(data),
                          );
                        },
                      ),
      ),
    );
  }

  Widget _buildElectricityCard(Map<String, String> data) {
    final change = data['change'] ?? '0.00';
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: cardWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFD60A), Color(0xFFFF9F0A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF9F0A).withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['location'] ?? '',
                    style: AppTextStyles.display(
                      color: AppColors.ink,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    "Electricity Price",
                    style: AppTextStyles.body(
                      color: AppColors.textMuted,
                      fontSize: 12.0,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  data['price'] ?? 'N/A',
                  style: AppTextStyles.tabularPrice(
                    color: AppColors.ink,
                    fontSize: 18.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  change,
                  style: AppTextStyles.tabularPrice(
                    color: _getChangeColor(change),
                    fontSize: 12.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
