// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:usa_gas_price/controller/gas_controller.dart';
import 'package:usa_gas_price/pages/desial_price.dart';
import 'package:usa_gas_price/pages/diesel_ev_tab_screen.dart';
import 'package:usa_gas_price/pages/ev_price.dart';
import 'package:usa_gas_price/theme/design_tokens.dart';

void main() {
  testWidgets('App theme smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: Text('Test'),
        ),
      ),
    );

    expect(find.text('Test'), findsOneWidget);
  });

  test('Map selection tokens are defined with high contrast', () {
    expect(AppColors.mapSelected, const Color(0xFF2563EB));
    expect(AppColors.mapSelectedBorder, const Color(0xFF0F172A));
    expect(AppColors.mapSelected, isNot(equals(AppColors.gold)));
    expect(AppColors.mapSelected, isNot(equals(AppColors.sage)));
    expect(AppColors.mapSelected, isNot(equals(AppColors.brick)));
  });

  test('GasController supports both gasInfo and evInfo lists concurrently', () {
    final controller = GasController();
    expect(controller.gasInfo, isEmpty);
    expect(controller.evInfo, isEmpty);
    expect(controller.showGasLoading.value, false);
    expect(controller.showEvLoading.value, false);
  });

  testWidgets('DieselEvTabScreen renders TabBar with Diesel and EV Charging tabs', (WidgetTester tester) async {
    Get.put(GasController());
    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const DieselEvTabScreen(),
      ),
    );

    expect(find.text('USA Diesel & EV Prices'), findsOneWidget);
    expect(find.text('Diesel'), findsWidgets);
    expect(find.text('EV Charging'), findsOneWidget);
    expect(find.byType(TabBar), findsOneWidget);
    expect(find.byType(TabBarView), findsOneWidget);

    final tabBarView = tester.widget<TabBarView>(find.byType(TabBarView));
    expect(tabBarView.physics, isA<NeverScrollableScrollPhysics>());
  });

  testWidgets('DesialPrice renders with AppBar when showAppBar is true', (WidgetTester tester) async {
    Get.put(GasController());
    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const DesialPrice(showAppBar: true),
      ),
    );

    expect(find.text('USA State Diesel Prices'), findsOneWidget);
  });

  testWidgets('EvPrice renders with AppBar when showAppBar is true', (WidgetTester tester) async {
    Get.put(GasController());
    await tester.pumpWidget(
      GetMaterialApp(
        theme: buildAppTheme(),
        home: const EvPrice(showAppBar: true),
      ),
    );

    expect(find.text('USA EV Charging Prices'), findsOneWidget);
  });
}

