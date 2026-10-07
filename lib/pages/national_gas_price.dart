import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class NationalGasPrice extends StatefulWidget {
  const NationalGasPrice({super.key});

  @override
  State<NationalGasPrice> createState() => _NationalGasPriceState();
}

class _NationalGasPriceState extends State<NationalGasPrice> {
  final GasController _gasController = Get.find();
  final Color primaryBlue = AppColors.brick;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: _buildPriceList(),
    );
  }

  Widget _buildPriceList() {
    return Column(
      children: [
        // National Average Hero Card (Matching Brick Red Card in Mockup)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.brick,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 12,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                "NATIONAL AVG GAS PRICE",
                style: AppTextStyles.eyebrow(
                  color: AppColors.goldTint,
                  fontSize: 12.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('MMMM d, yyyy')
                    .format(DateTime.now().toUtc().toLocal()),
                style: AppTextStyles.body(
                  color: AppColors.textOnInkSecondary,
                  fontSize: 12.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _gasController.gasInfoAvg[0].regular,
                style: AppTextStyles.displayTabular(
                  color: Colors.white,
                  fontSize: 36.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  color: AppColors.inkSoft,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildPrice(
                      title: "Regular",
                      price: _gasController.gasInfoAvg[0].regular,
                      color: AppColors.goldTint,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "MidGrade",
                      price: _gasController.gasInfoAvg[0].midGrade,
                      color: AppColors.goldTint,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "Premium",
                      price: _gasController.gasInfoAvg[0].premium,
                      color: AppColors.goldTint,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "Diesel",
                      price: _gasController.gasInfoAvg[0].diesel,
                      color: AppColors.goldTint,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Regional Prices List
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: _gasController.gasInfoAvg.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            if (index == 0) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: AppColors.line,
                  width: 1.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _gasController.gasInfoAvg[index].city,
                    style: AppTextStyles.display(
                      color: AppColors.ink,
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.marker),
                      color: AppColors.cream,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        buildPrice(
                          title: "Regular",
                          price: _gasController.gasInfoAvg[index].regular,
                          color: AppColors.brick,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "MidGrade",
                          price: _gasController.gasInfoAvg[index].midGrade,
                          color: AppColors.brick,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "Premium",
                          price: _gasController.gasInfoAvg[index].premium,
                          color: AppColors.brick,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "Diesel",
                          price: _gasController.gasInfoAvg[index].diesel,
                          color: AppColors.brick,
                          titleColor: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

Widget buildPrice({
  required String title,
  required String price,
  required Color color,
  Color? titleColor,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Text(
        title,
        style: AppTextStyles.eyebrow(
          color: titleColor ?? AppColors.textMuted,
          fontSize: 12.0,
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
