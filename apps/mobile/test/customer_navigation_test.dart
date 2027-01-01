import 'package:leasora/features/vehicles/data/saved_vehicle_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:leasora/features/shell/presentation/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Customer navigation includes Offers and Messages', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          user: {
            'fullName': 'Customer',
            'roles': ['Customer'],
          },
          onSignOut: () async {},
          savedApi: _FakeSavedVehicleApi(),
          loadVehicles: () async => [],
          loadOffers: () async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Vehicles'), findsNothing);
    expect(find.text('Messages'), findsOneWidget);
    await tester.tap(find.text('Offers'));
    await tester.pumpAndSettle();
    expect(find.text('Leasora · Offers'), findsOneWidget);
    expect(find.text('My finance offers'), findsNothing);
    expect(find.text('No finance offers yet.'), findsOneWidget);
    await tester.tap(find.text('Messages'));
    await tester.pumpAndSettle();
    expect(find.text('Private messages'), findsOneWidget);
  });
}

class _FakeSavedVehicleApi extends SavedVehicleApi {
  @override
  Future<Set<String>> getIds() async => {};
}
