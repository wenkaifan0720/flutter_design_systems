# Step progress: `GlassStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`GlassProgressBar`](linear-progress.md) for work the app does by itself.
- [`GlassPageDots`](page-dots.md) for pages without names.
- [`GlassTimeline`](timeline.md) for what has already happened.

## How it is made

`GlassStepProgress(…)`

- `required List<String> steps`: The steps' names, the first at the start.
- `required int index`: Which of `steps` is now; those before it are done.
- `ValueChanged<int>? onStepPressed`: Called with a step that is done when it is pressed, to go back to it; null when steps that are done can't be gone back to.
- `bool enabled = true`: Whether it can be used; false while the task works, and it fades.
- `Brightness? brightness`: Light or dark; null follows the platform.

Has to be true: `index >= 0`.

Used with it: [`GlassButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
          GlassStepProgress(
            steps: steps,
            index: step,
            onStepPressed: (back) => setState(() => step = back),
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
