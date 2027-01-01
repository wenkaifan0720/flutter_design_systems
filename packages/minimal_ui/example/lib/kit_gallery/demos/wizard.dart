/// A form in steps, in a card.
library;

import 'package:minimal_ui/minimal_ui.dart';

/// A new project: its name, its client, which can be skipped, and a look over
/// both.
class KitWizardDemo extends StatefulWidget {
  /// The form.
  const KitWizardDemo({super.key});

  @override
  State<KitWizardDemo> createState() => _KitWizardDemoState();
}

class _KitWizardDemoState extends State<KitWizardDemo> {
  final _name = TextEditingController();
  final _client = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _client.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MinimalCard(
    child: MinimalWizard(
      steps: [
        MinimalWizardStep(
          id: 'name',
          title: 'Project',
          child: MinimalTextFormField(
            controller: _name,
            labelText: 'Name',
            validator: (text) =>
                text!.trim().isEmpty ? 'Give the project a name.' : null,
          ),
        ),
        MinimalWizardStep(
          id: 'client',
          title: 'Client',
          isOptional: true,
          onSkip: _client.clear,
          child: MinimalTextFormField(
            controller: _client,
            labelText: 'Client',
            validator: (text) =>
                text!.trim().isEmpty ? 'Name the client, or skip this.' : null,
          ),
        ),
        MinimalWizardStep(
          id: 'review',
          title: 'Review',
          child: ListenableBuilder(
            listenable: Listenable.merge([_name, _client]),
            builder: (context, _) => Text(
              _client.text.isEmpty
                  ? _name.text
                  : '${_name.text}, for ${_client.text}',
            ),
          ),
        ),
      ],
      finishLabel: const Text('Create project'),
      onFinished: () => showMinimalSnackBar(context, 'Project created'),
    ),
  );
}
