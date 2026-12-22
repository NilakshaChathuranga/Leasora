import 'package:material_ui/material_ui.dart';

import '../../finance_requests/presentation/finance_request_form.dart';
import '../data/vehicle_api.dart';
import '../data/vehicle_listing.dart';

class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({super.key});

  @override
  State<VehicleListScreen> createState() => _VehicleListScreenState();
}

class _VehicleListScreenState extends State<VehicleListScreen> {
  final _searchController = TextEditingController();
  String _selectedType = 'All';
  String _searchQuery = '';
  final _api = VehicleApi();
  List<VehicleListing> _vehicles = [];
  bool _loading = true;
  String? _loadError;
  final Set<String> _savedVehicles = {};

  static const _types = ['All', 'SUV', 'Sedan', 'Hatchback', 'Van'];

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final vehicles = await _api.getVehicles();
      if (!mounted) return;
      setState(() {
        _vehicles = vehicles;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 42),
              const SizedBox(height: 12),
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadVehicles,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    final vehicles = _vehicles.where((vehicle) {
      final matchesType =
          _selectedType == 'All' || vehicle.type == _selectedType;
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          vehicle.name.toLowerCase().contains(query) ||
          vehicle.location.toLowerCase().contains(query);
      return matchesType && matchesSearch;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          'Find your next vehicle',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        const Text(
          'Explore vehicles and find a finance option that suits you.',
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _searchQuery = value.trim()),
          decoration: InputDecoration(
            hintText: 'Search by vehicle or location',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchQuery.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final type in _types) ...[
                ChoiceChip(
                  label: Text(type),
                  selected: _selectedType == type,
                  onSelected: (_) => setState(() => _selectedType = type),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          '${vehicles.length} vehicles',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (vehicles.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 44),
            child: Column(
              children: [
                Icon(Icons.search_off_rounded, size: 40),
                SizedBox(height: 12),
                Text('No vehicles match your search.'),
              ],
            ),
          )
        else
          for (final vehicle in vehicles)
            _VehicleCard(
              vehicle: vehicle,
              isSaved: _savedVehicles.contains(vehicle.name),
              onSave: () => setState(() {
                if (!_savedVehicles.add(vehicle.name)) {
                  _savedVehicles.remove(vehicle.name);
                }
              }),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
                ),
              ),
            ),
        const SizedBox(height: 8),
        const Text(
          'Listings are supplied by the Leasora API.',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({
    required this.vehicle,
    required this.isSaved,
    required this.onSave,
    required this.onTap,
  });

  final VehicleListing vehicle;
  final bool isSaved;
  final VoidCallback onSave;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 142,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondaryContainer,
                    ),
                    child: Icon(
                      vehicle.type == 'SUV'
                          ? Icons.directions_car_filled_rounded
                          : Icons.directions_car_rounded,
                      size: 64,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: IconButton.filledTonal(
                      tooltip: isSaved
                          ? 'Remove saved vehicle'
                          : 'Save vehicle',
                      onPressed: onSave,
                      icon: Icon(
                        isSaved ? Icons.favorite : Icons.favorite_border,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    child: Chip(label: Text(vehicle.type)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${vehicle.year}  ·  ${vehicle.mileage}  ·  ${vehicle.location}',
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'LKR ${_formatAmount(vehicle.price)}',
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VehicleDetailsScreen extends StatelessWidget {
  const VehicleDetailsScreen({super.key, required this.vehicle});

  final VehicleListing vehicle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vehicle details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 210,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.directions_car_filled_rounded,
              size: 92,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Text(vehicle.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('${vehicle.year} ${vehicle.type} · ${vehicle.location}'),
          const SizedBox(height: 14),
          Text(
            'LKR ${_formatAmount(vehicle.price)}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: const Text('Mileage'),
                  subtitle: Text(vehicle.mileage),
                ),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('Location'),
                  subtitle: Text(vehicle.location),
                ),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('Listing status'),
                  subtitle: const Text('Sample listing'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FinanceRequestForm(
                  initialNeed: '${vehicle.year} ${vehicle.name}',
                ),
              ),
            ),
            icon: const Icon(Icons.request_quote_outlined),
            label: const Text('Request finance for this vehicle'),
          ),
        ],
      ),
    );
  }
}

String _formatAmount(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write(',');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}
