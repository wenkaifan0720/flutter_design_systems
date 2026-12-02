// RawCapCenter 2.0 centres a label by its own family: a RawTypefaceScope's
// face, then RawCapCenter.knownCapHeights, then the factor given, then the
// platform face's. This file is the fail-first one: it compiles against
// 1.0.1, where the factor given always won (typeface_test.dart has the rest).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// How far RawCapCenter moves a 17 px label in [family], given [factor]; the test font draws every family alike, so two
// labels move alike exactly when they centre by the same factor.
Future<double> _move(
  WidgetTester tester, {
  required String family,
  required double factor,
}) async {
  final child = Align(
    alignment: Alignment.topLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 10.3),
      child: RawCapCenter(
        capHeightFactor: factor,
        child: SizedBox(
          height: 48,
          child: Text('Hg', style: TextStyle(fontSize: 17, fontFamily: family)),
        ),
      ),
    ),
  );
  await tester.pumpWidget(
    Directionality(textDirection: TextDirection.ltr, child: child),
  );
  return tester.getTopLeft(find.text('Hg')).dy -
      tester.getTopLeft(find.byType(RawCapCenter)).dy;
}

void main() {
  testWidgets("a known family centres by its own capitals, not the factor", (
    tester,
  ) async {
    final inter = await _move(tester, family: 'Inter', factor: 0.5);
    final byInters = await _move(tester, family: 'NoSuchFace', factor: 0.728);
    final byFactor = await _move(tester, family: 'NoSuchFace', factor: 0.5);
    expect(inter, byInters);
    expect(inter, isNot(byFactor));
  });
}
