import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:usa_gas_price/theme/design_tokens.dart';

class NaturalGasListScreen extends StatefulWidget {
  const NaturalGasListScreen({super.key});

  @override
  State<NaturalGasListScreen> createState() => _NaturalGasListScreenState();
}

class _NaturalGasListScreenState extends State<NaturalGasListScreen> {
  List<Map<String, String>> naturalGasPrices = [];
  bool isLoading = true;
  String errorMessage = '';

  final Color primaryBlue = const Color(0xFF007AFF);
  final Color backgroundGray = const Color(0xFFF2F2F7);
  final Color cardWhite = const Color(0xFFFFFFFF);
  final Color textPrimary = const Color(0xFF1C1C1E);
  final Color textSecondary = const Color(0xFF8E8E93);

  @override
  void initState() {
    super.initState();
    _fetchNaturalGasPrices();
  }

  Future<void> _fetchNaturalGasPrices() async {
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
      List<Map<String, String>> tempNaturalGas = [];

      final gasRows =
          document.querySelectorAll('table.gaselectricity tbody tr');
      for (var row in gasRows) {
        final cells = row.querySelectorAll('td');
        if (cells.length >= 3) {
          final location = cells[0].text.trim();
          final price = cells[1].text.trim();
          final change = cells[2].text.trim();

          tempNaturalGas.add({
            'location': location,
            'price': price,
            'change': change,
          });
        }
      }

      if (mounted) {
        setState(() {
          naturalGasPrices = tempNaturalGas;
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
          "USA Natural Gas Prices",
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
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 6, vertical: 16),
                    physics: const BouncingScrollPhysics(),
                    itemCount: naturalGasPrices.length,
                    itemBuilder: (context, index) {
                      final data = naturalGasPrices[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildGasCard(data),
                      );
                    },
                  ),
      ),
    );
  }

  Widget _buildGasCard(Map<String, String> data) {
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
                  colors: [Color(0xFF4AC1FF), Color(0xFF007AFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF007AFF).withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.whatshot_rounded,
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
                    "Natural Gas",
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
