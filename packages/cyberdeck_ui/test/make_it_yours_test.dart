// Cyberdeck 2.0's ways in, each shown to reach the parts: glyphs by role,
// motion tokens and their off switch, an app's typeface, theme extensions,
// the 2.0 style slots, and styleFrom's state tones.
library;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.accent);

  final Color accent;

  @override
  _Brand copyWith({Color? accent}) => _Brand(accent ?? this.accent);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(accent, other.accent, t)!);

  @override
  bool operator ==(Object other) => other is _Brand && other.accent == accent;

  @override
  int get hashCode => accent.hashCode;
}

Widget _app(CyberdeckThemeData theme, Widget child) => CyberdeckApp(
  theme: theme,
  darkTheme: theme,
  brightness: theme.colors.brightness,
  home: Center(child: child),
);

void main() {
  group('glyphs by role', () {
    testWidgets('a merged glyph replaces the role wherever a part draws it', (
      tester,
    ) async {
      final theme = CyberdeckThemeData.night().copyWith(
        glyphs: CyberdeckThemeData.lucide.merge(
          RawGlyphs({
            CyberdeckGlyph.empty: (context) =>
                const SizedBox.square(key: Key('own-empty'), dimension: 8),
            RawGlyph.chevronEnd: (context) =>
                const SizedBox.square(key: Key('own-chevron'), dimension: 8),
          }),
        ),
      );
      await tester.pumpWidget(
        _app(
          theme,
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CyberdeckEmptyState(title: Text('Nothing yet')),
              CyberdeckBreadcrumb(
                items: [
                  CyberdeckBreadcrumbItem(label: Text('Shelf')),
                  CyberdeckBreadcrumbItem(label: Text('Books')),
                  CyberdeckBreadcrumbItem(label: Text('Dune')),
                ],
              ),
            ],
          ),
        ),
      );
      expect(find.byKey(const Key('own-empty')), findsOneWidget);
      expect(find.byKey(const Key('own-chevron')), findsNWidgets(2));
    });

    testWidgets("an empty state's own icon wins over the glyph", (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          CyberdeckThemeData.night(),
          const CyberdeckEmptyState(
            icon: SizedBox.square(key: Key('given'), dimension: 8),
            title: Text('Nothing yet'),
          ),
        ),
      );
      expect(find.byKey(const Key('given')), findsOneWidget);
    });
  });

  group('motion', () {
    late CyberdeckMotion seen;
    Widget probe() => Builder(
      builder: (context) {
        seen = CyberdeckMotion.of(context);
        return const SizedBox.shrink();
      },
    );

    testWidgets("the theme's tokens are in force", (tester) async {
      const slow = RawMotion.timed(
        duration: Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
      final theme = CyberdeckThemeData.night().copyWith(
        motion: const CyberdeckMotion(state: slow),
      );
      await tester.pumpWidget(_app(theme, probe()));
      expect(seen.state, slow);
      expect(seen.travel, CyberdeckMotion.standard.travel);
      expect(
        RawMotion.durationOf(seen.state),
        const Duration(milliseconds: 400),
      );
    });

    testWidgets('Reduce Motion turns every token off', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: _app(CyberdeckThemeData.night(), probe()),
        ),
      );
      expect(seen, CyberdeckMotion.off);
    });

    testWidgets('off: a switch lands at once', (tester) async {
      Future<bool> animatesAfterTap(CyberdeckMotion motion) async {
        var on = false;
        await tester.pumpWidget(
          _app(
            CyberdeckThemeData.night().copyWith(motion: motion),
            StatefulBuilder(
              builder: (context, setState) => CyberdeckSwitch(
                value: on,
                onChanged: (v) => setState(() => on = v),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(CyberdeckSwitch));
        await tester.pump();
        final running = tester.hasRunningAnimations;
        await tester.pumpAndSettle();
        expect(on, isTrue);
        return running;
      }

      expect(await animatesAfterTap(CyberdeckMotion.standard), isTrue);
      expect(await animatesAfterTap(CyberdeckMotion.off), isFalse);
    });
  });

  group('typeface', () {
    test("Saira is the look's own", () {
      final theme = CyberdeckThemeData.night();
      expect(theme.textTheme.typeface, CyberdeckTextTheme.saira);
      expect(CyberdeckTextTheme.saira.capHeight, 0.688);
    });

    testWidgets("an app's face sets the parts' words", (tester) async {
      const jost = RawTypeface(family: 'Jost', capHeight: 0.7);
      final theme = CyberdeckThemeData.from(
        brightness: Brightness.dark,
        typeface: jost,
      );
      expect(theme.textTheme.typeface, jost);
      await tester.pumpWidget(
        _app(theme, CyberdeckButton(onPressed: () {}, child: const Text('Go'))),
      );
      final words = tester.widget<RichText>(
        find.descendant(
          of: find.byType(CyberdeckButton),
          matching: find.byType(RichText),
        ),
      );
      expect(words.text.style?.fontFamily, contains('Jost'));
    });
  });

  group('extensions', () {
    const red = Color(0xFFE5484D), blue = Color(0xFF3E63DD);

    testWidgets('a theme carries an app\'s own tokens to its parts', (
      tester,
    ) async {
      Color? read;
      final theme = CyberdeckThemeData.night().copyWith(
        extensions: RawThemeExtensions(const [_Brand(red)]),
      );
      await tester.pumpWidget(
        _app(
          theme,
          Builder(
            builder: (context) {
              read = CyberdeckTheme.of(context).extension<_Brand>()?.accent;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, red);
    });

    test('they lerp with the theme', () {
      final a = CyberdeckThemeData.night().copyWith(
        extensions: RawThemeExtensions(const [_Brand(red)]),
      );
      final b = CyberdeckThemeData.night().copyWith(
        extensions: RawThemeExtensions(const [_Brand(blue)]),
      );
      expect(
        CyberdeckThemeData.lerp(a, b, 0.5).extension<_Brand>()?.accent,
        Color.lerp(red, blue, 0.5),
      );
      expect(CyberdeckThemeData.night().extension<_Brand>(), isNull);
    });
  });

  group('the 2.0 style slots', () {
    testWidgets(
      'size, alignment, shadows, builders and cursor reach a button',
      (tester) async {
        const shadow = BoxShadow(color: Color(0xFFFF00FF), blurRadius: 6);
        await tester.pumpWidget(
          _app(
            CyberdeckThemeData.night(),
            CyberdeckButton(
              onPressed: () {},
              style:
                  CyberdeckButton.styleFrom(
                    fixedSize: const Size(220, 64),
                    alignment: AlignmentDirectional.centerStart,
                    shadows: const [shadow],
                    enabledMouseCursor: SystemMouseCursors.help,
                  ).copyWith(
                    foregroundBuilder: (context, states, child) => Stack(
                      children: [
                        child!,
                        const SizedBox.square(key: Key('front'), dimension: 4),
                      ],
                    ),
                  ),
              child: const Text('Go'),
            ),
          ),
        );
        final face = find.descendant(
          of: find.byType(CyberdeckButton),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.decoration is ShapeDecoration &&
                ((w.decoration as ShapeDecoration).shadows?.contains(shadow) ??
                    false),
          ),
        );
        expect(face, findsOneWidget);
        expect(tester.getSize(face), const Size(220, 64));
        expect(find.byKey(const Key('front')), findsOneWidget);
        // The words stand at the start, not centred.
        final words = tester.getRect(
          find.descendant(of: face, matching: find.byType(RichText)).first,
        );
        final block = tester.getRect(face);
        expect(words.left - block.left, lessThan(block.right - words.right));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(face));
        addTearDown(mouse.removePointer);
        await tester.pump();
        expect(
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
          SystemMouseCursors.help,
        );
      },
    );
  });

  group('styleFrom', () {
    const tones = CyberdeckStateTones();
    const acid = Color(0xFFF3E600), violet = Color(0xFF3A2470);

    test(
      'a hover lifts the fill toward white, a press sinks it toward black',
      () {
        for (final base in [acid, violet]) {
          final rest = tones.fill(base, const {});
          final hovered = tones.fill(base, const {WidgetState.hovered});
          final pressed = tones.fill(base, const {WidgetState.pressed});
          expect(rest, base);
          expect(
            hovered.computeLuminance(),
            greaterThan(base.computeLuminance()),
          );
          expect(pressed.computeLuminance(), lessThan(base.computeLuminance()));
          expect(tones.overlay(base, const {WidgetState.focused}), isNull);
        }
      },
    );

    test('disabled fades the fill and the words', () {
      expect(
        tones.fill(acid, const {WidgetState.disabled}).a,
        closeTo(0.38, 0.01),
      );
      expect(
        tones.foreground(violet, const {WidgetState.disabled}).a,
        closeTo(0.38, 0.01),
      );
    });

    testWidgets("a styleFrom fill reaches the button's face", (tester) async {
      await tester.pumpWidget(
        _app(
          CyberdeckThemeData.night(),
          CyberdeckButton(
            onPressed: () {},
            style: CyberdeckButton.styleFrom(fill: violet),
            child: const Text('Go'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final face = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(CyberdeckButton),
              matching: find.byWidgetPredicate(
                (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
              ),
            )
            .first,
      );
      expect((face.decoration as ShapeDecoration).color, violet);
    });
  });
}
