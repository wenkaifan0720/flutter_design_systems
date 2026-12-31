# Step progress: `AntSteps`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`AntProgress`](linear-progress.md) for work the app does by itself.
- [`AntPageIndicator`](page-dots.md) for pages without names.
- [`AntTimeline`](timeline.md) for what has already happened.

## How it is made

`AntSteps(…)`

- `required List<AntStep> steps`: The steps, in order.
- `required int current`: The index of the current step, from 0; the number of steps when all are done.
- `ValueChanged<int>? onChanged`: Called with the index of a pressed step, other than the current one; null means they can't be pressed.
- `Axis direction = Axis.horizontal`: Whether they are in a row or one below the other.
- `bool titleBelow = false`: Whether the titles are below the numbers instead of beside them.
- `bool small = false`: Whether it is smaller; only on a desktop.

## Its pieces

`AntStep(…)`: A step of an `AntSteps`.

- `required String title`: The title.
- `String? description`: A text below the title.
- `Widget? icon`: The icon, instead of the number.
- `AntStepStatus? status`: The status.

Used with it: [`AntButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 560),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AntSteps(
            current: step,
            steps: [for (final title in steps) AntStep(title: title)],
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
