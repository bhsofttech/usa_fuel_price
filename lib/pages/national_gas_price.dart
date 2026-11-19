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
    final hasAvg = _gasController.gasInfoAvg.isNotEmpty;
    final nationalAvg = hasAvg ? _gasController.gasInfoAvg[0] : null;

    return Column(
      children: [
        // National Average Hero Card (Matching Brick Red Card in Mockup)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.brick,
            borderRadius: BorderRadius.circular(AppRadius.cardLarge),
            border: Border.all(
              color: AppColors.brickDark,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.15),
                blurRadius: 14,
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
                  letterSpacing: 0.8,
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
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  nationalAvg?.regular ?? "--",
                  style: AppTextStyles.displayTabular(
                    color: Colors.white,
                    fontSize: 38.0,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.inkSoft,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1.0,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    buildPrice(
                      title: "Regular",
                      price: nationalAvg?.regular ?? "--",
                      color: Colors.white,
                      dotColor: AppColors.sage,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "MidGrade",
                      price: nationalAvg?.midGrade ?? "--",
                      color: Colors.white,
                      dotColor: AppColors.gold,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "Premium",
                      price: nationalAvg?.premium ?? "--",
                      color: Colors.white,
                      dotColor: AppColors.goldTint,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                    buildPrice(
                      title: "Diesel",
                      price: nationalAvg?.diesel ?? "--",
                      color: Colors.white,
                      dotColor: AppColors.brick,
                      titleColor: AppColors.textOnInkSecondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Regional Prices List
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: _gasController.gasInfoAvg.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            if (index == 0) return const SizedBox.shrink();
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(AppRadius.cardLarge),
                border: Border.all(
                  color: AppColors.line,
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.ink.withValues(alpha: 0.04),
                    blurRadius: 10,
                    spreadRadius: 0,
                    offset: const Offset(0, 3),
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
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.cream.withValues(alpha: 0.65),
                      border: Border.all(
                        color: AppColors.line.withValues(alpha: 0.8),
                        width: 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        buildPrice(
                          title: "Regular",
                          price: _gasController.gasInfoAvg[index].regular,
                          color: AppColors.ink,
                          dotColor: AppColors.sage,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "MidGrade",
                          price: _gasController.gasInfoAvg[index].midGrade,
                          color: AppColors.ink,
                          dotColor: AppColors.gold,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "Premium",
                          price: _gasController.gasInfoAvg[index].premium,
                          color: AppColors.ink,
                          dotColor: AppColors.brick,
                          titleColor: AppColors.textMuted,
                        ),
                        buildPrice(
                          title: "Diesel",
                          price: _gasController.gasInfoAvg[index].diesel,
                          color: AppColors.ink,
                          dotColor: AppColors.brickDark,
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
  Color? dotColor,
}) {
  final displayPrice = price.startsWith('\$') ? price : '\$$price';
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.eyebrow(
                  color: titleColor ?? AppColors.textMuted,
                  fontSize: 11.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            displayPrice,
            style: AppTextStyles.tabularPrice(
              color: color,
              fontSize: 16.0,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}
