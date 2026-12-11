// RawTextMagnifier.filterQuality: Flutter's RawMagnifier samples the
// enlarged text at FilterQuality.high, which smooths a pixel-art lens; a lens
// at another quality enlarges the same spot, as sharp as asked.
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

final _info = ValueNotifier<MagnifierInfo>(
  const MagnifierInfo(
    globalGesturePosition: Offset(120, 200),
    caretRect: Rect.fromLTWH(119, 190, 2, 20),
    fieldBounds: Rect.fromLTWH(20, 180, 300, 40),
    currentLineBoundaries: Rect.fromLTWH(20, 190, 300, 20),
  ),
);

Future<void> _pump(
  WidgetTester tester, {
  FilterQuality? filterQuality,
  MagnifierDecoration? decoration,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: const MediaQueryData(size: Size(400, 600)),
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: Color(0xFF808080))),
            if (filterQuality == null)
              RawTextMagnifier(magnifierInfo: _info, decoration: decoration)
            else
              RawTextMagnifier(
                magnifierInfo: _info,
                decoration: decoration,
                filterQuality: filterQuality,
              ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

// The lens's backdrop filter, as the engine gets it.
String _filter(WidgetTester tester) {
  final filters = [
    for (final layer in tester.layers)
      if (layer case final BackdropFilterLayer backdrop) backdrop.filter,
  ];
  expect(filters, hasLength(1));
  return filters.single.toString();
}

// The lens's border and shadows: where they paint.
Rect _frame(WidgetTester tester) => tester.getRect(
  find.byWidgetPredicate(
    (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
  ),
);

void main() {
  tearDownAll(_info.dispose);
  final lensPlatforms = TargetPlatformVariant.only(TargetPlatform.android)
    ..values.add(TargetPlatform.iOS);

  testWidgets('by default the lens is RawMagnifier, smoothing at high', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.byType(RawMagnifier), findsOneWidget);
    expect(_filter(tester), endsWith('FilterQuality.high)'));
  }, variant: lensPlatforms);

  for (final quality in [
    FilterQuality.none,
    FilterQuality.low,
    FilterQuality.medium,
  ]) {
    testWidgets(
      'at ${quality.name}: the same spot, enlarged as sharp as asked',
      (tester) async {
        await _pump(tester);
        final smooth = _filter(tester);
        final frame = _frame(tester);
        await _pump(tester, filterQuality: quality);
        expect(find.byType(RawMagnifier), findsNothing);
        // The same matrix (focal point, scale and place), at the quality asked.
        expect(
          _filter(tester),
          smooth.replaceFirst('FilterQuality.high)', '$quality)'),
        );
        expect(_frame(tester), frame);
      },
      variant: lensPlatforms,
    );
  }

  testWidgets('the lens keeps its decoration, its opacity and its shape', (
    tester,
  ) async {
    const decoration = MagnifierDecoration(
      opacity: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),
      shadows: [BoxShadow(blurRadius: 3)],
    );
    await _pump(tester, decoration: decoration);
    final frame = _frame(tester);
    await _pump(
      tester,
      filterQuality: FilterQuality.none,
      decoration: decoration,
    );
    expect(_frame(tester), frame);
    final box = tester.widget<DecoratedBox>(
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
      ),
    );
    expect(
      box.decoration,
      const ShapeDecoration(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
        shadows: [BoxShadow(blurRadius: 3)],
      ),
    );
    expect(
      tester.widgetList<Opacity>(find.byType(Opacity)).map((o) => o.opacity),
      everyElement(0.5),
    );
    expect(
      tester.widget<ClipPath>(find.byType(ClipPath)).clipper,
      isA<ShapeBorderClipper>().having(
        (c) => c.shape,
        'shape',
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(8)),
        ),
      ),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('a change of quality repaints the lens', (tester) async {
    await _pump(tester, filterQuality: FilterQuality.none);
    expect(_filter(tester), endsWith('FilterQuality.none)'));
    await _pump(tester, filterQuality: FilterQuality.low);
    expect(_filter(tester), endsWith('FilterQuality.low)'));
    await _pump(tester);
    expect(find.byType(RawMagnifier), findsOneWidget);
    expect(_filter(tester), endsWith('FilterQuality.high)'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('diagnostics name a quality other than high', () {
    String describe(RawTextMagnifier m) {
      final builder = DiagnosticPropertiesBuilder();
      m.debugFillProperties(builder);
      return builder.properties
          .where((p) => !p.isFiltered(DiagnosticLevel.info))
          .map((p) => p.toString())
          .join('\n');
    }

    expect(
      describe(RawTextMagnifier(magnifierInfo: _info)),
      isNot(contains('filterQuality')),
    );
    expect(
      describe(
        RawTextMagnifier(
          magnifierInfo: _info,
          filterQuality: FilterQuality.none,
        ),
      ),
      contains('filterQuality: none'),
    );
  });
}
