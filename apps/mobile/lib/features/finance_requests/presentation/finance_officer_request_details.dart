import 'package:material_ui/material_ui.dart';

import '../data/finance_offer_api.dart';

class FinanceOfficerRequestDetails extends StatefulWidget {
  const FinanceOfficerRequestDetails({super.key, required this.request});

  final Map<String, dynamic> request;

  @override
  State<FinanceOfficerRequestDetails> createState() =>
      _FinanceOfficerRequestDetailsState();
}

class _FinanceOfficerRequestDetailsState
    extends State<FinanceOfficerRequestDetails> {
  late Future<Map<String, dynamic>> _details;

  @override
  void initState() {
    super.initState();
    _details = _loadDetails(widget.request['id'].toString());
  }

  Future<Map<String, dynamic>> _loadDetails(String id) async {
    const api = FinanceOfferApi();
    final results = await Future.wait([api.getDetails(id), api.getLimits()]);
    return {...results[0], 'limits': results[1]};
  }

  final _form = GlobalKey<FormState>();
  final _rate = TextEditingController();
  final _months = TextEditingController();
  final _fee = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    _months.dispose();
    _fee.dispose();
    super.dispose();
  }

  String? _decimal(String? value, double max, int places) {
    final text = value?.trim() ?? '';
    final number = double.tryParse(text);
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text) ||
        (text.contains('.') && text.split('.').last.length > places) ||
        number == null ||
        !number.isFinite ||
        number < 0 ||
        number > max) {
      return 'Enter a number from 0 to $max.';
    }
    return null;
  }

  Future<void> _submit() async {
    if (_submitting || !_form.currentState!.validate()) return;
    final id = widget.request['id'];
    if (id is! String || id.isEmpty) {
      setState(() => _error = 'This request is unavailable.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm offer'),
        content: Text(
          'Annual rate: ${_rate.text.trim()}%\nDuration: ${_months.text.trim()} months\nUpfront fee: LKR ${_fee.text.trim()}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final offer = await const FinanceOfferApi().create(
        requestId: id,
        annualInterestRate: double.parse(_rate.text.trim()),
        durationMonths: int.parse(_months.text.trim()),
        upfrontFeeLkr: double.parse(_fee.text.trim()),
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Offer created'),
          content: Text(
            'Monthly payment: LKR ${offer['monthlyPaymentLkr']}\nFinal payment: LKR ${offer['finalPaymentLkr']}\nTotal including fee: LKR ${offer['totalPaymentLkr']}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is Exception
              ? error.toString().replaceFirst('Exception: ', '')
              : 'Could not create the offer.',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _details,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Request details')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    snapshot.error is Exception
                        ? _detailsErrorMessage(snapshot.error as Exception)
                        : 'Could not load request details. Please try again.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      final details = _loadDetails(
                        widget.request['id'].toString(),
                      );
                      setState(() {
                        _details = details;
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        return _buildForm(context, snapshot.data!);
      },
    );
  }

  String _detailsErrorMessage(Exception error) {
    const safeMessages = {
      'Exception: Please sign in again.',
      'Exception: Your account cannot view this request.',
      'Exception: This request is no longer available.',
      'Exception: Could not load request details.',
      'Exception: Could not load offer limits.',
    };
    final message = error.toString();
    return safeMessages.contains(message)
        ? message.substring('Exception: '.length)
        : 'Could not load request details. Please try again.';
  }

  Widget _buildForm(BuildContext context, Map<String, dynamic> request) {
    final offerStatus = request['offerStatus'];
    final statusLabel = switch (offerStatus) {
      0 || 'Pending' => 'Pending',
      1 || 'Accepted' => 'Accepted',
      2 || 'Rejected' => 'Rejected',
      3 || 'Superseded' => 'Superseded',
      _ => 'Unknown',
    };
    final requestStatus = request['status'];
    final isOpen =
        requestStatus == 0 ||
        requestStatus == 1 ||
        requestStatus == 'Submitted' ||
        requestStatus == 'UnderReview';
    return Scaffold(
      appBar: AppBar(title: const Text('Request details')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              request['financeNeed']?.toString() ?? '',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text('Location: ${request['location']}'),
            Text('Requested amount: LKR ${request['amountLkr']}'),
            Text(
              'Preferred monthly payment: LKR ${request['monthlyPaymentLkr']}',
            ),
            const SizedBox(height: 24),
            if (offerStatus != null)
              Text('Your offer status: $statusLabel')
            else if (!isOpen)
              const Text('This request is closed.')
            else ...[
              Text(
                'Create offer',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Text(
                'Monthly payments are calculated by the server using a fixed annual rate.',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Annual interest rate (%)',
                ),
                validator: (v) => _decimal(
                  v,
                  (request['limits']['maxAnnualInterestRate'] as num)
                      .toDouble(),
                  4,
                ),
              ),
              TextFormField(
                controller: _months,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (months)',
                ),
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  return n == null ||
                          n < 1 ||
                          n > (request['limits']['maxDurationMonths'] as num)
                      ? 'Enter a duration within the permitted limit.'
                      : null;
                },
              ),
              TextFormField(
                controller: _fee,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Upfront fee (LKR)',
                ),
                validator: (v) => _decimal(
                  v,
                  (request['limits']['maxUpfrontFeeLkr'] as num).toDouble(),
                  2,
                ),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? 'Creating…' : 'Create offer'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
