import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => TermApp(home: home),
  controls: {
    'radios': () => RadioGroup<String>(
      groupValue: 'Pickup',
      onChanged: (_) {},
      child: RawRadioGroupTraversal<String>(
        child: TermFieldset(
          labelText: 'Delivery method',
          children: [
            for (final name in const ['Pickup', 'Courier'])
              TermRadio<String>(value: name, label: Text(name)),
          ],
        ),
      ),
    ),
    'segments': () => TermToggleGroup<String>(
      options: const ['Week', 'Month'],
      selected: const {'Week'},
      semanticLabel: 'Reporting period',
      labelOf: (value) => value,
      onSelectionChanged: (_) {},
    ),
  },
);
