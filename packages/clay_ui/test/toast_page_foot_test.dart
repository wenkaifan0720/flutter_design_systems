// A toast never covers a page's foot (ClayScreen's footer, the page's one
// coral key): where the foot stands at the window's foot (a phone, or a body
// taller than the window beside a rail or a sidebar) the toast stands above
// it, as a Scaffold keeps a snackbar above its persistent footer buttons; on
// a phone "Changes saved" had stood over the page's Save. Beside a rail or a
// sidebar a short body's foot follows the body, and the toast stands at the
// window's foot under it. Its shadow keeps off the foot too.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _height = 844.0;
final _stage = GlobalKey();

Future<GlobalKey> _page(
  WidgetTester tester, {
  required double width,
  required Brightness brightness,
  TextDirection direction = TextDirection.ltr,
  bool footer = true,
  bool long = false,
}) async {
  tester.view.physicalSize = Size(width, _height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final page = GlobalKey();
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, navigator) => RepaintBoundary(
        key: _stage,
        child: Directionality(
          textDirection: direction,
          child: ClayHost(brightness: brightness, child: navigator!),
        ),
      ),
      home: ClayScreen(
        key: page,
        topBar: const ClayTopBar(title: Text('Task details')),
        footer: footer
            ? ClayButton.filled(
                onPressed: () {},
                child: const Text('Save changes'),
              )
            : null,
        body: long
            ? Column(
                children: [
                  for (var i = 0; i < 40; i++) Text('Proof the studio map $i'),
                ],
              )
            : const Text('Proof the studio map'),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return page;
}

Future<Uint8List> _pixels(WidgetTester tester) async {
  final boundary =
      _stage.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
}

/// How many pixels of the rows [top] to [bottom] differ between [a] and [b]
/// by more than a step or two.
int _changed(Uint8List a, Uint8List b, int width, int top, int bottom) {
  var n = 0;
  for (var y = top; y < bottom; y++) {
    for (var x = 0; x < width; x++) {
      final i = (y * width + x) * 4;
      if ((a[i] - b[i]).abs() > 2 ||
          (a[i + 1] - b[i + 1]).abs() > 2 ||
          (a[i + 2] - b[i + 2]).abs() > 2) {
        n++;
      }
    }
  }
  return n;
}

Rect _toast(WidgetTester tester) => tester.getRect(
  find
      .ancestor(
        of: find.text('Changes saved'),
        matching: find.byType(ClaySurface),
      )
      .first,
);

void main() {
  for (final brightness in Brightness.values) {
    for (final (width, long) in const [
      (390.0, false),
      (900.0, false),
      (1440.0, false),
      (1440.0, true),
    ]) {
      for (final direction in TextDirection.values) {
        testWidgets('at ${width.round()}${long ? ' under a long body' : ''}, '
            '${brightness.name}, ${direction.name}: a toast and its shadow '
            'keep off the page foot', (tester) async {
          final page = await _page(
            tester,
            width: width,
            brightness: brightness,
            direction: direction,
            long: long,
          );
          // The foot: the page's Save key and the room above and below it.
          final save = tester.getRect(
            find
                .ancestor(
                  of: find.text('Save changes'),
                  matching: find.byType(ClaySurface),
                )
                .first,
          );
          final footTop = save.top - ClaySpacing.medium;
          final footBottom = math.min(
            save.bottom + ClaySpacing.medium,
            _height,
          );
          // The foot stands at the window's foot on a phone and under a long
          // body; a short body's foot follows it from 600 wide.
          final atFoot = width < ClayMetrics.railBreakpoint || long;
          expect(footBottom, atFoot ? _height : lessThan(_height / 2));
          final before = await _pixels(tester);
          final handle = showClayToast(
            page.currentContext!,
            'Changes saved',
            persist: true,
          );
          await tester.pumpAndSettle();
          final toast = _toast(tester);
          if (atFoot) {
            expect(
              toast.bottom,
              lessThanOrEqualTo(footTop),
              reason: 'toast $toast, foot from $footTop',
            );
          } else {
            expect(
              toast.top,
              greaterThanOrEqualTo(footBottom),
              reason: 'toast $toast, foot to $footBottom',
            );
          }
          final after = await _pixels(tester);
          expect(
            _changed(
              before,
              after,
              width.round(),
              footTop.round(),
              footBottom.round(),
            ),
            0,
            reason:
                "the toast's shadow reaches the foot ($footTop to "
                '$footBottom)',
          );
          handle.dismiss();
          await tester.pumpAndSettle();
          expect(find.text('Changes saved'), findsNothing);
        });
      }
    }
  }

  testWidgets('with no foot, a toast stands at the screen foot', (
    tester,
  ) async {
    final page = await _page(
      tester,
      width: 390,
      brightness: Brightness.light,
      footer: false,
    );
    final handle = showClayToast(
      page.currentContext!,
      'Changes saved',
      persist: true,
    );
    await tester.pumpAndSettle();
    expect(_toast(tester).bottom, _height - ClaySpacing.large);
    handle.dismiss();
    await tester.pumpAndSettle();
    expect(find.text('Changes saved'), findsNothing);
  });
}
