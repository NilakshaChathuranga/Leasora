import 'package:flutter_test/flutter_test.dart';
import 'package:leasora/features/shell/presentation/customer_home_screen.dart';
import 'package:leasora/features/vehicles/data/vehicle_listing.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Home displays the full vehicle feed and filters it', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerHomeScreen(
            name: 'Customer',
            loadVehicles: () async => [
              for (var i = 0; i < 4; i++)
                VehicleListing(
                  id: '$i',
                  name: 'Vehicle $i',
                  type: 'Sedan',
                  year: 2024,
                  price: 1000000,
                  location: 'Colombo',
                  mileage: '100 km',
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome back, Customer'), findsOneWidget);
    expect(find.text('Quick access'), findsNothing);
    expect(find.text('Vehicle 0'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Vehicle 2');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Card, 'Vehicle 2'), findsOneWidget);
    expect(find.text('Vehicle 0'), findsNothing);
    expect(find.text('Vehicle 3'), findsNothing);
  });

  testWidgets('Home handles empty and failed vehicle responses', (
    tester,
  ) async {
    var failed = true;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerHomeScreen(
            name: '',
            loadVehicles: () async {
              if (failed) throw Exception('Unavailable');
              return [];
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Could not load vehicles.'), findsOneWidget);
    failed = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No vehicles available right now.'), findsOneWidget);
  });

  testWidgets('Home can scroll to listings beyond the first screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerHomeScreen(
            name: '',
            loadVehicles: () async => [
              for (var i = 0; i < 10; i++)
                VehicleListing(
                  id: '$i',
                  name: 'Listing $i',
                  type: 'Sedan',
                  year: 2024,
                  price: 1000000,
                  location: 'Colombo',
                  mileage: '100 km',
                ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Listing 9'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Listing 9'), findsOneWidget);
  });

  testWidgets('Home saves and removes a vehicle by its ID', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerHomeScreen(
            name: '',
            loadVehicles: () async => [
              const VehicleListing(
                id: 'one',
                name: 'Car',
                type: 'SUV',
                year: 2024,
                price: 1000,
                location: 'Kandy',
                mileage: '10 km',
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save vehicle'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove saved vehicle'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove saved vehicle'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Save vehicle'), findsOneWidget);
  });
}
