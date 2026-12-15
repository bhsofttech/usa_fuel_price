import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/vehicle_context_helper.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/maintenance_category_model.dart';
import '../../../data/models/maintenance_record_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/maintenance_repository.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../controllers/maintenance_controller.dart';

class AddEditMaintenanceView extends StatefulWidget {
  final MaintenanceRecordModel? recordToEdit;
  final String? initialVehicleId;

  const AddEditMaintenanceView({super.key, this.recordToEdit, this.initialVehicleId});

  @override
  State<AddEditMaintenanceView> createState() => _AddEditMaintenanceViewState();
}

class _AddEditMaintenanceViewState extends State<AddEditMaintenanceView> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedVehicleId;
  late TextEditingController _dateController;
  late TextEditingController _titleController;
  late TextEditingController _odometerController;
  late TextEditingController _providerController;
  late TextEditingController _garageController;
  late TextEditingController _locationController;
  late TextEditingController _laborCostController;
  late TextEditingController _partsCostController;
  late TextEditingController _additionalCostController;
  late TextEditingController _totalCostController;
  late TextEditingController _partsReplacedController;
  late TextEditingController _descriptionController;
  late TextEditingController _notesController;
  DateTime _serviceDate = DateTime.now();

  String? _selectedCategoryId;
  String? _selectedCategoryName;
  String _selectedStatus = 'Completed';
  String? _selectedPaymentMethodId;
  String? _selectedPaymentMethodName;
  String? _receiptPath;
  bool _recordAsExpense = true;

  List<MaintenanceCategoryModel> _categories = [];
  List<PaymentMethodModel> _paymentMethods = [];
  bool _isSaving = false;
  bool _expandOptional = false;
  bool _titleManuallyEdited = false;

  @override
  void initState() {
    super.initState();
    final editRec = widget.recordToEdit ?? (Get.arguments is MaintenanceRecordModel ? Get.arguments as MaintenanceRecordModel : null);
    final passedArgs = Get.arguments is Map ? Get.arguments as Map : null;
    final controller = Get.find<MaintenanceController>();
    _titleManuallyEdited = editRec != null;

    _selectedVehicleId = editRec?.vehicleId ??
        resolveDefaultVehicleId(
          controller.activeVehicles,
          explicitVehicleId: widget.initialVehicleId ?? passedArgs?['vehicleId'],
          controllerFilterVehicleId: controller.selectedVehicleFilter.value,
        );

    double initialOdo = editRec?.odometer ?? 0.0;
    if (editRec == null && _selectedVehicleId != null) {
      initialOdo =
          controller.activeVehicles.firstWhereOrNull((v) => v.id == _selectedVehicleId)?.currentOdometer ?? 0.0;
    }

    _titleController = TextEditingController(text: editRec?.title ?? '');
    _odometerController = TextEditingController(text: initialOdo > 0 ? initialOdo.toStringAsFixed(0) : '');
    _providerController = TextEditingController(text: editRec?.providerName ?? '');
    _garageController = TextEditingController(text: editRec?.garageName ?? '');
    _locationController = TextEditingController(text: editRec?.location ?? '');
    _laborCostController = TextEditingController(text: editRec != null && editRec.laborCost > 0 ? editRec.laborCost.toStringAsFixed(2) : '');
    _partsCostController = TextEditingController(text: editRec != null && editRec.partsCost > 0 ? editRec.partsCost.toStringAsFixed(2) : '');
    _additionalCostController = TextEditingController(text: editRec != null && editRec.additionalCost > 0 ? editRec.additionalCost.toStringAsFixed(2) : '');
    _totalCostController = TextEditingController(text: editRec != null && editRec.totalCost > 0 ? editRec.totalCost.toStringAsFixed(2) : '');
    _partsReplacedController = TextEditingController(text: editRec?.partsReplaced ?? '');
    _descriptionController = TextEditingController(text: editRec?.description ?? '');
    _notesController = TextEditingController(text: editRec?.notes ?? '');

    if (editRec != null) {
      _serviceDate = DateTime.tryParse(editRec.serviceDate) ?? DateTime.now();
      _selectedCategoryId = editRec.categoryId;
      _selectedCategoryName = editRec.categoryName;
      _selectedStatus = editRec.serviceStatus;
      _selectedPaymentMethodId = editRec.paymentMethodId;
      _selectedPaymentMethodName = editRec.paymentMethodName;
      _receiptPath = editRec.receiptPath;
      _recordAsExpense = editRec.expenseId != null;
    }

    _dateController = TextEditingController(text: AppFormatters.date(_serviceDate));
    _expandOptional = editRec != null &&
        ((editRec.garageName?.isNotEmpty ?? false) ||
            (editRec.location?.isNotEmpty ?? false) ||
            (editRec.partsReplaced?.isNotEmpty ?? false) ||
            editRec.description.isNotEmpty ||
            editRec.receiptPath != null ||
            (editRec.notes?.isNotEmpty ?? false));

    _loadCategoriesAndPaymentMethods(isEditing: editRec != null);
  }

  Future<void> _loadCategoriesAndPaymentMethods({required bool isEditing}) async {
    final catList = await MaintenanceRepository().getAllCategories();
    final pmList = await PaymentMethodRepository().getAllPaymentMethods();

    if (mounted) {
      setState(() {
        _categories = catList;
        _paymentMethods = pmList;

        if (_selectedCategoryId == null && catList.isNotEmpty) {
          _selectedCategoryId = catList.first.id;
          _selectedCategoryName = catList.first.name;
          if (!isEditing && !_titleManuallyEdited && _titleController.text.trim().isEmpty) {
            _titleController.text = catList.first.name;
          }
        }

        if (_selectedPaymentMethodId == null && !isEditing && pmList.isNotEmpty) {
          final def = pmList.firstWhereOrNull((m) => m.isDefault) ?? pmList.first;
          _selectedPaymentMethodId = def.id;
          _selectedPaymentMethodName = def.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _titleController.dispose();
    _odometerController.dispose();
    _providerController.dispose();
    _garageController.dispose();
    _locationController.dispose();
    _laborCostController.dispose();
    _partsCostController.dispose();
    _additionalCostController.dispose();
    _totalCostController.dispose();
    _partsReplacedController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;
    final parts = double.tryParse(_partsCostController.text.trim()) ?? 0.0;
    final addl = double.tryParse(_additionalCostController.text.trim()) ?? 0.0;
    final sum = labor + parts + addl;
    _totalCostController.text = sum > 0 ? sum.toStringAsFixed(2) : '';
  }

  Future<void> _submitForm() async {
    if (_titleController.text.trim().isEmpty && _selectedCategoryName != null) {
      _titleController.text = _selectedCategoryName!;
    }
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final controller = Get.find<MaintenanceController>();
    final editRec = widget.recordToEdit ?? (Get.arguments is MaintenanceRecordModel ? Get.arguments as MaintenanceRecordModel : null);

    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;
    final parts = double.tryParse(_partsCostController.text.trim()) ?? 0.0;
    final addl = double.tryParse(_additionalCostController.text.trim()) ?? 0.0;
    final parsedTotal = double.tryParse(_totalCostController.text.trim());
    final total = parsedTotal ?? (labor + parts + addl);
    final odo = double.parse(_odometerController.text.trim());

    final success = await controller.saveRecord(
      id: editRec?.id,
      vehicleId: _selectedVehicleId!,
      title: _titleController.text.trim(),
      categoryId: _selectedCategoryId,
      categoryName: _selectedCategoryName ?? 'General Service',
      serviceDate: AppFormatters.dateToIso(_serviceDate),
      odometer: odo,
      providerName: _providerController.text.trim(),
      garageName: _garageController.text.trim(),
      location: _locationController.text.trim(),
      laborCost: labor,
      partsCost: parts,
      additionalCost: addl,
      totalCost: total,
      partsReplaced: _partsReplacedController.text.trim(),
      description: _descriptionController.text.trim(),
      notes: _notesController.text.trim(),
      paymentMethodId: _selectedPaymentMethodId,
      paymentMethodName: _selectedPaymentMethodName,
      receiptPath: _receiptPath,
      serviceStatus: _selectedStatus,
      recordAsExpense: _recordAsExpense,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaintenanceController>();
    final isEditing = (widget.recordToEdit ?? (Get.arguments is MaintenanceRecordModel ? Get.arguments : null)) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Service' : 'Add Service'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = controller.activeVehicles;
          if ((_selectedVehicleId == null || !vehicles.any((v) => v.id == _selectedVehicleId)) &&
              vehicles.isNotEmpty) {
            final resolvedId = resolveDefaultVehicleId(
              vehicles,
              explicitVehicleId: widget.initialVehicleId,
              controllerFilterVehicleId: controller.selectedVehicleFilter.value,
            );
            _selectedVehicleId = resolvedId;
            final match = vehicles.firstWhereOrNull((v) => v.id == resolvedId) ?? vehicles.first;
            if (_odometerController.text.isEmpty && match.currentOdometer > 0) {
              _odometerController.text = match.currentOdometer.toStringAsFixed(0);
            }
          }
          final validVehicleValue =
              vehicles.any((v) => v.id == _selectedVehicleId) ? _selectedVehicleId : null;
          final now = DateTime.now();
          final recentProviders = <String>{
            ...controller.records
                .map((r) => r.providerName.trim())
                .where((p) => p.isNotEmpty),
            'Self / DIY',
            'Dealership',
            'Local Auto Shop',
          }.take(6).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(6, 12, 6, 36),
            children: [
              if (vehicles.isEmpty)
                EmptyVehicleBanner(
                  message: 'No active vehicles found. Add a vehicle first.',
                  onVehicleAdded: () => controller.loadVehicles(),
                ),

              FormSectionCard(
                title: 'Service Summary',
                subtitle: 'Scheduled or completed vehicle maintenance',
                icon: Icons.build_circle_rounded,
                iconColor: AppColors.maintenance,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    value: validVehicleValue,
                    items: vehicles.map((v) {
                      return DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.licensePlate})'));
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedVehicleId = val;
                        if (val != null) {
                          final match = vehicles.firstWhereOrNull((v) => v.id == val);
                          if (match != null && _odometerController.text.isEmpty) {
                            _odometerController.text = match.currentOdometer.toStringAsFixed(0);
                          }
                        }
                      });
                    },
                    isRequired: true,
                    validator: (v) => v == null ? 'Please select a vehicle' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Category',
                          value: _selectedCategoryId,
                          items: _categories.map((c) {
                            return DropdownMenuItem(
                              value: c.id,
                              child: Row(
                                children: [
                                  Icon(c.iconData, size: 16, color: c.color),
                                  const SizedBox(width: 8),
                                  Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedCategoryId = val;
                              _selectedCategoryName =
                                  _categories.firstWhereOrNull((c) => c.id == val)?.name;
                              if (!_titleManuallyEdited && _selectedCategoryName != null) {
                                _titleController.text = _selectedCategoryName!;
                              }
                            });
                          },
                          isRequired: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Status',
                          value: _selectedStatus,
                          items: AppConstants.serviceStatuses
                              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                              .toList(),
                          onChanged: (val) => setState(() => _selectedStatus = val ?? 'Completed'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Service Title',
                    hint: 'Auto-fills from category or enter custom title',
                    controller: _titleController,
                    isRequired: true,
                    onChanged: (val) => _titleManuallyEdited = val.trim().isNotEmpty,
                    validator: (v) => AppValidators.required(v, 'Service title'),
                  ),
                  const SizedBox(height: 12),
                  SmartDateField(
                    label: 'Service Date',
                    value: _serviceDate,
                    firstDate: DateTime(2000),
                    lastDate: now.add(const Duration(days: 365)),
                    isRequired: true,
                    quickDates: [
                      (label: 'Today', date: now),
                      (label: 'Yesterday', date: now.subtract(const Duration(days: 1))),
                    ],
                    onChanged: (picked) {
                      if (picked != null) {
                        setState(() {
                          _serviceDate = picked;
                          _dateController.text = AppFormatters.date(picked);
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Odometer',
                          hint: 'e.g. 50200',
                          controller: _odometerController,
                          isRequired: true,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                          validator: (v) =>
                              AppValidators.positiveNumber(v, 'Odometer', allowZero: false),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                            child: Text(
                              AppFormatters.distanceUnit,
                              style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Total Cost',
                          hint: '0.00',
                          controller: _totalCostController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? null
                              : AppValidators.positiveNumber(v, 'Total cost', allowZero: true),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            child: Text(
                              AppFormatters.currencySymbol,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Mechanic / Provider',
                    hint: 'e.g. Dealership, Self',
                    controller: _providerController,
                    isRequired: true,
                    onChanged: (_) => setState(() {}),
                    validator: (v) => AppValidators.required(v, 'Provider name'),
                  ),
                  QuickSuggestionChips(
                    options: recentProviders
                        .map(
                          (p) => QuickChipOption(
                            label: p,
                            selected: _providerController.text.trim().toLowerCase() == p.toLowerCase(),
                            onTap: () => setState(() => _providerController.text = p),
                          ),
                        )
                        .toList(),
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: 10),
                    Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Also Record in Expenses',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.adaptiveTextPrimary(context),
                        ),
                      ),
                      subtitle: Text(
                        'Includes this cost in overall vehicle spending',
                        style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
                      ),
                      value: _recordAsExpense,
                      onChanged: (val) => setState(() => _recordAsExpense = val),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  initiallyExpanded: _expandOptional,
                  shape: const Border(),
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.adaptiveSurfaceVariant(context),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.tune_rounded,
                      size: 18,
                      color: AppColors.adaptivePrimaryIcon(context),
                    ),
                  ),
                  title: Text(
                    'More Details (Optional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.adaptiveTextPrimary(context),
                    ),
                  ),
                  subtitle: Text(
                    'Cost breakdown, garage, parts, payment, receipt & notes',
                    style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                  ),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Labor',
                            hint: '0.00',
                            controller: _laborCostController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                            onChanged: (_) => _calculateTotal(),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                              child: Text(
                                AppFormatters.currencySymbol,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomTextField(
                            label: 'Parts',
                            hint: '0.00',
                            controller: _partsCostController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                            onChanged: (_) => _calculateTotal(),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                              child: Text(
                                AppFormatters.currencySymbol,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: CustomTextField(
                            label: 'Other',
                            hint: '0.00',
                            controller: _additionalCostController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                            onChanged: (_) => _calculateTotal(),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                              child: Text(
                                AppFormatters.currencySymbol,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Shop / Garage',
                            hint: 'e.g. City Service Center',
                            controller: _garageController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomTextField(
                            label: 'Location',
                            hint: 'e.g. Main St',
                            controller: _locationController,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomDropdown<String>(
                      label: 'Payment Method',
                      value: _selectedPaymentMethodId,
                      items: _paymentMethods
                          .map((m) => DropdownMenuItem(value: m.id, child: Text(m.name)))
                          .toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedPaymentMethodId = val;
                          _selectedPaymentMethodName =
                              _paymentMethods.firstWhereOrNull((m) => m.id == val)?.name;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Parts Replaced',
                      hint: 'e.g. Synthetic Oil 5W-30, OEM Filter',
                      controller: _partsReplacedController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Description',
                      hint: 'Summary of service performed...',
                      controller: _descriptionController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(
                      label: 'Receipt / Invoice',
                      filePath: _receiptPath,
                      prefix: 'maint_rcpt',
                      onChanged: (p) => setState(() => _receiptPath = p),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Next service recommendations...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Service Record' : 'Save Service Record',
                onPressed: _submitForm,
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
              ),
            ],
          );
        }),
      ),
    );
  }
}
