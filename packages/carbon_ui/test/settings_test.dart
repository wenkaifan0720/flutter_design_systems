// Settings on a desk: Appearance and Motion stand side by side, each at
// its readable width and on the page title's start edge, with one column
// below them; on a tablet and a phone every group stays in one column.
// The package's gallery offers no ink (it wears Carbon's own blue); the
// six inks are on the docs site.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

import '../example/lib/everyday_screens.dart';

Future<void> _pump(WidgetTester tester, double width, Brightness b) async {
  tester.view.physicalSize = Size(width, width < 600 ? 844 : 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    everydayScreens
        .firstWhere((s) => s.id == 'settings')
        .app(b, TextDirection.ltr),
  );
  await tester.pumpAndSettle();
}

// The card a field's label stands in.
Rect _card(WidgetTester tester, String label) => tester.getRect(
  find.ancestor(of: find.text(label), matching: find.byType(CarbonCard)).first,
);

Rect _header(WidgetTester tester, String text) =>
    tester.getRect(find.widgetWithText(CarbonSectionHeader, text));

Rect _group(WidgetTester tester, String header) =>
    tester.getRect(find.widgetWithText(CarbonListGroup, header));

void main() {
  for (final b in Brightness.values) {
    testWidgets('at 1440 by ${b.name}, Appearance and Motion side by side', (
      tester,
    ) async {
      await _pump(tester, 1440, b);
      final title = tester.getRect(find.text('Settings').last);
      final look = _card(tester, 'Theme');
      final effects = _group(tester, 'Motion');
      // Side by side, tops level, Motion after Appearance.
      expect(effects.top, _header(tester, 'Appearance').top);
      expect(effects.left, greaterThan(look.right));
      // Each at its readable width.
      for (final card in [look, effects]) {
        expect(card.width, inInclusiveRange(440, 520));
      }
      // The groups' boxes on one edge, the content column's; the page title
      // 16 in from the bar's start (Carbon's header name), the bar spanning
      // the column with its margins.
      final edge = look.left;
      expect(_header(tester, 'Appearance').left, closeTo(edge, 1));
      expect(
        title.left,
        closeTo(edge - CarbonSpacing.pageMargin(1440) + 16, 1),
      );
      // One column below both, on the same edge.
      final reading = _group(tester, 'Reading');
      final motion = _group(tester, 'Motion');
      expect(reading.top, greaterThan(look.bottom));
      expect(reading.top, greaterThan(motion.bottom));
      expect(reading.left, closeTo(edge, 1));
      expect(_card(tester, 'Daily goal').left, closeTo(edge, 1));
    });
  }

  for (final width in const [390.0, 768.0]) {
    testWidgets('at ${width.toInt()}, one column', (tester) async {
      await _pump(tester, width, Brightness.light);
      final look = _card(tester, 'Theme');
      final effects = _group(tester, 'Motion');
      expect(effects.top, greaterThan(look.bottom));
      expect(effects.left, look.left);
      expect(effects.width, look.width);
    });
  }

  testWidgets("the package's gallery offers no ink: it wears Carbon's own "
      'blue (the six inks are on the docs site)', (tester) async {
    await _pump(tester, 1440, Brightness.light);
    expect(find.byType(CarbonRadioGroup<RawNamedPalette>), findsNothing);
    expect(
      CarbonTheme.of(tester.element(find.text('Theme').first))
          .colors
          .interactive,
      CarbonColors.light.interactive,
    );
  });
}
