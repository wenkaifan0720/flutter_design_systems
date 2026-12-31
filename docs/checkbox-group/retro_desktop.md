# Checkbox group in Retro Desktop

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/retro_desktop.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/retro_desktop.md) for a single yes or no.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose alerts

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
        RetroDesktopCheckboxGroup<String>(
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
  const RetroDesktopApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `labelText`: The title.
- `helperText`: The help text under it.
- `errorText`: The error text under it; the checkboxes are then shown as wrong.
- `options`: The options.
- `labelOf`: Returns the label of an option.
- `value`: The checked options, if you keep the state yourself; null lets it keep its own.
- `onChanged`: Called with the checked options; null disables all of them.
- `selectAllLabel`: The label of the checkbox that checks all or none, such as "Select all"; null shows none.
- `direction`: Whether the checkboxes are below or beside each other.

API: [RetroDesktopCheckboxGroup](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is its own Tab stop, the select-all box first; Space checks or clears the focused box.
- **Screen readers.** The group reads its legend, then its help or error, and is marked invalid while the error shows. Each box reads its label and checked state; the select-all box reads mixed while only some boxes are checked.
- **Direction and type.** Boxes sit at the start of their labels and move to the right in right-to-left text. At 200% text long labels wrap beside their box.
