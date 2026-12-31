# Checkbox group in Streamline

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/streamline.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/streamline.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/streamline.md) for a single yes or no.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose alerts

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ChooseAlerts extends StatefulWidget {
  const ChooseAlerts({super.key});

  @override
  State<ChooseAlerts> createState() => _ChooseAlertsState();
}

class _ChooseAlertsState extends State<ChooseAlerts> {
  static const options = ['Orders', 'Messages', 'Offers'];
  Set<String> alerts = {'Orders'};

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StreamlineCheckbox(
          tristate: true,
          value: alerts.length == options.length
              ? true
              : alerts.isEmpty
              ? false
              : null,
          label: const Text('All alerts'),
          onChanged: (_) => setState(
            () => alerts = alerts.length == options.length ? {} : {...options},
          ),
        ),
        const SizedBox(height: 12),
        StreamlineCheckboxGroup<String>(
          legendText: 'Send me alerts about',
          helperText: 'Choose at least one.',
          errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
          options: options,
          labelOf: (option) => option,
          value: alerts,
          onChanged: (next) => setState(() => alerts = next),
        ),
        const SizedBox(height: 12),
        Text(
          alerts.isEmpty
              ? 'No alerts chosen'
              : 'Alerts: ${options.where(alerts.contains).join(', ')}',
        ),
      ],
    ),
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `labelOf`: The label of an option.
- `value`: The checked options.
- `onChanged`: Called with the new set; null disables the group.
- `isEnabled`: Whether an option can be changed; null allows all.
- `legendText`: The label above the group.
- `helperText`: The help text under it.
- `errorText`: The error text under it, shown instead of `helperText`.
- `selectAllLabel`: The label of a checkbox above the others that checks or clears them all; null shows none.
- `direction`: Whether it is a column, or a row that wraps.

API: [StreamlineCheckboxGroup](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
