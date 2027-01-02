import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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

  Widget get wizard => MacOs9Wizard(
    finishLabel: const Text('Create project'),
    onFinished: () => setState(() => created = true),
    steps: [
      MacOs9WizardStep(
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
              builder: (field) => MacOs9TextField(
                controller: name,
                labelText: 'Name',
                errorText: field.errorText,
                onChanged: field.didChange,
              ),
            ),
            MacOs9Switch(
              value: billed,
              label: const Text('Bill the hours'),
              onChanged: (on) => setState(() => billed = on),
            ),
          ],
        ),
      ),
      MacOs9WizardStep(
        id: 'client',
        title: 'Client',
        isOptional: true,
        child: RawFormField<String>(
          initialValue: client.text,
          validator: (text) =>
              text!.trim().isEmpty ? 'Name the client, or skip this.' : null,
          builder: (field) => MacOs9TextField(
            controller: client,
            labelText: 'Name',
            errorText: field.errorText,
            onChanged: field.didChange,
          ),
        ),
      ),
      if (billed)
        MacOs9WizardStep(
          id: 'rate',
          title: 'Rate',
          child: RawFormField<RawMoney>(
            validator: (rate) => rate == null ? 'Enter a rate.' : null,
            builder: (field) => MacOs9MoneyField(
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
      MacOs9Button(onPressed: startAgain, child: const Text('Start again')),
    ],
  );
}
