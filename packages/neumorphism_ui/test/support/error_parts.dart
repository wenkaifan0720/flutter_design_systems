// Shared by the error-state tests: a part at rest against the part in error,
// by day and night, in both directions.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'plain_page.dart';

final GlobalKey _shot = GlobalKey();

Widget _host(Widget part, Brightness brightness, TextDirection direction) =>
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: neumorphicPages,
      debugShowCheckedModeBanner: false,
      home: NeumorphicTheme(
        data: brightness == Brightness.dark
            ? NeumorphicThemeData.dark()
            : NeumorphicThemeData.light(),
        child: RepaintBoundary(
          key: _shot,
          child: Directionality(
            textDirection: direction,
            child: plainPage(
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(width: 340, child: part),
              ),
            ),
          ),
        ),
      ),
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<(Uint8List, int)> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    image.dispose();
    return (data!.buffer.asUint8List(), width);
  }))!;
}

Rect _box(WidgetTester tester, Finder part, [double grow = 0]) => tester
    .getRect(part)
    .inflate(grow)
    .shift(-tester.getTopLeft(find.byKey(_shot)));

Iterable<int> _at((Uint8List, int) shot, Rect box) sync* {
  final (pixels, width) = shot;
  final height = pixels.length ~/ (4 * width);
  for (
    var y = box.top.floor().clamp(0, height);
    y < box.bottom.ceil().clamp(0, height);
    y++
  ) {
    for (
      var x = box.left.floor().clamp(0, width);
      x < box.right.ceil().clamp(0, width);
      x++
    ) {
      yield (y * width + x) * 4;
    }
  }
}

/// Whether the error shows on the part, as the state audit reads a state:
/// enough of its pixels moved from rest, far enough.
bool _shows((Uint8List, int) rest, (Uint8List, int) now, Rect box) {
  var strong = 0, any = 0, most = 0, all = 0;
  for (final i in _at(rest, box)) {
    var move = 0;
    for (var k = 0; k < 3; k++) {
      final d = (rest.$1[i + k] - now.$1[i + k]).abs();
      if (d > move) move = d;
    }
    if (move > 24) strong++;
    if (move > 8) any++;
    if (move > most) most = move;
    all++;
  }
  if (all == 0) return false;
  final s = 100 * strong / all, a = 100 * any / all;
  return s >= 0.3 || (a >= 15 && most >= 10);
}

int _near((Uint8List, int) shot, Rect box, List<Color> inks) {
  int level(double c) => (c * 255).round();
  var count = 0;
  for (final ink in inks) {
    final (r, g, b) = (level(ink.r), level(ink.g), level(ink.b));
    for (final i in _at(shot, box)) {
      if ((shot.$1[i] - r).abs() <= 40 &&
          (shot.$1[i + 1] - g).abs() <= 40 &&
          (shot.$1[i + 2] - b).abs() <= 40) {
        count++;
      }
    }
  }
  return count;
}

int _invalid(WidgetTester tester) {
  var count = 0;
  bool visit(SemanticsNode node) {
    if (!node.isMergedIntoParent &&
        node.getSemanticsData().validationResult ==
            SemanticsValidationResult.invalid) {
      count++;
    }
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

List<Color> _danger(BuildContext context) => [
  // The look's failure ink (the mark's glyph) and its ink on a box's rim.
  context.neumorphicTheme.colors.danger,
  context.neumorphicTheme.colors.text,
];

/// A case: [make] builds the part, in error or not; [control] finds where
/// its error is drawn: the control when the error changes it (a checkbox's
/// rim), else the line this look writes under the part (a field or a picker
/// is a well, and no failure is drawn on a well); [part] what Tab must reach.
typedef ErrorCase = ({
  Widget Function(bool wrong) make,
  Finder control,
  Finder part,
});

/// For each case, by day and night, left to right and right to left: nothing
/// heard as invalid at rest; in error the control changes as the state audit
/// reads a state and is heard as invalid; Tab reaches the part and the error
/// colour stays drawn round it while focused.
void errorCases(Map<String, ErrorCase> cases) {
  for (final MapEntry(key: name, value: c) in cases.entries) {
    for (final brightness in Brightness.values) {
      for (final direction in TextDirection.values) {
        final where = '${brightness.name}, ${direction.name}';
        testWidgets('$name ($where)', (tester) async {
          final semantics = tester.ensureSemantics();
          // Room for a tall part (a calendar) and its message under it.
          tester.view.physicalSize = const Size(2400, 4800);
          tester.view.devicePixelRatio = 3;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(_host(c.make(false), brightness, direction));
          await _settle(tester);
          final rest = await _pixels(tester);
          expect(
            _invalid(tester),
            0,
            reason: 'nothing heard as invalid at rest',
          );
          await tester.pumpWidget(_host(c.make(true), brightness, direction));
          await _settle(tester);
          final box = _box(tester, c.control.first);
          expect(
            _shows(rest, await _pixels(tester), box),
            isTrue,
            reason: 'the error drawn where the part shows it',
          );
          expect(
            _invalid(tester),
            greaterThanOrEqualTo(1),
            reason: 'heard as invalid',
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await _settle(tester);
          final focused = FocusManager.instance.primaryFocus?.context;
          expect(
            find.descendant(
              of: c.part.first,
              matching: find.byElementPredicate((e) => e == focused),
            ),
            findsOneWidget,
            reason: 'Tab reached the part',
          );
          expect(
            _near(
              await _pixels(tester),
              _box(tester, c.control.first, 6),
              _danger(tester.element(c.control.first)),
            ),
            greaterThan(0),
            reason: 'focused, the error colour stays drawn',
          );
          semantics.dispose();
        });
      }
    }
  }
}
