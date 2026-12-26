import 'finance_officer_request_details.dart';

import 'package:material_ui/material_ui.dart';

import '../data/finance_officer_request_api.dart';

class FinanceOfficerRequestsScreen extends StatefulWidget {
  const FinanceOfficerRequestsScreen({super.key});

  @override
  State<FinanceOfficerRequestsScreen> createState() =>
      _FinanceOfficerRequestsScreenState();
}

class _FinanceOfficerRequestsScreenState
    extends State<FinanceOfficerRequestsScreen> {
  final _api = const FinanceOfficerRequestApi();
  late Future<List<Map<String, dynamic>>> _requests;

  @override
  void initState() {
    super.initState();
    _requests = _api.getRequests();
  }

  Future<void> _refresh() async {
    if (!mounted) return;

    final future = _api.getRequests();
    setState(() {
      _requests = future;
    });

    try {
      await future;
    } catch (_) {
      // FutureBuilder displays the error.
    }
  }

  String _statusLabel(dynamic status) {
    return switch (status) {
      0 => 'Submitted',
      1 => 'Under review',
      2 => 'Closed',
      3 => 'Cancelled',
      _ => status?.toString() ?? 'Unknown',
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _requests,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load finance requests.'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _refresh, child: const Text('Retry')),
              ],
            ),
          );
        }

        final requests = snapshot.data ?? [];

        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Customer requests',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text('Finance requests in your assigned districts.'),
              const SizedBox(height: 16),
              if (requests.isEmpty)
                const Text('No eligible requests available yet.'),
              for (final request in requests)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(request['financeNeed']?.toString() ?? ''),
                    subtitle: Text(
                      '${request['location']}\n'
                      'Amount: LKR ${request['amountLkr']}\n'
                      'Monthly: LKR ${request['monthlyPaymentLkr']}\n'
                      'Status: ${_statusLabel(request['status'])}',
                    ),
                    onTap: () async {
                      final created = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              FinanceOfficerRequestDetails(request: request),
                        ),
                      );
                      if (created == true && mounted) await _refresh();
                    },
                    isThreeLine: true,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
