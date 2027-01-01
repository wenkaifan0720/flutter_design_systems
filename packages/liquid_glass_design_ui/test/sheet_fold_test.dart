import 'dart:async' show unawaited;
import 'dart:ui' show DisplayFeature, DisplayFeatureState, DisplayFeatureType;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A sheet on a screen that folds. Held like a book the screen is two halves, and the sheet stands in one of them, as Apple's does. Half open on a
// table it lies over the fold, and only a hinge that hides a strip of the screen divides it there.
void main() {
  const book = Size(951, 669), table = Size(669, 951);
  const upright = Rect.fromLTWH(455.5, 0, 40, 669),
      level = Rect.fromLTWH(0, 455.5, 669, 40);
  const left = Rect.fromLTRB(0, 0, 455.5, 669),
      right = Rect.fromLTRB(495.5, 0, 951, 669),
      upper = Rect.fromLTRB(0, 0, 669, 455.5),
      lower = Rect.fromLTRB(0, 495.5, 669, 951);
  const content = Key('content'), source = Key('source');

  late BuildContext page;
  late EdgeInsets inside;

  Future<void> show(
    WidgetTester t, {
    required Size size,
    Rect? fold,
    DisplayFeatureType type = DisplayFeatureType.fold,
    DisplayFeatureState state = DisplayFeatureState.postureHalfOpened,
    EdgeInsets padding = EdgeInsets.zero,
    double keyboard = 0,
    TextDirection direction = TextDirection.ltr,
  }) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: padding,
          viewPadding: padding,
          viewInsets: EdgeInsets.only(bottom: keyboard),
          displayFeatures: [
            if (fold != null)
              DisplayFeature(bounds: fold, type: type, state: state),
          ],
        ),
        child: GlassApp(
          builder: (context, child) =>
              Directionality(textDirection: direction, child: child!),
          home: Builder(
            builder: (context) {
              page = context;
              return Align(
                alignment: const Alignment(.8, -.8),
                child: GlassButton(
                  key: source,
                  onPressed: () {},
                  child: const Text('Share'),
                ),
              );
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // What lies on the sheet, as high as it gets or 200 high.
  Widget lies(BuildContext context, {bool tall = false}) {
    inside = MediaQuery.paddingOf(context);
    return SizedBox(
      key: content,
      width: double.infinity,
      height: tall ? null : 200,
      child: const Align(
        alignment: Alignment.topCenter,
        child: GlassTextField(semanticLabel: 'Name', autofocus: false),
      ),
    );
  }

  Future<Rect> open(
    WidgetTester t, {
    List<double>? heights,
    Key? from,
    Offset? anchorPoint,
    bool settle = true,
  }) async {
    unawaited(
      showGlassSheet<void>(
        page,
        from: from,
        heights: heights,
        anchorPoint: anchorPoint,
        builder: (context) => lies(context, tall: heights != null),
      ),
    );
    if (settle) await t.pumpAndSettle();
    return settle ? t.getRect(find.byKey(content)) : Rect.zero;
  }

  void within(Rect sheet, Rect half) {
    expect(half.expandToInclude(sheet), half, reason: '$sheet');
    expect(sheet.center.dx, moreOrLessEquals(half.center.dx, epsilon: .5));
  }

  const phone = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  for (final (name, direction, half) in const [
    ('the half where reading starts', TextDirection.ltr, left),
    ('the same, right to left', TextDirection.rtl, right),
  ]) {
    testWidgets('held like a book it stands in $name', (t) async {
      await show(
        t,
        size: book,
        fold: upright,
        direction: direction,
        padding: EdgeInsets.only(
          left: direction == TextDirection.rtl ? 80 : 0,
          right: direction == TextDirection.rtl ? 0 : 80,
          top: 24,
        ),
      );
      final own = await open(t);
      within(own, half);
      // As along the bottom of a narrow screen: 8 points from its sides.
      expect(own.width, moreOrLessEquals(half.width - 16, epsilon: 1));
      expect(own.bottom, moreOrLessEquals(669 - 8, epsilon: 1));
      // The camera is in the other half.
      expect((inside.left, inside.right), (0, 0));
    }, variant: phone);
  }

  testWidgets('held like a book one at its full height fills the half', (
    t,
  ) async {
    await show(t, size: book, fold: upright);
    final sheet = await open(t, heights: const [1]);
    within(sheet, left);
    expect(sheet.width, moreOrLessEquals(left.width, epsilon: 1));
    expect(sheet.bottom, moreOrLessEquals(669, epsilon: 1));
    expect(sheet.height, greaterThan(560));
  }, variant: phone);

  testWidgets('anchorPoint chooses the other half', (t) async {
    await show(t, size: book, fold: upright);
    within(await open(t, anchorPoint: const Offset(900, 0)), right);
  }, variant: phone);

  testWidgets('it still comes out of its button in the other half', (t) async {
    await show(t, size: book, fold: upright);
    final button = t.getRect(find.byKey(source));
    expect(right.contains(button.center), isTrue);
    await open(t, from: source, heights: const [1], settle: false);
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 8));
    }
    final early = t.getRect(find.byKey(content));
    expect(early.right, greaterThan(button.left), reason: '$early');
    await t.pumpAndSettle();
    within(t.getRect(find.byKey(content)), left);
  }, variant: phone);

  for (final heights in [
    null,
    const [1.0],
    const [.5, 1.0],
  ]) {
    testWidgets(
      'on a table it lies over the fold as on a screen without one, $heights',
      (t) async {
        await show(t, size: table);
        final plain = await open(t, heights: heights);
        await t.pumpWidget(const SizedBox());
        await show(t, size: table, fold: level);
        expect(await open(t, heights: heights), plain);
      },
      variant: phone,
    );

    testWidgets('on a table under a hinge that hides a strip, $heights', (
      t,
    ) async {
      await show(
        t,
        size: table,
        fold: level,
        type: DisplayFeatureType.hinge,
        padding: const EdgeInsets.only(top: 24, bottom: 20),
      );
      within(await open(t, heights: heights), lower);
      // The clock is in the other half.
      expect(inside.top, 0);
      // The keyboard takes the lower one.
      await t.tap(find.byType(EditableText));
      await t.pump();
      await show(
        t,
        size: table,
        fold: level,
        type: DisplayFeatureType.hinge,
        padding: const EdgeInsets.only(top: 24),
        keyboard: 320,
      );
      within(t.getRect(find.byKey(content)), upper);
    }, variant: phone);
  }

  testWidgets('a fold that lies flat divides nothing', (t) async {
    await show(t, size: book);
    final plain = await open(t);
    await t.pumpWidget(const SizedBox());
    await show(
      t,
      size: book,
      fold: const Rect.fromLTWH(475.5, 0, 0, 669),
      state: DisplayFeatureState.postureFlat,
    );
    expect(await open(t), plain);
  }, variant: phone);
}
