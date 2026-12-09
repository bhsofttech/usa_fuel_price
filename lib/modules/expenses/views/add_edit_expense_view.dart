import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/routes/app_routes.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/app_feedback.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/attachment_picker_widget.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/custom_dropdown.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/modern_ui_components.dart';
import '../../../data/models/expense_category_model.dart';
import '../../../data/models/expense_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/repositories/category_repository.dart';
import '../../../data/repositories/payment_method_repository.dart';
import '../controllers/expense_controller.dart';

class AddEditExpenseView extends StatefulWidget {
  final ExpenseModel? expenseToEdit;
  final String? initialVehicleId;

  const AddEditExpenseView({super.key, this.expenseToEdit, this.initialVehicleId});

  @override
  State<AddEditExpenseView> createState() => _AddEditExpenseViewState();
}

class _AddEditExpenseViewState extends State<AddEditExpenseView> {
  final _formKey = GlobalKey<FormState>();

  String? _selectedVehicleId;
  late TextEditingController _dateController;
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _odometerController;
  late TextEditingController _vendorController;
  late TextEditingController _notesController;
  DateTime _expenseDate = DateTime.now();

  String? _selectedCategoryId;
  String? _selectedCategoryName;
  String? _selectedPaymentMethodId;
  String? _selectedPaymentMethodName;
  String? _receiptPath;

  List<ExpenseCategoryModel> _categories = [];
  List<PaymentMethodModel> _paymentMethods = [];
  bool _isSaving = false;
  bool _expandOptional = false;

  @override
  void initState() {
    super.initState();
    final editExp = widget.expenseToEdit ?? (Get.arguments is ExpenseModel ? Get.arguments as ExpenseModel : null);
    final passedArgs = Get.arguments is Map ? Get.arguments as Map : null;

    final controller = Get.find<ExpenseController>();

    _selectedVehicleId = editExp?.vehicleId ??
        widget.initialVehicleId ??
        passedArgs?['vehicleId'] ??
        (controller.activeVehicles.isNotEmpty
            ? (controller.activeVehicles.firstWhereOrNull((v) => v.isDefault)?.id ??
                controller.activeVehicles.first.id)
            : null);

    _titleController = TextEditingController(text: editExp?.title ?? '');
    _amountController = TextEditingController(text: editExp != null ? editExp.amount.toStringAsFixed(2) : '');
    _odometerController = TextEditingController(text: editExp?.odometer != null ? editExp!.odometer!.toStringAsFixed(0) : '');
    _vendorController = TextEditingController(text: editExp?.vendor ?? '');
    _notesController = TextEditingController(text: editExp?.notes ?? '');

    if (editExp != null) {
      _expenseDate = DateTime.tryParse(editExp.expenseDate) ?? DateTime.now();
      _selectedCategoryId = editExp.categoryId;
      _selectedCategoryName = editExp.categoryName;
      _selectedPaymentMethodId = editExp.paymentMethodId;
      _selectedPaymentMethodName = editExp.paymentMethodName;
      _receiptPath = editExp.receiptPath;
    }

    _dateController = TextEditingController(text: AppFormatters.date(_expenseDate));
    _expandOptional = editExp != null &&
        (editExp.odometer != null ||
            (editExp.vendor?.isNotEmpty ?? false) ||
            editExp.receiptPath != null ||
            (editExp.notes?.isNotEmpty ?? false));

    _loadCategoriesAndPaymentMethods(isEditing: editExp != null);
  }

  Future<void> _loadCategoriesAndPaymentMethods({required bool isEditing}) async {
    final catList = await CategoryRepository().getAllCategories();
    final pmList = await PaymentMethodRepository().getAllPaymentMethods();

    if (mounted) {
      setState(() {
        _categories = catList;
        _paymentMethods = pmList;

        if (_selectedCategoryId == null && catList.isNotEmpty) {
          if (isEditing && _selectedCategoryName != null) {
            final byName = catList.firstWhereOrNull(
              (c) => c.name.toLowerCase() == _selectedCategoryName!.toLowerCase(),
            );
            if (byName != null) {
              _selectedCategoryId = byName.id;
              _selectedCategoryName = byName.name;
            }
          } else if (!isEditing) {
            _selectedCategoryId = catList.first.id;
            _selectedCategoryName = catList.first.name;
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
    _amountController.dispose();
    _odometerController.dispose();
    _vendorController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expenseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && mounted) {
      setState(() {
        _expenseDate = picked;
        _dateController.text = AppFormatters.date(picked);
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedVehicleId == null) {
      AppFeedback.showWarning('Please add or select a vehicle first.');
      return;
    }

    setState(() => _isSaving = true);
    final controller = Get.find<ExpenseController>();
    final editExp = widget.expenseToEdit ?? (Get.arguments is ExpenseModel ? Get.arguments as ExpenseModel : null);

    final amount = double.parse(_amountController.text.trim());
    final odo = double.tryParse(_odometerController.text.trim());

    final success = await controller.saveExpense(
      id: editExp?.id,
      vehicleId: _selectedVehicleId!,
      title: _titleController.text.trim(),
      categoryId: _selectedCategoryId,
      categoryName: _selectedCategoryName ?? 'Other',
      expenseDate: AppFormatters.dateToIso(_expenseDate),
      amount: amount,
      odometer: odo,
      vendor: _vendorController.text.trim(),
      paymentMethodId: _selectedPaymentMethodId,
      paymentMethodName: _selectedPaymentMethodName,
      receiptPath: _receiptPath,
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSaving = false);
    if (success) {
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ExpenseController>();
    final isEditing = (widget.expenseToEdit ?? (Get.arguments is ExpenseModel ? Get.arguments : null)) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Expense' : 'Add Expense'),
      ),
      body: Form(
        key: _formKey,
        child: Obx(() {
          final vehicles = controller.activeVehicles;
          if ((_selectedVehicleId == null || !vehicles.any((v) => v.id == _selectedVehicleId)) &&
              vehicles.isNotEmpty) {
            final match = vehicles.firstWhereOrNull((v) => v.isDefault) ?? vehicles.first;
            _selectedVehicleId = match.id;
          }
          final validVehicleValue =
              vehicles.any((v) => v.id == _selectedVehicleId) ? _selectedVehicleId : null;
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
                          'No active vehicles found. Add a vehicle before logging expenses.',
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
                title: 'Expense Details',
                subtitle: 'Categorize and record your vehicle expense',
                icon: Icons.receipt_long_rounded,
                children: [
                  CustomDropdown<String>(
                    label: 'Vehicle',
                    value: validVehicleValue,
                    items: vehicles.map((v) {
                      return DropdownMenuItem(value: v.id, child: Text('${v.name} (${v.licensePlate})'));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedVehicleId = val),
                    isRequired: true,
                    validator: (v) => v == null ? 'Please select a vehicle' : null,
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                    label: 'Expense Title',
                    hint: 'e.g. Car Wash, Insurance Renewal, Toll',
                    controller: _titleController,
                    isRequired: true,
                    validator: (v) => AppValidators.required(v, 'Expense title'),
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
                            });
                          },
                          isRequired: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomTextField(
                          label: 'Amount',
                          hint: '0.00',
                          controller: _amountController,
                          isRequired: true,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                          validator: (v) => AppValidators.positiveNumber(v, 'Amount', allowZero: false),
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
                    label: 'Date',
                    controller: _dateController,
                    readOnly: true,
                    onTap: _selectDate,
                    isRequired: true,
                    suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
                  ),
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
                    'Odometer, vendor, payment method, receipt & notes',
                    style: TextStyle(fontSize: 11.5, color: AppColors.adaptiveTextMuted(context)),
                  ),
                  children: [
                    CustomTextField(
                      label: 'Odometer',
                      hint: 'e.g. 45200',
                      controller: _odometerController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*'))],
                      validator: (v) =>
                          AppValidators.optionalPositiveNumber(v, 'Odometer', allowZero: true),
                      suffixIcon: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                        child: Text(
                          AppFormatters.distanceUnit,
                          style: TextStyle(fontSize: 11, color: AppColors.adaptiveTextMuted(context)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: CustomTextField(
                            label: 'Vendor / Provider',
                            hint: 'e.g. Local Auto Shop',
                            controller: _vendorController,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Payment Method',
                            value: _selectedPaymentMethodId,
                            items: _paymentMethods.map((m) {
                              return DropdownMenuItem(value: m.id, child: Text(m.name));
                            }).toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedPaymentMethodId = val;
                                _selectedPaymentMethodName =
                                    _paymentMethods.firstWhereOrNull((m) => m.id == val)?.name;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    AttachmentPickerWidget(
                      label: 'Receipt Photo',
                      filePath: _receiptPath,
                      prefix: 'rcpt_exp',
                      allowManualFilePath: false,
                      onChanged: (p) => setState(() => _receiptPath = p),
                    ),
                    const SizedBox(height: 12),
                    CustomTextField(
                      label: 'Notes',
                      hint: 'Service details, warranty info, notes...',
                      controller: _notesController,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              CustomButton(
                text: isEditing ? 'Update Expense' : 'Save Expense',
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
