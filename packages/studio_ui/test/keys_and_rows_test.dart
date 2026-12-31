// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => StudioApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => StudioMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          StudioMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
      builder: (_, toggle, open) =>
          StudioButton(const Text('Sort files'), onPressed: toggle),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => StudioFader(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => StudioReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => StudioListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => StudioSwipeRow(
      endActions: [StudioSwipeAction(label: Text(action), onPressed: onAction)],
      child: StudioListTile(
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
          StudioProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          StudioLampRing(lit: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => StudioButton(const Text('Send'), onPressed: act),
      'checkbox': (act) => StudioCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => StudioSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => StudioListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'stepper': (act) => StudioStepper(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
