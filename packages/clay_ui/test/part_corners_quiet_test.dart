// A Clay part keeps its own corners for an app's corners that differ (a
// face takes one radius) and draws a square step square, without a word in
// a debug build.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

double _radius(WidgetTester tester, Key key) => tester
    .widget<ClaySurface>(
      find
          .descendant(of: find.byKey(key), matching: find.byType(ClaySurface))
          .first,
    )
    .decoration
    .radius;

void main() {
  testWidgets('mixed corners leave a card its own; a square step is square; '
      'debug says nothing', (tester) async {
    final lines = <String>[];
    final was = debugPrint;
    debugPrint = (message, {wrapWidth}) => lines.add(message ?? '');
    const cut = ClayStyle(
      corners: WidgetStatePropertyAll(
        RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
      ),
    );
    const square = ClayStyle(
      corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.none)),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ClayTheme(
          data: ClayThemeData.clay(Brightness.light),
          child: const Column(
            children: [
              ClayCard(
                key: Key('cut'),
                style: cut,
                child: SizedBox(width: 100, height: 40),
              ),
              ClayCard(
                key: Key('square'),
                style: square,
                child: SizedBox(width: 100, height: 40),
              ),
            ],
          ),
        ),
      ),
    );
    expect(_radius(tester, const Key('cut')), 24);
    expect(_radius(tester, const Key('square')), 0);
    debugPrint = was;
    expect(lines.where((l) => l.contains('corner')), isEmpty);
  });
}
