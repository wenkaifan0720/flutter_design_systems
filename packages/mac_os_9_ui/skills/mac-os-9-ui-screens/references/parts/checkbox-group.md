# Checkbox group: `MacOs9CheckboxGroup`

A checkbox group is one question with several answers, any number of which can be chosen.

**Use it** for a short list of answers that can all be in view.

**Use instead:**

- [`MacOs9RadioGroup`](radio-group.md) when only one answer can be chosen.
- [`MacOs9TagInput`](multi-select.md) for a list too long to show.
- [`MacOs9Checkbox`](checkbox.md) for a single yes or no.

## How it is made

`MacOs9CheckboxGroup<T>(…)`

- `required List<T> options`: The answers.
- `required String Function(T) labelOf`: The label of an answer.
- `required Set<T> value`: Those that are checked.
- `required ValueChanged<Set<T>>? onChanged`: Called with those that are checked now.
- `bool Function(T)? isEnabled`: Says which answers can be changed; null says all.
- `Axis direction = Axis.vertical`: Whether the boxes stand under each other or side by side.
- `String? labelText`: The question, above the boxes.
- `String? helperText`: What helps to answer, in small letters under the boxes.
- `String? errorText`: What is wrong with the answer, in red under the boxes.
- `String? selectAllLabel`: The label of a box that checks all others, which stand indented under it.

## Choose alerts

Orders starts checked. Check All alerts to check every box, then clear it to clear them all; while only some boxes are checked it shows a mixed state. Clear every box and the group asks you to choose at least one.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9CheckboxGroup<String>(
          labelText: 'Send me alerts about',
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
  );
}
```
