# Step progress in Civic

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/civic.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/civic.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/civic.md) for what has already happened.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Review an order

```dart
import 'package:civic_ui/civic_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  static const steps = ['Cart', 'Address', 'Review'];
  int step = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CivicStepIndicator(steps: steps, currentStep: step),
      Align(
        child: CivicButton.secondary(
          expand: false,
          onPressed: () => setState(() => step = (step + 1) % steps.length),
          child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: The names of the steps, in order.
- `currentStep`: The index of the current step.
- `countLabel`: Writes the number of the step, which starts at 1, and the number of steps; `CivicLocalizations.stepOf` when null.

API: [CivicStepIndicator](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicStepIndicator-class.html)

## Shared behaviour

- **Keyboard and focus.** It takes no focus where it only shows how far one is.
- **Screen readers.** The steps are read with their names. Say the current one in the heading of the page as well.
- **Direction and type.** The first step stands at the reading start.
