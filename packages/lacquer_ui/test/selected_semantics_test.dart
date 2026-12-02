// A Lacquer icon button that is on (a toggled tool) and a list's chosen row
// tell a screen reader they are selected and stay buttons, as ui_core's
// toggle buttons and the family's chosen rows say it; an icon button that is
// off and a row not chosen say nothing of it, as a plain button.
import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import 'support/host.dart';

// Whether the part [label] names is a button, and whether it says it is
// chosen (isTrue), not chosen (isFalse) or nothing of it (none), or toggled.
(bool, Tristate, Tristate) _said(WidgetTester t, String label) {
  final f = t
      .getSemantics(find.bySemanticsLabel(label))
      .getSemanticsData()
      .flagsCollection;
  return (f.isButton, f.isSelected, f.isToggled);
}

void main() {
  for (final on in const [true, false]) {
    testWidgets('LacquerIconButton ${on ? 'on' : 'off'}: a button that '
        '${on ? 'reads selected' : 'says nothing of it'}', (t) async {
      final semantics = t.ensureSemantics();
      await pumpLacquer(
        t,
        LacquerIconButton(
          icon: const SizedBox.square(dimension: 16),
          semanticLabel: 'Bold',
          onPressed: () {},
          selected: on,
        ),
      );
      expect(_said(t, 'Bold'), (
        true,
        on ? Tristate.isTrue : Tristate.none,
        Tristate.none,
      ));
      semantics.dispose();
    });

    testWidgets('LacquerListTile ${on ? 'chosen' : 'not chosen'}: a button '
        'that ${on ? 'reads selected' : 'says nothing of it'}', (t) async {
      final semantics = t.ensureSemantics();
      await pumpLacquer(
        t,
        LacquerListTile(
          title: const Text('Fiction'),
          onTap: () {},
          selected: on,
        ),
      );
      expect(_said(t, 'Fiction'), (
        true,
        on ? Tristate.isTrue : Tristate.none,
        Tristate.none,
      ));
      semantics.dispose();
    });
  }
}
