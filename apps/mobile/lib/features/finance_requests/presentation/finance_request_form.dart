import 'package:material_ui/material_ui.dart';

class FinanceRequestForm extends StatefulWidget {
  const FinanceRequestForm({super.key, this.initialNeed});

  final String? initialNeed;

  @override
  State<FinanceRequestForm> createState() => _FinanceRequestFormState();
}

class _FinanceRequestFormState extends State<FinanceRequestForm> {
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
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;

              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RequestReviewScreen(
                    need: _need.text.trim(),
                    location: _location.text.trim(),
                    amount: _amount.text.trim(),
                    monthlyPayment: _monthly.text.trim(),
                  ),
                ),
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

class RequestReviewScreen extends StatelessWidget {
  const RequestReviewScreen({
    super.key,
    required this.need,
    required this.location,
    required this.amount,
    required this.monthlyPayment,
  });

  final String need;
  final String location;
  final String amount;
  final String monthlyPayment;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          _detail(context, 'Vehicle or finance need', need),
          _detail(context, 'Location', location),
          _detail(context, 'Finance amount needed', 'LKR $amount'),
          _detail(context, 'Preferred monthly payment', 'LKR $monthlyPayment'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Request submission will be connected next.'),
                ),
              );
            },
            child: const Text('Submit request'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Go back and edit'),
          ),
        ],
      ),
    );
  }

  Widget _detail(BuildContext context, String label, String value) {
    return Card(
      child: ListTile(title: Text(label), subtitle: Text(value)),
    );
  }
}
