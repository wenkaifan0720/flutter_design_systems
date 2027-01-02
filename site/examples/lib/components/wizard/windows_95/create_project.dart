import 'package:windows_95_ui/windows_95_ui.dart';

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

  Widget get wizard => Win95Wizard(
    finishLabel: const Text('Create project'),
    onFinished: () => setState(() => created = true),
    steps: [
      Win95WizardStep(
        id: 'project',
        title: 'Project',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 16,
          children: [
            RawFormField<String>(
              initialValue: name.text,
              validator: (text) =>
                  text!.trim().isEmpty ? 'Give the project a name.' : null,
              builder: (field) => Win95TextField(
                controller: name,
                labelText: 'Name',
                errorText: field.errorText,
                onChanged: field.didChange,
              ),
            ),
            Win95Switch(
              value: billed,
              label: const Text('Bill the hours'),
              onChanged: (on) => setState(() => billed = on),
            ),
          ],
        ),
      ),
      Win95WizardStep(
        id: 'client',
        title: 'Client',
        isOptional: true,
        child: RawFormField<String>(
          initialValue: client.text,
          validator: (text) =>
              text!.trim().isEmpty ? 'Name the client, or skip this.' : null,
          builder: (field) => Win95TextField(
            controller: client,
            labelText: 'Name',
            errorText: field.errorText,
            onChanged: field.didChange,
          ),
        ),
      ),
      if (billed)
        Win95WizardStep(
          id: 'rate',
          title: 'Rate',
          child: RawFormField<RawMoney>(
            validator: (rate) => rate == null ? 'Enter a rate.' : null,
            builder: (field) => Win95MoneyField(
              labelText: 'Hourly rate',
              currencies: const ['EUR', 'USD', 'GBP'],
              value: field.value,
              errorText: field.errorText,
              onChanged: field.didChange,
            ),
          ),
        ),
    ],
  );

  Widget get done => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      Text('${name.text} is created.'),
      Win95Button(onPressed: startAgain, child: const Text('Start again')),
    ],
  );
}
