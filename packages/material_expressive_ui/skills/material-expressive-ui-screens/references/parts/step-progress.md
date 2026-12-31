# Step progress: `ExpressiveStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`ExpressiveLinearProgressIndicator`](linear-progress.md) for work the app does by itself.
- [`ExpressivePageDots`](page-dots.md) for pages without names.
- [`ExpressiveTimeline`](timeline.md) for what has already happened.

## How it is made

`ExpressiveStepProgress(…)`

- `required int count`: The number of steps.
- `required int currentStep`: The active step, from 0 (`count` when every step is done).
- `List<String>? labels`: A label per step, or none; a step past the list's end has none.
- `Widget Function(BuildContext, int)? labelBuilder`: Builds step `step`'s label (from 0), drawn in the label's type and colour; over `labels` when both are given.
- `ExpressiveStepProgressKind kind = ExpressiveStepProgressKind.numbered`: Numbered markers or flat segments.

Has to be true: `currentStep >= 0 && currentStep <= count`.

## Its pieces

`ExpressiveStepProgressKind`: `numbered`, `segmented`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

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
```
