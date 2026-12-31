// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => OneApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => OneMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          OneMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) =>
          OneButton(onPressed: anchor.toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => OneSlider(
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
    list: (items, onReorder) => OneReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => OneSwipeActions(
      endActions: [OneSwipeAction(label: action, onPressed: onAction)],
      child: OneListTile(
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
          OneProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          OneProgressRing(value: value, semanticLabel: label),
    },
  );
}
