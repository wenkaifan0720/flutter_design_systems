// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => GlossApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => GlossMenu(
      semanticLabel: 'Sort files',
      items: [
        for (final sort in items)
          GlossMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
      builder: (_, toggle, open) =>
          GlossButton(onPressed: toggle, child: const Text('Sort files')),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => GlossSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => GlossReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => GlossListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => GlossSwipeRow(
      endActions: [GlossSwipeAction(label: Text(action), onPressed: onAction)],
      child: GlossListTile(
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
          GlossProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => GlossButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => GlossCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => GlossSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => GlossListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'stepper': (act) => GlossStepper(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
