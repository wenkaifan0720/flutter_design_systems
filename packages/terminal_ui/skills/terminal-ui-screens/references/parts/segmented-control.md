# Segmented control: `TermToggleGroup`

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [`TermTabBar`](tabs.md) for sections with content of their own.
- [`TermRadio`](radio-group.md) for an answer in a form.

## How it is made

With the constructors and parameters on the page [Toggle group](toggle-group.md): it is the same component.

## Choose a reporting period

Switch between Week and Month. The line below names the period included in the report.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ChoosePeriod extends StatefulWidget {
  const ChoosePeriod({super.key});
  @override
  State<ChoosePeriod> createState() => _ChoosePeriodState();
}

class _ChoosePeriodState extends State<ChoosePeriod> {
  Set<String> period = {'Week'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TermToggleGroup<String>(
          options: const ['Week', 'Month'],
          selected: period,
          semanticLabel: 'Reporting period',
          labelOf: (value) => value,
          onSelectionChanged: (next) => setState(() => period = next),
        ),
        const SizedBox(height: 12),
        Text('Report period: ${period.single}'),
      ],
    ),
  );
}
```
