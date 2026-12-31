// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => NothingApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => NothingMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          NothingMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => NothingButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => NothingSlider(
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
    list: (items, onReorder) => NothingReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => NothingSwipeActions(
      endActions: [NothingSwipeAction(label: action, onPressed: onAction)],
      child: NothingListTile(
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
          NothingProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          NothingButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => NothingCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => NothingSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => NothingListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => NothingNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
