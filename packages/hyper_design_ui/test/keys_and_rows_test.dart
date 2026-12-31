// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => HyperApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => HyperMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          HyperMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => HyperButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => HyperSlider(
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
    list: (items, onReorder) => HyperReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => HyperSwipeActions(
      endActions: [HyperSwipeAction(label: action, onPressed: onAction)],
      child: HyperListTile(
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
          HyperProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => HyperButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => HyperCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => HyperSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => HyperListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => HyperNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
