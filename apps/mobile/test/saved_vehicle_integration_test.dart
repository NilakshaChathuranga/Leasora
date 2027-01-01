import 'package:flutter_test/flutter_test.dart';
import 'package:leasora/features/shell/presentation/app_shell.dart';
import 'package:leasora/features/vehicles/data/saved_vehicle_api.dart';
import 'package:leasora/features/vehicles/data/vehicle_listing.dart';
import 'package:material_ui/material_ui.dart';

class _MemorySavedApi extends SavedVehicleApi {
  final ids = <String>{'initial'};
  bool fail = false;

  @override
  Future<Set<String>> getIds() async => {...ids};

  @override
  Future<void> save(String id) async {
    if (fail) throw Exception('Unavailable');
    ids.add(id);
  }

  @override
  Future<void> remove(String id) async {
    if (fail) throw Exception('Unavailable');
    ids.remove(id);
  }
}

void main() {
  testWidgets('Saved hearts follow the service and retain state on failure', (
    tester,
  ) async {
    final api = _MemorySavedApi();
    await tester.pumpWidget(
      MaterialApp(
        home: AppShell(
          user: const {
            'fullName': 'Customer',
            'roles': ['Customer'],
          },
          onSignOut: () async {},
          savedApi: api,
          loadVehicles: () async => const [
            VehicleListing(
              id: 'initial',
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
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove saved vehicle'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove saved vehicle'));
    await tester.pumpAndSettle();
    expect(api.ids, isEmpty);
    expect(find.byTooltip('Save vehicle'), findsOneWidget);
    api.fail = true;
    await tester.tap(find.byTooltip('Save vehicle'));
    await tester.pumpAndSettle();
    expect(api.ids, isEmpty);
    expect(find.byTooltip('Save vehicle'), findsOneWidget);
    api.fail = false;
    await tester.tap(find.byTooltip('Save vehicle'));
    await tester.pumpAndSettle();
    expect(api.ids, contains('initial'));
    expect(find.byTooltip('Remove saved vehicle'), findsOneWidget);
  });
}
