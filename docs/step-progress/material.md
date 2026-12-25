# Step progress in Material (Flutter)

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material.md) for what has already happened.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Review an order

```dart
import 'package:material_ui/material_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SizedBox(
      height: 168,
      child: Stepper(
        type: StepperType.horizontal,
        currentStep: step,
        onStepContinue: () => setState(() => step = (step + 1) % steps.length),
        controlsBuilder: (context, details) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton(
            onPressed: details.onStepContinue,
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ),
        steps: [
          for (final (index, name) in steps.indexed)
            Step(
              title: Text(name),
              content: Text('Step ${index + 1}: $name'),
              isActive: index <= step,
              state: index < step ? StepState.complete : StepState.indexed,
            ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ReviewOrder())),
  ),
);
```

## Parameters

- `steps`: The steps, as Step titles with content.
- `currentStep`: The index of the open step.
- `type`: Lays the steps out down the page or across it.
- `onStepContinue`: Called by the Continue button.
- `onStepTapped`: Called with the index of a tapped step.
- `controlsBuilder`: Builds the buttons under the open step.

API: [Stepper](https://pub.dev/documentation/material_ui/latest/material_ui/Stepper-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
