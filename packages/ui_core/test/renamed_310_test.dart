// ignore_for_file: deprecated_member_use_from_same_package, the old names on purpose.

// ui_core 3.1.0's old names still work, each the same as its new one, until
// 4.0.0 removes them.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('RawTapTargets.floorFor and floorOn are sizeFor and sizeOn', () {
    const targets = RawTapTargets.material;
    expect(targets.floorFor(RawInput.touch), targets.sizeFor(RawInput.touch));
    expect(
      targets.floorOn(TargetPlatform.windows),
      targets.sizeOn(TargetPlatform.windows),
    );
  });

  test('RawSelectOpenPlace.unlitChosen is chosenNotHighlighted', () {
    expect(
      RawSelectOpenPlace.unlitChosen,
      RawSelectOpenPlace.chosenNotHighlighted,
    );
  });

  test('RawAccentFill.ink and accentFill\'s inks are the foregrounds', () {
    const old = RawAccentFill(fill: Color(0xFF2563EB), ink: Color(0xFFFFFFFF));
    expect(
      old,
      const RawAccentFill(
        fill: Color(0xFF2563EB),
        foreground: Color(0xFFFFFFFF),
      ),
    );
    expect(old.ink, old.foreground);
    expect(
      RawPalette.accentFill(
        const Color(0xFFC9A227),
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        darkInk: const Color(0xFF000000),
        ratio: 3,
      ),
      RawPalette.accentFill(
        const Color(0xFFC9A227),
        brightness: Brightness.light,
        rule: RawAccentRule.named,
        darkForeground: const Color(0xFF000000),
        ratio: 3,
      ),
    );
    expect(
      () => RawAccentFill(fill: const Color(0xFF2563EB)),
      throwsAssertionError,
    );
  });

  testWidgets('a subclass overriding faceRect is read through visibleRect', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: _OldPadding(child: SizedBox(width: 30, height: 20)),
        ),
      ),
    );
    final box = tester.renderObject<RenderTapTargetPadding>(
      find.byType(_OldPadding),
    );
    expect(box.visibleRect, const Rect.fromLTWH(1, 2, 3, 4));
    expect(
      RenderTapTargetPadding.faceRectOf(box),
      RenderTapTargetPadding.visibleRectOf(box),
    );
  });
}

class _OldPadding extends SingleChildRenderObjectWidget {
  const _OldPadding({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _OldRender(const Size.square(40));
}

class _OldRender extends RenderTapTargetPadding {
  _OldRender(super.minSize);

  @override
  Rect? get faceRect => const Rect.fromLTWH(1, 2, 3, 4);
}
