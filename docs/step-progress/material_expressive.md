# Step progress in Material 3 Expressive

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/material_expressive.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/material_expressive.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/material_expressive.md) for what has already happened.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Review an order

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
          ExpressiveStepProgress(
            count: steps.length,
            currentStep: step,
            labels: steps,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          ExpressiveOutlinedButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const ExpressiveApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `count`: The number of steps.
- `currentStep`: The active step, from 0 (`count` when every step is done).
- `labels`: A label per step, or none; a step past the list's end has none.

API: [ExpressiveStepProgress](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step stands at the reading start.
