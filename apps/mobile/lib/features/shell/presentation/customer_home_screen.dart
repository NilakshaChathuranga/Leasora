import 'package:material_ui/material_ui.dart';

import '../../vehicles/data/vehicle_listing.dart';
import '../../vehicles/presentation/vehicle_list_screen.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({
    super.key,
    required this.name,
    this.loadVehicles,
    this.savedIds,
    this.onSavedChanged,
    this.savesEnabled = true,
  });

  final bool savesEnabled;
  final String name;
  final Future<List<VehicleListing>> Function()? loadVehicles;
  final Set<String>? savedIds;
  final void Function(String)? onSavedChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return VehicleListScreen(
      loadVehicles: loadVehicles,
      savesEnabled: savesEnabled,
      savedIds: savedIds,
      onSavedChanged: onSavedChanged,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name.isEmpty ? 'Welcome back' : 'Welcome back, $name',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            'Explore vehicles and find finance options.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          Text('Browse vehicles', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}
