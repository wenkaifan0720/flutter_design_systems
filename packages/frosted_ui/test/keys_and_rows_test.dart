// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => FrostedApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => Builder(
      builder: (anchor) => FrostedButton(
        onPressed: () async {
          final to = await FrostedMenu.show<String>(
            anchor,
            semanticLabel: 'Sort files',
            items: [
              for (final sort in items) FrostedMenuItem(sort, Text(sort)),
            ],
          );
          if (to != null) onChosen(to);
        },
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => FrostedSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => FrostedReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      shrinkWrap: true,
      onReorder: onReorder,
      itemBuilder: (context, stop) => FrostedListTile(
        title: Text(stop),
        meta: const Text('Make first'),
        onPressed: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => FrostedSwipeActions(
      trailing: [
        FrostedSwipeAction(
          label: Text(action),
          icon: const Icon(FrostedGlyphs.file),
          onPressed: onAction,
        ),
      ],
      child: FrostedListTile(
        title: Text(title),
        meta: const Text('Unread'),
        onPressed: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          FrostedLinearProgressIndicator(value: value, label: label),
      'a ring': (value, label) =>
          FrostedCircularProgressIndicator(value: value, label: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          FrostedButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => FrostedCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => FrostedSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          FrostedListTile(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => FrostedNumberField(
        value: 2,
        onChanged: (_) => act(),
        labelText: 'Guests',
      ),
    },
  );
}
