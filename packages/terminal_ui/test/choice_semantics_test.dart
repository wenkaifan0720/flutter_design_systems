// Every choice control in Terminal announces as ui_core's
// RawSegmentedButton does: one choice reads as radios in a group (checked,
// one of a mutually exclusive group), many as toggle buttons (a button that
// is selected or not). The census: TermToggleGroup's one choice (its own
// radios), its many and its one-or-none (RawToggleGroup), and TermChip (a
// toggle of its own, as one of many).
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _host(Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: TermThemeData.dark(),
    child: Center(child: child),
  ),
);

// What a screen reader is told of a choice.
String _said(WidgetTester t, String label) {
  final data = t.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
  final f = data.flagsCollection;
  return [
    'button=${f.isButton}',
    'selected=${f.isSelected}',
    'checked=${f.isChecked}',
    'exclusive=${f.isInMutuallyExclusiveGroup}',
    'toggled=${f.isToggled}',
  ].join(' ');
}

const _options = ['day', 'week'];

void main() {
  setUpAll(loadFaces);

  for (final (name, multi, empty) in [
    ('one choice', false, false),
    ('one choice or none', false, true),
    ('many', true, true),
  ]) {
    testWidgets('TermToggleGroup, $name, reads as RawSegmentedButton', (
      t,
    ) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _host(
          RawSegmentedButton<String>(
            options: _options,
            selected: const {'day'},
            onSelectionChanged: (_) {},
            multiSelectionEnabled: multi,
            emptySelectionAllowed: empty,
            labelOf: (v) => v,
            itemBuilder: (context, value, states) => Text(value),
          ),
        ),
      );
      final want = {for (final v in _options) v: _said(t, v)};
      await t.pumpWidget(
        _host(
          TermToggleGroup<String>(
            options: _options,
            selected: const {'day'},
            onSelectionChanged: (_) {},
            multiSelectionEnabled: multi,
            emptySelectionAllowed: empty,
            labelOf: (v) => v,
          ),
        ),
      );
      for (final v in _options) {
        expect(_said(t, v), want[v], reason: v);
      }
      semantics.dispose();
    });
  }

  for (final on in [true, false]) {
    testWidgets('TermChip(selected: $on) reads as one of many in a '
        'RawSegmentedButton', (t) async {
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _host(
          RawSegmentedButton<String>(
            options: const ['failed'],
            selected: on ? const {'failed'} : const {},
            onSelectionChanged: (_) {},
            multiSelectionEnabled: true,
            emptySelectionAllowed: true,
            labelOf: (v) => v,
            itemBuilder: (context, value, states) => Text(value),
          ),
        ),
      );
      final want = _said(t, 'failed');
      await t.pumpWidget(
        _host(
          TermChip(
            label: const Text('failed'),
            selected: on,
            onSelected: (_) {},
          ),
        ),
      );
      expect(_said(t, 'failed'), want);
      semantics.dispose();
    });
  }
}
