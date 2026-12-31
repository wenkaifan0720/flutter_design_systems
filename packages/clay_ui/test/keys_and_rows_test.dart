// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => ClayApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => ClayMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          ClayMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
      builder: (_, toggle, open) =>
          ClayButton(onPressed: toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => ClaySlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => ClayReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => ClayListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => ClaySwipeRow(
      endActions: [ClaySwipeAction(label: Text(action), onPressed: onAction)],
      child: ClayListTile(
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
          ClayProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          ClayProgressRing(value: value, semanticLabel: label),
    },
  );
}
