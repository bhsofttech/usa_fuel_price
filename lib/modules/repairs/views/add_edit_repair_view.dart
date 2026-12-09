import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/repair_record_model.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../../../routes/app_routes.dart';
import '../controllers/repair_controller.dart';

class AddEditRepairView extends StatefulWidget {
  final RepairRecordModel? record;

  const AddEditRepairView({super.key, this.record});

  @override
  State<AddEditRepairView> createState() => _AddEditRepairViewState();
}

class _AddEditRepairViewState extends State<AddEditRepairView> {
  final _formKey = GlobalKey<FormState>();
  final RepairController _controller = Get.find<RepairController>();
  final PaymentMethodRepository _paymentRepo = PaymentMethodRepository();

  late String _selectedVehicleId;
  late TextEditingController _titleController;
  late String _selectedCategory;
  late TextEditingController _dateController;
  late TextEditingController _odoController;
  late TextEditingController _shopController;
  late TextEditingController _mechanicController;
  late TextEditingController _descController;
  late TextEditingController _partsReplacedController;
  late TextEditingController _laborCostController;
  late TextEditingController _partsCostController;
  late TextEditingController _additionalCostController;
  late TextEditingController _warrantyController;
  late TextEditingController _notesController;

  String _repairStatus = 'Completed';
  String? _selectedPaymentMethodId;
  String? _selectedPaymentMethodName;
  String? _receiptPath;
  bool _recordAsExpense = true;
  DateTime _selectedDate = DateTime.now();
  List<PaymentMethodModel> _paymentMethods = [];
  bool _isSaving = false;
  bool _expandOptional = false;

  double get _totalCost {
    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;
    final parts = double.tryParse(_partsCostController.text.trim()) ?? 0.0;
    final addl = double.tryParse(_additionalCostController.text.trim()) ?? 0.0;
    return labor + parts + addl;
  }

  @override
  void initState() {
    super.initState();
    final rec = widget.record ??
        (Get.arguments is RepairRecordModel ? Get.arguments as RepairRecordModel : null);
    _loadPaymentMethods(isEditing: rec != null);

    if (rec != null) {
      _selectedVehicleId = rec.vehicleId;
      _titleController = TextEditingController(text: rec.title);
      _selectedCategory = rec.categoryName;
      _selectedDate = DateTime.tryParse(rec.repairDate) ?? DateTime.now();
      _dateController = TextEditingController(text: AppFormatters.date(_selectedDate));
      _odoController = TextEditingController(text: rec.odometer.toStringAsFixed(0));
      _shopController = TextEditingController(text: rec.repairShop);
      _mechanicController = TextEditingController(text: rec.mechanicName ?? '');
      _descController = TextEditingController(text: rec.description);
      _partsReplacedController = TextEditingController(text: rec.partsReplaced ?? '');
      _laborCostController = TextEditingController(
        text: rec.laborCost > 0 ? rec.laborCost.toStringAsFixed(2) : '',
      );
      _partsCostController = TextEditingController(
        text: rec.partsCost > 0 ? rec.partsCost.toStringAsFixed(2) : '',
      );
      _additionalCostController = TextEditingController(
        text: rec.additionalCost > 0 ? rec.additionalCost.toStringAsFixed(2) : '',
      );
      _warrantyController = TextEditingController(text: rec.warrantyDetails ?? '');
      _notesController = TextEditingController(text: rec.notes ?? '');
      _repairStatus = rec.repairStatus;
      _selectedPaymentMethodId = rec.paymentMethodId;
      _selectedPaymentMethodName = rec.paymentMethodName;
      _receiptPath = rec.receiptPath;
      _recordAsExpense = rec.expenseId != null;
      _expandOptional = (rec.mechanicName?.isNotEmpty ?? false) ||
          (rec.partsReplaced?.isNotEmpty ?? false) ||
          (rec.warrantyDetails?.isNotEmpty ?? false) ||
          rec.receiptPath != null ||
          (rec.notes?.isNotEmpty ?? false);
    } else {
      _selectedVehicleId = _controller.activeVehicles.isNotEmpty
          ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ??
              _controller.activeVehicles.first.id)
          : '';
      _titleController = TextEditingController();
      _selectedCategory = AppConstants.repairCategoryNames.first;
      _dateController = TextEditingController(text: AppFormatters.date(_selectedDate));
      _odoController = TextEditingController();
      _shopController = TextEditingController();
      _mechanicController = TextEditingController();
      _descController = TextEditingController();
      _partsReplacedController = TextEditingController();
      _laborCostController = TextEditingController();
      _partsCostController = TextEditingController();
      _additionalCostController = TextEditingController();
      _warrantyController = TextEditingController();
      _notesController = TextEditingController();
      _prefillOdometer();
    }
  }

  void _prefillOdometer() {
    final v = _controller.activeVehicles.firstWhereOrNull((veh) => veh.id == _selectedVehicleId);
    if (v != null && v.currentOdometer > 0) {
      _odoController.text = v.currentOdometer.toStringAsFixed(0);
    }
  }

  Future<void> _loadPaymentMethods({required bool isEditing}) async {
    final list = await _paymentRepo.getAllPaymentMethods();
    if (mounted) {
      setState(() {
        _paymentMethods = list;
        if (_selectedPaymentMethodId == null && !isEditing && list.isNotEmpty) {
          final def = list.firstWhereOrNull((p) => p.isDefault) ?? list.first;
          _selectedPaymentMethodId = def.id;
          _selectedPaymentMethodName = def.name;
        }
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dateController.dispose();
    _odoController.dispose();
    _shopController.dispose();
    _mechanicController.dispose();
    _descController.dispose();
    _partsReplacedController.dispose();
    _laborCostController.dispose();
    _partsCostController.dispose();
    _additionalCostController.dispose();
    _warrantyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.record != null || Get.arguments is RepairRecordModel;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Repair' : 'Add Repair'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = _controller.activeVehicles;
          if (_selectedVehicleId.isEmpty && vehicles.isNotEmpty) {
            _selectedVehicleId =
                vehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? vehicles.first.id;
          }
          final catNames = _controller.categories.map((c) => c.name).toSet().toList();
          if (!catNames.contains(_selectedCategory)) {
            catNames.insert(0, _selectedCategory);
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
            children: [
              if (vehicles.isEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.warning),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'No active vehicles found. Add a vehicle first.',
                          style: TextStyle(fontSize: 12.5),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Get.toNamed(AppRoutes.addVehicle),
                        child: const Text('Add Vehicle'),
                      ),
                    ],
                  ),
                ),
              ],

              FormSectionCard(
                title: 'Essential Repair Info',
                icon: Icons.handyman_rounded,
                iconColor: AppColors.repair,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    isRequired: true,
                    value: _selectedVehicleId.isNotEmpty ? _selectedVehicleId : null,
                    items: vehicles
                        .map((v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                        .toList(),
                    validator: (v) => (v == null || v.isEmpty) ? 'Please select a vehicle' : null,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedVehicleId = val;
                          _prefillOdometer();
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Repair Title',
                    isRequired: true,
                    hint: 'e.g. Alternator Replacement, Brake Line Fix',
                    controller: _titleController,
                    validator: (val) => AppValidators.required(val, 'Repair title'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Category',
                          isRequired: true,
                          value: _selectedCategory,
                          items: catNames
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCategory = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomDropdown<String>(
                          label: 'Status',
                          value: _repairStatus,
                          items: const [
                            DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                            DropdownMenuItem(value: 'In Progress', child: Text('In Progress')),
                            DropdownMenuItem(value: 'Pending Parts', child: Text('Pending Parts')),
                            DropdownMenuItem(value: 'Scheduled', child: Text('Scheduled')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _repairStatus = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Repair Date',
                          isRequired: true,
                          controller: _dateController,
                          readOnly: true,
                          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now().add(const Duration(days: 30)),
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _selectedDate = picked;
                                _dateController.text = AppFormatters.date(picked);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomTextField(
                          label: 'Odometer',
                          isRequired: true,
                          hint: 'e.g. 64200',
                          controller: _odoController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                          validator: (val) =>
                              AppValidators.positiveNumber(val, 'Odometer', allowZero: false),
                          suffixIcon: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                            child: Text(
                              AppFormatters.distanceUnit,
                              style: TextStyle(fontSize: 12, color: AppColors.adaptiveTextMuted(context)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Repair Shop',
                    isRequired: true,
                    hint: 'e.g. City Auto Repair',
                    controller: _shopController,
                    validator: (val) => AppValidators.required(val, 'Repair shop'),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              FormSectionCard(
                title: 'Repair Cost',
                subtitle: 'Total updates automatically: ${Formatters.currency(_totalCost)}',
                icon: Icons.payments_outlined,
                iconColor: AppColors.danger,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Labor',
                          hint: '0.00',
                          controller: _laborCostController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setState(() {}),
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
                          onChanged: (_) => setState(() {}),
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
                          onChanged: (_) => setState(() {}),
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
                  if (!isEditing) ...[
                    const SizedBox(height: 10),
                    Divider(height: 1, color: AppColors.adaptiveBorderSoft(context)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Also Record in Expenses',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Includes this cost in overall vehicle spending',
                        style: TextStyle(fontSize: 12),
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
                    'Description, parts, mechanic, payment, warranty & receipt',
                    style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                  ),
                  children: [
                    CustomTextField(
                      label: 'Problem Description',
                      hint: 'What failed, symptoms, or diagnostics...',
                      controller: _descController,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Parts Replaced',
                      hint: 'e.g. OEM Alternator, Belt',
                      controller: _partsReplacedController,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Mechanic Name',
                            hint: 'e.g. Dave',
                            controller: _mechanicController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        if (_paymentMethods.isNotEmpty)
                          Expanded(
                            child: CustomDropdown<String>(
                              label: 'Payment Method',
                              value: _selectedPaymentMethodId,
                              items: _paymentMethods
                                  .map((pm) => DropdownMenuItem(value: pm.id, child: Text(pm.name)))
                                  .toList(),
                              onChanged: (val) {
                                final pm = _paymentMethods.firstWhereOrNull((p) => p.id == val);
                                setState(() {
                                  _selectedPaymentMethodId = val;
                                  _selectedPaymentMethodName = pm?.name;
                                });
                              },
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Warranty Coverage',
                      hint: 'e.g. 12 months / 12,000 miles',
                      controller: _warrantyController,
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(
                      label: 'Receipt / Invoice',
                      filePath: _receiptPath,
                      prefix: 'rep',
                      onChanged: (p) => setState(() => _receiptPath = p),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Invoice #, observations...',
                      controller: _notesController,
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Repair Record' : 'Save Repair Record',
                isLoading: _isSaving,
                isFullWidth: true,
                icon: Icons.check_circle_outline_rounded,
                onPressed: _saveRecord,
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _saveRecord() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final odo = double.parse(_odoController.text.trim());
    final labor = double.tryParse(_laborCostController.text.trim()) ?? 0.0;
    final parts = double.tryParse(_partsCostController.text.trim()) ?? 0.0;
    final addl = double.tryParse(_additionalCostController.text.trim()) ?? 0.0;

    final catObj = _controller.categories.firstWhereOrNull((c) => c.name == _selectedCategory);
    final rec = widget.record ??
        (Get.arguments is RepairRecordModel ? Get.arguments as RepairRecordModel : null);

    final success = await _controller.saveRepairRecord(
      id: rec?.id,
      vehicleId: _selectedVehicleId,
      title: _titleController.text,
      categoryId: catObj?.id,
      categoryName: _selectedCategory,
      repairDate: AppFormatters.dateToIso(_selectedDate),
      odometer: odo,
      repairShop: _shopController.text,
      mechanicName: _mechanicController.text,
      description: _descController.text,
      partsReplaced: _partsReplacedController.text,
      laborCost: labor,
      partsCost: parts,
      additionalCost: addl,
      paymentMethodId: _selectedPaymentMethodId,
      paymentMethodName: _selectedPaymentMethodName,
      warrantyDetails: _warrantyController.text,
      receiptPath: _receiptPath,
      notes: _notesController.text,
      repairStatus: _repairStatus,
      recordAsExpense: _recordAsExpense,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }
}
