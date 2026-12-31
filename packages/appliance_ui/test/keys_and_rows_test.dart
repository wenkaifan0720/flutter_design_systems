// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => ApplianceApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => ApplianceMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          RawMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => ApplianceButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => ApplianceSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (v) => '${v.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => ApplianceReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      title: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => ApplianceSwipeActions(
      endActions: [
        ApplianceSwipeAction(label: Text(action), onPressed: onAction),
      ],
      child: ApplianceListTile(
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
          ApplianceProgressBar(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          ApplianceProgressRing(value: value, semanticLabel: label),
    },
  );
}
