// Keyboard focus raises a part: by default the look's own lift, with a least throw of its own under a low relief. The
// relief's focusLift scales the whole lift, that least throw too: any value, 0 none.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';
import 'support/plain_page.dart';

const _stage = ValueKey('stage');

Future<Uint8List> _shot(
  WidgetTester tester, {
  required bool focused,
  NeumorphicReliefStyle? relief,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(320, 200);
  addTearDown(tester.view.reset);
  final previous = FocusManager.instance.highlightStrategy;
  FocusManager.instance.highlightStrategy =
      FocusHighlightStrategy.alwaysTraditional;
  addTearDown(() => FocusManager.instance.highlightStrategy = previous);
  final node = FocusNode();
  addTearDown(node.dispose);
  final base = NeumorphicThemeData.light();
  final theme = relief == null ? base : base.copyWith(relief: relief);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      home: NeumorphicTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: _stage,
            child: ColoredBox(
              color: theme.colors.background,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: NeumorphicButton(
                  focusNode: node,
                  onPressed: () {},
                  child: const Text('Save'),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  if (focused) node.requestFocus();
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_stage),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return bytes.buffer.asUint8List();
  }))!;
}

/// The summed channel change between [a] and [b].
int _change(Uint8List a, Uint8List b) {
  expect(a.length, b.length);
  var sum = 0;
  for (var i = 0; i < a.length; i++) {
    sum += (a[i] - b[i]).abs();
  }
  return sum;
}

void main() {
  setUpAll(loadNeumorphicFonts);
  final standard = NeumorphicThemeData.light().relief;

  testWidgets('focus raises a part by default', (tester) async {
    final rest = await _shot(tester, focused: false);
    final focus = await _shot(tester, focused: true);
    expect(_change(rest, focus), greaterThan(0));
  });

  testWidgets('focusLift 0 draws no lift', (tester) async {
    final relief = standard.copyWith(focusLift: 0);
    final rest = await _shot(tester, focused: false, relief: relief);
    final focus = await _shot(tester, focused: true, relief: relief);
    expect(_change(rest, focus), 0);
  });

  testWidgets(
    'under a low relief a smaller focusLift goes below the default least throw',
    (tester) async {
      final low = standard.copyWith(distance: .3);
      final rest = await _shot(tester, focused: false, relief: low);
      final own = _change(
        rest,
        await _shot(tester, focused: true, relief: low),
      );
      final half = _change(
        rest,
        await _shot(tester, focused: true, relief: low.copyWith(focusLift: .4)),
      );
      final more = _change(
        rest,
        await _shot(
          tester,
          focused: true,
          relief: low.copyWith(focusLift: 1.6),
        ),
      );
      expect(half, greaterThan(0));
      expect(half, lessThan(own));
      expect(more, greaterThan(own));
    },
  );
}
