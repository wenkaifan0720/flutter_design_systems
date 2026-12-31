// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => LacquerApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => LacquerMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          LacquerMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
      builder: (_, toggle, open) =>
          LacquerButton(onPressed: toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => LacquerSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => LacquerReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => LacquerListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => LacquerSwipeRow(
      endActions: [
        LacquerSwipeAction(label: Text(action), onPressed: onAction),
      ],
      child: LacquerListTile(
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
          LacquerProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          LacquerSpinner(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          LacquerButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => LacquerCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => LacquerSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => LacquerListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => LacquerNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
