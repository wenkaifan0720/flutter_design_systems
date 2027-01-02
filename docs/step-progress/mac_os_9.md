# Step progress in Mac OS 9

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/mac_os_9.md) for work the app does by itself.
- [Wizard](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/mac_os_9.md) for a form in steps.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/mac_os_9.md) for what has already happened.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Review an order

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
          MacOs9StepProgress(steps: steps, currentStep: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          MacOs9Button(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The names of the steps.
- `currentStep`: The current step, from 0.

API: [MacOs9StepProgress](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9StepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step is at the reading start.
