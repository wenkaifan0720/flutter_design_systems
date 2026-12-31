# Step progress: `GlossStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`GlossProgressBar`](linear-progress.md) for work the app does by itself.
- [`GlossPageDots`](page-dots.md) for pages without names.
- [`GlossTimeline`](timeline.md) for what has already happened.

## How it is made

`GlossStepProgress(…)`

- `required List<String> steps`: The steps' names.
- `required int currentStep`: The current step, from 0; the number of `steps` when all are done.

Has to be true: `currentStep >= 0`.

Used with it: [`GlossButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
          GlossStepProgress(steps: steps, currentStep: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          GlossButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}
```
