// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => RetroDesktopApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => RetroDesktopMenuAnchor<String>(
      items: [for (final sort in items) RetroDesktopMenuItem(sort, sort)],
      builder: (_, open) =>
          RetroDesktopButton(const Text('Sort files'), onPressed: open),
      onSelected: onChosen,
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => RetroDesktopSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => RetroDesktopReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => RetroDesktopListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        semanticLabel: '$stop, make first',
        onPressed: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          RetroDesktopLinearProgressIndicator(value: value, label: Text(label)),
      'a ring': (value, label) => RetroDesktopCircularProgressIndicator(
        value: value,
        semanticLabel: label,
      ),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => RetroDesktopButton(const Text('Send'), onPressed: act),
      'checkbox': (act) => RetroDesktopCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => RetroDesktopSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          RetroDesktopListTile(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => RetroDesktopNumberField(
        value: 2,
        onChanged: (_) => act(),
        labelText: 'Guests',
      ),
    },
  );
}
