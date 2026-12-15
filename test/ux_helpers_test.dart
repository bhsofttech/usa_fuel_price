import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/core/utils/formatters.dart';
import 'package:usa_gas_price/core/utils/vehicle_context_helper.dart';
import 'package:usa_gas_price/core/widgets/custom_dropdown.dart';
import 'package:usa_gas_price/core/widgets/modern_ui_components.dart';
import 'package:usa_gas_price/data/models/vehicle_model.dart';

VehicleModel _makeVehicle(String id, String name, {bool isDefault = false}) {
  return VehicleModel(
    id: id,
    name: name,
    make: 'Standard Auto',
    model: 'Sedan',
    year: 2022,
    vehicleType: 'Sedan',
    fuelType: 'Gasoline',
    licensePlate: 'ABC123',
    currentOdometer: 12000,
    ownershipType: 'Owned',
    isDefault: isDefault,
    createdAt: '2026-01-01T00:00:00Z',
    updatedAt: '2026-01-01T00:00:00Z',
  );
}

void main() {
  tearDown(Get.reset);

  testWidgets('CustomDropdown reflects programmatic value changes', (tester) async {
    String selected = 'Monthly';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                CustomDropdown<String>(
                  label: 'Frequency',
                  value: selected,
                  items: const [
                    DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                    DropdownMenuItem(value: 'Semi-Annually', child: Text('Semi-Annually')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => selected = v);
                  },
                ),
                ElevatedButton(
                  onPressed: () => setState(() => selected = 'Semi-Annually'),
                  child: const Text('Switch'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('Monthly'), findsOneWidget);
    await tester.tap(find.text('Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Semi-Annually'), findsOneWidget);
  });

  testWidgets('SmartDateField displays formatted date while syncing ISO controller', (tester) async {
    final isoCtrl = TextEditingController(text: '2026-05-15');
    addTearDown(isoCtrl.dispose);

    final quickDate = DateTime(2026, 12, 20);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Form(
            child: SmartDateField(
              label: 'Expiry Date',
              isoController: isoCtrl,
              allowClear: true,
              isRequired: true,
              quickDates: [(label: 'Preset', date: quickDate)],
            ),
          ),
        ),
      ),
    );

    expect(find.text(AppFormatters.date(DateTime(2026, 5, 15))), findsOneWidget);

    await tester.tap(find.text('Preset'));
    await tester.pumpAndSettle();
    expect(isoCtrl.text, '2026-12-20');
    expect(find.text(AppFormatters.date(quickDate)), findsOneWidget);

    await tester.tap(find.byIcon(Icons.clear_rounded));
    await tester.pumpAndSettle();
    expect(isoCtrl.text, '');
  });

  testWidgets('QuickSuggestionChips triggers callback when tapped', (tester) async {
    var tapped = '';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuickSuggestionChips(
            caption: 'Providers',
            options: [
              QuickChipOption(
                label: 'National Auto',
                selected: false,
                onTap: () => tapped = 'National Auto',
              ),
              QuickChipOption(
                label: 'Auto Club',
                selected: true,
                onTap: () => tapped = 'Auto Club',
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Providers'), findsOneWidget);
    await tester.tap(find.text('National Auto'));
    expect(tapped, 'National Auto');
  });

  test('resolveDefaultVehicleId prioritizes explicit, filter, and default vehicles', () {
    final v1 = _makeVehicle('v1', 'Car 1');
    final v2 = _makeVehicle('v2', 'Car 2', isDefault: true);
    final v3 = _makeVehicle('v3', 'Car 3');
    final list = [v1, v2, v3];

    expect(resolveDefaultVehicleId(list, explicitVehicleId: 'v3'), 'v3');
    expect(resolveDefaultVehicleId(list, controllerFilterVehicleId: 'v1'), 'v1');
    expect(resolveDefaultVehicleId(list, controllerFilterVehicleId: 'all'), 'v2');
    expect(resolveDefaultVehicleId([v1, v3]), 'v1');
    expect(resolveDefaultVehicleId([]), isNull);
    expect(extractRouteVehicleId({'vehicleId': 'v2'}), 'v2');
    expect(extractRouteVehicleId({'vehicleId': 'all'}), isNull);
  });
}
