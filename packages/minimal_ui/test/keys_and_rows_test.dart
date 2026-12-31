// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:minimal_ui/minimal_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => MinimalApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => MinimalMenu.button(
      const SizedBox(width: 14, height: 14),
      text: const Text('Sort'),
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          MinimalMenuItem(sort, onPressed: () => onChosen(sort)),
      ],
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => MinimalSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => MinimalReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => MinimalListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => MinimalSwipeActions(
      trailing: [MinimalSwipeAction(action, onPressed: onAction)],
      child: MinimalListTile(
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
          MinimalLinearProgressIndicator(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          MinimalCircularProgressIndicator(value: value, semanticLabel: label),
    },
  );
}
