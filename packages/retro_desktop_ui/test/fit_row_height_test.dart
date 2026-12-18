// A fit row reports the height it lays out at the width it is given: a
// label that wraps there is two lines tall in its intrinsic height too, so
// an IntrinsicHeight round it neither cuts it nor overflows.
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_parts.dart';
import 'package:ui_core_test/ui_core_test.dart';

/// Shows [part] on a page [width] wide, in [locale], its words at [text] times their size.
Future<void> _show(
  WidgetTester tester,
  Widget part, {
  double width = 390,
  double text = 2,
  Locale locale = const Locale('ar'),
}) async {
  tester.view
    ..physicalSize = Size(width, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    RetroDesktopApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar'), Locale('de')],
      home: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: part,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _label = 'تمت مراجعة الطلب وإرساله';

void main() {
  testWidgets('a wrapped label is its own height inside IntrinsicHeight, '
      'at 390, Arabic, 200%', (tester) async {
    await _show(
      tester,
      const IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: RetroDesktopFitRow(
                fill: 0,
                children: [Text(_label), Text('٩:٤٠')],
              ),
            ),
          ],
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final row = tester.getRect(find.byType(RetroDesktopFitRow));
    final label = tester.getRect(find.text(_label));
    expect(label.height, greaterThan(60), reason: 'it wraps at this width');
    expect(row.height, moreOrLessEquals(label.height, epsilon: 0.5));
    const DesignOverflowCheck(label: 'Retro Desktop')
        .check(tester.element(find.byType(RetroDesktopFitRow)))
        .verify();
  });

  testWidgets('its intrinsic height is the laid-out height at that width', (
    tester,
  ) async {
    await _show(
      tester,
      const Align(
        alignment: AlignmentDirectional.topStart,
        child: SizedBox(
          width: 200,
          child: RetroDesktopFitRow(
            fill: 0,
            align: RetroDesktopFitAlign.baseline,
            children: [Text(_label), Text('٩:٤٠')],
          ),
        ),
      ),
    );
    final box = tester.renderObject<RenderBox>(find.byType(RetroDesktopFitRow));
    expect(box.size.width, 200);
    expect(
      box.getMinIntrinsicHeight(box.size.width),
      moreOrLessEquals(box.size.height),
    );
    expect(
      box.getMaxIntrinsicHeight(box.size.width),
      moreOrLessEquals(box.size.height),
    );
  });
}
