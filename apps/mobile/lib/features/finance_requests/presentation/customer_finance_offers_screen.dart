import 'package:material_ui/material_ui.dart';

import '../data/finance_request_api.dart';

class CustomerFinanceOffersScreen extends StatefulWidget {
  const CustomerFinanceOffersScreen({
    super.key,
    this.embedded = false,
    this.loadOffers,
  });

  final bool embedded;
  final Future<List<Map<String, dynamic>>> Function()? loadOffers;

  @override
  State<CustomerFinanceOffersScreen> createState() =>
      _CustomerFinanceOffersScreenState();
}

class _CustomerFinanceOffersScreenState
    extends State<CustomerFinanceOffersScreen> {
  final _api = const FinanceRequestApi();
  late Future<List<Map<String, dynamic>>> _offers;

  @override
  void initState() {
    super.initState();
    _offers = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      widget.loadOffers?.call() ?? _api.getMyOffers();

  void _refresh() {
    final future = _load();
    setState(() {
      _offers = future;
    });
  }

  final Set<String> _busy = {};

  String _status(dynamic value) => switch (value) {
    0 || 'Pending' => 'Pending',
    1 || 'Accepted' => 'Accepted',
    2 || 'Rejected' => 'Rejected',
    3 || 'Superseded' => 'Superseded',
    _ => 'Unknown',
  };

  Future<void> _respond(Map<String, dynamic> offer, bool accept) async {
    final id = offer['id']?.toString();
    if (id == null || _busy.contains(id)) return;
    final action = accept ? 'Accept' : 'Reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action offer?'),
        content: Text(
          accept
              ? 'Accept the offer from ${offer['companyName']}? Other pending offers for this request will be closed.'
              : 'Reject the offer from ${offer['companyName']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _busy.contains(id)) return;
    setState(() => _busy.add(id));
    try {
      await _api.respondToOffer(id, accept: accept);
      if (!mounted) return;
      _refresh();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(accept ? 'Offer accepted.' : 'Offer rejected.')),
      );
    } catch (error) {
      if (!mounted) return;
      _refresh();
      const safeMessages = {
        'Exception: Please sign in again.',
        'Exception: This offer is no longer available. Refresh and try again.',
        'Exception: Could not update the offer. Please refresh before retrying.',
      };
      final message = safeMessages.contains(error.toString())
          ? error.toString().substring('Exception: '.length)
          : 'Could not update the offer. Refresh before retrying.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) setState(() => _busy.remove(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: const Text('My finance offers'),
              actions: [
                IconButton(
                  onPressed: _refresh,
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
      body: Column(
        children: [
          if (widget.embedded)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: _refresh,
                tooltip: 'Refresh offers',
                icon: const Icon(Icons.refresh),
              ),
            ),
          Expanded(child: _offerList()),
        ],
      ),
    );
  }

  Widget _offerList() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _offers,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load finance offers.'),
                TextButton(onPressed: _refresh, child: const Text('Try again')),
              ],
            ),
          );
        }

        final offers = snapshot.data ?? [];

        if (offers.isEmpty) {
          return const Center(child: Text('No finance offers yet.'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: offers.length,
          itemBuilder: (context, index) {
            final offer = offers[index];
            final status = _status(offer['status']);

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      offer['companyName']?.toString() ?? '',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${offer['financeNeed']}\n'
                      'Principal: LKR ${offer['principalLkr']}\n'
                      'Annual rate: ${offer['annualInterestRate']}%\n'
                      'Duration: ${offer['durationMonths']} months\n'
                      'Monthly: LKR ${offer['monthlyPaymentLkr']}\n'
                      'Final: LKR ${offer['finalPaymentLkr']}\n'
                      'Upfront fee: LKR ${offer['upfrontFeeLkr']}\n'
                      'Total: LKR ${offer['totalPaymentLkr']}\n'
                      'Status: $status',
                    ),
                    if (status == 'Pending')
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton(
                            onPressed: _busy.contains(offer['id']?.toString())
                                ? null
                                : () => _respond(offer, false),
                            child: const Text('Reject'),
                          ),
                          FilledButton(
                            onPressed: _busy.contains(offer['id']?.toString())
                                ? null
                                : () => _respond(offer, true),
                            child: const Text('Accept'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
