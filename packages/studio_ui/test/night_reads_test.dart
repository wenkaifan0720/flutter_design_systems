// By night as by day (state audit round 2, F8): a field's well, a checkbox's
// key and a sheet's finger slot stand 3:1 from the dark metal round them, as
// by day; the recess's lower lip and the key's top edge catch the light.
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart' show RawBottomSheetDragHandle;

import 'support/painted.dart';
import 'support/plain_page.dart';

const _frame = ValueKey('frame');

/// The contrast with the ground (the pixel at [ground]) that 3% of the marks
/// in [within] reach, in a frame [width] pixels wide.
double _edge(Uint8List pixels, int width, Rect within, Offset ground) {
  double at(int x, int y) {
    final i = (y * width + x) * 4;
    return paintedLuminance(pixels[i], pixels[i + 1], pixels[i + 2]);
  }

  final g = at(ground.dx.round(), ground.dy.round());
  final ratios = <double>[
    for (var y = within.top.round(); y < within.bottom.round(); y++)
      for (var x = within.left.round(); x < within.right.round(); x++)
        paintedRatio(at(x, y), g),
  ]..removeWhere((r) => r <= 1.05);
  ratios.sort();
  return ratios.isEmpty ? 1 : ratios[(ratios.length * .97).floor()];
}

Future<double> _standsOff(
  WidgetTester tester,
  Brightness brightness,
  TextDirection direction,
  Widget part,
  Finder Function() find0,
) async {
  tester.view
    ..physicalSize = const Size(480, 400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = brightness == Brightness.dark
      ? StudioThemeData.dark()
      : StudioThemeData.light();
  final under = data.colors.chassis;
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: studioPages,
      home: StudioTheme(
        data: data,
        child: Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: RepaintBoundary(
              key: _frame,
              child: ColoredBox(
                color: under,
                child: Padding(padding: const EdgeInsets.all(16), child: part),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final frame = tester.getRect(find.byKey(_frame));
  // The part's own box, and a pixel of what it stands on just above it.
  final box = tester.getRect(find0()).shift(-frame.topLeft);
  return _edge(
    await paintedPixels(tester, find.byKey(_frame)),
    frame.width.round(),
    box.inflate(2),
    box.topLeft.translate(box.width / 2, -6),
  );
}

void main() {
  final parts = <String, (Widget, Finder Function())>{
    "a field's well": (
      const SizedBox(width: 300, child: StudioTextField()),
      () => find.byType(StudioTextField),
    ),
    "a checkbox's key": (
      StudioCheckbox(value: false, onChanged: (_) {}),
      () => find.byType(StudioCheckbox),
    ),
    // The slot at the top of a sheet's finger target, on the sheet.
    "a sheet's finger slot": (
      const SizedBox(
        width: 320,
        height: 120,
        child: StudioSheet(child: SizedBox(height: 40)),
      ),
      () => find.descendant(
        of: find.byType(RawBottomSheetDragHandle),
        matching: find.byType(AnimatedStudioSurface),
      ),
    ),
  };
  for (final MapEntry(key: name, value: (part, finder)) in parts.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name stands 3:1 off its ground by night as by day '
          '(${direction.name})', (tester) async {
        final day = await _standsOff(
          tester,
          Brightness.light,
          direction,
          part,
          finder,
        );
        final night = await _standsOff(
          tester,
          Brightness.dark,
          direction,
          part,
          finder,
        );
        // ignore: avoid_print
        print('STANDS $name ${direction.name}: day $day night $night');
        expect(
          night,
          greaterThanOrEqualTo(3),
          reason: 'night $night, day $day',
        );
      });
    }
  }

  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      testWidgets('a breadcrumb sinks its recess under a finger '
          '(${brightness.name}, ${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(480, 200)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final data = brightness == Brightness.dark
            ? StudioThemeData.dark()
            : StudioThemeData.light();
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: studioPages,
            home: StudioTheme(
              data: data,
              child: Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: RepaintBoundary(
                    key: _frame,
                    child: ColoredBox(
                      color: data.colors.chassis,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: StudioBreadcrumb(
                          crumbs: [
                            StudioCrumb(const Text('Files'), onPressed: () {}),
                            const StudioCrumb(Text('Draft')),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final rest = await paintedPixels(tester, find.byKey(_frame));
        final finger = await tester.startGesture(
          tester.getCenter(find.text('Files')),
          kind: PointerDeviceKind.touch,
        );
        // The recess eases in while the finger stays.
        await tester.pumpAndSettle();
        final held = await paintedPixels(tester, find.byKey(_frame));
        await finger.up();
        await tester.pumpAndSettle();
        expect(paintedChange(rest, held), readsAtAGlance);
      });
    }
  }
}
