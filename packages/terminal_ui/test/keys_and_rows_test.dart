// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => TermApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => TermMenu(
      semanticLabel: 'Sort files',
      anchorBuilder: (_, a) =>
          TermButton(label: const Text('Sort files'), onPressed: a.toggle),
      items: [
        for (final sort in items)
          TermMenuItem(label: Text(sort), onPressed: () => onChosen(sort)),
      ],
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => TermSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => TermReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      shrinkWrap: true,
      onReorder: onReorder,
      itemBuilder: (context, stop) => TermListTile(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          TermProgressBar(value: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => TermButton(label: const Text('Send'), onPressed: act),
      'checkbox': (act) => TermCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => TermSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => TermListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => TermNumberField(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
