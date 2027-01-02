# Wizard in Minimal

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/minimal.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/minimal.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/minimal.md) for parts that can be done in any order.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Create a project

```dart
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

void main() => runApp(
  const MinimalApp(
    home: Center(child: CreateProject()),
  ),
);
```

## Parameters

- `steps`: The steps, in order.
- `onFinished`: Called by the last step's button when every step is right, such as to save and close the page.
- `finishLabel`: The label of the last step's button, such as "Create project"; "Done" when null.
- `step`: The id of the step that shows; null starts with the first.
- `onStepChanged`: Called with the id of the new step, such as to save a draft or to change the address of the page.
- `errorMessage`: What to say above the buttons when `onFinished` or the `onNext` of a step throws, such as "No connection.
- `confirmLeave`: Asked before people leave, once something was changed; return false to stay.
- `onLeave`: Called when people leave, with the close button, Escape or the back button on the first step.
- `MinimalWizardStep.isOptional`: Whether the step can be skipped.
- `MinimalWizardStep.onNext`: Called before the next step opens, such as to ask a server; the button is busy until it is done.
- `MinimalWizardStep.onSkip`: Called when the step is skipped, such as to empty its fields.

API: [MinimalWizard](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalWizard-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
