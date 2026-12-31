# Step progress: `SketchStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`SketchProgressBar`](linear-progress.md) for work the app does by itself.
- [`SketchPageDots`](page-dots.md) for pages without names.
- [`SketchTimeline`](timeline.md) for what has already happened.

## How it is made

`SketchStepProgress(…)`

- `required List<Widget> steps`: The names of the steps, in order, usually `Text`s.
- `required int currentStep`: The index of the current step, or the length of `steps` when all are finished.

Has to be true: `currentStep >= 0`.

Used with it: [`SketchButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
          SketchStepProgress(
            steps: [for (final step in steps) Text(step)],
            currentStep: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          SketchButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
