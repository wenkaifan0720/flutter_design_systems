// A radio group's choice shows its secondary after its words, as
// RadioListTile.secondary does (a palette's swatches): on their line, right
// after them, silent to a screen reader, and a press on it chooses.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

const _at = ValueKey('at');
const _options = ['Ember', 'Grove', 'Plain'];

Widget _swatches(String option) => Row(
  key: ValueKey('swatches $option'),
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final colour in const [
      Color(0xFFB3123F),
      Color(0xFF2E7D32),
      Color(0xFF1565C0),
    ])
      Padding(
        padding: const EdgeInsetsDirectional.only(end: 2),
        child: SizedBox.square(dimension: 12, child: ColoredBox(color: colour)),
      ),
  ],
);

Widget? _swatchesOf(String option) =>
    option == 'Plain' ? null : _swatches(option);

Future<void> _pump(
  WidgetTester t, {
  TextDirection direction = TextDirection.ltr,
  Widget? Function(String option) secondaryOf = _swatchesOf,
  ValueChanged<String>? onChanged,
}) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      builder: (context, app) => RetroDesktopHost(child: app!),
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: 360,
              child: Semantics(
                key: _at,
                container: true,
                child: RetroDesktopRadioGroup<String>(
                  labelText: 'Palette',
                  options: [
                    for (final option in _options)
                      RetroDesktopRadio(
                        option,
                        option,
                        secondary: secondaryOf(option),
                      ),
                  ],
                  value: 'Ember',
                  onChanged: onChanged ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 600));
}

// The names a screen reader hears under [_at]: a merged node's whole label,
// else each node's own.
List<String> _heard(WidgetTester t) {
  final heard = <String>[];
  void walk(SemanticsNode node) {
    if (node.mergeAllDescendantsIntoThisNode) {
      final label = node.getSemanticsData().label;
      if (label.isNotEmpty) heard.add(label);
      return;
    }
    if (node.label.isNotEmpty) heard.add(node.label);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(t.getSemantics(find.byKey(_at)));
  return heard;
}

int _times(List<String> heard, String words) => heard.fold(
  0,
  (n, name) =>
      n +
      RegExp(
        RegExp.escape(words),
        caseSensitive: false,
      ).allMatches(name).length,
);

void main() {
  testWidgets('a choice shows its swatches right after its words', (t) async {
    await _pump(t);
    for (final option in ['Ember', 'Grove']) {
      final swatches = t.getRect(find.byKey(ValueKey('swatches $option')));
      final words = t.getRect(find.text(option));
      expect(
        swatches.left - words.right,
        inInclusiveRange(0, 16),
        reason: option,
      );
      expect(swatches.center.dy, inInclusiveRange(words.top, words.bottom));
    }
    expect(find.byKey(const ValueKey('swatches Plain')), findsNothing);
  });

  testWidgets('right to left, the swatches come before the words', (t) async {
    await _pump(t, direction: TextDirection.rtl);
    final swatches = t.getRect(find.byKey(const ValueKey('swatches Grove')));
    final words = t.getRect(find.text('Grove'));
    expect(words.left - swatches.right, inInclusiveRange(0, 16));
  });

  testWidgets('a press on the swatches chooses their choice', (t) async {
    String? chosen;
    await _pump(t, onChanged: (option) => chosen = option);
    await t.tap(find.byKey(const ValueKey('swatches Grove')));
    await t.pump();
    expect(chosen, 'Grove');
  });

  testWidgets('a screen reader hears the words alone', (t) async {
    final handle = t.ensureSemantics();
    await _pump(t, secondaryOf: (option) => Text('$option colours'));
    final heard = _heard(t);
    expect(_times(heard, 'colours'), 0, reason: '$heard');
    expect(_times(heard, 'Grove'), 1, reason: '$heard');
    handle.dispose();
  });
}
