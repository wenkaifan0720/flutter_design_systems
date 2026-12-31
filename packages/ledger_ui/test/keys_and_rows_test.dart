// Letters typed in a menu, the slider's keys, and what a screen reader can do with a row.
import 'package:flutter/services.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/typed_letters.dart';

void main() {
  Widget app(Widget home) => LedgerApp(currency: 'USD', home: home);

  testTypedLetters(
    app: app,
    menu: (items, onChosen) => LedgerMenu<String>(
      onChanged: onChosen,
      semanticLabel: 'Sort order',
      items: [
        for (final sort in items) LedgerMenuItem(value: sort, label: sort),
      ],
    ),
  );

  testSliderKeys(
    app: app,
    slider: (value, onChanged) => LedgerSlider(
      value: value,
      max: 100,
      divisions: 20,
      label: const Text('Volume'),
      onChanged: onChanged,
    ),
  );

  testRowMoves(
    app: app,
    list: (items, onReorder) => LedgerReorderableList<String>(
      items: items,
      labelOf: (stop) => stop,
      onReorder: onReorder,
      itemBuilder: (context, stop) => LedgerRow(
        title: Text(stop),
        subtitle: const Text('Make first'),
        onTap: () {},
      ),
    ),
  );

  testSwipeActions(
    app: app,
    row: (title, action, onAction) => LedgerSwipeActions(
      trailing: [LedgerSwipeAction(action, onPressed: onAction)],
      child: LedgerRow(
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
          LedgerProgressBar(value: value, label: Text(label)),
      'a ring': (value, label) =>
          LedgerProgressRing(value: value, label: Text(label), showValue: true),
    },
  );

  testHeldKeys(
    app: app,
    once: {
      'button': (act) => LedgerButton(const Text('Send'), onPressed: act),
      'checkbox': (act) => LedgerCheckbox(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'switch': (act) => LedgerSwitch(
        value: true,
        onChanged: (_) => act(),
        semanticLabel: 'Remind me',
      ),
      'row': (act) => LedgerRow(title: const Text('Letters'), onTap: act),
    },
    again: {
      'stepper': (act) =>
          LedgerStepper(value: 2, onChanged: (_) => act(), labelText: 'Guests'),
    },
    // Its plus and minus are buttons.
    keys: const {'stepper': LogicalKeyboardKey.space},
  );
}
