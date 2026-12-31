// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => PixelApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => PixelMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          PixelMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => PixelButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => PixelSlider(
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
    list: (items, onReorder) => PixelReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => PixelSwipeActions(
      endActions: [PixelSwipeAction(label: action, onPressed: onAction)],
      child: PixelListTile(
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
          PixelProgressBar(value: value, semanticLabel: label),
    },
  );
}
