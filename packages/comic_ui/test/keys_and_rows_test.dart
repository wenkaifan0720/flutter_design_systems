// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/services.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => ComicApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => ComicMenuAnchor<String>(
      items: [for (final sort in items) ComicMenuItem(sort, sort)],
      builder: (_, open) =>
          ComicButton(onPressed: open, child: const Text('Sort files')),
      onSelected: onChosen,
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => ComicSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => ComicReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      shrinkWrap: true,
      itemBuilder: (context, stop) => ComicListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        semanticLabel: '$stop, make first',
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => ComicSwipeActions(
      endActions: [RawSwipeAction(label: action, onPressed: onAction)],
      child: ComicListTile(
        title: Text(title),
        subtitle: const Text('Unread'),
        semanticLabel: '$title, unread',
        onTap: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          ComicLinearProgressIndicator(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          ComicCircularProgressIndicator(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => ComicButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => ComicCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => ComicSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => ComicListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) =>
          ComicNumberField(value: 2, onChanged: (_) => act()),
    },
    keys: const {'number field': LogicalKeyboardKey.space},
  );
}
