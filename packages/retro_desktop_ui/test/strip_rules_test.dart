// A strip's rules between its segments are drawn as its frame's line: an app's side, its colour and its width, as a
// segmented button's dividers take its side; with no side of the app's, the look's own outline.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

import 'support/plain_page.dart';

const _shot = Key('shot');

Future<(Uint8List, int, Rect)> _strip(
  WidgetTester tester,
  RetroDesktopThemeData theme,
) async {
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: retroDesktopPages,
      debugShowCheckedModeBanner: false,
      home: RetroDesktopTheme(
        data: theme,
        child: Align(
          alignment: Alignment.topLeft,
          child: RepaintBoundary(
            key: _shot,
            child: RetroDesktopToggleGroup<String>(
              values: const ['Week', 'Month'],
              selected: const {'Month'},
              labelOf: (v) => v,
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_shot));
  final origin = tester.getTopLeft(find.byKey(_shot));
  final bytes = (await tester.runAsync(() async {
    final image = await box.toImage();
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    image.dispose();
    return data.buffer.asUint8List();
  }))!;
  final week = tester.getRect(find.text('Week')).shift(-origin);
  final month = tester.getRect(find.text('Month')).shift(-origin);
  return (
    bytes,
    box.size.width.round(),
    Rect.fromLTRB(week.right, week.center.dy, month.left, week.center.dy + 1),
  );
}

int _inked((Uint8List, int, Rect) shot, Color ink) {
  final (bytes, width, between) = shot;
  final y = between.top.floor();
  var n = 0;
  for (var x = between.left.ceil(); x < between.right.floor(); x++) {
    final i = (y * width + x) * 4;
    if (bytes[i] == (ink.r * 255).round() &&
        bytes[i + 1] == (ink.g * 255).round() &&
        bytes[i + 2] == (ink.b * 255).round()) {
      n++;
    }
  }
  return n;
}

void main() {
  testWidgets("a strip's rule takes an app's side, its colour and width", (
    tester,
  ) async {
    const ink = Color(0xFF3060FF);
    final theme = RetroDesktopThemeData.classic().copyWith(
      buttonTheme: RetroDesktopStyle.from(
        side: const BorderSide(color: ink, width: 2),
      ),
    );
    expect(_inked(await _strip(tester, theme), ink), 2);
  });

  testWidgets("with no side of the app's, the rule is the look's outline", (
    tester,
  ) async {
    final theme = RetroDesktopThemeData.classic();
    expect(_inked(await _strip(tester, theme), theme.colors.outline), 1);
  });

  testWidgets(
    "a chosen segment's words read where the shade is the words' ink",
    (tester) async {
      // A one-bit palette by night: its shade, a held segment's ground, is the
      // words' own white.
      final night = RetroDesktopThemeData.classic(Brightness.dark);
      final c = night.colors;
      final theme = night.copyWith(
        colors: c.copyWith(bevelDark: c.text),
        page: c.copyWith(bevelDark: c.text),
      );
      final (bytes, width, _) = await _strip(tester, theme);
      final origin = tester.getTopLeft(find.byKey(_shot));
      final words = tester.getRect(find.text('Month')).shift(-origin);
      final seen = <int>{};
      for (var y = words.top.ceil(); y < words.bottom.floor(); y++) {
        for (var x = words.left.ceil(); x < words.right.floor(); x++) {
          final i = (y * width + x) * 4;
          seen.add(bytes[i] << 16 | bytes[i + 1] << 8 | bytes[i + 2]);
        }
      }
      // The words stand on a ground of another colour.
      expect(seen.length, greaterThan(1));
    },
  );

  Widget strip(RetroDesktopStyle style) => WidgetsApp(
    color: const Color(0xFF000000),
    pageRouteBuilder: retroDesktopPages,
    debugShowCheckedModeBanner: false,
    home: RetroDesktopTheme(
      data: RetroDesktopThemeData.classic(),
      child: Align(
        alignment: Alignment.topLeft,
        child: RetroDesktopToggleGroup<String>(
          values: const ['Week', 'Month'],
          selected: const {'Month'},
          labelOf: (v) => v,
          onChanged: (_) {},
          style: style,
        ),
      ),
    ),
  );

  testWidgets("each segment takes a strip style's cursor, reach, alignment "
      'and foreground builder', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const mark = Key('mark');
    await tester.pumpWidget(
      strip(
        RetroDesktopStyle.from(
          enabledMouseCursor: SystemMouseCursors.help,
          tapTargetSize: const Size(0, 64),
          fixedSize: const Size.fromWidth(160),
          alignment: AlignmentDirectional.centerStart,
        ).copyWith(
          foregroundBuilder: (context, states, child) =>
              KeyedSubtree(key: mark, child: child!),
        ),
      ),
    );
    await tester.pump();
    expect(
      tester
          .widgetList<MouseRegion>(find.byType(MouseRegion))
          .where((r) => r.cursor == SystemMouseCursors.help),
      hasLength(2),
    );
    expect(
      tester.getSize(find.byType(RetroDesktopToggleGroup<String>)).height,
      greaterThanOrEqualTo(64),
    );
    expect(find.byKey(mark), findsNWidgets(2));
    // At the start of a 160 cell, not in its middle.
    final week = tester.getRect(find.text('Week'));
    expect(week.left, lessThan(40));
  });
}
