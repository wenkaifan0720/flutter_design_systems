# Step progress in Windows 95

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/windows_95.md) for work the app does by itself.
- [Wizard](https://wenkaifan0720.github.io/flutter_design_systems/docs/wizard/windows_95.md) for a form in steps.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/windows_95.md) for what has already happened.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Review an order

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Win95StepProgress(steps: steps, currentStep: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          Win95Button(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The names of the steps.
- `currentStep`: The current step, from 0.

API: [Win95StepProgress](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95StepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step is at the reading start.
