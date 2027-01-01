import 'package:material_ui/material_ui.dart';

import '../../finance_requests/presentation/finance_officer_requests_screen.dart';
import '../../../shared/presentation/placeholder_section.dart';
import '../../finance_requests/presentation/finance_request_form.dart';
import '../../applications/presentation/application_tracker_screen.dart';
import '../../finance_requests/presentation/customer_finance_offers_screen.dart';
import 'customer_home_screen.dart';
import '../../vehicles/data/vehicle_listing.dart';
import '../../vehicles/data/saved_vehicle_api.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.user,
    required this.onSignOut,
    this.loadVehicles,
    this.loadOffers,
    this.savedApi,
  });

  final Map<String, dynamic> user;
  final Future<void> Function() onSignOut;
  final SavedVehicleApi? savedApi;
  final Future<List<VehicleListing>> Function()? loadVehicles;
  final Future<List<Map<String, dynamic>>> Function()? loadOffers;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  final Set<String> _savedVehicles = {};
  final Set<String> _savingVehicles = {};
  late final SavedVehicleApi _savedApi;
  bool _savedLoaded = false;
  bool _savedLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _savedApi = widget.savedApi ?? SavedVehicleApi();
    if (!_isOfficer) _loadSavedVehicles();
  }

  Future<void> _loadSavedVehicles() async {
    setState(() => _savedLoadFailed = false);
    try {
      final ids = await _savedApi.getIds();
      if (!mounted) return;
      setState(() {
        _savedVehicles
          ..clear()
          ..addAll(ids);
        _savedLoaded = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _savedLoadFailed = true);
    }
  }

  Future<void> _toggleSavedVehicle(String id) async {
    if (!_savedLoaded || !_savingVehicles.add(id)) return;
    final wasSaved = _savedVehicles.contains(id);
    try {
      if (wasSaved) {
        await _savedApi.remove(id);
      } else {
        await _savedApi.save(id);
      }
      if (!mounted) return;
      setState(() {
        if (wasSaved) {
          _savedVehicles.remove(id);
        } else {
          _savedVehicles.add(id);
        }
      });
    } catch (_) {
      if (mounted) {
        _showNotice(
          context,
          'Could not update saved vehicles. Please try again.',
        );
      }
    } finally {
      _savingVehicles.remove(id);
    }
  }

  bool get _isOfficer {
    final roles = widget.user['roles'];
    if (roles is! List) return false;
    return roles.any(
      (role) => role.toString().toLowerCase().contains('officer'),
    );
  }

  List<_AppSection> get _sections => _isOfficer
      ? const [
          _AppSection('Home', Icons.home_outlined, Icons.home),
          _AppSection('Requests', Icons.inbox_outlined, Icons.inbox),
          _AppSection('Offers', Icons.local_offer_outlined, Icons.local_offer),
          _AppSection('Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
          _AppSection('Profile', Icons.person_outline, Icons.person),
        ]
      : const [
          _AppSection('Home', Icons.home_outlined, Icons.home),
          _AppSection(
            'Requests',
            Icons.description_outlined,
            Icons.description,
          ),
          _AppSection('Offers', Icons.local_offer_outlined, Icons.local_offer),
          _AppSection('Messages', Icons.chat_bubble_outline, Icons.chat_bubble),
          _AppSection('Profile', Icons.person_outline, Icons.person),
        ];

  @override
  Widget build(BuildContext context) {
    final section = _sections[_selectedIndex];
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.account_balance_rounded, size: 23),
            const SizedBox(width: 9),
            Text('Leasora · ${section.label}'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () =>
                _showNotice(context, 'Notifications will appear here.'),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: SafeArea(child: _sectionBody(section.label)),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: [
          for (final item in _sections)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selectedIcon),
              label: item.label,
            ),
        ],
      ),
    );
  }

  Widget _sectionBody(String label) {
    if (label == 'Home') return _home();
    if (label == 'Profile') return _profile();

    if (label == 'Requests') {
      if (_isOfficer) {
        return const FinanceOfficerRequestsScreen();
      }
      return const FinanceRequestForm();
    }

    if (label == 'Offers') {
      if (!_isOfficer) {
        return CustomerFinanceOffersScreen(
          embedded: true,
          loadOffers: widget.loadOffers,
        );
      }
      return PlaceholderSection(
        icon: Icons.local_offer_outlined,
        title: 'Your offers',
        description:
            'Prepare clear finance offers with payment and fee details.',
        actionLabel: 'Create an offer',
        onAction: () => _showNotice(context, 'Offer creation is coming next.'),
      );
    }
    return PlaceholderSection(
      icon: Icons.lock_outline_rounded,
      title: 'Private messages',
      description: 'Text and voice conversations will be protected with end-to-end encryption.',
      actionLabel: 'Open messages',
      onAction: () => _showNotice(context, 'Secure messaging is coming next.'),
    );
  }

  Widget _home() {
    if (!_isOfficer) {
      final fullName = widget.user['fullName']?.toString().trim() ?? '';
      final home = CustomerHomeScreen(
        name: fullName.isEmpty ? '' : fullName.split(RegExp(r'\s+')).first,
        loadVehicles: widget.loadVehicles,
        savedIds: _savedVehicles,
        onSavedChanged: _toggleSavedVehicle,
        savesEnabled: _savedLoaded,
      );
      if (_savedLoadFailed) {
        return Column(
          children: [
            TextButton(
              onPressed: _loadSavedVehicles,
              child: const Text('Could not load saved vehicles. Retry'),
            ),
            Expanded(child: home),
          ],
        );
      }
      return home;
    }
    final name =
        widget.user['fullName']?.toString().split(' ').first ?? 'there';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Good day, $name',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 6),
        Text(
          _isOfficer
              ? 'Your finance workspace'
              : 'Your vehicle finance, made clearer.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 24),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const CircleAvatar(child: Icon(Icons.auto_awesome_outlined)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isOfficer
                            ? 'Your next opportunity'
                            : 'Start with a finance request',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        _isOfficer
                            ? 'See requests that may match your services.'
                            : 'Share what you need and receive suitable offers.',
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, size: 16),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Your activity', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.track_changes_outlined),
            title: const Text('Applications and updates'),
            subtitle: const Text(
              'Your progress and next steps will appear here.',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ApplicationTrackerScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _profile() {
    final roles = widget.user['roles'];
    final roleLabel = roles is List ? roles.join(', ') : 'Customer';
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                child: Text(
                  (widget.user['fullName']?.toString().isNotEmpty ?? false)
                      ? widget.user['fullName'].toString()[0].toUpperCase()
                      : 'L',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.user['fullName']?.toString() ?? 'Leasora user',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(widget.user['email']?.toString() ?? ''),
              const SizedBox(height: 6),
              Chip(label: Text(roleLabel)),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_isOfficer) ...[
          const Card(
            child: ListTile(
              leading: Icon(Icons.verified_outlined),
              title: Text('Verification'),
              subtitle: Text('Officer verification details will appear here.'),
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.workspace_premium_outlined),
              title: Text('Reviews and badges'),
              subtitle: Text('Verified experience and customer feedback.'),
            ),
          ),
        ] else ...[
          const Card(
            child: ListTile(
              leading: Icon(Icons.bookmark_border_rounded),
              title: Text('Saved vehicles and offers'),
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_offer_outlined),
              title: const Text('My finance offers'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const CustomerFinanceOffersScreen(),
                  ),
                );
              },
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.folder_outlined),
              title: Text('Applications and documents'),
            ),
          ),
        ],
        const Card(
          child: ListTile(
            leading: Icon(Icons.settings_outlined),
            title: Text('Preferences and accessibility'),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
      ],
    );
  }

  void _showNotice(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _AppSection {
  const _AppSection(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
