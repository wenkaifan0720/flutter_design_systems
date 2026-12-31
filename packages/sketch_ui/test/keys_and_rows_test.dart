// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => SketchApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => SketchMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          SketchMenuItem(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, toggle, open) =>
          SketchButton(onPressed: toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => SketchSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => SketchReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      shrinkWrap: true,
      onReorder: onReorder,
      itemBuilder: (context, stop) => SketchListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => SketchSwipeRow(
      endActions: [SketchSwipeAction(label: action, onPressed: onAction)],
      child: SketchListTile(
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
          SketchProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          SketchSpinner(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          SketchButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => SketchCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => SketchSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => SketchListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => SketchNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
