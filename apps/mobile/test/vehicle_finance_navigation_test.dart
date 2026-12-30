import 'package:flutter_test/flutter_test.dart';
import 'package:leasora/features/vehicles/data/vehicle_listing.dart';
import 'package:leasora/features/vehicles/presentation/vehicle_list_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'Vehicle finance opens a material form with the vehicle filled in',
    (tester) async {
      const vehicle = VehicleListing(
        id: 'test-id',
        name: 'Honda Vezel',
        type: 'SUV',
        year: 2020,
        price: 14250000,
        location: 'Kandy',
        mileage: '58000 km',
      );
      await tester.pumpWidget(
        const MaterialApp(home: VehicleDetailsScreen(vehicle: vehicle)),
      );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Request finance for this vehicle'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
      await tester.tap(find.text('Request finance for this vehicle'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Request finance'), findsOneWidget);
      expect(find.text('2020 Honda Vezel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
