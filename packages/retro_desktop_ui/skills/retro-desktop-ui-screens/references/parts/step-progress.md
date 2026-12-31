# Step progress: `RetroDesktopStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`RetroDesktopLinearProgressIndicator`](linear-progress.md) for work the app does by itself.
- [`RetroDesktopPageDots`](page-dots.md) for pages without names.
- [`RetroDesktopTimeline`](timeline.md) for what has already happened.

## How it is made

`RetroDesktopStepProgress(…)`

- `required int count`: How many steps there are.
- `required int currentStep`: The current step; the first is 0.
- `required String name`: The name of the current step.
- `String? phase`: A text after the name.

Has to be true: `count > 0`; `currentStep >= 0 && currentStep < count`.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RetroDesktopStepProgress(
              count: steps.length,
              currentStep: step,
              name: 'Checkout',
            ),
            const SizedBox(height: 12),
            Text('Step ${step + 1}: ${steps[step]}'),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
              onPressed: () => setState(() => step = (step + 1) % steps.length),
            ),
          ],
        ),
      ),
    ),
  );
}
```
