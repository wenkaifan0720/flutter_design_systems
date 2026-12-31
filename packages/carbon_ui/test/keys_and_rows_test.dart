// The slider's keys, and what a screen reader can do with a row.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';

void main() {
  Widget app(Widget home) => CarbonApp(home: home);

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => CarbonSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => CarbonReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      shrinkWrap: true,
      onReorder: onReorder,
      itemBuilder: (context, stop) => CarbonListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => CarbonSwipeRow(
      endActions: [CarbonSwipeAction(label: action, onPressed: onAction)],
      child: CarbonListTile(
        title: Text(title),
        subtitle: const Text('Unread'),
        onTap: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) => CarbonProgressBar(value: value, label: label),
      'a ring': (value, label) =>
          CarbonSpinner(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          CarbonButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => CarbonCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => CarbonSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => CarbonListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => CarbonNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
