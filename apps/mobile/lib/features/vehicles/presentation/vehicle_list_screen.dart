import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../finance_requests/presentation/finance_request_form.dart';
import '../data/vehicle_api.dart';
import '../data/vehicle_listing.dart';

class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({
    super.key,
    this.initialQuery = '',
    this.header,
    this.loadVehicles,
    this.savedIds,
    this.onSavedChanged,
    this.savesEnabled = true,
  });

  final bool savesEnabled;
  final String initialQuery;
  final Widget? header;
  final Future<List<VehicleListing>> Function()? loadVehicles;
  final Set<String>? savedIds;
  final void Function(String)? onSavedChanged;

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
  static const _pageSize = 30;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;
  bool _loadedOnce = false;
  String? _moreError;
  List<String> _types = [];
  final _scroll = ScrollController();
  Timer? _searchDebounce;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _searchQuery = widget.initialQuery.trim();
    _searchController.text = _searchQuery;
    _scroll.addListener(_onScroll);
    _loadVehicles();
  }

  void _onScroll() {
    if (_scroll.hasClients && _scroll.position.extentAfter < 500) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading || _moreError != null) return;
    final generation = _generation;
    setState(() => _loadingMore = true);
    try {
      final result = await _api.getPage(
        page: _page + 1,
        pageSize: _pageSize,
        query: _searchQuery,
        type: _selectedType,
      );
      if (!mounted || generation != _generation) return;
      setState(() {
        final ids = _vehicles.map((v) => v.id).toSet();
        _vehicles.addAll(result.items.where((v) => ids.add(v.id)));
        _page++;
        _hasMore = result.hasMore;
        _types = result.types;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loadingMore = false;
        _moreError = 'Could not load more vehicles.';
      });
    }
  }

  Future<void> _loadVehicles() async {
    final generation = ++_generation;
    setState(() {
      _loading = !_loadedOnce;
      _loadError = null;
      _loadingMore = false;
      _moreError = null;
      _hasMore = false;
    });
    try {
      final page = widget.loadVehicles == null
          ? await _api.getPage(
              page: 1,
              pageSize: _pageSize,
              query: _searchQuery,
              type: _selectedType,
            )
          : null;
      final vehicles = page?.items ?? await widget.loadVehicles!.call();
      if (!mounted || generation != _generation) return;
      setState(() {
        _vehicles = vehicles;
        _loadedOnce = true;
        _page = 1;
        _hasMore = page?.hasMore ?? false;
        _types = page?.types ?? vehicles.map((v) => v.type).toSet().toList();
        _loading = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loadError = 'Could not load vehicles.';
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scroll.dispose();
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
    final types = ['All', ..._types.where((type) => type != 'All')];

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.header != null) ...[
          widget.header!,
          const SizedBox(height: 20),
        ] else ...[
          Text(
            'Find your next vehicle',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          const Text(
            'Explore vehicles and find a finance option that suits you.',
          ),
          const SizedBox(height: 18),
        ],
        TextField(
          controller: _searchController,
          onChanged: (value) {
            setState(() => _searchQuery = value.trim());
            if (widget.loadVehicles != null) return;
            _generation++;
            _loadingMore = false;
            _hasMore = false;
            _searchDebounce?.cancel();
            _searchDebounce = Timer(
              const Duration(milliseconds: 350),
              _loadVehicles,
            );
          },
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
                      if (widget.loadVehicles == null) {
                        _searchDebounce?.cancel();
                        _loadVehicles();
                      }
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
              for (final type in types) ...[
                ChoiceChip(
                  label: Text(type),
                  selected: _selectedType == type,
                  onSelected: (_) {
                    setState(() => _selectedType = type);
                    if (widget.loadVehicles == null) {
                      _searchDebounce?.cancel();
                      _loadVehicles();
                    }
                  },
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
      ],
    );
    return ListView.builder(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount:
          (vehicles.isEmpty ? 2 : vehicles.length + 1) + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == 0) return header;
        if (_hasMore && index == (vehicles.isEmpty ? 2 : vehicles.length + 1)) {
          return Center(
            child: _loadingMore
                ? const CircularProgressIndicator()
                : TextButton(
                    onPressed: () {
                      setState(() => _moreError = null);
                      _loadMore();
                    },
                    child: Text(_moreError ?? 'Load more'),
                  ),
          );
        }
        if (vehicles.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 44),
            child: Column(
              children: [
                const Icon(Icons.search_off_rounded, size: 40),
                const SizedBox(height: 12),
                Text(
                  _vehicles.isEmpty
                      ? 'No vehicles available right now.'
                      : 'No vehicles match your search.',
                ),
              ],
            ),
          );
        }
        final vehicle = vehicles[index - 1];
        return VehicleCard(
          vehicle: vehicle,
          isSaved: (widget.savedIds ?? _savedVehicles).contains(vehicle.id),
          onSave: !widget.savesEnabled
              ? null
              : () {
                  if (widget.onSavedChanged != null) {
                    widget.onSavedChanged!(vehicle.id);
                  } else {
                    setState(() {
                      if (!_savedVehicles.add(vehicle.id)) {
                        _savedVehicles.remove(vehicle.id);
                      }
                    });
                  }
                },
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => VehicleDetailsScreen(vehicle: vehicle),
            ),
          ),
        );
      },
    );
  }
}

class VehicleCard extends StatelessWidget {
  const VehicleCard({
    super.key,
    required this.vehicle,
    required this.isSaved,
    required this.onSave,
    required this.onTap,
  });

  final VehicleListing vehicle;
  final bool isSaved;
  final VoidCallback? onSave;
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
                  if (onSave != null)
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
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Request finance')),
                  body: SafeArea(
                    child: FinanceRequestForm(
                      initialNeed: '${vehicle.year} ${vehicle.name}',
                    ),
                  ),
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
