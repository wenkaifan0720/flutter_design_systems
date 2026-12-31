// The slider's keys, and what a screen reader can do with a row.
import 'package:ant_design_ui/ant_design_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';

void main() {
  Widget app(Widget home) => AntApp(home: home);

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => AntSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      tooltip: (value) => '${value.round()}%',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => AntReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => AntSwipeAction(
      endActions: [AntSwipeButton(label: action, onPressed: onAction)],
      child: AntListItem(
        title: Text(title),
        description: const Text('Unread'),
        onPressed: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          AntProgress(value: value, semanticLabel: label),
      'a ring': (value, label) =>
          AntProgress.circle(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => AntButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => AntCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => AntSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => AntListItem(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => AntInputNumber(
        value: 2,
        onChanged: (_) => act(),
        labelText: 'Guests',
      ),
    },
  );
}
