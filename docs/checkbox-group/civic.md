# Checkbox group in Civic

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/civic.md) when only one answer can be chosen.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/civic.md) for a list too long to show.
- [Checkbox](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox/civic.md) for a single yes or no.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Choose alerts

Civic shows the error on the group, as GOV.UK does, and not on each box.

```dart
import 'package:civic_ui/civic_ui.dart';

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
        CivicCheckboxGroup<String>(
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
  const CivicApp(
    home: Center(child: ChooseAlerts()),
  ),
);
```

## Parameters

- `labelText`: The question.
- `helperText`: The help text under the question.
- `errorText`: The error text; null when there is no error.
- `options`: The options, in order.
- `labelOf`: The label of an option.
- `value`: The checked options; when null, the group keeps them itself.
- `onChanged`: Called with the checked options; null disables all of them.
- `selectAllLabel`: The label of a checkbox above the options that checks all of them; null shows none.

API: [CivicCheckboxGroup](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicCheckboxGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** Each box is a Tab stop, the one for all of them first. Space checks or clears it.
- **Screen readers.** The group is read with its question and its help or error. Each box is read with its label and whether it is checked, and the one for all as mixed while only some are.
- **Direction and type.** Each box is at the start of its label, on the right in right-to-left text. Long labels wrap beside it.
