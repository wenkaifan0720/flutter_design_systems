// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:spectrum_ui/spectrum_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => SpectrumApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => SpectrumMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          SpectrumMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => SpectrumButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => SpectrumSlider(
      value: value,
      max: 100,
      divisions: 20,
      labelText: 'Volume',
      valueText: '${value.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => SpectrumReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => SpectrumSwipeActions(
      endActions: [SpectrumSwipeAction(label: action, onPressed: onAction)],
      child: SpectrumListTile(
        title: Text(title),
        description: const Text('Unread'),
        onPressed: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          SpectrumProgressBar(value: value, labelText: label),
      'a ring': (value, label) =>
          SpectrumProgressCircle(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          SpectrumButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => SpectrumCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => SpectrumSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          SpectrumListTile(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => SpectrumNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
