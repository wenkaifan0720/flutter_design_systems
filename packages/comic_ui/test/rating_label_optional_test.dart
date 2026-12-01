// A rating always has a name. Inside a labelled form field it needs none of its
// own: the field's label is its name. Alone, with no semanticLabel, it is named
// with ui_core's ratingLabel, the reader's word for "Rating".
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

const _at = ValueKey('at');

Future<void> _pump(WidgetTester t, Widget child) async {
  await t.pumpWidget(
    MaterialApp(
      builder: (context, app) => ComicHost(child: app!),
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
  testWidgets("a rating in a labelled field takes the field's label", (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      ComicFormField(
        const Text('Score'),
        child: ComicRating(value: 3, onChanged: (_) {}),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Score'), 1, reason: '$heard');
    handle.dispose();
  });

  testWidgets("alone and unnamed, a rating is named in the reader's word", (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await _pump(t, ComicRating(value: 3, onChanged: (_) {}));
    expect(_times(_heard(t), 'Rating'), 1, reason: '${_heard(t)}');
    await _pump(
      t,
      Builder(
        builder: (context) => Localizations.override(
          context: context,
          locale: const Locale('de'),
          delegates: const [RawWidgetsLocalizations.delegate],
          child: ComicRating(value: 3, onChanged: (_) {}),
        ),
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Bewertung'), 1, reason: '$heard');
    expect(_times(heard, 'Rating'), 0, reason: '$heard');
    handle.dispose();
  });

  testWidgets('a rating given a name is heard by it alone', (t) async {
    final handle = t.ensureSemantics();
    await _pump(
      t,
      ComicRating(
        semanticLabel: 'Rate this issue',
        value: 3,
        onChanged: (_) {},
      ),
    );
    final heard = _heard(t);
    expect(_times(heard, 'Rate this issue'), 1, reason: '$heard');
    expect(_times(heard, 'Rating'), 0, reason: '$heard');
    handle.dispose();
  });
}
