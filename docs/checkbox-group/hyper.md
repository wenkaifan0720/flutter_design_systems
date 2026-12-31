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
          labelText: 'Send me alerts about',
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

- `options`: The options.
- `labelOf`: The label of an option.
- `value`: The options that are on.
- `onChanged`: Called with the options that are on; null disables all of them.
- `isEnabled`: Whether an option can be used; null allows all.
- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `required`: Whether at least one must be on.
- `selectAllLabel`: The label of a checkbox that turns all on or off; null shows none.
- `direction`: Whether they are below each other or beside each other.
- `style`: The style of the checkboxes, over `HyperThemeData.checkboxStyle`.

API: [HyperCheckboxGroup](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is a Tab stop, the one for all of them first. Space checks or clears it.
- **Screen readers.** The group is read with its question and its help or error. Each box is read with its label and whether it is checked, and the one for all as mixed while only some are.
- **Direction and type.** Each box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
