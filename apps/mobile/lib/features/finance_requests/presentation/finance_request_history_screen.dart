import 'package:material_ui/material_ui.dart';

import '../data/finance_request_api.dart';

class FinanceRequestHistoryScreen extends StatefulWidget {
  const FinanceRequestHistoryScreen({super.key});

  @override
  State<FinanceRequestHistoryScreen> createState() =>
      _FinanceRequestHistoryScreenState();
}

class _FinanceRequestHistoryScreenState
    extends State<FinanceRequestHistoryScreen> {
  final _api = const FinanceRequestApi();
  late Future<List<Map<String, dynamic>>> _requests;

  @override
  void initState() {
    super.initState();
    _requests = _api.getMine();
  }

  void _refresh() {
    setState(() {
      _requests = _api.getMine();
    });
  }

  String _status(dynamic value) {
    return switch (value) {
      0 => 'Submitted',
      1 => 'Under review',
      2 => 'Closed',
      3 => 'Cancelled',
      _ => 'Unknown',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My finance requests'),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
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
                  TextButton(
                    onPressed: _refresh,
                    child: const Text('Try again'),
                  ),
                ],
              ),
            );
          }

          final requests = snapshot.data ?? [];

          if (requests.isEmpty) {
            return const Center(child: Text('No finance requests yet.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];

              return Card(
                child: ListTile(
                  title: Text(request['financeNeed'].toString()),
                  subtitle: Text(
                    '${request['location']}\n'
                    'Amount: LKR ${request['amountLkr']}\n'
                    'Monthly: LKR ${request['monthlyPaymentLkr']}\n'
                    'Status: ${_status(request['status'])}',
                  ),
                  isThreeLine: true,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
