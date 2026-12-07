import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tripcost/main.dart';
import 'package:tripcost/core/units.dart';
import 'package:tripcost/models/settings.dart';
import 'package:tripcost/models/vehicle.dart';
import 'package:tripcost/screens/vehicle_form_screen.dart';
import 'package:tripcost/state/app_state.dart';

void main() {
  testWidgets('onboarding → add fuel vehicle → trip estimate', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await state.updateSettings(const AppSettings()); // km, km/L, litres
    await tester.pumpWidget(TripTallyApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Fuel vehicle'));
    await tester.pumpAndSettle();
    expect(find.text('Add vehicle'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Test car');
    Future<void> fill(String label, String value) async {
      final f = find.widgetWithText(TextFormField, label);
      await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
      await tester.enterText(f, value);
    }

    await fill('Mileage (fuel economy)', '15');
    await fill('Fuel price', '2');
    await tester.tap(find.text('Save vehicle'));
    await tester.pumpAndSettle();

    expect(state.vehicles.single.name, 'Test car');
    expect(find.text('Trip cost'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Distance (one way)'), '150');
    await tester.pumpAndSettle();
    expect(find.text('Estimated trip cost'), findsOneWidget);
    // Prices are in the device-region currency; just check the amount.
    expect(find.textContaining('20.00'), findsWidgets);

    // Visit every tab to make sure they render.
    for (final tab in ['Compare', 'Budget', 'Garage']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    expect(find.text('Test car'), findsWidgets);
  });

  testWidgets('units can be changed from the input field', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final state = await AppState.load();
    await state.updateSettings(const AppSettings());
    await state.upsertVehicle(const Vehicle(
      id: 'v', name: 'Car', energy: EnergyType.fuel, body: VehicleBody.car, kmPerL: 15, pricePerL: 2));
    await state.completeOnboarding();
    await tester.pumpWidget(TripTallyApp(state: state));
    await tester.pumpAndSettle();

    // Distance: km -> miles, typed value stays.
    await tester.enterText(find.widgetWithText(TextFormField, 'Distance (one way)'), '100');
    await tester.tap(find.byTooltip('Change unit').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Miles').last);
    await tester.pumpAndSettle();
    expect(state.settings.distanceUnit, DistanceUnit.mi);
    expect(find.text('100'), findsOneWidget);

    // Fuel volume: litres -> US gallons, price field converts from stored price.
    await tester.tap(find.byTooltip('Change unit').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('US gallons').last);
    await tester.pumpAndSettle();
    expect(state.settings.volumeUnit, VolumeUnit.usGallon);
    expect(find.text('7.57'), findsOneWidget); // 2 per L = 7.57 per US gal

    // Edit vehicle: switching mileage unit converts the pre-filled value.
    await tester.tap(find.text('Garage').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Car').first);
    await tester.pumpAndSettle();
    expect(find.text('15'), findsOneWidget);
    final formUnit = find.descendant(of: find.byType(VehicleFormScreen), matching: find.byTooltip('Change unit')).first;
    final formList = find.descendant(of: find.byType(VehicleFormScreen), matching: find.byType(Scrollable)).first;
    await tester.ensureVisible(formUnit);
    await tester.drag(formList, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(formUnit);
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Litres per 100 km').last);
    await tester.pumpAndSettle();
    expect(state.settings.fuelEconomyUnit, FuelEconomyUnit.lPer100km);
    expect(find.text('6.67'), findsOneWidget); // 15 km/L = 6.67 L/100 km
  });
}
