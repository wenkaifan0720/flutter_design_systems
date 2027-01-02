# Wizard: `Win95Wizard`

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [`Win95TextField`](form-field.md) for a form that fits on one page.
- [`Win95StepProgress`](step-progress.md) for steps without fields, such as an order on its way.
- [`Win95Tabs`](tabs.md) for parts that can be done in any order.

## How it is made

`Win95Wizard(…)`

- `required List<RawWizardStep> steps`: The steps, in order.
- `required FutureOr<void> Function() onFinished`: Called by the last step's button when every step is right, such as to save and close the window.
- `Widget? finishLabel`: The label of the last step's button, such as "Create"; "Done" when null.
- `String? step`: The id of the step that shows; null starts with the first.
- `ValueChanged<String>? onStepChanged`: Called with the id of the new step, such as to save a draft or to change the address of the page.
- `String Function(Object)? errorMessage`: What to say above the buttons when `onFinished` or the `onNext` of a step throws, such as "No connection.
- `FutureOr<bool> Function()? confirmLeave`: Asked before the user leaves, once something was changed; return false to stay.
- `VoidCallback? onLeave`: Called when the user leaves, with Cancel, Escape or the back button on the first step.

Used with it: [`Win95Button`](button.md), [`Win95MoneyField`](money-field.md), [`Win95Switch`](switch.md), [`Win95TextField`](text-field.md).

## Create a project

Press Next without a name to see the message. Give the project a name, skip the client and enter a rate. Turn Bill the hours off and the rate isn’t asked for. A finished step above the fields opens again.

```dart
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
```
