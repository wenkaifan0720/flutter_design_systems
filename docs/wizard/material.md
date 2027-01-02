# Wizard in Material (Flutter)

A wizard is a form in steps. Each step has its own fields, and the steps stand above them.

**Use it** for a form that is too long to look over at once, or whose questions depend on earlier answers.

**Use instead:**

- [Form field](https://wenkaifan0720.github.io/flutter_design_systems/docs/form-field/material.md) for a form that fits on one page.
- [Step progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/step-progress/material.md) for steps without fields, such as an order on its way.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/material.md) for parts that can be done in any order.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Create a project

```dart
import 'package:material_ui/material_ui.dart';

class CreateProject extends StatefulWidget {
  const CreateProject({super.key});
  @override
  State<CreateProject> createState() => _CreateProjectState();
}

class _CreateProjectState extends State<CreateProject> {
  final project = GlobalKey<FormState>();
  final rate = GlobalKey<FormState>();
  int step = 0;
  bool billed = true;

  void next(List<Step> steps) {
    final form = [project, null, rate][step];
    if (form?.currentState?.validate() == false) return;
    setState(() => step = (step + 1) % steps.length);
    if (step > 0) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('The project is created.')));
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      Step(
        title: const Text('Project'),
        content: Form(
          key: project,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (text) =>
                    text!.trim().isEmpty ? 'Give the project a name.' : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Bill the hours'),
                value: billed,
                onChanged: (on) => setState(() => billed = on),
              ),
            ],
          ),
        ),
      ),
      Step(
        title: const Text('Client'),
        subtitle: const Text('Optional'),
        content: TextFormField(
          decoration: const InputDecoration(labelText: 'Name'),
        ),
      ),
      if (billed)
        Step(
          title: const Text('Rate'),
          content: Form(
            key: rate,
            child: TextFormField(
              decoration: const InputDecoration(labelText: 'Hourly rate'),
              keyboardType: TextInputType.number,
              validator: (text) => text!.isEmpty ? 'Enter a rate.' : null,
            ),
          ),
        ),
    ];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: SingleChildScrollView(
        child: Stepper(
          // A Stepper can't change how many steps it has.
          key: ValueKey(steps.length),
          physics: const NeverScrollableScrollPhysics(),
          currentStep: step,
          onStepContinue: () => next(steps),
          onStepCancel: step == 0 ? null : () => setState(() => step--),
          steps: steps,
        ),
      ),
    );
  }
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: CreateProject())),
  ),
);
```

## Parameters

- `steps`: The steps, as Step titles with content.
- `currentStep`: The index of the open step.
- `onStepContinue`: Called by the Continue button. Check the fields here.
- `onStepCancel`: Called by the Cancel button, such as to go a step back.
- `onStepTapped`: Called with the index of a tapped step.
- `controlsBuilder`: Builds the buttons under the open step.

API: [Stepper](https://pub.dev/documentation/material_ui/latest/material_ui/Stepper-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter in a field goes to the next step, and the focus to its first field. When something is wrong the focus goes there. After a step back it is on Next.
- **Screen readers.** A new step is read with its name and its place, such as "Step 2 of 3, Client". The steps are buttons where they can be opened.
- **Leaving.** The back button of a phone or a browser goes a step back. On the first step it leaves, and the app can ask before what was typed is lost.
- **Direction and type.** The first step is at the reading start. Where the names of the steps have no room, only the current one is shown.
- **Motion.** With Reduce Motion a step changes without sliding.
