# Step progress: `CarbonStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`CarbonProgressBar`](linear-progress.md) for work the app does by itself.
- [`CarbonPageDots`](page-dots.md) for pages without names.
- [`CarbonTimeline`](timeline.md) for what has already happened.

## How it is made

`CarbonStepProgress(…)`

- `required List<Widget> steps`: The names of the steps, each usually a `Text`.
- `required int currentStep`: The index of the current step; the number of `steps` when all are done.
- `Set<int> invalidSteps = const {}`: The indexes of steps with an error.
- `Set<int> disabledSteps = const {}`: The indexes of steps that are disabled.
- `Map<int, Widget> secondaryLabels = const {}`: A second line for steps, by their index, such as "Optional".
- `bool spaceEqually = false`: Whether the steps share the whole width; otherwise each is 128 wide, where there is room.
- `bool vertical = false`: Whether the steps are below each other.

Has to be true: `currentStep >= 0`.

Used with it: [`CarbonButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
          CarbonStepProgress(
            steps: [for (final step in steps) Text(step)],
            currentStep: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          CarbonButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
