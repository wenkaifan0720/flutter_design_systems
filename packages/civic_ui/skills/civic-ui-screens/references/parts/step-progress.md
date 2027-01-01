# Step progress: `CivicStepIndicator`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`CivicProgressBar`](linear-progress.md) for work the app does by itself.
- [`CivicTimeline`](timeline.md) for what has already happened.

## How it is made

`CivicStepIndicator(…)`

- `required List<String> steps`: The names of the steps, in order.
- `required int currentStep`: The index of the current step.
- `String Function(int, int)? countLabel`: Writes the number of the step, which starts at 1, and the number of steps; `CivicLocalizations.stepOf` when null.

Used with it: [`CivicButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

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
```
