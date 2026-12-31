// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => NeumorphicApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => Builder(
      builder: (anchor) => NeumorphicButton(
        onPressed: () async {
          final box = anchor.findRenderObject()! as RenderBox;
          final to = await showNeumorphicMenu<String>(
            anchor,
            anchor: box.localToGlobal(Offset.zero) & box.size,
            label: 'Sort files',
            items: [
              for (final sort in items)
                NeumorphicMenuItem(sort, label: Text(sort)),
            ],
          );
          if (to != null) onChosen(to);
        },
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => NeumorphicSlider(
      value: value,
      max: 100,
      divisions: 20,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => NeumorphicReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => NeumorphicListTile(
        title: Text('$stop, make first'),
        onPressed: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => NeumorphicSwipeActions(
      endActions: [RawSwipeAction(label: action, onPressed: onAction)],
      child: NeumorphicListTile(
        title: Text('$title, unread'),
        onPressed: () {},
      ),
    ),
  );

  testProgressBars(
    app: app,
    bars: {
      'a bar': (value, label) =>
          NeumorphicLinearProgressIndicator(value: value, label: Text(label)),
      'a ring': (value, label) => NeumorphicCircularProgressIndicator(
        value: value,
        semanticLabel: label,
      ),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          NeumorphicButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => NeumorphicCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => NeumorphicSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          NeumorphicListTile(title: const Text('Letters'), onPressed: act),
    },
    again: {
      'number field': (act) => NeumorphicNumberField(
        value: 2,
        onChanged: (_) => act(),
        labelText: 'Guests',
      ),
    },
  );
}
