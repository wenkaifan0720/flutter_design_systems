# Switch: `SpectrumSwitch`

A switch turns one setting on or off, at once.

**Use it** for a setting that needs no Save button, such as reminders.

**Use instead:**

- [`SpectrumCheckbox`](checkbox.md) for a choice in a form that is sent later.
- [`SpectrumRadioGroup`](radio-group.md) for a setting with more than two answers.

## How it is made

`SpectrumSwitch(…)`

- `required bool value`: Whether it is on.
- `required ValueChanged<bool>? onChanged`: Called with the new value; null disables it.
- `Widget? label`: The label.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool? emphasized`: Whether it has the accent colour while it is on, instead of black; when null, as in its form.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Set reminders

Turn reminders on, then off. The text below says which it is.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SetReminders extends StatefulWidget {
  const SetReminders({super.key});
  @override
  State<SetReminders> createState() => _SetRemindersState();
}

class _SetRemindersState extends State<SetReminders> {
  bool reminders = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SpectrumSwitch(
          label: const Text('Reminders'),
          value: reminders,
          onChanged: (next) => setState(() => reminders = next),
        ),
        const SizedBox(height: 12),
        Text(reminders ? 'Reminders on' : 'Reminders off'),
      ],
    ),
  );
}
```
