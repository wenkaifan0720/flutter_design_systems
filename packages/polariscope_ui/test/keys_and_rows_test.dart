// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => PolariscopeApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => PolariscopeMenu(
      semanticLabel: 'Sort files',
      entries: [
        for (final sort in items)
          PolariscopeMenuEntry(label: sort, onPressed: () => onChosen(sort)),
      ],
      builder: (_, anchor) => PolariscopeButton(
        onPressed: anchor.toggle,
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => PolariscopeSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      semanticFormatterCallback: (value) => '${value.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => PolariscopeReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => PolariscopeSwipeActions(
      endActions: [PolariscopeSwipeAction(label: action, onPressed: onAction)],
      child: PolariscopeListTile(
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
          PolariscopeProgressBar(value: value, semanticLabel: label),
    },
  );
}
