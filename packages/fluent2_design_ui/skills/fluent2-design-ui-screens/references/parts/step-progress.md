# Step progress: `Fluent2StepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`Fluent2ProgressBar`](linear-progress.md) for work the app does by itself.
- [`Fluent2PageDots`](page-dots.md) for pages without names.
- [`Fluent2Timeline`](timeline.md) for what has already happened.

## How it is made

`Fluent2StepProgress(…)`

- `required int count`: The number of steps.
- `required int currentStep`: The index of the current step.
- `required String name`: The name of the current step.
- `Widget? phase`: A short text beside the name, such as "Optional".

Has to be true: `count > 0`; `currentStep >= 0 && currentStep < count`.

Used with it: [`Fluent2Button`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
          Fluent2StepProgress(
            count: steps.length,
            currentStep: step,
            name: 'Checkout',
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          Fluent2Button(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
