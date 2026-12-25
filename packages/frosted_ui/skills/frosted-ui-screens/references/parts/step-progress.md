# Step progress: `FrostedStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`FrostedLinearProgressIndicator`](linear-progress.md) for work the app does by itself.
- [`FrostedPageDots`](page-dots.md) for pages without names.
- [`FrostedTimeline`](timeline.md) for what has already happened.

## How it is made

`FrostedStepProgress(…)`

- `required int count`: Total number of steps.
- `required int currentStep`: Zero-based index of the current step.
- `required Widget name`: Accessible name for the sequence.
- `Widget? phase`: Words in place of "Step 2 of 4" ("Almost done").

Used with it: [`FrostedButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
          FrostedStepProgress(
            count: steps.length,
            currentStep: step,
            name: Text('Checkout'),
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          FrostedButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
