import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/garage_controller.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

/// Modal dialog to configure user-verified IRS mileage rate for a specific tax year.
/// Zero dummy data, zero assumed rates: user enters their desired rate per mile.
class ConfigureTaxRateModal extends StatefulWidget {
  final int initialTaxYear;
  const ConfigureTaxRateModal({super.key, required this.initialTaxYear});

  static Future<void> show(BuildContext context, {required int taxYear}) {
    return showDialog(
      context: context,
      builder: (context) => ConfigureTaxRateModal(initialTaxYear: taxYear),
    );
  }

  @override
  State<ConfigureTaxRateModal> createState() => _ConfigureTaxRateModalState();
}

class _ConfigureTaxRateModalState extends State<ConfigureTaxRateModal> {
  final GarageController controller = Get.find<GarageController>();

  late int _selectedYear;
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  String? _rateError;

  @override
  void initState() {
    super.initState();
    _selectedYear = widget.initialTaxYear;
    final existing = controller.getRateConfigForYear(_selectedYear);
    if (existing != null) {
      _rateController.text = existing.ratePerMile.toStringAsFixed(3);
      _noteController.text = existing.sourceNote ?? '';
    }
  }

  @override
  void dispose() {
    _rateController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onYearChanged(int year) {
    setState(() {
      _selectedYear = year;
      _rateError = null;
      final existing = controller.getRateConfigForYear(year);
      if (existing != null) {
        _rateController.text = existing.ratePerMile.toStringAsFixed(3);
        _noteController.text = existing.sourceNote ?? '';
      } else {
        _rateController.clear();
        _noteController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentYears = [
      DateTime.now().year + 1,
      DateTime.now().year,
      DateTime.now().year - 1,
      DateTime.now().year - 2,
      DateTime.now().year - 3,
    ];

    return AlertDialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.request_quote_outlined, color: AppColors.gold, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Configure Mileage Rate',
              style: AppTextStyles.display(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.ink),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                'Enter the standard business mileage rate for your chosen tax year. The rate is stored locally and used to calculate your estimated mileage deductions.',
                style: AppTextStyles.caption(fontSize: 11, height: 1.4, color: AppColors.inkSoft),
              ),
            ),
            const SizedBox(height: 14),

            // Tax Year Dropdown
            Text('Tax Year', style: AppTextStyles.eyebrow(fontSize: 11)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.cream.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.line),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedYear,
                  isExpanded: true,
                  items: currentYears.map((yr) {
                    final hasConfig = controller.getRateConfigForYear(yr) != null;
                    return DropdownMenuItem<int>(
                      value: yr,
                      child: Text(
                        'Tax Year $yr ${hasConfig ? "• Configured" : ""}',
                        style: AppTextStyles.body(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) _onYearChanged(val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Rate per mile
            Text('Rate per Mile (\$/mile) *', style: AppTextStyles.eyebrow(fontSize: 11)),
            const SizedBox(height: 4),
            TextField(
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              style: AppTextStyles.tabularPrice(fontSize: 14, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                prefixText: '\$ ',
                suffixText: '/ mile',
                hintText: 'e.g. 0.67',
                hintStyle: AppTextStyles.hint(fontSize: 12.5),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                errorText: _rateError,
                errorMaxLines: 2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onChanged: (_) {
                if (_rateError != null) {
                  setState(() => _rateError = null);
                }
              },
            ),
            const SizedBox(height: 14),

            // Source / Verification Note
            Text('Source or Note (Optional)', style: AppTextStyles.eyebrow(fontSize: 11)),
            const SizedBox(height: 4),
            TextField(
              controller: _noteController,
              keyboardType: TextInputType.text,
              textCapitalization: TextCapitalization.sentences,
              style: AppTextStyles.body(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'e.g. User verified under IRS Notice for $_selectedYear',
                hintStyle: AppTextStyles.hint(fontSize: 11.5),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        if (controller.getRateConfigForYear(_selectedYear) != null)
          TextButton(
            onPressed: () async {
              final nav = Navigator.of(context);
              await controller.deleteTaxRate(_selectedYear);
              nav.pop();
            },
            child: const Text('Delete Rate', style: TextStyle(color: AppColors.negativeRed)),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
        ),
        ElevatedButton(
          onPressed: () async {
            final rateText = _rateController.text.trim();
            final rate = double.tryParse(rateText);
            if (rateText.isEmpty) {
              setState(() => _rateError = 'Please enter a mileage rate.');
              return;
            }
            if (rate == null || rate <= 0) {
              setState(() => _rateError = 'Enter a valid rate greater than zero.');
              return;
            }
            if (rate > 5.0) {
              setState(() => _rateError = 'Rate cannot exceed \$5.00/mile.');
              return;
            }

            final nav = Navigator.of(context);
            await controller.setTaxRateForYear(
              taxYear: _selectedYear,
              ratePerMile: rate,
              sourceNote: _noteController.text.trim(),
            );
            nav.pop();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.ink,
            foregroundColor: AppColors.white,
          ),
          child: const Text('Save Rate'),
        ),
      ],
    );
  }
}
