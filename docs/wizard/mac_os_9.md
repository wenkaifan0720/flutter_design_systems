# Wizard in Mac OS 9

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/mac_os_9.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/mac_os_9.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/mac_os_9.md) for parts that can be done in any order.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Create a project

Enter goes to the next step. The back button of a phone or a browser goes one back.

```dart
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

void main() => runApp(
  const MacOs9App(
    home: Center(child: CreateProject()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `onFinished`: Called by the last step's button when every step is right, such as to save and close the window.
- `finishLabel`: The label of the last step's button, such as "Create"; "Done" when null.
- `step`: The id of the step that shows; null starts with the first.
- `onStepChanged`: Called with the id of the new step, such as to save a draft or to change the address of the page.
- `errorMessage`: What to say above the buttons when `onFinished` or the `onNext` of a step throws, such as "No connection.
- `confirmLeave`: Asked before the user leaves, once something was changed; return false to stay.
- `onLeave`: Called when the user leaves, with Cancel, Escape or the back button on the first step.

API: [MacOs9Wizard](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Wizard-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
