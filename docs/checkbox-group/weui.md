# Checkbox group in WeUI

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/weui.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/weui.md) for a single yes or no.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose alerts

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          WeCheckboxGroup<String>(
            legendText: 'Send me alerts about',
            helperText: 'Choose at least one.',
            errorText: alerts.isEmpty ? 'Choose at least one alert.' : null,
            options: options,
            selectAllLabel: 'All alerts',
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
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `options`: The choices.
- `labelOf`: The words of a choice.
- `value`: What is on.
- `onChanged`: Called with what is on after a press; null turns the group off.
- `isEnabled`: Whether a choice can be used; all can when null.
- `legendText`: The group's name.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `required`: Whether at least one has to be on.
- `selectAllLabel`: The words of a checkbox over the others that turns all on or off.
- `direction`: Under each other, or in lines.

API: [WeCheckboxGroup](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
