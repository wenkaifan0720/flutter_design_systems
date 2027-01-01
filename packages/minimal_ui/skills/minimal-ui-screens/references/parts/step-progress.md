# Step progress: `MinimalStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`MinimalLinearProgressIndicator`](linear-progress.md) for work the app does by itself.
- [`MinimalWizard`](wizard.md) for a form in steps.
- [`MinimalTimeline`](timeline.md) for what has already happened.

## How it is made

`MinimalStepProgress(…)`

- `required List<String> steps`: The names of the steps.
- `required int current`: The index of the current step; the length of `steps` when all are done.
- `ValueChanged<int>? onStepPressed`: Called with the index of a finished step that is pressed, to go back to it; null for steps that can't be pressed.
- `Widget Function(BuildContext, int)? labelBuilder`: Builds something in place of a step's name.

Used with it: [`MinimalButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          MinimalStepProgress(steps: steps, current: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          MinimalButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}
```
