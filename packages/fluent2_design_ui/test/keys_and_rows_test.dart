// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => Fluent2App(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => Builder(
      builder: (anchor) => Fluent2Button(
        onPressed: () async {
          final to = await Fluent2Menu.show<String>(
            anchor,
            semanticLabel: 'Sort files',
            items: [for (final sort in items) Fluent2MenuItem(sort, sort)],
          );
          if (to != null) onChosen(to);
        },
        child: const Text('Sort files'),
      ),
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => Fluent2Slider(
      value: value,
      max: 100,
      step: 5,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => Fluent2ReorderableListView<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      shrinkWrap: true,
      itemBuilder: (context, stop) => Fluent2ListItem(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => Fluent2SwipeActions(
      trailing: [
        Fluent2SwipeAction(
          label: action,
          icon: const Icon(Fluent2Icons.archive),
          onPressed: onAction,
        ),
      ],
      child: Fluent2ListItem(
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
          Fluent2ProgressBar(value: value, label: Text(label)),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          Fluent2Button(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => Fluent2Checkbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => Fluent2Switch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => Fluent2ListItem(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => Fluent2SpinButton(
        value: 2,
        onChanged: (_) => act(),
        semanticLabel: 'Guests',
      ),
    },
  );
}
