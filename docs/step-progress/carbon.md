# Step progress in IBM Carbon

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/carbon.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/carbon.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/carbon.md) for what has already happened.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Review an order

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CarbonStepProgress(
            steps: [for (final step in steps) Text(step)],
            currentStep: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The steps' names, in order (a `Text` takes `body-compact-01`).
- `currentStep`: The step the reader is on, from 0; `steps`.length when all are done.
- `invalidSteps`: The steps (from 0) that need fixing: Carbon's `warning` in `support-error` in place of their icon.
- `disabledSteps`: The steps (from 0) that are off: their icon in `icon-disabled`, their name in `text-disabled` (Carbon's `disabled` step).
- `secondaryLabels`: Text under a step's name, by step (from 0): Carbon's `secondaryLabel` (`.cds--progress-optional`), `label-01` in `text-secondary`, 28 down and 24 in, wrapping within the step.
- `spaceEqually`: Whether the steps share the row's width (Carbon's `spaceEqually`) rather than standing 128 across each.
- `style`: Overrides, over `CarbonThemeData.stepProgressStyle`, for each step's state (selected for the current one): the icon and the line of what is done or current (`RawStyle.iconColor`), the icon's size (`RawStyle.iconSize`) and the names (`RawStyle.foregroundColor`, `RawStyle.textStyle`).

API: [CarbonStepProgress](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
