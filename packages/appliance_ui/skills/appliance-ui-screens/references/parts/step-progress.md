# Step progress: `ApplianceStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`ApplianceProgressBar`](linear-progress.md) for work the app does by itself.
- [`AppliancePageDots`](page-dots.md) for pages without names.
- [`ApplianceTimeline`](timeline.md) for what has already happened.

## How it is made

`ApplianceStepProgress(…)`

- `required List<Widget> steps`: The names of the steps, in order: `Text`s or any widgets.
- `required int current`: The index of the current step.

Has to be true: `current >= 0`.

Used with it: [`ApplianceButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
          ApplianceStepProgress(
            steps: [for (final step in steps) Text(step)],
            current: step,
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          ApplianceButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}
```
