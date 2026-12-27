# Step progress in Northern Lights

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/northern_lights.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/northern_lights.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/northern_lights.md) for what has already happened.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Review an order

Finished steps have a check, and the current step lights up.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraStepProgress(steps: steps, current: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          AuroraButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const AuroraApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The names of the steps, in order.
- `current`: The current step, counted from 0. Pass the number of steps when all are finished.

API: [AuroraStepProgress](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
