// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => WeApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => WeMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          WeMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) =>
          WeButton(onPressed: anchor.toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => WeSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      label: '${value.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => WeReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => WeSwipeActions(
      endActions: [WeSwipeAction(label: action, onPressed: onAction)],
      child: WeListTile(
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
          WeProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => WeButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => WeCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => WeSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => WeListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => WeNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
