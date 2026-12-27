# Checkbox group in HyperOS

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hyper.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/hyper.md) for a single yes or no.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose alerts

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperCheckbox(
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
        HyperCheckboxGroup<String>(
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
  const HyperApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `labelOf`: The label of an option.
- `value`: The checked options.
- `onChanged`: Called with the checked options after a press. Null disables the group.
- `isEnabled`: Decides which options can be checked.
- `legendText`: The question above the boxes.
- `helperText`: Help under the boxes.
- `errorText`: An error message under the boxes.
- `required`: Whether at least one option must be checked. A screen reader says so.
- `selectAllLabel`: The label of a box that checks every option. Null leaves that box out.
- `direction`: Whether the boxes are in a column, or in a row that wraps.
- `style`: The levers for all its checkboxes, as on a single `HyperCheckbox`.

API: [HyperCheckboxGroup](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
