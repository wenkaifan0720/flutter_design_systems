// What ui_core 2.0 opens on Clay: glyphs by role, motion tokens, an app's own
// theme extensions, the theme's corner style, and a style's depth, shadows,
// cursor, sizes, tap target and styleFrom.
import 'dart:ui' show PointerDeviceKind;

import 'package:clay_ui/clay_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _gold = Color(0xFFFFD23F);
const _navy = Color(0xFF1B1B6F);

Widget _app(ClayThemeData data, Widget child) => ClayApp(
  debugShowCheckedModeBanner: false,
  theme: data,
  darkTheme: data,
  brightness: data.colors.brightness,
  home: Center(child: child),
);

/// The face of the first piece of clay under [of].
ClaySurfaceDecoration _faceUnder(WidgetTester tester, Finder of) {
  final w = tester.widget(
    find
        .descendant(
          of: of,
          matching: find.byWidgetPredicate(
            (w) => w is ClaySurface || w is AnimatedClaySurface,
          ),
        )
        .first,
  );
  return w is ClaySurface
      ? w.decoration
      : (w as AnimatedClaySurface).decoration;
}

class _Glow extends RawThemeExtension<_Glow> {
  const _Glow(this.glow);

  final Color glow;

  @override
  _Glow copyWith({Color? glow}) => _Glow(glow ?? this.glow);

  @override
  _Glow lerp(_Glow? other, double t) =>
      other == null ? this : _Glow(Color.lerp(glow, other.glow, t)!);
}

void main() {
  group('glyphs', () {
    testWidgets("a glyph given by role replaces the look's", (tester) async {
      const mine = IconData(0xe8b6, fontFamily: 'MaterialIcons');
      final data = ClayThemeData.light().copyWith(
        glyphs: ClayThemeData.lucide.merge(
          const RawGlyphs.icons({RawGlyph.search: mine}),
        ),
      );
      await tester.pumpWidget(
        _app(data, const SizedBox(width: 320, child: ClaySearchField())),
      );
      expect(find.byIcon(mine), findsOneWidget);
    });

    test("the look's own roles are in the default set", () {
      for (final role in [
        ClayGlyph.pull,
        ClayGlyph.dateRange,
        ClayGlyph.empty,
        ClayGlyph.offline,
        RawGlyph.back,
        RawGlyph.close,
      ]) {
        expect(ClayThemeData.lucide.has(role), isTrue, reason: '$role');
      }
    });
  });

  group('motion', () {
    test(
      'the tokens default to the springs 1.0 drew, and can be turned off',
      () {
        final own = ClayThemeData.light();
        expect(own.motion, ClayMotion.standard);
        expect(
          own.motion.press,
          const RawMotion.spring(dampingRatio: 1, stiffness: 2000),
        );
        final still = own.copyWith(motion: ClayMotion.off);
        expect(still.motion.press, RawMotion.none);
        expect(ClayThemeData.lerp(own, still, 1).motion, ClayMotion.off);
      },
    );
  });

  group('extensions', () {
    testWidgets("an app's own values ride on the theme and blend with it", (
      tester,
    ) async {
      final day = ClayThemeData.light().copyWith(
        extensions: RawThemeExtensions([const _Glow(Color(0xFF000000))]),
      );
      final night = ClayThemeData.dark().copyWith(
        extensions: RawThemeExtensions([const _Glow(Color(0xFFFFFFFF))]),
      );
      late BuildContext inside;
      await tester.pumpWidget(
        _app(
          day,
          Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        ClayTheme.of(inside).extension<_Glow>()?.glow,
        const Color(0xFF000000),
      );
      final half = ClayThemeData.lerp(day, night, .5).extension<_Glow>()!;
      expect(
        half.glow,
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), .5),
      );
      expect(ClayThemeData.light().extension<_Glow>(), isNull);
    });
  });

  group('corners', () {
    testWidgets("a group's rows are cut to the theme's corner style", (
      tester,
    ) async {
      Widget group(ClayThemeData data) => _app(
        data,
        SizedBox(
          width: 320,
          child: ClayGroup(
            children: [ClayListTile(title: const Text('Walk'), onTap: () {})],
          ),
        ),
      );
      await tester.pumpWidget(group(ClayThemeData.light()));
      expect(
        find.descendant(
          of: find.byType(ClayGroup),
          matching: find.byType(ClipRRect),
        ),
        findsOneWidget,
      );
      const own = ClayThemeData.defaultShapeScheme;
      await tester.pumpWidget(
        group(
          ClayThemeData.light().copyWith(
            shapeScheme: own.copyWith(
              corners: own.corners.copyWith(style: RawCornerStyle.bevel),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final clip = tester.widget<ClayCornerClip>(
        find.descendant(
          of: find.byType(ClayGroup),
          matching: find.byType(ClayCornerClip),
        ),
      );
      expect(clip.radius, ClayThemeData.light().shapeScheme.corners.large);
      expect(
        find.descendant(
          of: find.byType(ClayGroup),
          matching: find.byType(ClipPath),
        ),
        findsWidgets,
      );
    });

    test('a face round end to end stays round under any corner style', () {
      for (final style in RawCornerStyle.values) {
        expect(
          clayStyleOutline(style, 20, const Size(120, 40)),
          isNull,
          reason: '$style',
        );
      }
      expect(
        clayStyleOutline(RawCornerStyle.continuous, 12, const Size(120, 40)),
        isNull,
      );
      expect(
        clayStyleOutline(RawCornerStyle.bevel, 12, const Size(120, 40)),
        isA<RawCornerBorder>(),
      );
    });
  });

  group('style', () {
    testWidgets('styleFrom colours a key in every state', (tester) async {
      final style = ClayButton.styleFrom(fill: _gold, foreground: _navy);
      Widget key(VoidCallback? onPressed) => _app(
        ClayThemeData.light(),
        ClayButton(style: style, onPressed: onPressed, child: const Text('Go')),
      );
      await tester.pumpWidget(key(() {}));
      final button = find.byType(ClayButton);
      expect(_faceUnder(tester, button).color, _gold);
      final press = await tester.startGesture(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(_faceUnder(tester, button).color, _gold);
      expect(_faceUnder(tester, button).press, 1);
      await press.up();
      await tester.pumpAndSettle();
      await tester.pumpWidget(key(null));
      await tester.pumpAndSettle();
      final off = _faceUnder(tester, button);
      expect(off.color, _gold);
      expect(off.elevation, lessThan(1));
    });

    testWidgets("a part takes its style's depth and shadows", (tester) async {
      const soft = [BoxShadow(blurRadius: 12, offset: Offset(0, 4))];
      final own = ClayThemeData.light();
      await tester.pumpWidget(
        _app(
          own.copyWith(
            cardStyle: const ClayStyle(
              depth: WidgetStatePropertyAll(.5),
              shadows: WidgetStatePropertyAll(soft),
            ),
          ),
          const ClayCard(child: Text('Doors')),
        ),
      );
      final face = _faceUnder(tester, find.byType(ClayCard));
      final plain = ClaySurfaceDecoration.raised(own.colors);
      expect(face.elevation, plain.elevation * .5);
      expect(face.lightOpacity, plain.lightOpacity * .5);
      expect(face.shadows, soft);
    });

    testWidgets("a style's cursor shows over its part, by state", (
      tester,
    ) async {
      final style = ClayButton.styleFrom(
        enabledMouseCursor: SystemMouseCursors.help,
        disabledMouseCursor: SystemMouseCursors.forbidden,
      );
      Widget key(VoidCallback? onPressed) => _app(
        ClayThemeData.light(),
        ClayButton(style: style, onPressed: onPressed, child: const Text('Go')),
      );
      MouseCursor? shown() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

      await tester.pumpWidget(key(() {}));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(ClayButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(shown(), SystemMouseCursors.help);
      await tester.pumpWidget(key(null));
      await tester.pump();
      expect(shown(), SystemMouseCursors.forbidden);
    });

    testWidgets('a fixed size sets the face, and a tap target its reach', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          ClayThemeData.light(),
          ClayIconButton(
            style: const ClayStyle(
              fixedSize: WidgetStatePropertyAll(Size(40, 40)),
              tapTargetSize: Size(80, 80),
            ),
            tooltip: 'Share',
            onPressed: () => taps++,
            icon: const SizedBox.square(dimension: 20),
          ),
        ),
      );
      final face = find.descendant(
        of: find.byType(ClayIconButton),
        matching: find.byType(AnimatedClaySurface),
      );
      expect(tester.getSize(face), const Size(40, 40));
      // 36 px below the centre: outside the face, inside the 80 px target.
      await tester.tapAt(tester.getCenter(face) + const Offset(0, 36));
      expect(taps, 1);
    });

    testWidgets('a fixed size and an alignment place the words in a key', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          ClayThemeData.light(),
          ClayButton(
            style: ClayButton.styleFrom(
              fixedSize: const Size(240, 56),
              alignment: AlignmentDirectional.centerStart,
            ),
            onPressed: () {},
            child: const Text('Go'),
          ),
        ),
      );
      final key = tester.getRect(find.byType(AnimatedClaySurface).first);
      expect(key.size, const Size(240, 56));
      expect(
        tester.getRect(find.text('Go')).left - key.left,
        lessThan(key.width / 4),
      );
    });
  });

  group('menus', () {
    Widget menu({ClayStyle? style}) => ClayMenu(
      style: style,
      items: [ClayMenuItem(label: const Text('Rename'), onPressed: () {})],
      builder: (context, toggle, open) =>
          ClayButton(onPressed: toggle, child: const Text('More')),
    );

    Future<Iterable<Color>> openPanels(WidgetTester tester) async {
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      return tester
          .widgetList<ClaySurface>(find.byType(ClaySurface))
          .map((s) => s.decoration.color);
    }

    testWidgets("the theme's menu style tints the open panel", (tester) async {
      final data = ClayThemeData.light().copyWith(
        menuStyle: const ClayStyle(
          backgroundColor: WidgetStatePropertyAll(_gold),
        ),
      );
      await tester.pumpWidget(_app(data, menu()));
      expect(await openPanels(tester), contains(_gold));
    });

    testWidgets("a menu's own style wins over the theme's", (tester) async {
      final data = ClayThemeData.light().copyWith(
        menuStyle: const ClayStyle(
          backgroundColor: WidgetStatePropertyAll(_gold),
        ),
      );
      await tester.pumpWidget(
        _app(
          data,
          menu(
            style: const ClayStyle(
              backgroundColor: WidgetStatePropertyAll(_navy),
            ),
          ),
        ),
      );
      final panels = await openPanels(tester);
      expect(panels, contains(_navy));
      expect(panels, isNot(contains(_gold)));
    });
  });
}
