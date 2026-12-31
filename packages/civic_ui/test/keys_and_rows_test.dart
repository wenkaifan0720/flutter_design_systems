// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => CivicApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => CivicMenu<String>(
      semanticLabel: 'Sort order',
      items: [
        for (final sort in items) CivicMenuItem(value: sort, label: sort),
      ],
      onSelected: onChosen,
      builder: (context, anchor) => CivicButton.secondary(
        expand: false,
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => CivicSlider(
      labelText: 'Volume',
      value: value,
      max: 100,
      divisions: 20,
      valueLabel: (v) => 'Volume ${v.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => CivicReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => CivicSwipeActions(
      menuLabel: 'Actions for $title',
      endActions: [CivicSwipeAction(label: action, onPressed: onAction)],
      child: CivicListRow(title: Text(title), subtitle: const Text('Unread')),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          CivicProgressBar(value: value, label: Text(label)),
    },
  );
}
