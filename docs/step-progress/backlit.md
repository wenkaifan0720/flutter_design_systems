# Step progress in Backlit

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/backlit.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/backlit.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/backlit.md) for what has already happened.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Review an order

Steps that are done have a check; the current one glows.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitStepProgress(steps: steps, current: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          BacklitButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The steps' names, in order.
- `current`: The step under way, from 0; the length of `steps` when all are done.

API: [BacklitStepProgress](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
