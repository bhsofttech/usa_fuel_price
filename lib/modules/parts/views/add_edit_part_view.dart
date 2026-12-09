import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/part_accessory_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/part_accessory_controller.dart';

class AddEditPartView extends StatefulWidget {
  final VehiclePartModel? part;

  const AddEditPartView({super.key, this.part});

  @override
  State<AddEditPartView> createState() => _AddEditPartViewState();
}

class _AddEditPartViewState extends State<AddEditPartView> {
  final _formKey = GlobalKey<FormState>();
  final PartAccessoryController _controller = Get.find<PartAccessoryController>();

  late String _selectedVehicleId;
  late TextEditingController _nameCtrl;
  late String _category;
  late TextEditingController _customCategoryCtrl;
  bool _isAccessory = false;
  late TextEditingController _brandCtrl;
  late TextEditingController _modelCtrl;
  late TextEditingController _partNumCtrl;
  late TextEditingController _serialCtrl;
  late TextEditingController _purchaseDateCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _qtyCtrl;
  late TextEditingController _vendorCtrl;
  late TextEditingController _installDateCtrl;
  late TextEditingController _installOdoCtrl;
  late TextEditingController _installCostCtrl;
  late TextEditingController _warrantyDurCtrl;
  late TextEditingController _warrantyExpCtrl;
  late TextEditingController _notesCtrl;

  String _status = 'Purchased';
  String? _receiptPath;
  bool _recordAsExpense = true;
  bool _isSaving = false;
  VehiclePartModel? _editRec;

  @override
  void initState() {
    super.initState();
    _editRec = widget.part ?? (Get.arguments is VehiclePartModel ? Get.arguments as VehiclePartModel : null);
    final p = _editRec;

    _selectedVehicleId = p?.vehicleId ??
        (_controller.activeVehicles.isNotEmpty
            ? (_controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ?? _controller.activeVehicles.first.id)
            : '');
    _nameCtrl = TextEditingController(text: p?.name ?? '');
    if (p != null && !AppConstants.partCategories.contains(p.category)) {
      _category = 'Other';
      _customCategoryCtrl = TextEditingController(text: p.category);
    } else {
      _category = p?.category ?? AppConstants.partCategories.first;
      _customCategoryCtrl = TextEditingController();
    }
    _isAccessory = p?.isAccessory ?? false;
    _brandCtrl = TextEditingController(text: p?.brand ?? '');
    _modelCtrl = TextEditingController(text: p?.model ?? '');
    _partNumCtrl = TextEditingController(text: p?.partNumber ?? '');
    _serialCtrl = TextEditingController(text: p?.serialNumber ?? '');
    _purchaseDateCtrl = TextEditingController(text: p?.purchaseDate ?? AppFormatters.dateToIso(DateTime.now()));
    _priceCtrl = TextEditingController(text: p != null ? p.purchasePrice.toStringAsFixed(2) : '');
    _qtyCtrl = TextEditingController(text: (p?.quantity ?? 1).toString());
    _vendorCtrl = TextEditingController(text: p?.vendor ?? '');
    _installDateCtrl = TextEditingController(text: p?.installationDate ?? '');
    _installOdoCtrl = TextEditingController(text: p?.installationOdometer?.toStringAsFixed(0) ?? '');
    _installCostCtrl = TextEditingController(text: p?.installationCost?.toStringAsFixed(2) ?? '');
    _warrantyDurCtrl = TextEditingController(text: p?.warrantyDuration ?? '');
    _warrantyExpCtrl = TextEditingController(text: p?.warrantyExpiryDate ?? '');
    _notesCtrl = TextEditingController(text: p?.notes ?? '');
    _status = p?.status ?? 'Purchased';
    _receiptPath = p?.receiptPath;
    _recordAsExpense = p == null || p.expenseId != null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _customCategoryCtrl.dispose();
    _brandCtrl.dispose();
    _modelCtrl.dispose();
    _partNumCtrl.dispose();
    _serialCtrl.dispose();
    _purchaseDateCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _vendorCtrl.dispose();
    _installDateCtrl.dispose();
    _installOdoCtrl.dispose();
    _installCostCtrl.dispose();
    _warrantyDurCtrl.dispose();
    _warrantyExpCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final initial = DateTime.tryParse(ctrl.text) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
    );
    if (picked != null) setState(() => ctrl.text = AppFormatters.dateToIso(picked));
  }

  Future<void> _save() async {
    if (_selectedVehicleId.isEmpty) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final now = DateTime.now().toIso8601String();
    final effectiveCat = (_category == 'Other' && _customCategoryCtrl.text.trim().isNotEmpty)
        ? _customCategoryCtrl.text.trim()
        : _category;

    final model = VehiclePartModel(
      id: _editRec?.id ?? IdGenerator.generate('part'),
      vehicleId: _selectedVehicleId,
      name: _nameCtrl.text.trim(),
      category: effectiveCat,
      isAccessory: _isAccessory,
      brand: _brandCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      partNumber: _partNumCtrl.text.trim().isEmpty ? null : _partNumCtrl.text.trim(),
      serialNumber: _serialCtrl.text.trim().isEmpty ? null : _serialCtrl.text.trim(),
      purchaseDate: _purchaseDateCtrl.text.trim(),
      purchasePrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      quantity: int.tryParse(_qtyCtrl.text.trim()) ?? 1,
      vendor: _vendorCtrl.text.trim().isEmpty ? null : _vendorCtrl.text.trim(),
      installationDate: _installDateCtrl.text.trim().isEmpty ? null : _installDateCtrl.text.trim(),
      installationOdometer: double.tryParse(_installOdoCtrl.text.trim()),
      installationCost: double.tryParse(_installCostCtrl.text.trim()),
      warrantyDuration: _warrantyDurCtrl.text.trim().isEmpty ? null : _warrantyDurCtrl.text.trim(),
      warrantyExpiryDate: _warrantyExpCtrl.text.trim().isEmpty ? null : _warrantyExpCtrl.text.trim(),
      warrantyId: _editRec?.warrantyId,
      status: _status,
      receiptPath: _receiptPath,
      expenseId: _editRec?.expenseId,
      reminderId: _editRec?.reminderId,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: _editRec?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = await _controller.savePart(model, isEdit: _editRec != null, recordAsExpense: _recordAsExpense);
    if (mounted) {
      setState(() => _isSaving = false);
      if (ok) Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = _editRec != null;
    final vehicles = _controller.activeVehicles.isNotEmpty
        ? _controller.activeVehicles
        : _controller.allVehicles;
    final dropdownVehicles = vehicles.any((v) => v.id == _selectedVehicleId) || _selectedVehicleId.isEmpty
        ? vehicles
        : [
            ...vehicles,
            ..._controller.allVehicles.where((v) => v.id == _selectedVehicleId),
          ];
    final hasExtraDetails = _partNumCtrl.text.isNotEmpty ||
        _serialCtrl.text.isNotEmpty ||
        _installDateCtrl.text.isNotEmpty ||
        _installOdoCtrl.text.isNotEmpty ||
        _installCostCtrl.text.isNotEmpty ||
        _warrantyDurCtrl.text.isNotEmpty ||
        _warrantyExpCtrl.text.isNotEmpty ||
        _notesCtrl.text.isNotEmpty ||
        _receiptPath != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Part / Accessory' : 'Add Part / Accessory')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (dropdownVehicles.isEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.adaptiveTintBg(context, AppColors.warningLight, AppColors.warning),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.directions_car_outlined, color: AppColors.warning, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Add an active vehicle first to save parts or accessories.', style: TextStyle(fontSize: 13)),
                    ),
                    TextButton(
                      onPressed: () async {
                        await Get.toNamed(AppRoutes.addVehicle);
                        await _controller.loadVehicles();
                        if (mounted && _controller.activeVehicles.isNotEmpty) {
                          setState(() => _selectedVehicleId = _controller.activeVehicles.first.id);
                        }
                      },
                      child: const Text('Add Vehicle'),
                    ),
                  ],
                ),
              ),
            FormSectionCard(
              title: 'Part & Accessory Details',
              icon: Icons.settings_input_component_rounded,
              iconColor: AppColors.maintenance,
              children: [
                if (dropdownVehicles.isNotEmpty) ...[
                  CustomDropdown<String>(
                    label: 'Vehicle *',
                    value: dropdownVehicles.any((v) => v.id == _selectedVehicleId)
                        ? _selectedVehicleId
                        : dropdownVehicles.first.id,
                    items: dropdownVehicles.map((v) => DropdownMenuItem(value: v.id, child: Text(v.name))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedVehicleId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Is Accessory (vs Replacement Part)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _isAccessory,
                  onChanged: (v) => setState(() => _isAccessory = v),
                ),
                CustomTextField(
                  label: 'Part / Accessory Name *',
                  controller: _nameCtrl,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
                const SizedBox(height: 12),
                CustomDropdown<String>(
                  label: 'Category *',
                  value: _category,
                  items: AppConstants.partCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                if (_category == 'Other') ...[
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Custom Category', controller: _customCategoryCtrl),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Brand *',
                        controller: _brandCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Model *',
                        controller: _modelCtrl,
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            FormSectionCard(
              title: 'Purchase & Status',
              icon: Icons.receipt_long_outlined,
              iconColor: AppColors.accent,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Purchase Date *',
                        controller: _purchaseDateCtrl,
                        readOnly: true,
                        onTap: () => _pickDate(_purchaseDateCtrl),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomTextField(
                        label: 'Unit Price (${AppFormatters.currencySymbol}) *',
                        controller: _priceCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        validator: (v) => AppValidators.positiveNumber(v, 'Unit price'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'Quantity *',
                        controller: _qtyCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          final q = int.tryParse(v?.trim() ?? '');
                          if (q == null || q <= 0) return 'Min 1';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomDropdown<String>(
                        label: 'Part Status',
                        value: _status,
                        items: AppConstants.partStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _status = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                CustomTextField(label: 'Vendor / Store (Optional)', controller: _vendorCtrl),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Record Cost as Expense', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  value: _recordAsExpense,
                  onChanged: (v) => setState(() => _recordAsExpense = v),
                ),
              ],
            ),
            const SizedBox(height: 14),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: ExpansionTile(
                shape: const Border(),
                collapsedShape: const Border(),
                tilePadding: EdgeInsets.zero,
                initiallyExpanded: hasExtraDetails,
                title: const Text('Identifiers, Install & Warranty (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                children: [
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(label: 'Part #', controller: _partNumCtrl)),
                      const SizedBox(width: 12),
                      Expanded(child: CustomTextField(label: 'Serial #', controller: _serialCtrl)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Install Date',
                          controller: _installDateCtrl,
                          readOnly: true,
                          suffixIcon: _installDateCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded, size: 18),
                                  onPressed: () => setState(() => _installDateCtrl.clear()),
                                )
                              : null,
                          onTap: () => _pickDate(_installDateCtrl),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Install Odometer (${AppFormatters.distanceUnit})',
                          controller: _installOdoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Install odometer'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          label: 'Install Cost (${AppFormatters.currencySymbol})',
                          controller: _installCostCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          validator: (v) => AppValidators.optionalPositiveNumber(v, 'Install cost'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: CustomTextField(label: 'Warranty Duration', controller: _warrantyDurCtrl)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Warranty Expiry',
                    controller: _warrantyExpCtrl,
                    readOnly: true,
                    suffixIcon: _warrantyExpCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () => setState(() => _warrantyExpCtrl.clear()),
                          )
                        : null,
                    onTap: () => _pickDate(_warrantyExpCtrl),
                  ),
                  const SizedBox(height: 12),
                  AttachmentPickerWidget(
                    label: 'Receipt Attachment',
                    filePath: _receiptPath,
                    prefix: 'part',
                    onChanged: (p) => setState(() => _receiptPath = p),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(label: 'Notes', controller: _notesCtrl, maxLines: 2),
                  const SizedBox(height: 10),
                ],
              ),
            ),
            const SizedBox(height: 20),
            CustomButton(
              text: isEdit ? 'Update Part' : 'Save Part',
              isLoading: _isSaving,
              isFullWidth: true,
              icon: Icons.check_circle_outline_rounded,
              onPressed: _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
