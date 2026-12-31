// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => KeycapApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => KeycapMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          RawMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => KeycapButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => KeycapSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      valueText: (v) => '${v.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => KeycapReorderableList<String>(
      items: items,
      title: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => KeycapSwipeActions(
      endActions: [RawSwipeAction(label: action, onPressed: onAction)],
      child: KeycapListTile(
        title: Text(title),
        subtitle: const Text('Unread'),
        onTap: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          KeycapProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          KeycapSpinner(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          KeycapButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => KeycapCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => KeycapSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => KeycapListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'stepper': (act) => KeycapStepper(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
