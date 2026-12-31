// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => CyberdeckApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => CyberdeckMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          CyberdeckMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
      anchorBuilder: (_, anchor) => CyberdeckButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => CyberdeckSlider(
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
    list: (items, onReorder) => CyberdeckReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => CyberdeckSwipeActions(
      endActions: [RawSwipeAction(label: action, onPressed: onAction)],
      child: CyberdeckListTile(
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
          CyberdeckProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          CyberdeckButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => CyberdeckCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => CyberdeckSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          CyberdeckListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => CyberdeckNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
