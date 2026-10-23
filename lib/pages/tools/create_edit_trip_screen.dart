import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:usa_gas_price/controller/trip_controller.dart';
import 'package:usa_gas_price/model/trip_model.dart';
import 'package:usa_gas_price/pages/tools/city_search_dialog.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

class CreateEditTripScreen extends StatefulWidget {
  final TripModel? existingTrip;

  const CreateEditTripScreen({super.key, this.existingTrip});

  @override
  State<CreateEditTripScreen> createState() => _CreateEditTripScreenState();
}

class _CreateEditTripScreenState extends State<CreateEditTripScreen> {
  final TripController _tripController = Get.isRegistered<TripController>()
      ? Get.find<TripController>()
      : Get.put(TripController());

  // Locations
  CityLocation? _fromCity;
  CityLocation? _toCity;

  // Calculated Road Distance in Miles
  double? _calculatedDistanceMiles;

  // Fuel Type
  VehicleFuelType _selectedFuelType = VehicleFuelType.gasoline;

  // Form Controllers
  final TextEditingController _efficiencyController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _tollsController = TextEditingController();
  final TextEditingController _tripTitleController = TextEditingController();
  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _actualExpenseController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  bool _isRoundTrip = false;
  int _passengerCount = 1;

  // Validation States
  String? _efficiencyError;
  String? _priceError;
  String? _tollsError;
  String? _actualExpenseError;
  String? _durationError;

  bool get _isEditing => widget.existingTrip != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadExistingTrip(widget.existingTrip!);
    }
    // When creating a new trip, all input fields start completely blank.
    // The user enters all data manually.
  }

  @override
  void dispose() {
    _efficiencyController.dispose();
    _priceController.dispose();
    _tollsController.dispose();
    _tripTitleController.dispose();
    _vehicleController.dispose();
    _actualExpenseController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _loadExistingTrip(TripModel trip) {
    _fromCity = trip.fromCity;
    _toCity = trip.toCity;
    _calculatedDistanceMiles = trip.distanceMiles;
    _selectedFuelType = trip.fuelType;
    _efficiencyController.text = trip.fuelEfficiency.toString();
    _priceController.text = trip.fuelPrice.toStringAsFixed(2);
    _tripTitleController.text = trip.title;
    if (trip.tolls > 0) {
      _tollsController.text = trip.tolls.toStringAsFixed(2);
    }
    _isRoundTrip = trip.isRoundTrip;
    _passengerCount = trip.passengerCount;
    if (trip.vehicleName != null && trip.vehicleName!.isNotEmpty) {
      _vehicleController.text = trip.vehicleName!;
    }
    if (trip.actualExpense != null && trip.actualExpense! > 0) {
      _actualExpenseController.text = trip.actualExpense!.toStringAsFixed(2);
    }
    if (trip.tripDurationMinutes != null && trip.tripDurationMinutes! > 0) {
      _durationController.text = trip.tripDurationMinutes.toString();
    }
  }

  void _onFuelTypeChanged(VehicleFuelType newType) {
    if (_selectedFuelType == newType) return;
    setState(() {
      _selectedFuelType = newType;
      _efficiencyError = null;
      _priceError = null;
    });
    // Never auto-fill preferences; user fills and controls all data manually.
  }

  // Swap From & To cities
  void _swapCities() {
    if (_fromCity == null && _toCity == null) return;
    setState(() {
      final temp = _fromCity;
      _fromCity = _toCity;
      _toCity = temp;
    });
    HapticFeedback.lightImpact();
    _recalculateRouteDistance();
  }

  // Automatic driving distance calculation
  Future<void> _recalculateRouteDistance() async {
    if (_fromCity == null || _toCity == null) {
      setState(() {
        _calculatedDistanceMiles = null;
      });
      return;
    }

    if (_fromCity == _toCity ||
        (_fromCity!.name.toLowerCase() == _toCity!.name.toLowerCase() &&
            _fromCity!.state.toLowerCase() == _toCity!.state.toLowerCase())) {
      setState(() {
        _calculatedDistanceMiles = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Starting city and destination cannot be identical.'),
          backgroundColor: AppColors.brick,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final distance = await _tripController.calculateDistance(
      from: _fromCity!,
      to: _toCity!,
    );

    if (mounted) {
      setState(() {
        _calculatedDistanceMiles = distance;
      });
      // Suggest title if title is empty
      if (_tripTitleController.text.trim().isEmpty &&
          _fromCity != null &&
          _toCity != null) {
        _tripTitleController.text =
            '${_fromCity!.name} to ${_toCity!.name}';
      }
    }
  }

  // Open City Picker
  Future<void> _pickCity({required bool isFrom}) async {
    final title = isFrom ? 'Select Starting City' : 'Select Destination City';
    final disabledCity = isFrom ? _toCity : _fromCity;

    final selected = await CitySearchDialog.show(
      context: context,
      title: title,
      disabledCity: disabledCity,
    );

    if (selected != null && mounted) {
      setState(() {
        if (isFrom) {
          _fromCity = selected;
        } else {
          _toCity = selected;
        }
      });
      _recalculateRouteDistance();
    }
  }

  // Dynamic calculations for preview
  double? get _parsedEfficiency => double.tryParse(_efficiencyController.text);
  double? get _parsedPrice => double.tryParse(_priceController.text);
  double get _parsedTolls => double.tryParse(_tollsController.text) ?? 0.0;

  bool get _hasSufficientDataForEstimate {
    return _calculatedDistanceMiles != null &&
        _calculatedDistanceMiles! > 0 &&
        _parsedEfficiency != null &&
        _parsedEfficiency! > 0 &&
        _parsedPrice != null &&
        _parsedPrice! > 0;
  }

  double get _effectiveDistance =>
      (_calculatedDistanceMiles ?? 0.0) * (_isRoundTrip ? 2 : 1);

  double get _energyNeeded {
    if (!_hasSufficientDataForEstimate) return 0.0;
    if (_selectedFuelType == VehicleFuelType.ev) {
      return (_effectiveDistance / 100.0) * _parsedEfficiency!;
    } else {
      return _effectiveDistance / _parsedEfficiency!;
    }
  }

  double get _estimatedFuelCost => _energyNeeded * (_parsedPrice ?? 0.0);
  double get _effectiveTolls => _parsedTolls * (_isRoundTrip ? 2 : 1);
  double get _totalTripCost => _estimatedFuelCost + _effectiveTolls;
  double get _costPerPerson =>
      _totalTripCost / (_passengerCount > 0 ? _passengerCount : 1);
  double get _costPerMile =>
      _effectiveDistance > 0 ? _totalTripCost / _effectiveDistance : 0.0;

  // Validation & Save
  void _saveTrip() async {
    bool hasError = false;

    if (_fromCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a starting city.'),
          backgroundColor: AppColors.brick,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_toCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a destination city.'),
          backgroundColor: AppColors.brick,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_calculatedDistanceMiles == null || _calculatedDistanceMiles! <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both cities to calculate distance.'),
          backgroundColor: AppColors.brick,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      final effText = _efficiencyController.text.trim();
      if (effText.isEmpty) {
        _efficiencyError = 'Please enter fuel economy for your vehicle.';
        hasError = true;
      } else {
        final eff = double.tryParse(effText);
        if (eff == null || eff <= 0) {
          _efficiencyError = 'Please enter a valid positive value.';
          hasError = true;
        } else {
          _efficiencyError = null;
        }
      }

      final priceText = _priceController.text.trim();
      if (priceText.isEmpty) {
        _priceError = 'Please enter fuel price.';
        hasError = true;
      } else {
        final price = double.tryParse(priceText);
        if (price == null || price <= 0) {
          _priceError = 'Please enter a valid positive price value.';
          hasError = true;
        } else {
          _priceError = null;
        }
      }

      final tollsText = _tollsController.text.trim();
      if (tollsText.isNotEmpty) {
        final tolls = double.tryParse(tollsText);
        if (tolls == null || tolls < 0) {
          _tollsError = 'Tolls must be >= \$0.';
          hasError = true;
        } else {
          _tollsError = null;
        }
      } else {
        _tollsError = null;
      }

      final actualText = _actualExpenseController.text.trim();
      if (actualText.isNotEmpty) {
        final actual = double.tryParse(actualText);
        if (actual == null || actual < 0) {
          _actualExpenseError = 'Receipt must be >= \$0.';
          hasError = true;
        } else {
          _actualExpenseError = null;
        }
      } else {
        _actualExpenseError = null;
      }

      final durText = _durationController.text.trim();
      if (durText.isNotEmpty) {
        final dur = int.tryParse(durText);
        if (dur == null || dur <= 0) {
          _durationError = 'Duration must be > 0 min.';
          hasError = true;
        } else {
          _durationError = null;
        }
      } else {
        _durationError = null;
      }
    });

    if (hasError) return;

    final title = _tripTitleController.text.trim().isNotEmpty
        ? _tripTitleController.text.trim()
        : '${_fromCity!.name} to ${_toCity!.name}';

    final vehicleName = _vehicleController.text.trim().isNotEmpty
        ? _vehicleController.text.trim()
        : null;
    final actualExpense = double.tryParse(_actualExpenseController.text.trim());
    final durationMinutes = int.tryParse(_durationController.text.trim());

    final tripToSave = TripModel(
      id: _isEditing
          ? widget.existingTrip!.id
          : DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      fromCity: _fromCity!,
      toCity: _toCity!,
      distanceMiles: _calculatedDistanceMiles!,
      fuelType: _selectedFuelType,
      fuelPrice: _parsedPrice!,
      fuelEfficiency: _parsedEfficiency!,
      isRoundTrip: _isRoundTrip,
      tolls: _parsedTolls,
      passengerCount: _passengerCount,
      vehicleName: vehicleName,
      actualExpense: (actualExpense != null && actualExpense > 0) ? actualExpense : null,
      tripDurationMinutes: (durationMinutes != null && durationMinutes > 0) ? durationMinutes : null,
      createdAt: _isEditing ? widget.existingTrip!.createdAt : DateTime.now(),
      updatedAt: DateTime.now(),
    );

    bool success;
    if (_isEditing) {
      success = await _tripController.updateTrip(tripToSave);
    } else {
      success = await _tripController.saveTrip(tripToSave);
    }

    if (success && mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Text(_isEditing ? 'Trip updated successfully!' : 'Trip saved successfully!'),
            ],
          ),
          backgroundColor: AppColors.sage,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.simpleCurrency(decimalDigits: 2);

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Trip' : 'Create Route Trip',
          style: AppTextStyles.display(
            color: Colors.white,
            fontSize: 18.0,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Trip Title (Optional custom name)
              _buildTripTitleField(),
              const SizedBox(height: 14),

              // City Selection Card (From & To)
              _buildCitySelectionCard(),
              const SizedBox(height: 14),

              // Route Distance Status / Calculation Card
              _buildRouteDistanceCard(),
              const SizedBox(height: 16),

              // Fuel Type Selector
              _buildFuelTypeSelectorCard(),
              const SizedBox(height: 16),

              // Efficiency and Price Inputs
              _buildEfficiencyAndPriceCard(),
              const SizedBox(height: 16),

              // Optional Trip Modifiers (Round trip, tolls, passenger split)
              _buildTripModifiersCard(),
              const SizedBox(height: 16),

              // Optional Vehicle & Actual Expenses (for advanced analytics)
              _buildVehicleAndActualExpenseCard(),
              const SizedBox(height: 18),

              // Estimated Expenses Summary Card
              _buildExpenseEstimateCard(currency),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveTrip,
                  icon: const Icon(Icons.save_rounded, color: Colors.white),
                  label: Text(
                    _isEditing ? 'Update Trip' : 'Save Trip to My Records',
                    style: AppTextStyles.body(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.card),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Components ---

  Widget _buildTripTitleField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: TextField(
        controller: _tripTitleController,
        keyboardType: TextInputType.text,
        textCapitalization: TextCapitalization.words,
        style: AppTextStyles.body(fontWeight: FontWeight.w600, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Trip Name (e.g. Summer Road Trip, Austin Commute)',
          hintStyle: AppTextStyles.hint(fontSize: 13),
          border: InputBorder.none,
          icon: const Icon(Icons.edit_note_rounded, color: AppColors.brick),
        ),
      ),
    );
  }

  Widget _buildCitySelectionCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ROUTE SELECTION',
                style: AppTextStyles.eyebrow(
                  color: AppColors.brick,
                  letterSpacing: 0.8,
                  fontSize: 11.5,
                ),
              ),
              IconButton(
                tooltip: 'Swap From & To',
                icon: const Icon(Icons.swap_vert_rounded,
                    color: AppColors.brick, size: 22),
                onPressed: _swapCities,
              ),
            ],
          ),
          const SizedBox(height: 6),

          // From City
          _buildCityTile(
            label: 'FROM (Starting City)',
            city: _fromCity,
            icon: Icons.trip_origin_rounded,
            iconColor: AppColors.sage,
            onTap: () => _pickCity(isFrom: true),
          ),
          const SizedBox(height: 10),

          // To City
          _buildCityTile(
            label: 'TO (Destination City)',
            city: _toCity,
            icon: Icons.location_on_rounded,
            iconColor: AppColors.brick,
            onTap: () => _pickCity(isFrom: false),
          ),
        ],
      ),
    );
  }

  Widget _buildCityTile({
    required String label,
    required CityLocation? city,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: city != null ? AppColors.line : AppColors.line.withValues(alpha: 0.6),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: iconColor),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.eyebrow(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    city != null
                        ? (city.state.isNotEmpty
                            ? '${city.name}, ${city.state}'
                            : city.name)
                        : 'Tap to select city...',
                    style: AppTextStyles.body(
                      fontSize: 14.5,
                      fontWeight:
                          city != null ? FontWeight.w700 : FontWeight.w400,
                      color: city != null ? AppColors.ink : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildRouteDistanceCard() {
    return Obx(() {
      if (_tripController.isCalculatingDistance.value) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.line),
          ),
          child: const Row(
            children: [
              SpinKitFadingCircle(color: AppColors.brick, size: 24.0),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Calculating approximate straight-line distance...',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      if (_tripController.routeCalculationError.isNotEmpty) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.incorrectBg,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.brick.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.error_outline_rounded,
                  color: AppColors.brick, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _tripController.routeCalculationError.value,
                  style: const TextStyle(
                    color: AppColors.brick,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton(
                onPressed: _recalculateRouteDistance,
                child: const Text('Retry',
                    style: TextStyle(
                        color: AppColors.brick, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      }

      if (_calculatedDistanceMiles != null) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(AppRadius.card),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.straighten_rounded,
                      color: AppColors.goldTint, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'APPROX. STRAIGHT-LINE DISTANCE',
                          style: AppTextStyles.eyebrow(
                            color: AppColors.goldTint,
                            fontSize: 10.5,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          '${_calculatedDistanceMiles!.toStringAsFixed(1)} miles (one-way)',
                          style: AppTextStyles.displayTabular(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.offline_bolt_rounded,
                            size: 13, color: AppColors.goldTint),
                        SizedBox(width: 4),
                        Text(
                          'Offline',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline_rounded,
                        size: 13, color: Colors.white70),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Calculated locally using Haversine formula based on city coordinates. Note: Actual road driving distance may be 10–20% longer depending on highway routes.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 10.5,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded,
                size: 18, color: AppColors.textMuted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Select both starting and destination cities to compute route distance.',
                style: AppTextStyles.caption(fontSize: 12),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFuelTypeSelectorCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'SELECT VEHICLE FUEL TYPE',
            style: AppTextStyles.eyebrow(
              color: AppColors.brick,
              fontSize: 11.5,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: VehicleFuelType.values.map((type) {
              final isSelected = _selectedFuelType == type;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () => _onFuelTypeChanged(type),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.ink : AppColors.cream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? AppColors.ink : AppColors.line,
                          width: isSelected ? 1.5 : 1.0,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Column(
                        children: [
                          Icon(
                            type == VehicleFuelType.ev
                                ? Icons.electric_bolt_rounded
                                : type == VehicleFuelType.diesel
                                    ? Icons.oil_barrel_rounded
                                    : type == VehicleFuelType.gas
                                        ? Icons.whatshot_rounded
                                        : Icons.local_gas_station_rounded,
                            size: 18,
                            color: isSelected
                                ? AppColors.goldTint
                                : AppColors.ink,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            type.shortName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: isSelected ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEfficiencyAndPriceCard() {
    final isEv = _selectedFuelType == VehicleFuelType.ev;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isEv
                ? 'EV EFFICIENCY & CHARGING COST'
                : 'VEHICLE EFFICIENCY & FUEL PRICE',
            style: AppTextStyles.eyebrow(
              color: AppColors.brick,
              fontSize: 11.5,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vehicle Efficiency
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          isEv ? 'Energy Consumption' : 'Fuel Economy',
                          style: AppTextStyles.eyebrow(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _efficiencyController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      style: AppTextStyles.tabularPrice(
                          fontSize: 16, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: isEv ? 'e.g. 30.0' : 'e.g. 28.0',
                        hintStyle: AppTextStyles.hint(fontSize: 13),
                        suffixText: _selectedFuelType.efficiencyUnit,
                        suffixStyle: const TextStyle(fontSize: 12),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                        errorText: _efficiencyError,
                        errorMaxLines: 2,
                      ),
                      onChanged: (_) => setState(() => _efficiencyError = null),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Fuel Price
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text(
                          isEv ? 'Charging Rate' : 'Fuel Price',
                          style: AppTextStyles.eyebrow(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    TextField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      style: AppTextStyles.tabularPrice(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.brick,
                      ),
                      decoration: InputDecoration(
                        prefixText: '\$ ',
                        hintText: '0.00',
                        hintStyle: AppTextStyles.hint(fontSize: 13),
                        suffixText: _selectedFuelType.priceUnit.replaceAll('\$ / ', '/'),
                        suffixStyle: const TextStyle(fontSize: 12),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.line),
                        ),
                        errorText: _priceError,
                        errorMaxLines: 2,
                      ),
                      onChanged: (_) => setState(() => _priceError = null),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTripModifiersCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Round Trip Switch
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Round Trip',
                      style: AppTextStyles.body(fontWeight: FontWeight.w600)),
                  Text('Doubles distance & toll calculations',
                      style: AppTextStyles.caption(fontSize: 11)),
                ],
              ),
              Switch(
                value: _isRoundTrip,
                activeTrackColor: AppColors.brick,
                thumbColor: const WidgetStatePropertyAll(Colors.white),
                onChanged: (val) {
                  setState(() => _isRoundTrip = val);
                },
              ),
            ],
          ),
          const Divider(height: 20),

          // Highway Tolls (Optional)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text('Highway Tolls (Optional)',
                            style: AppTextStyles.eyebrow(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: TextField(
                        controller: _tollsController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                        ],
                        style: AppTextStyles.tabularPrice(
                            fontSize: 15, fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          prefixText: '\$ ',
                          hintText: '0.00',
                          hintStyle: AppTextStyles.hint(fontSize: 13),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                          errorText: _tollsError,
                          errorMaxLines: 2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                        onChanged: (_) => setState(() {
                          if (_tollsError != null) _tollsError = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Passengers Split
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text('Travelers Sharing Gas',
                            style: AppTextStyles.eyebrow(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    SizedBox(
                      height: 44,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline_rounded,
                                  size: 20),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: _passengerCount > 1
                                  ? () => setState(() => _passengerCount--)
                                  : null,
                            ),
                            Text(
                              '$_passengerCount ${_passengerCount == 1 ? "person" : "people"}',
                              style: AppTextStyles.body(
                                  fontWeight: FontWeight.w700, fontSize: 13),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline_rounded,
                                  size: 20),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                              onPressed: _passengerCount < 10
                                  ? () => setState(() => _passengerCount++)
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleAndActualExpenseCard() {
    final vehiclePresets = ['Sedan', 'SUV', 'Truck', 'Electric Vehicle', 'Hybrid'];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune_rounded, size: 16, color: AppColors.brick),
              const SizedBox(width: 6),
              Text(
                'Vehicle & Actual Expense (Optional)',
                style: AppTextStyles.body(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Vehicle Name / Profile
          Text('Vehicle Model / Profile', style: AppTextStyles.eyebrow(fontSize: 11)),
          const SizedBox(height: 4),
          TextField(
            controller: _vehicleController,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'e.g. Family Sedan, Daily SUV, Work Truck, Electric Vehicle',
              hintStyle: AppTextStyles.hint(fontSize: 12.5),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.line),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Quick presets chips
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: vehiclePresets.map((preset) {
              return ActionChip(
                label: Text(preset, style: const TextStyle(fontSize: 11)),
                padding: EdgeInsets.zero,
                backgroundColor: AppColors.cream,
                onPressed: () {
                  setState(() {
                    _vehicleController.text = preset;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 14),

          // Actual Logged Expense & Duration (Aligned)
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text('Actual Fuel Receipt (\$)', style: AppTextStyles.eyebrow(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: TextField(
                        controller: _actualExpenseController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                        ],
                        style: AppTextStyles.tabularPrice(fontSize: 14, fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          prefixText: '\$ ',
                          hintText: 'Pump / Charger total',
                          hintStyle: AppTextStyles.hint(fontSize: 12),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          errorText: _actualExpenseError,
                          errorMaxLines: 2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                        onChanged: (_) {
                          if (_actualExpenseError != null) {
                            setState(() => _actualExpenseError = null);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 26,
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        child: Text('Duration (Minutes)', style: AppTextStyles.eyebrow(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: TextField(
                        controller: _durationController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: AppTextStyles.tabularPrice(fontSize: 14, fontWeight: FontWeight.w700),
                        decoration: InputDecoration(
                          hintText: 'e.g. 120 (2 hrs)',
                          hintStyle: AppTextStyles.hint(fontSize: 12),
                          suffixText: 'min',
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          errorText: _durationError,
                          errorMaxLines: 2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                        onChanged: (_) {
                          if (_durationError != null) {
                            setState(() => _durationError = null);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseEstimateCard(NumberFormat currency) {
    if (!_hasSufficientDataForEstimate) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const Icon(Icons.calculate_outlined,
                color: AppColors.textMuted, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Complete the city selection, efficiency, and fuel price fields above to preview your trip expense estimate.',
                style: AppTextStyles.caption(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.ink, AppColors.inkSoft],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppRadius.cardLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ESTIMATED TRIP EXPENSE',
                style: AppTextStyles.eyebrow(
                  color: AppColors.goldTint,
                  fontSize: 11,
                  letterSpacing: 0.8,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.brick,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _isRoundTrip ? 'ROUND TRIP' : 'ONE-WAY',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Total Price
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                currency.format(_totalTripCost),
                style: AppTextStyles.displayTabular(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (_passengerCount > 1) ...[
                const SizedBox(width: 8),
                Text(
                  '(${currency.format(_costPerPerson)} / person)',
                  style: AppTextStyles.body(
                    fontSize: 13,
                    color: AppColors.goldTint,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),

          // Metrics Grid
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildEstimateMetric(
                  'Approx. Distance',
                  '${_effectiveDistance.toStringAsFixed(1)} mi',
                ),
                _buildEstimateDivider(),
                _buildEstimateMetric(
                  _selectedFuelType == VehicleFuelType.ev
                      ? 'Energy Needed'
                      : 'Fuel Needed',
                  '${_energyNeeded.toStringAsFixed(1)} ${_selectedFuelType.consumptionUnitName}',
                ),
                _buildEstimateDivider(),
                _buildEstimateMetric(
                  'Cost / Mile',
                  '${currency.format(_costPerMile)}/mi',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEstimateMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.tabularPrice(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption(
            color: AppColors.textOnInkMuted,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildEstimateDivider() {
    return Container(
      height: 26,
      width: 1,
      color: Colors.white.withValues(alpha: 0.15),
    );
  }
}
