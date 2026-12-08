// What ui_core 2.0 opens on Brutal: glyphs by role, motion tokens, an app's own theme extensions, and a style's
// cursor, sizes, tap target, own hard shadow and styleFrom; label widgets handed to ui_core's parts.
import 'dart:ui' show PointerDeviceKind;

import 'package:brutal_ui/brutal_parts.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _gold = Color(0xFFFFD23F);
const _navy = Color(0xFF1B1B6F);

Widget _app(BrutalThemeData data, Widget child) => BrutalApp(
  debugShowCheckedModeBanner: false,
  builder: (context, home) => BrutalTheme(data: data, child: home!),
  home: Center(child: child),
);

/// The face of the first surface under [of].
BrutalSurfaceDecoration _faceUnder(WidgetTester tester, Finder of) => tester
    .widget<AnimatedBrutalSurface>(
      find
          .descendant(of: of, matching: find.byType(AnimatedBrutalSurface))
          .first,
    )
    .decoration;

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
      final data = BrutalThemeData.light().copyWith(
        glyphs: BrutalThemeData.lucide.merge(
          const RawGlyphs.icons({RawGlyph.search: LucideIcons.compass}),
        ),
      );
      await tester.pumpWidget(
        _app(data, const SizedBox(width: 320, child: BrutalSearchField())),
      );
      expect(find.byIcon(LucideIcons.compass), findsOneWidget);
    });

    test("the look's own roles are in the default set", () {
      for (final role in [
        BrutalGlyph.previous,
        BrutalGlyph.next,
        BrutalGlyph.empty,
        BrutalGlyph.retry,
        RawGlyph.back,
        RawGlyph.close,
      ]) {
        expect(BrutalThemeData.lucide.has(role), isTrue, reason: '$role');
      }
    });
  });

  group('motion', () {
    test(
      'the tokens default to the springs 1.0 drew, and can be turned off',
      () {
        final own = BrutalThemeData.light();
        expect(own.motion, BrutalMotion.standard);
        expect(
          own.motion.press,
          const RawMotion.spring(dampingRatio: 1, stiffness: 3000),
        );
        final still = own.copyWith(motion: BrutalMotion.off);
        expect(still.motion.press, RawMotion.none);
        expect(BrutalThemeData.lerp(own, still, 1).motion, BrutalMotion.off);
      },
    );
  });

  group('extensions', () {
    testWidgets("an app's own values ride on the theme and blend with it", (
      tester,
    ) async {
      final day = BrutalThemeData.light().copyWith(
        extensions: RawThemeExtensions([const _Glow(Color(0xFF000000))]),
      );
      final night = BrutalThemeData.dark().copyWith(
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
        BrutalTheme.of(inside).extension<_Glow>()?.glow,
        const Color(0xFF000000),
      );
      final half = BrutalThemeData.lerp(day, night, .5).extension<_Glow>()!;
      expect(
        half.glow,
        Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), .5),
      );
      expect(BrutalThemeData.light().extension<_Glow>(), isNull);
    });
  });

  group('style', () {
    testWidgets('styleFrom colours a button in every enabled state', (
      tester,
    ) async {
      final style = BrutalButton.styleFrom(fill: _gold, foreground: _navy);
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(),
          BrutalButton(style: style, onPressed: () {}, child: const Text('Go')),
        ),
      );
      final button = find.byType(BrutalButton);
      expect(_faceUnder(tester, button).fill, _gold);
      expect(_faceUnder(tester, button).foreground, _navy);
      final press = await tester.startGesture(tester.getCenter(button));
      await tester.pumpAndSettle();
      expect(_faceUnder(tester, button).fill, _gold);
      await press.up();
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(),
          BrutalButton(style: style, onPressed: null, child: const Text('Go')),
        ),
      );
      await tester.pumpAndSettle();
      expect(_faceUnder(tester, button).fill, _gold.withValues(alpha: .38));
    });

    testWidgets("a block takes its style's face", (tester) async {
      const soft = [BoxShadow(blurRadius: 12)];
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light().copyWith(
            blockStyle: const BrutalStyle(
              depth: WidgetStatePropertyAll(.5),
              shadows: WidgetStatePropertyAll(soft),
              side: WidgetStatePropertyAll(BorderSide(width: 5)),
            ),
          ),
          BrutalBlock(onTap: () {}, child: const Text('Doors')),
        ),
      );
      final face = _faceUnder(tester, find.byType(BrutalBlock));
      expect(face.depth, .5);
      expect(face.shadows, soft);
      expect(face.borderWidth, 5);
    });

    testWidgets('a part casts its own hard shadow', (tester) async {
      const own = BrutalShadow(offset: Offset(9, 9));
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(),
          BrutalButton(
            style: BrutalButton.styleFrom(shadow: own),
            onPressed: () {},
            child: const Text('Go'),
          ),
        ),
      );
      expect(_faceUnder(tester, find.byType(BrutalButton)).cast, own);
    });

    testWidgets("a style's cursor shows over its part, by state", (
      tester,
    ) async {
      final style = BrutalButton.styleFrom(
        enabledMouseCursor: SystemMouseCursors.help,
        disabledMouseCursor: SystemMouseCursors.forbidden,
      );
      Widget button(VoidCallback? onPressed) => _app(
        BrutalThemeData.light(),
        BrutalButton(
          style: style,
          onPressed: onPressed,
          child: const Text('Go'),
        ),
      );
      MouseCursor? shown() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);

      await tester.pumpWidget(button(() {}));
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(
        location: tester.getCenter(find.byType(BrutalButton)),
      );
      addTearDown(mouse.removePointer);
      await tester.pump();
      expect(shown(), SystemMouseCursors.help);
      await tester.pumpWidget(button(null));
      await tester.pump();
      expect(shown(), SystemMouseCursors.forbidden);
    });

    testWidgets('a fixed size sets the face, and a tap target its reach', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(),
          BrutalIconButton(
            style: const BrutalStyle(
              fixedSize: WidgetStatePropertyAll(Size(40, 40)),
              tapTargetSize: Size(80, 80),
            ),
            tooltip: 'Share',
            onPressed: () => taps++,
            icon: const Icon(LucideIcons.share2),
          ),
        ),
      );
      final face = find.descendant(
        of: find.byType(BrutalIconButton),
        matching: find.byType(AnimatedBrutalSurface),
      );
      expect(tester.getSize(face), const Size(40, 40));
      // 36 px below the centre: outside the face, inside the 80 px target.
      await tester.tapAt(tester.getCenter(face) + const Offset(0, 36));
      expect(taps, 1);
    });
  });

  testWidgets("a tab's label widget reaches ui_core's tab", (tester) async {
    const starred = Row(
      mainAxisSize: MainAxisSize.min,
      children: [Icon(LucideIcons.star), Text('Starred')],
    );
    await tester.pumpWidget(
      _app(
        BrutalThemeData.light(),
        SizedBox(
          width: 360,
          child: BrutalTabBar(
            tabs: const [starred, Text('All')],
            selectedIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );
    final bar = tester.widget<RawTabBar>(find.byType(RawTabBar));
    expect(bar.tabs.first.labelWidget, same(starred));
    expect(bar.tabs.first.label, '');
    expect(find.byIcon(LucideIcons.star), findsOneWidget);
  });

  group('form fields', () {
    Color? labelInk(WidgetTester tester) => tester
        .renderObject<RenderParagraph>(find.text('Name'))
        .text
        .style
        ?.color;

    Widget field({BrutalStyle? style}) => BrutalFormField(
      labelText: 'Name',
      style: style,
      child: const SizedBox(width: 200, height: 40),
    );

    final navyLabels = BrutalThemeData.light().copyWith(
      formFieldStyle: const BrutalStyle(
        foregroundColor: WidgetStatePropertyAll(_navy),
      ),
    );

    testWidgets("the theme's form-field style dresses the label", (
      tester,
    ) async {
      await tester.pumpWidget(_app(navyLabels, field()));
      expect(labelInk(tester), _navy);
    });

    testWidgets("a form field's own style wins over the theme's", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          navyLabels,
          field(
            style: const BrutalStyle(
              foregroundColor: WidgetStatePropertyAll(_gold),
            ),
          ),
        ),
      );
      expect(labelInk(tester), _gold);
    });
  });
}
