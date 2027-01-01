import 'package:minimal_ui/minimal_ui.dart';

class CreateProject extends StatefulWidget {
  const CreateProject({super.key});
  @override
  State<CreateProject> createState() => _CreateProjectState();
}

class _CreateProjectState extends State<CreateProject> {
  final name = TextEditingController();
  final client = TextEditingController();
  bool billed = true;
  bool created = false;

  @override
  void dispose() {
    name.dispose();
    client.dispose();
    super.dispose();
  }

  void startAgain() {
    name.clear();
    client.clear();
    setState(() => created = false);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(child: created ? done : wizard),
  );

  Widget get wizard => MinimalWizard(
    finishLabel: const Text('Create project'),
    onFinished: () => setState(() => created = true),
    steps: [
      MinimalWizardStep(
        id: 'project',
        title: 'Project',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            MinimalTextFormField(
              controller: name,
              labelText: 'Name',
              validator: (text) =>
                  text!.trim().isEmpty ? 'Give the project a name.' : null,
            ),
            MinimalSwitch(
              value: billed,
              label: const Text('Bill the hours'),
              showLabel: true,
              onChanged: (on) => setState(() => billed = on),
            ),
          ],
        ),
      ),
      MinimalWizardStep(
        id: 'client',
        title: 'Client',
        isOptional: true,
        child: MinimalTextFormField(
          controller: client,
          labelText: 'Name',
          validator: (text) =>
              text!.trim().isEmpty ? 'Name the client, or skip this.' : null,
        ),
      ),
      if (billed)
        MinimalWizardStep(
          id: 'rate',
          title: 'Rate',
          child: MinimalMoneyFormField(
            labelText: 'Hourly rate',
            currencies: const ['EUR', 'USD', 'GBP'],
            validator: (rate) => rate == null ? 'Enter a rate.' : null,
          ),
        ),
    ],
  );

  Widget get done => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      Text('${name.text} is created.'),
      MinimalButton(onPressed: startAgain, child: const Text('Start again')),
    ],
  );
}
