// How much of a part is drawn in the error colour, and which nodes a screen
// reader hears as invalid: the round-2 state audit's error pass (F15, F16,
// S2) read as tests.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'themed_page.dart';

final GlobalKey _shot = GlobalKey();

/// The theme [night] picks.
MinimalThemeData errorTheme({required bool night}) =>
    night ? nightTheme : dayTheme;

/// [part] at the top start of a page, by day or by [night], left to right or
/// right to left.
Widget errorHost(Widget part, {required bool night, required bool rtl}) =>
    MinimalApp(
      light: dayTheme,
      dark: nightTheme,
      brightness: night ? Brightness.dark : Brightness.light,
      home: MinimalScaffold(
        padding: EdgeInsets.zero,
        body: RepaintBoundary(
          key: _shot,
          child: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(width: 340, child: part),
              ),
            ),
          ),
        ),
      ),
    );

/// How many pixels inside [part]'s box (grown by [grow] on every side) stand
/// within a few levels of [ink]: the error colour a border, a rule or a
/// ring is drawn in.
Future<int> inkPixels(
  WidgetTester tester,
  Finder part,
  Color ink, {
  double grow = 0,
}) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final origin = tester.getTopLeft(find.byKey(_shot));
  final box = tester.getRect(part).inflate(grow).shift(-origin);
  final shot = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final width = image.width;
    final height = image.height;
    image.dispose();
    return (data!.buffer.asUint8List(), width, height);
  }))!;
  final (pixels, width, height) = shot;
  int level(double c) => (c * 255).round();
  final (r, g, b) = (level(ink.r), level(ink.g), level(ink.b));
  var count = 0;
  for (
    var y = math.max(0, box.top.floor());
    y < math.min(height, box.bottom.ceil());
    y++
  ) {
    for (
      var x = math.max(0, box.left.floor());
      x < math.min(width, box.right.ceil());
      x++
    ) {
      final i = (y * width + x) * 4;
      if ((pixels[i] - r).abs() <= 40 &&
          (pixels[i + 1] - g).abs() <= 40 &&
          (pixels[i + 2] - b).abs() <= 40) {
        count++;
      }
    }
  }
  return count;
}

/// The nodes a screen reader hears as invalid, anywhere on the page.
int invalidNodes(WidgetTester tester) => invalidLabels(tester).length;

/// What each node a screen reader hears as invalid says, anywhere on the
/// page.
List<String> invalidLabels(WidgetTester tester) {
  final count = <String>[];
  bool visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    // A node merged into its parent is heard as part of it, not again.
    if (!node.isMergedIntoParent &&
        data.validationResult == SemanticsValidationResult.invalid) {
      count.add('${data.label}|${data.role}|${data.flagsCollection}');
    }
    node.visitChildren(visit);
    return true;
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}
