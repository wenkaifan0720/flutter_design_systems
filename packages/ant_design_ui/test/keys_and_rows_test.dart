// The slider's keys, and what a screen reader can do with a row.
import 'package:ant_design_ui/ant_design_ui.dart';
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
}
