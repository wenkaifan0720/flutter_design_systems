import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/scroll_edge.dart'
    show GlassScrollEdge;

import 'scene.dart';

const _white = Color(0xFFFFFFFF), _black = Color(0xFF000000);

// What shows under a Mac's bar over columns of black, white, grey and red, on a page of [ground].
Future<(Seen, double)> _open(
  WidgetTester t, {
  Color ground = _white,
  GlassScrollEdgeStyle? style = GlassScrollEdgeStyle.hard,
  Brightness brightness = Brightness.light,
  Color? color,
  bool mac = true,
}) async {
  await ready(t, size: const Size(800, 300));
  await t.pumpWidget(const SizedBox());
  final scroll = ScrollController();
  addTearDown(scroll.dispose);
  await t.pumpWidget(
    stage(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(800, 300),
          platformBrightness: brightness,
        ),
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          brightness: brightness,
          builder: (context, child) => mac
              ? GlassSizes.desktop(child: child!)
              : GlassSizes.touch(child: child!),
          home: GlassBarRoom(
            bar: GlassNavigationBar(
              title: const SizedBox(width: 1, height: 1),
              controller: scroll,
              scrollEdgeStyle: style,
              scrollEdgeColor: color,
            ),
            builder: (context, top) => ColoredBox(
              color: ground,
              child: ListView(
                controller: scroll,
                padding: EdgeInsets.only(top: top),
                children: const [
                  SizedBox(
                    height: 2000,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: ColoredBox(color: _black)),
                        Expanded(child: ColoredBox(color: _white)),
                        Expanded(child: ColoredBox(color: Color(0xFF808080))),
                        Expanded(child: ColoredBox(color: Color(0xFFFF0000))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  scroll.jumpTo(300);
  await t.pumpAndSettle();
  return (await see(t), t.getRect(find.byType(GlassScrollEdge)).bottom);
}

void main() {
  SceneBinding.instance;

  // macOS 27.3, scrollEdgeEffectStyle(.hard).
  testWidgets("a hard edge with a Mac's sizes covers as much as a Mac's", (
    t,
  ) async {
    for (final (brightness, ground, want) in [
      (Brightness.light, _white, const [211.0, 255.0, 234.0, 255.0, 210.0]),
      (
        Brightness.dark,
        const Color(0xFF1E1E1E),
        const [34.0, 77.0, 56.0, 77.0, 32.0],
      ),
      (
        Brightness.light,
        const Color(0xFFF2F2F7),
        const [207.0, 250.0, 229.0, 250.0, 207.0],
      ),
    ]) {
      final (seen, foot) = await _open(
        t,
        brightness: brightness,
        ground: ground,
      );
      final y = foot / 2, why = '$brightness, $ground';
      for (final (i, x) in const [60.0, 300.0, 500.0].indexed) {
        expect(seen.at(Offset(x, y)), closeTo(want[i], 3), reason: why);
      }
      final [r, g, _] = seen.colour(Offset(740, y));
      expect(r, closeTo(want[3], 3), reason: why);
      expect(g, closeTo(want[4], 3), reason: why);
      // The same down to the line, which lies on the page as it is.
      expect(seen.at(Offset(60, foot - 2)), closeTo(want[0], 3), reason: why);
      final night = brightness == Brightness.dark;
      expect(seen.at(Offset(60, foot - 1)), closeTo(night ? 18 : 0, 2));
      expect(seen.at(Offset(300, foot - 1)), closeTo(night ? 255 : 230, 2));
      expect(seen.at(Offset(60, foot)), closeTo(0, 1));
    }
  });

  testWidgets('its veil is the colour an app gives', (t) async {
    final (seen, foot) = await _open(t, color: const Color(0xFFFF0000));
    final [r, g, _] = seen.colour(Offset(60, foot / 2));
    expect(r, closeTo(209, 4));
    expect(g, closeTo(10, 3));
  });

  // macOS 27.3: a bar by itself, and with scrollEdgeEffectStyle(.soft).
  testWidgets("in the dark a Mac's bar is a little lighter than its page", (
    t,
  ) async {
    for (final style in [null, GlassScrollEdgeStyle.soft]) {
      for (final (ground, want) in const [
        (Color(0xFF1E1E1E), [27.0, 129.0, 78.0]),
        (_black, [8.0, 110.0, 59.0]),
      ]) {
        final (seen, foot) = await _open(
          t,
          brightness: Brightness.dark,
          ground: ground,
          style: style,
        );
        // In the middle of each column; what lies beside it shows a little.
        for (final (i, x) in const [20.0, 300.0, 500.0].indexed) {
          expect(
            seen.at(Offset(x, foot / 2)),
            closeTo(want[i], 7),
            reason: '$style, $ground at $x',
          );
        }
        expect(seen.at(Offset(20, foot - 1)), closeTo(18, 2));
        expect(seen.at(Offset(20, foot)), closeTo(0, 1));
      }
    }
  });

  testWidgets("a soft edge with a Mac's sizes is what a bar has by itself", (
    t,
  ) async {
    for (final brightness in Brightness.values) {
      final (itself, foot) = await _open(
        t,
        style: null,
        brightness: brightness,
      );
      final (soft, end) = await _open(
        t,
        style: GlassScrollEdgeStyle.soft,
        brightness: brightness,
      );
      expect(end, foot);
      for (final x in [20.0, 199.0, 300.0, 500.0, 740.0]) {
        for (final y in [2.0, foot / 2, foot - 2, foot - 1, foot + 4]) {
          expect(soft.colour(Offset(x, y)), itself.colour(Offset(x, y)));
        }
      }
    }
  });

  testWidgets('without a style, and on a phone, it stays as it was', (t) async {
    for (final (style, mac) in [
      (null, true),
      (GlassScrollEdgeStyle.hard, false),
      (null, false),
    ]) {
      final (seen, foot) = await _open(t, style: style, mac: mac);
      expect(
        seen.at(Offset(20, foot / 2)),
        closeTo(138, 5),
        reason: '$style, $mac',
      );
    }
  });
}
