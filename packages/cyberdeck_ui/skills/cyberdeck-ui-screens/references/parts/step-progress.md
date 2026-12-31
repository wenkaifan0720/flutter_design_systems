# Step progress: `CyberdeckStepProgress`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`CyberdeckProgressBar`](linear-progress.md) for work the app does by itself.
- [`CyberdeckPageDots`](page-dots.md) for pages without names.
- [`CyberdeckTimeline`](timeline.md) for what has already happened.

## How it is made

`CyberdeckStepProgress(…)`

- `required List<CyberdeckStep> steps`: The steps in their order.
- `required int currentStep`: The index of the current step.

## Its pieces

`CyberdeckStep(…)`: A step of a `CyberdeckStepProgress`.

- `required Widget label`: The label.
- `Widget? subtitle`: More text below the label.

Used with it: [`CyberdeckButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const steps = ['Cart', 'Address', 'Review'];
  static const stages = [
    CyberdeckStep(label: Text('Cart')),
    CyberdeckStep(label: Text('Address')),
    CyberdeckStep(label: Text('Review')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CyberdeckStepProgress(steps: stages, currentStep: step),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${steps[step]}'),
          const SizedBox(height: 12),
          CyberdeckButton(
            onPressed: () => setState(() => step = (step + 1) % steps.length),
            child: Text(step == steps.length - 1 ? 'Start again' : 'Continue'),
          ),
        ],
      ),
    ),
  );
}
```
