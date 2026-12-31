// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => HologramApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => HologramMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          RawMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => HologramButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => HologramSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => HologramReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      shrinkWrap: true,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => HologramSwipeActions(
      endActions: [HologramSwipeAction(label: action, onPressed: onAction)],
      child: HologramListRow(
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
          HologramProgress(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          HologramSpinner(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          HologramButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => HologramCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => HologramSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => HologramListRow(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => HologramNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
