# Step progress in Retro Desktop

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/retro_desktop.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/retro_desktop.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/retro_desktop.md) for what has already happened.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Review an order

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

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `count`: Total number of steps.
- `currentStep`: Zero-based index of the current step.
- `name`: Accessible name for the sequence.

API: [RetroDesktopStepProgress](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopStepProgress-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
