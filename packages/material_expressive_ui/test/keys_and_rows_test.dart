// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:flutter/services.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => ExpressiveApp(home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => ExpressiveMenu(
      label: 'Sort files',
      builder: (_, menu) => ExpressiveFilledButton(
        onPressed: menu.toggle,
        child: const Text('Sort files'),
      ),
      entries: [
        for (final sort in items)
          ExpressiveMenuRadioItem(
            Text(sort),
            selected: false,
            onSelected: () => onChosen(sort),
          ),
      ],
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => ExpressiveSlider(
      value: value,
      max: 100,
      steps: 19,
      semanticLabel: 'Volume',
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => ExpressiveReorderableListView(
      itemCount: items.length,
      onReorder: onReorder,
      itemBuilder: (context, i) => ExpressiveListTile(
        key: ValueKey(items[i]),
        title: Text(items[i]),
        subtitle: const Text('Make first'),
        onTap: () {},
        trailing: ExpressiveReorderHandle(index: i),
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => ExpressiveSwipeActions(
      trailing: [
        ExpressiveSwipeAction(
          label: Text(action),
          icon: const Icon(ExpressiveSymbols.archive),
          onPressed: onAction,
        ),
      ],
      child: ExpressiveListTile(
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
          ExpressiveLinearProgressIndicator(value: value, semanticLabel: label),
      'a ring': (value, label) => ExpressiveCircularProgressIndicator(
        value: value,
        semanticLabel: label,
      ),
      'a shape': (value, label) =>
          ExpressiveLoadingIndicator(progress: value, semanticLabel: label),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) =>
          ExpressiveFilledButton(onPressed: act, child: const Text('Send')),
      'checkbox': (act) => ExpressiveCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => ExpressiveSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) =>
          ExpressiveListTile(title: const Text('Letters'), onTap: act),
    },
    again: {
      'number field': (act) => ExpressiveNumberField(
        value: 2,
        onChanged: (_) => act(),
        labelText: 'Guests',
      ),
    },
    // Its plus and minus are buttons.
    keys: const {'number field': LogicalKeyboardKey.space},
  );
}
