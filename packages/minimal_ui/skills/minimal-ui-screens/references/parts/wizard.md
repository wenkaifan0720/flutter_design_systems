# Wizard: `MinimalWizard`

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [`MinimalFormField`](form-field.md) for a form that fits on one page.
- [`MinimalStepProgress`](step-progress.md) for steps without fields, such as an order on its way.
- [`MinimalTabBar`](tabs.md) for parts that can be done in any order.

## How it is made

`MinimalWizard(…)`

- `required List<RawWizardStep> steps`: The steps, in order.
- `required FutureOr<void> Function() onFinished`: Called by the last step's button when every step is right, such as to save and close the page.
- `Widget? finishLabel`: The label of the last step's button, such as "Create project"; "Done" when null.
- `String? step`: The id of the step that shows; null starts with the first.
- `ValueChanged<String>? onStepChanged`: Called with the id of the new step, such as to save a draft or to change the address of the page.
- `String Function(Object)? errorMessage`: What to say above the buttons when `onFinished` or the `onNext` of a step throws, such as "No connection.
- `FutureOr<bool> Function()? confirmLeave`: Asked before people leave, once something was changed; return false to stay.
- `VoidCallback? onLeave`: Called when people leave, with the close button, Escape or the back button on the first step.

## Its pieces

`MinimalMoneyFormField(…)`: A `MinimalMoneyField` for a `MinimalForm`: `validator` returns the error text and `onSaved` receives the amount.

- `RawMoney? initialValue`: The first amount; null for an empty field.
- `FormFieldValidator<RawMoney>? validator`: Returns the error text, or null when the amount is right.
- `FormFieldSetter<RawMoney>? onSaved`: Called with the amount when the form is submitted and every field is right.
- `ValueChanged<RawMoney?>? onChanged`: Called as the amount changes.
- `AutovalidateMode autovalidateMode = AutovalidateMode.disabled`: When the field checks its amount by itself.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while it is empty.
- `String? helperText`: The help text under it.
- `bool required = false`: Whether it has to be filled in: it shows an asterisk after the label.
- `bool enabled = true`: Whether it can be used.
- `bool readOnly = false`: Whether the amount can be selected and copied but not changed.
- `FocusNode? focusNode`: The focus node of the text; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `TextInputAction? textInputAction`: The keyboard's action button.
- As in `MinimalMoneyField`: `currencies`, `min`, `max`.

Used with it: [`MinimalButton`](button.md), [`MinimalSwitch`](switch.md), [`MinimalTextFormField`](rows-and-forms.md).

## Create a project

Press Next without a name to see the message. Give the project a name, skip the client and enter a rate. Turn Bill the hours off and the rate isn’t asked for. A finished step above the fields opens again.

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
```
