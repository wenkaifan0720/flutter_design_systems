# Step progress: `TermSteps`

Step progress shows the steps of a task and which one people are at.

**Use it** for a task of three to six steps in a fixed order, such as a checkout.

**Use instead:**

- [`TermProgressBar`](linear-progress.md) for work the app does by itself.
- [`TermTimeline`](timeline.md) for what has already happened.

## How it is made

`TermSteps(…)`

- `required List<({String label, TermStepState state})> steps`: The label of each step and how far it is.

## Its pieces

`TermStepState`: `upcoming`, `current`, `done`, `failed`

Used with it: [`TermButton`](button.md).

## Review an order

Start at Cart, continue to Address and Review, then start again. The current step and its name change together.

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
```
