// Two plain segments side by side have a hairline between them; without
// it "Low" and "Normal" read as one label. The chosen plaque is its own
// edge, so no hairline stands beside it.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

enum _P { low, normal, high }

void main() {
  final theme = LacquerThemeData.light();

  Future<Finder> pump(WidgetTester tester, _P value, TextDirection dir) async {
    await tester.pumpWidget(
      LacquerApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        home: Directionality(
          textDirection: dir,
          child: LacquerScreen(
            body: LacquerSegmentedButton<_P>(
              semanticLabel: 'Priority',
              value: value,
              onChanged: (_) {},
              segments: [
                for (final p in _P.values)
                  LacquerSegment(value: p, label: Text(p.name)),
              ],
            ),
          ),
        ),
      ),
    );
    return find.byWidgetPredicate(
      (w) => w.runtimeType.toString() == '_SegmentRuns',
    );
  }

  // The full-height hairlines the segments' row paints, in global x.
  List<double> seams(WidgetTester tester, Finder runs) {
    final box = tester.getRect(runs);
    final out = <double>[];
    expect(
      runs,
      paints..everything((method, args) {
        if (method == #drawRect && args.length == 2) {
          final r = args[0] as Rect;
          final p = args[1] as Paint;
          // The paint keeps 8 bits a channel: compare as those.
          if (p.color.toARGB32() == theme.colors.line.toARGB32() &&
              r.width == theme.stroke &&
              r.height == box.height) {
            out.add(r.center.dx + box.left);
          }
        }
        return true;
      }),
    );
    return out;
  }

  for (final dir in TextDirection.values) {
    testWidgets('a hairline between two plain segments (${dir.name})', (
      tester,
    ) async {
      final runs = await pump(tester, _P.high, dir);
      final low = tester.getRect(find.text('low'));
      final normal = tester.getRect(find.text('normal'));
      final between = dir == TextDirection.ltr
          ? (low.right + normal.left) / 2
          : (normal.right + low.left) / 2;
      final found = seams(tester, runs);
      expect(found, hasLength(1));
      expect(found.single, closeTo(between, 8));
    });
  }

  testWidgets('none beside the chosen plaque', (tester) async {
    final runs = await pump(tester, _P.normal, TextDirection.ltr);
    expect(seams(tester, runs), isEmpty);
  });
}
