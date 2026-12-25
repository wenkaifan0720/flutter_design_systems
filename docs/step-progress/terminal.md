# Step progress in Terminal

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [Linear progress](https://wenkaifan0720.github.io/flutter_design_systems/docs/linear-progress/terminal.md) for work the app does by itself.
- [Page indicator dots](https://wenkaifan0720.github.io/flutter_design_systems/docs/page-dots/terminal.md) for pages without names.
- [Timeline](https://wenkaifan0720.github.io/flutter_design_systems/docs/timeline/terminal.md) for what has already happened.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Review an order

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReviewOrder extends StatefulWidget {
  const ReviewOrder({super.key});
  @override
  State<ReviewOrder> createState() => _ReviewOrderState();
}

class _ReviewOrderState extends State<ReviewOrder> {
  int step = 0;
  static const labels = ['Cart', 'Address', 'Review'];
  TermStepState stateFor(int index) {
    if (index < step) return TermStepState.done;
    return index == step ? TermStepState.current : TermStepState.upcoming;
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 520),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TermSteps(
            steps: [
              for (var i = 0; i < labels.length; i++)
                (label: labels[i], state: stateFor(i)),
            ],
          ),
          const SizedBox(height: 12),
          Text('Step ${step + 1}: ${labels[step]}'),
          const SizedBox(height: 12),
          TermButton(
            label: Text(step == labels.length - 1 ? 'Start again' : 'Continue'),
            onPressed: () => setState(() => step = (step + 1) % labels.length),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const TermApp(
    home: Center(child: ReviewOrder()),
  ),
);
```

## Parameters

- `steps`: Names and completion states in reading order.

API: [TermSteps](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSteps-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Continue and activate it to advance. At Review the same action becomes Start again.
- **Screen readers.** Read the indicator and the current step’s name. The action below it identifies what happens next.
- **Direction and type.** In RTL, inspect the sequence from the reading start. At 200% text compare the step labels with the current-step readout.
