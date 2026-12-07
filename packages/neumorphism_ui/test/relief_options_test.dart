// The relief's options drawn: a face's form, an app's own shadows in place of the relief's pair, the style's depth as a
// multiple of the relief, the theme's intensity, a part's own sizes and tap target, and the range slider's style.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

final _shot = GlobalKey();

/// [child] alone in the middle of a 300 x 300 screen, by day.
Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  NeumorphicThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(300, 300);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shot,
      child: neumorphicApp(
        theme == null
            ? Center(child: child)
            : NeumorphicTheme(
                data: theme,
                child: Center(child: child),
              ),
        width: 300,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// The screen's colour at [at].
Future<Color> _at(WidgetTester tester, Offset at) async {
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final i = (at.dy.floor() * image.width + at.dx.floor()) * 4;
    image.dispose();
    return Color.fromARGB(
      data.getUint8(i + 3),
      data.getUint8(i),
      data.getUint8(i + 1),
      data.getUint8(i + 2),
    );
  }))!;
}

Widget _slab(NeumorphicStyle? style) => NeumorphicSurface(
  cast: NeumorphicSurfaceLevel.part,
  style: style,
  child: const SizedBox(width: 100, height: 60),
);

void main() {
  setUpAll(loadNeumorphicFonts);

  testWidgets(
    "a style's shadows are drawn as given, in place of the relief's pair",
    (tester) async {
      const red = Color(0xFFFF0000);
      await _pump(
        tester,
        _slab(
          const NeumorphicStyle(
            shadows: WidgetStatePropertyAll([
              BoxShadow(color: red, offset: Offset(20, 20)),
            ]),
          ),
        ),
      );
      final face = tester.getRect(find.byType(NeumorphicSurface));
      // Past the face's bottom end corner, where only the shadow reaches.
      expect(await _at(tester, face.bottomRight + const Offset(10, 10)), red);
      // Before its top start, where the relief's light would be: the wall.
      final ground = NeumorphicThemeData.porcelain().colors.background;
      expect(await _at(tester, face.topLeft - const Offset(6, 6)), ground);
    },
  );

  testWidgets("a style's depth of 0 lays the face flat on the wall", (
    tester,
  ) async {
    await _pump(
      tester,
      _slab(const NeumorphicStyle(depth: WidgetStatePropertyAll(0))),
    );
    final face = tester.getRect(find.byType(NeumorphicSurface));
    final ground = NeumorphicThemeData.porcelain().colors.background;
    expect(await _at(tester, face.bottomRight + const Offset(4, 4)), ground);
    expect(await _at(tester, face.topLeft - const Offset(3, 3)), ground);
    // Raised, the same spot is in the shadow.
    await _pump(tester, _slab(null));
    expect(
      await _at(tester, face.bottomRight + const Offset(4, 4)),
      isNot(ground),
    );
  });

  testWidgets(
    "the theme's intensity of 0 shows no relief; its form shapes the face",
    (tester) async {
      final porcelain = NeumorphicThemeData.porcelain();
      final ground = porcelain.colors.background;
      await _pump(
        tester,
        _slab(null),
        theme: porcelain.copyWith(
          relief: const NeumorphicReliefStyle(intensity: 0),
        ),
      );
      final face = tester.getRect(find.byType(NeumorphicSurface));
      expect(await _at(tester, face.bottomRight + const Offset(4, 4)), ground);
      // Convex: lit toward the light at the top start, shaded away from it.
      await _pump(
        tester,
        _slab(null),
        theme: porcelain.copyWith(
          relief: const NeumorphicReliefStyle(form: NeumorphicForm.convex),
        ),
      );
      final lit = await _at(tester, face.topLeft + const Offset(6, 6));
      final shade = await _at(tester, face.bottomRight - const Offset(6, 6));
      expect(lit.computeLuminance(), greaterThan(shade.computeLuminance()));
      // Concave: the other way round.
      await _pump(
        tester,
        _slab(null),
        theme: porcelain.copyWith(
          relief: const NeumorphicReliefStyle(form: NeumorphicForm.concave),
        ),
      );
      final dished = await _at(tester, face.topLeft + const Offset(6, 6));
      final far = await _at(tester, face.bottomRight - const Offset(6, 6));
      expect(dished.computeLuminance(), lessThan(far.computeLuminance()));
    },
  );

  testWidgets("a part's own relief slot changes its face's form", (
    tester,
  ) async {
    await _pump(
      tester,
      _slab(const NeumorphicReliefStyle(form: NeumorphicForm.convex).asStyle()),
    );
    final face = tester.getRect(find.byType(NeumorphicSurface));
    final lit = await _at(tester, face.topLeft + const Offset(6, 6));
    final shade = await _at(tester, face.bottomRight - const Offset(6, 6));
    expect(lit.computeLuminance(), greaterThan(shade.computeLuminance()));
  });

  testWidgets("a style's fixed, least and most sizes hold the part", (
    tester,
  ) async {
    await _pump(
      tester,
      NeumorphicButton(
        style: const NeumorphicStyle(
          fixedSize: WidgetStatePropertyAll(Size(180, 64)),
        ),
        onPressed: () {},
        child: const Text('Save'),
      ),
    );
    expect(tester.getSize(find.byType(NeumorphicSurface)), const Size(180, 64));
    await _pump(
      tester,
      SizedBox(
        width: 280,
        child: NeumorphicButton(
          style: const NeumorphicStyle(
            maximumSize: WidgetStatePropertyAll(Size(120, double.infinity)),
          ),
          onPressed: () {},
          child: const Text('A long name for a key'),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(NeumorphicSurface)).width,
      lessThanOrEqualTo(120),
    );
  });

  testWidgets("a style's tap target is the control's least reach", (
    tester,
  ) async {
    await _pump(
      tester,
      NeumorphicIconButton(
        const Icon(NeumorphicGlyphs.plus),
        semanticLabel: 'Add',
        style: const NeumorphicStyle(tapTargetSize: Size(64, 64)),
        onPressed: () {},
      ),
    );
    final tap = tester.getSize(find.byType(NeumorphicTap).first);
    expect(tap.width, greaterThanOrEqualTo(64));
    expect(tap.height, greaterThanOrEqualTo(64));
  });

  testWidgets("the range slider draws its span in its style's fill", (
    tester,
  ) async {
    const green = Color(0xFF00A000);
    await _pump(
      tester,
      SizedBox(
        width: 260,
        child: NeumorphicRangeSlider(
          values: const RawRangeValues(.2, .8),
          onChanged: (_) {},
          style: const NeumorphicStyle(
            backgroundColor: WidgetStatePropertyAll(green),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(NeumorphicRangeSlider));
    final mid = await _at(tester, box.center);
    expect(mid.g, greaterThan(mid.r));
    expect(mid.g, greaterThan(mid.b));
  });
}
