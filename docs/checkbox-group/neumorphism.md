# Checkbox group in Neumorphism

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/neumorphism.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/neumorphism.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/neumorphism.md) for a single yes or no.

Package: [`neumorphism_ui`](https://pub.dev/packages/neumorphism_ui), added with `flutter pub add neumorphism_ui`. Setup, styles and palettes: [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism.md).

## Choose alerts

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeumorphicCheckboxGroup<String>(
          labelText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: const ['Orders', 'Messages', 'Offers'],
          labelOf: (option) => option,
          selectAllLabel: 'All alerts',
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${[
                  for (final option in const ['Orders', 'Messages', 'Offers'])
                    if (alerts.contains(option)) option,
                ].join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const NeumorphicApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `labelText`: The legend: the question the boxes answer.
- `helperText`: Says what to choose.
- `errorText`: Says what to fix on the design system's error line, in place of the help; every check sinks into its error state.
- `options`: Orders, Messages and Offers, in reading order.
- `labelOf`: Each option's words.
- `value`: The checked options.
- `onChanged`: Called with the checked options after a press.
- `selectAllLabel`: Adds a parent box that checks or clears them all, mixed while some are checked.
- `direction`: Down a column, or along a row.

API: [NeumorphicCheckboxGroup](https://pub.dev/documentation/neumorphism_ui/latest/neumorphism_ui/NeumorphicCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
