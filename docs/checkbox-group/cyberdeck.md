# Checkbox group in Cyberpunk

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cyberdeck.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cyberdeck.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/cyberdeck.md) for a single yes or no.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose alerts

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckCheckboxGroup<String>(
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
  const CyberdeckApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `helperText`: The help text under it.
- `errorText`: The error text under it, in place of `helperText`.
- `options`: The options in their order.
- `labelOf`: The label of an option.
- `value`: The options that are on; null lets it keep its own state.
- `onChanged`: Called with the options that are on; null disables all of them.
- `selectAllLabel`: The label of a checkbox that turns all on or off; null shows none.

API: [CyberdeckCheckboxGroup](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is a Tab stop, the one for all of them first. Space checks or clears it.
- **Screen readers.** The group is read with its question and its help or error. Each box is read with its label and whether it is checked, and the one for all as mixed while only some are.
- **Direction and type.** Each box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
