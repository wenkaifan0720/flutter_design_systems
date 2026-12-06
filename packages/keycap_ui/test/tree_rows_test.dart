// A tree's row is a finger's target at least (40 tall) at every density and
// grows with its words; its disclosure is a 40 square at the least. At
// compact density (a desktop's) the rows stood 36 tall, the disclosure 36 wide.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core/ui_core.dart';

const _children = <String, List<String>>{
  'Projects': ['Website', 'Mobile app'],
  'Website': ['Brief.pdf'],
};

Future<void> _tree(WidgetTester tester, {required double scale}) async {
  tester.view
    ..physicalSize = const Size(900, 700)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeycapApp(
      density: RawDensity.compact,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: Center(
            child: SizedBox(
              key: const Key('view'),
              width: 320,
              height: 600,
              child: Builder(
                builder: (context) {
                  final c = RawTreeController<String>(
                    roots: const ['Projects', 'Archive'],
                    childrenOf: (n) => _children[n] ?? const [],
                    expanded: const ['Projects', 'Website'],
                  );
                  addTearDown(c.dispose);
                  return KeycapTree<String>(controller: c, labelOf: (n) => n);
                },
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The row a label stands in: the nearest box above it as wide as the tree.
Rect _rowOf(WidgetTester tester, String label) {
  final view = tester.getRect(find.byKey(const Key('view')));
  RenderObject? o = tester.renderObject(find.text(label));
  while (o != null) {
    if (o is RenderBox && o.hasSize && o.size.width >= view.width - 0.5) {
      return o.localToGlobal(Offset.zero) & o.size;
    }
    o = o.parent;
  }
  throw StateError('no row for $label');
}

void main() {
  setUpAll(keycapLoadFonts);

  for (final scale in [1.0, 2.0]) {
    testWidgets(
      'at ${(scale * 100).round()}% text every row is 40 at least and '
      'holds its words, the disclosure a 40 square',
      (tester) async {
        await _tree(tester, scale: scale);
        expect(tester.takeException(), isNull);
        for (final label in [
          'Projects',
          'Website',
          'Brief.pdf',
          'Mobile app',
          'Archive',
        ]) {
          final row = _rowOf(tester, label);
          final words = tester.getRect(find.text(label));
          expect(row.height, greaterThanOrEqualTo(40), reason: label);
          expect(
            words.height,
            lessThanOrEqualTo(row.height + 0.5),
            reason: label,
          );
        }
        // A disclosure: the first GestureDetector above the hinge's glyph.
        final hinge = find.byWidgetPredicate(
          (w) => w.runtimeType.toString() == '_Hinge',
        );
        final target = tester.getRect(
          find
              .ancestor(of: hinge.first, matching: find.byType(GestureDetector))
              .first,
        );
        expect(target.width, greaterThanOrEqualTo(40));
        expect(target.height, greaterThanOrEqualTo(40));
      },
      variant: const TargetPlatformVariant({TargetPlatform.macOS}),
    );
  }
}
