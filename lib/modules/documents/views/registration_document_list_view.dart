import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirmation_dialog.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../routes/app_routes.dart';
import '../controllers/registration_document_controller.dart';

class RegistrationDocumentListView extends StatefulWidget {
  const RegistrationDocumentListView({super.key});

  @override
  State<RegistrationDocumentListView> createState() => _RegistrationDocumentListViewState();
}

class _RegistrationDocumentListViewState extends State<RegistrationDocumentListView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context, String status) {
    switch (status) {
      case 'Active':
      case 'Renewed':
        return AppColors.success;
      case 'Upcoming':
      case 'Upcoming Expiry':
        return AppColors.warning;
      case 'Expired':
        return AppColors.error;
      default:
        return AppColors.adaptiveTextMuted(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(RegistrationDocumentController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registration & Documents'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Registrations'),
            Tab(text: 'Vehicle Documents'),
          ],
        ),
      ),
      body: Column(
        children: [
          Obx(() {
            final vehicles = controller.activeVehicles;
            final currentValue = vehicles.any((v) => v.id == controller.selectedVehicleFilter.value)
                ? controller.selectedVehicleFilter.value
                : 'all';
            return SearchFilterBar(
              controller: _searchCtrl,
              hintText: 'Search number, title, authority...',
              searchQuery: controller.searchQuery.value,
              onChanged: controller.onSearchChanged,
              onClear: () {
                _searchCtrl.clear();
                controller.onSearchChanged('');
              },
              trailingFilter: CompactDropdownPill<String>(
                value: currentValue,
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All Cars')),
                  ...vehicles.map(
                    (v) => DropdownMenuItem(
                      value: v.id,
                      child: Text(v.name, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],
                onChanged: (val) {
                  if (val != null) controller.onVehicleFilterChanged(val);
                },
              ),
            );
          }),
          if (_tabController.index == 1)
            SizedBox(
              height: 44,
              child: Obx(() {
                final cats = ['all', ...AppConstants.documentCategories];
                final selectedCat = controller.selectedDocCategoryFilter.value;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  itemCount: cats.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final c = cats[index];
                    return ModernFilterPill(
                      label: c == 'all' ? 'All Categories' : c,
                      selected: selectedCat == c,
                      accentColor: AppColors.accent,
                      onTap: () => controller.onCategoryFilterChanged(c),
                    );
                  },
                );
              }),
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Registrations
                Obx(() {
                  if (controller.isLoadingRegistrations.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.registrations.isEmpty) {
                    final hasFilters = controller.searchQuery.value.isNotEmpty ||
                        controller.selectedVehicleFilter.value != 'all';
                    return EmptyStateWidget(
                      icon: Icons.badge_outlined,
                      title: hasFilters ? 'No Matching Registrations' : 'No Registration Records',
                      message: hasFilters
                          ? 'Try clearing your search or vehicle filter.'
                          : 'Track vehicle registration numbers, expiry dates, renewal costs, and documents.',
                      actionText: hasFilters ? 'Clear Filters' : 'Add Registration',
                      onAction: () {
                        if (hasFilters) {
                          _searchCtrl.clear();
                          controller.clearFilters();
                        } else {
                          Get.toNamed(AppRoutes.addRegistration);
                        }
                      },
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.registrations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final reg = controller.registrations[idx];
                      final sc = _statusColor(ctx, reg.status);
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.addRegistration, arguments: reg),
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: sc.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(Icons.badge_outlined, color: sc, size: 22),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${reg.registrationNumber} • ${reg.registrationType}',
                                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${controller.getVehicleName(reg.vehicleId)} • Expires ${Formatters.dateFromString(reg.expiryDate)}',
                                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                StatusPill(label: reg.status, color: sc, compact: true),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 19, color: AppColors.error),
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Delete registration',
                                  onPressed: () {
                                    ConfirmationDialog.show(
                                      title: 'Delete Registration',
                                      message: 'Delete registration "${reg.registrationNumber}"?',
                                      confirmText: 'Delete',
                                      isDestructive: true,
                                      onConfirm: () => controller.deleteRegistration(reg.id),
                                    );
                                  },
                                ),
                              ],
                            ),
                            if (reg.renewalCost != null && reg.renewalCost! > 0) ...[
                              const SizedBox(height: 10),
                              Divider(height: 1, color: AppColors.adaptiveBorderSoft(ctx)),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Renewal Fee',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                  ),
                                  Text(
                                    Formatters.currency(reg.renewalCost),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.adaptiveTextPrimary(ctx),
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                }),

                // Tab 2: Vehicle Documents
                Obx(() {
                  if (controller.isLoadingDocuments.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (controller.documents.isEmpty) {
                    final hasFilters = controller.searchQuery.value.isNotEmpty ||
                        controller.selectedVehicleFilter.value != 'all' ||
                        controller.selectedDocCategoryFilter.value != 'all';
                    return EmptyStateWidget(
                      icon: Icons.folder_copy_outlined,
                      title: hasFilters ? 'No Matching Documents' : 'No Vehicle Documents',
                      message: hasFilters
                          ? 'Try clearing your search or category filter.'
                          : 'Store vehicle titles, emissions certificates, tax papers, and PDFs offline.',
                      actionText: hasFilters ? 'Clear Filters' : 'Add Document',
                      onAction: () {
                        if (hasFilters) {
                          _searchCtrl.clear();
                          controller.clearFilters();
                        } else {
                          Get.toNamed(AppRoutes.addDocument);
                        }
                      },
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: controller.documents.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (ctx, idx) {
                      final doc = controller.documents[idx];
                      final sc = _statusColor(ctx, doc.status);
                      return CustomCard(
                        onTap: () => Get.toNamed(AppRoutes.documentDetail, arguments: doc),
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.adaptiveTintBg(ctx, AppColors.infoLight, AppColors.accent),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                doc.fileType == 'pdf' ? Icons.picture_as_pdf_rounded : Icons.description_outlined,
                                color: AppColors.accent,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          doc.title,
                                          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      StatusPill(label: doc.status, color: sc, compact: true),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${controller.getVehicleName(doc.vehicleId)} • ${doc.category}',
                                    style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextSecondary(ctx)),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(
                                      'Expires: ${Formatters.dateFromString(doc.expiryDate)}',
                                      style: TextStyle(fontSize: 11.5, color: sc, fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.error),
                              visualDensity: VisualDensity.compact,
                              onPressed: () {
                                ConfirmationDialog.show(
                                  title: 'Delete Document',
                                  message: 'Delete "${doc.title}"?',
                                  confirmText: 'Delete',
                                  isDestructive: true,
                                  onConfirm: () => controller.deleteDocument(doc.id),
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_reg_doc_fab',
        onPressed: () {
          if (_tabController.index == 0) {
            Get.toNamed(AppRoutes.addRegistration);
          } else {
            Get.toNamed(AppRoutes.addDocument);
          }
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(_tabController.index == 0 ? 'Add Registration' : 'Add Document'),
      ),
    );
  }
}
