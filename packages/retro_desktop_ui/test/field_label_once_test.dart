// A labelled select is named once: its button says the label, and the label
// drawn over it is silent.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      builder: (context, app) => RetroDesktopHost(child: app!),
      home: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: 360,
            child: Semantics(key: _at, container: true, child: child),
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
  testWidgets('a labelled select is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      RetroDesktopSelect<String>(
        options: const [
          RetroDesktopOption('print', 'Print'),
          RetroDesktopOption('ebook', 'Ebook'),
        ],
        value: 'print',
        onChanged: (_) {},
        labelText: 'Format',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a labelled select with help is heard once', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      RetroDesktopSelect<String>(
        options: const [
          RetroDesktopOption('print', 'Print'),
          RetroDesktopOption('ebook', 'Ebook'),
        ],
        value: 'print',
        onChanged: (_) {},
        labelText: 'Format',
        helperText: 'How the book is sold',
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Format'), 1, reason: '$heard');
    handle.dispose();
  });
}
