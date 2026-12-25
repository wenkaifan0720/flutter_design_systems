# Segmented control in Terminal

A segmented control is a row of short options, one of which is always on.

**Use it** for two to five options that take effect at once, such as day, week or month.

**Use instead:**

- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/terminal.md) for sections with content of their own.
- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/terminal.md) for an answer in a form.
- [Toggle group](https://wenkaifan0720.github.io/flutter_design_systems/docs/toggle-group/terminal.md) for options that can be on together.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a reporting period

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

void main() => runApp(
  const TermApp(
    home: Center(child: ChoosePeriod()),
  ),
);
```

## Parameters

- `options`: Available reporting periods.
- `selected`: A set containing the chosen period.
- `onSelectionChanged`: Receives the new selection.

API: [TermToggleGroup](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the options, then follow their focus indicator to change the period. Some looks move between segments with the arrows.
- **Screen readers.** Read the segment names and inspect which option is selected. The example also prints the chosen period.
- **Direction and type.** In RTL the options follow reading order. Try the phone width with larger text to inspect both labels.
