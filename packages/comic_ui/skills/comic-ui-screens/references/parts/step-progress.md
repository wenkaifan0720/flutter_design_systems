# Step progress: `ComicStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`ComicLinearProgressIndicator`](linear-progress.md) for work the app does by itself.
- [`ComicPageDots`](page-dots.md) for pages without names.
- [`ComicTimeline`](timeline.md) for what has already happened.

## How it is made

`ComicStepProgress(…)`

- `required int count`: The number of steps.
- `required int currentStep`: The index of the current step.
- `required Widget name`: The name of the whole task, for a screen reader.
- `Widget? phase`: The name of the current step, shown above the steps; `name` when null.

Has to be true: `count > 0`; `currentStep >= 0`; `currentStep < count`.

Used with it: [`ComicButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:comic_ui/comic_ui.dart';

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
          ComicStepProgress(
            count: steps.length,
            currentStep: step,
            name: Text('Checkout'),
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          ComicButton(
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % steps.length),
          ),
        ],
      ),
    ),
  );
}
```
