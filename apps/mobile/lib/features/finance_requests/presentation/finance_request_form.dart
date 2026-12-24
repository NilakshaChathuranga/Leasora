import 'package:material_ui/material_ui.dart';

import '../data/finance_request_api.dart';
import 'finance_request_history_screen.dart';

class FinanceRequestForm extends StatefulWidget {
  const FinanceRequestForm({super.key, this.initialNeed});

  final String? initialNeed;

  @override
  State<FinanceRequestForm> createState() => _FinanceRequestFormState();
}

class _FinanceRequestFormState extends State<FinanceRequestForm> {
  final _api = const FinanceRequestApi();
  final _formKey = GlobalKey<FormState>();
  final _need = TextEditingController();
  final _location = TextEditingController();
  final _amount = TextEditingController();
  final _monthly = TextEditingController();

  @override
  void initState() {
    super.initState();
    _need.text = widget.initialNeed ?? '';
  }

  @override
  void dispose() {
    _need.dispose();
    _location.dispose();
    _amount.dispose();
    _monthly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const FinanceRequestHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('My finance requests'),
          ),
          Text(
            'Request finance',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Share what you need so eligible, verified finance officers can respond.',
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Private request'),
              subtitle: Text('Only eligible officers can see your request.'),
            ),
          ),
          const SizedBox(height: 16),
          _field(_need, 'Vehicle or finance need'),
          _field(_location, 'City or district'),
          _field(_amount, 'Finance amount needed (LKR)', numeric: true),
          _field(_monthly, 'Preferred monthly payment (LKR)', numeric: true),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () async {
              if (!_formKey.currentState!.validate()) return;

              final submitted = await Navigator.of(context).push<bool>(
                MaterialPageRoute<bool>(
                  builder: (_) => RequestReviewScreen(
                    api: _api,
                    need: _need.text.trim(),
                    location: _location.text.trim(),
                    amount: _amount.text.trim(),
                    monthlyPayment: _monthly.text.trim(),
                  ),
                ),
              );
              if (!context.mounted || submitted != true) return;
              _need.clear();
              _location.clear();
              _amount.clear();
              _monthly.clear();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Finance request submitted.')),
              );
            },
            child: const Text('Review request'),
          ),
        ],
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool numeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: numeric ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        validator: (value) => value == null || value.trim().isEmpty
            ? 'Please enter $label'
            : null,
      ),
    );
  }
}

class RequestReviewScreen extends StatefulWidget {
  const RequestReviewScreen({
    super.key,
    required this.api,
    required this.need,
    required this.location,
    required this.amount,
    required this.monthlyPayment,
  });

  final FinanceRequestApi api;
  final String need;
  final String location;
  final String amount;
  final String monthlyPayment;

  @override
  State<RequestReviewScreen> createState() => _RequestReviewScreenState();
}

class _RequestReviewScreenState extends State<RequestReviewScreen> {
  bool _submitting = false;
  String? _error;

  Future<void> _submit() async {
    if (_submitting) return;
    final amount = double.tryParse(widget.amount);
    final monthly = double.tryParse(widget.monthlyPayment);
    if (amount == null ||
        monthly == null ||
        !amount.isFinite ||
        !monthly.isFinite ||
        amount < 0.01 ||
        monthly < 0.01 ||
        amount > 1000000000 ||
        monthly > 1000000000) {
      setState(
        () => _error = 'Enter valid amounts between 0.01 and 1,000,000,000.',
      );
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await widget.api.submit(
        financeNeed: widget.need,
        location: widget.location,
        amountLkr: amount,
        monthlyPaymentLkr: monthly,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _error = error.toString().contains('Please sign in again.')
            ? 'Please sign in again.'
            : 'Could not submit the request. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Review request')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Check your details',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text('Make sure everything looks right before continuing.'),
            const SizedBox(height: 20),
            _detail('Vehicle or finance need', widget.need),
            _detail('Location', widget.location),
            _detail('Finance amount needed', 'LKR ${widget.amount}'),
            _detail(
              'Preferred monthly payment',
              'LKR ${widget.monthlyPayment}',
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              child: Text(_submitting ? 'Submitting...' : 'Submit request'),
            ),
            TextButton(
              onPressed: _submitting ? null : () => Navigator.of(context).pop(),
              child: const Text('Go back and edit'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Card(
      child: ListTile(title: Text(label), subtitle: Text(value)),
    );
  }
}
