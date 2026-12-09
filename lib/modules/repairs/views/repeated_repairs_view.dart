import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/repair_record_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/repair_controller.dart';

class RepeatedRepairsView extends StatelessWidget {
  const RepeatedRepairsView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RepairController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Repeated Issues Analysis'),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final repeated = controller.repeatedRepairs;

        if (repeated.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.verified_outlined,
            title: 'No Repeated Issues',
            message:
                'Great news! No vehicle components or repair categories have suffered multiple failures.',
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: AppColors.isDark(context) ? 0.16 : 0.1),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.danger,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${repeated.length} Problem Areas Detected',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Components requiring repeated fixes, tracking time and mileage between failures.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.adaptiveTextSecondary(context),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => Get.toNamed(AppRoutes.warrantyList),
                          child: const Text(
                            'Tip: 3+ repairs on the same issue may qualify for US Lemon Law or warranty claims → View Warranties',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            ...repeated.map((group) {
              final catName = group['category_name'] as String;
              final count = group['repair_count'] as int;
              final totalSpent = group['total_spent'] as double;
              final records = group['records'] as List<RepairRecordModel>;

              final intervals = <Map<String, dynamic>>[];
              for (int i = 1; i < records.length; i++) {
                final prev = records[i - 1];
                final curr = records[i];

                final prevDate = DateTime.tryParse(prev.repairDate);
                final currDate = DateTime.tryParse(curr.repairDate);

                int? days;
                if (prevDate != null && currDate != null) {
                  days = currDate.difference(prevDate).inDays;
                }
                final distance = curr.odometer - prev.odometer;

                intervals.add({
                  'days': days,
                  'distance': distance,
                  'fromShop': prev.repairShop,
                  'toShop': curr.repairShop,
                  'prevCost': prev.totalCost,
                  'currCost': curr.totalCost,
                  'record': curr,
                });
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CustomCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      initiallyExpanded: true,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.danger.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.build_circle_outlined,
                          color: AppColors.danger,
                          size: 22,
                        ),
                      ),
                      title: Text(
                        catName,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5),
                      ),
                      subtitle: Text(
                        '$count failures • Total: ${Formatters.currency(totalSpent)}',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.adaptiveTextSecondary(context),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      children: [
                        Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                        const SizedBox(height: 12),

                        ...records.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final rec = entry.value;
                          final vName = controller.getVehicleName(rec.vehicleId);

                          return InkWell(
                            onTap: () => Get.toNamed(AppRoutes.repairDetail, arguments: rec.id),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 13,
                                        backgroundColor:
                                            idx == 0 ? AppColors.accent : AppColors.danger,
                                        child: Text(
                                          '#${idx + 1}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      if (idx < records.length - 1)
                                        Container(
                                          width: 2,
                                          height: 46,
                                          color: AppColors.adaptiveBorder(context),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                rec.title,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13.5,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            Text(
                                              Formatters.currency(rec.totalCost),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                fontSize: 13.5,
                                                color: AppColors.danger,
                                                fontFeatures: [FontFeature.tabularFigures()],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '$vName • ${Formatters.dateString(rec.repairDate)} at ${Formatters.distance(rec.odometer)}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.adaptiveTextSecondary(context),
                                          ),
                                        ),
                                        Text(
                                          'Facility: ${rec.repairShop}',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppColors.adaptiveTextMuted(context),
                                          ),
                                        ),
                                        if (idx > 0 && idx - 1 < intervals.length) ...[
                                          const SizedBox(height: 6),
                                          StatusPill(
                                            label:
                                                'Failed again after: ${intervals[idx - 1]['days'] ?? '?'} days (${(intervals[idx - 1]['distance'] as num) >= 0 ? Formatters.distance(intervals[idx - 1]['distance']) : 'N/A'})',
                                            color: AppColors.warning,
                                            compact: true,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      }),
    );
  }
}
