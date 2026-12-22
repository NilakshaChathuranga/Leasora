import 'package:material_ui/material_ui.dart';

class ApplicationTrackerScreen extends StatelessWidget {
  const ApplicationTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My application')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Application status',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 12),
          const Card(
            child: ListTile(
              leading: Icon(Icons.hourglass_top_rounded),
              title: Text('Preparing your application'),
              subtitle: Text('Your progress and next step will appear here.'),
            ),
          ),
          const SizedBox(height: 20),
          Text('Progress', style: Theme.of(context).textTheme.titleLarge),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.check_circle, color: Colors.green),
                  title: Text('Request created'),
                  subtitle: Text('Your finance request has been prepared.'),
                ),
                ListTile(
                  leading: Icon(Icons.radio_button_checked),
                  title: Text('Officer review'),
                  subtitle: Text(
                    'Waiting for an officer to review the request.',
                  ),
                ),
                ListTile(
                  leading: Icon(Icons.radio_button_unchecked),
                  title: Text('Finance decision'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Document checklist',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Card(
            child: Column(
              children: [
                CheckboxListTile(
                  value: false,
                  onChanged: null,
                  title: Text('Proof of identity'),
                  subtitle: Text('Not added yet'),
                ),
                CheckboxListTile(
                  value: false,
                  onChanged: null,
                  title: Text('Proof of income'),
                  subtitle: Text('Not added yet'),
                ),
                CheckboxListTile(
                  value: false,
                  onChanged: null,
                  title: Text('Vehicle information'),
                  subtitle: Text('Not added yet'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'This is a sample tracker. Application data and document uploads will be connected later.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
