// The customisation pattern: a part's style over its theme slot over the look; the rule, shadow, shape, press,
// lettering and focus dials open, taken as given; a fill of the caller's own takes black or white words; the brand
// factory keeps its colours as given; the typeface reaches the parts and the Material theme under them.
import 'package:brutal_ui/brutal_parts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _gold = Color(0xFFFFD23F);
const _navy = Color(0xFF1B1B6F);

Widget _app(BrutalThemeData data, Widget child) => MaterialApp(
  debugShowCheckedModeBanner: false,
  builder: (context, home) => BrutalTheme(data: data, child: home!),
  home: Center(child: child),
);

/// The face of the first surface under [of].
BrutalSurfaceDecoration _faceUnder(WidgetTester tester, Finder of) {
  final animated = find.descendant(
    of: of,
    matching: find.byType(AnimatedBrutalSurface),
  );
  if (animated.evaluate().isNotEmpty) {
    return tester.widget<AnimatedBrutalSurface>(animated.first).decoration;
  }
  return tester
      .widget<BrutalSurface>(
        find.descendant(of: of, matching: find.byType(BrutalSurface)).first,
      )
      .decoration;
}

void main() {
  group('dials', () {
    test('the rule and the shadow take any value', () {
      final theme = BrutalThemeData.light().copyWith(
        borderWidth: 6,
        shadow: const BrutalShadow(
          offset: Offset(12, -3),
          color: _navy,
          fill: BrutalShadowFill.hatched,
        ),
      );
      expect(theme.borderWidth, 6);
      expect(theme.shadow.offset, const Offset(12, -3));
      expect(theme.shadowColor, _navy);
      expect(theme.shadowReach, 12);
      final bare = BrutalThemeData.light().copyWith(
        borderWidth: 0,
        shadow: BrutalShadow.none,
      );
      expect(bare.borderWidth, 0);
      expect(bare.shadow.casts, isFalse);
    });

    test('the other dials keep what they are given', () {
      final theme = BrutalThemeData.light().copyWith(
        borderColor: _navy,
        borderLine: BrutalBorderLine.double,
        shape: const StadiumBorder(),
        press: BrutalPress.lift,
        lettering: BrutalLettering.asWritten,
        focusStyle: const BrutalFocusStyle(
          form: BrutalFocusForm.outline,
          color: _gold,
        ),
      );
      expect(theme.ruleColor, _navy);
      expect(theme.borderLine, BrutalBorderLine.double);
      expect(theme.shape, const StadiumBorder());
      expect(theme.press, BrutalPress.lift);
      expect(theme.letters('Save'), 'Save');
      expect(BrutalThemeData.light().letters('Save'), 'SAVE');
      expect(theme.focusColor, _gold);
      expect(BrutalThemeData.lerp(BrutalThemeData.light(), theme, 1), theme);
    });

    testWidgets('the rule width reaches a part', (tester) async {
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light().copyWith(borderWidth: 3),
          BrutalButton(onPressed: () {}, child: const Text('Go')),
        ),
      );
      final face = _faceUnder(tester, find.byType(BrutalButton));
      // A null width means the theme's.
      expect(face.borderWidth, isNull);
      final surface = find.descendant(
        of: find.byType(BrutalButton),
        matching: find.byType(AnimatedBrutalSurface),
      );
      expect(BrutalTheme.of(tester.element(surface.first)).borderWidth, 3);
    });
  });

  group('layers', () {
    testWidgets('a kind slot styles every button of the kind', (tester) async {
      final theme = BrutalThemeData.light().copyWith(
        filledButtonStyle: const BrutalStyle(
          backgroundColor: WidgetStatePropertyAll(_gold),
        ),
      );
      await tester.pumpWidget(
        _app(
          theme,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrutalButton.filled(
                key: const Key('filled'),
                onPressed: () {},
                child: const Text('Buy'),
              ),
              BrutalButton(
                key: const Key('framed'),
                onPressed: () {},
                child: const Text('Later'),
              ),
            ],
          ),
        ),
      );
      expect(_faceUnder(tester, find.byKey(const Key('filled'))).fill, _gold);
      expect(
        _faceUnder(tester, find.byKey(const Key('framed'))).fill,
        theme.colors.surface,
      );
    });

    testWidgets('a part\'s style wins over its slot', (tester) async {
      final theme = BrutalThemeData.light().copyWith(
        chipStyle: const BrutalStyle(
          backgroundColor: WidgetStatePropertyAll(_navy),
        ),
      );
      await tester.pumpWidget(
        _app(
          theme,
          BrutalChip(
            label: const Text('Free'),
            selected: true,
            onSelected: (_) {},
            style: const BrutalStyle(
              backgroundColor: WidgetStatePropertyAll(_gold),
            ),
          ),
        ),
      );
      final face = _faceUnder(tester, find.byType(BrutalChip));
      expect(face.fill, _gold);
      // No foreground given: the words take black on gold by contrast, not
      // the look's paper.
      expect(face.foreground, const Color(0xFF000000));
    });

    testWidgets('a destructive button reads its slot over its kind\'s', (
      tester,
    ) async {
      final theme = BrutalThemeData.light().copyWith(
        filledButtonStyle: const BrutalStyle(
          backgroundColor: WidgetStatePropertyAll(_gold),
        ),
        destructiveButtonStyle: const BrutalStyle(
          backgroundColor: WidgetStatePropertyAll(_navy),
        ),
      );
      await tester.pumpWidget(
        _app(
          theme,
          BrutalButton.filled(
            onPressed: () {},
            isDestructiveAction: true,
            child: const Text('Delete'),
          ),
        ),
      );
      expect(_faceUnder(tester, find.byType(BrutalButton)).fill, _navy);
    });
  });

  group('words', () {
    test('words on a colour are black or white, whichever reads', () {
      expect(BrutalColors.textOn(_navy), const Color(0xFFFFFFFF));
      expect(BrutalColors.textOn(_gold), const Color(0xFF000000));
    });

    testWidgets('a block of the caller\'s colour picks its words', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(),
          const BrutalBlock(color: _navy, child: Text('Tonight')),
        ),
      );
      expect(
        _faceUnder(tester, find.byType(BrutalBlock)).foreground,
        const Color(0xFFFFFFFF),
      );
    });

    test('the brand factory keeps the colours it is given', () {
      final named = BrutalThemeData.from(signal: _gold, blue: _navy);
      expect(named.colors.blue, _navy);
      final brand = BrutalThemeData.from(signal: _navy);
      expect(brand.colors.signal, _navy);
      expect(brand.colors.onSignal, const Color(0xFFFFFFFF));
    });
  });

  group('typeface', () {
    test('any cap height is taken', () {
      const face = RawTypeface(family: 'Face', capHeight: 0.95);
      expect(face.capHeight, 0.95);
    });

    testWidgets('the face reaches the parts and the Material theme', (
      tester,
    ) async {
      const face = RawTypeface(family: 'TestFace', capHeight: 0.72);
      late BuildContext inside;
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light(typeface: face),
          Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final brutal = BrutalTheme.of(inside);
      expect(brutal.textTheme.body.fontFamily, 'TestFace');
      expect(brutal.capHeightFactor, 0.72);
      expect(Theme.of(inside).textTheme.bodyMedium?.fontFamily, 'TestFace');
    });

    test('the same family with a fallback added takes the fallback', () {
      // An app that adds a script's face to the look's own (Arabic, CJK) by
      // copyWith keeps the family and gains the fallback in every style, as
      // a theme built in that typeface has it.
      const own = BrutalThemeData.spaceGrotesk;
      final face = RawTypeface(
        family: own.family,
        package: own.package,
        capHeight: own.capHeight,
        fallback: const ['Noto Sans Arabic'],
      );
      final copied = BrutalThemeData.light().copyWith(typeface: face);
      final built = BrutalThemeData.light(typeface: face).textTheme;
      // The bundled face under its package's name, the app's face behind it
      // under its own: read as the package's ('packages/brutal_ui/Noto Sans
      // Arabic'), no app has it registered and the platform's face draws.
      expect(built.body.fontFamily, _registered(own));
      expect(built.body.fontFamilyFallback, ['Noto Sans Arabic']);
      final t = copied.textTheme;
      for (final (name, style, want) in [
        ('display', t.display, built.display),
        ('headline', t.headline, built.headline),
        ('title', t.title, built.title),
        ('body', t.body, built.body),
        ('label', t.label, built.label),
        ('secondary', t.secondary, built.secondary),
        ('caption', t.caption, built.caption),
      ]) {
        expect(style.fontFamily, want.fontFamily, reason: name);
        expect(style.fontFamilyFallback, want.fontFamilyFallback, reason: name);
      }
      expect(copied.typeface, face);
    });

    testWidgets("an app's face behind the bundled one reaches the Material "
        'theme as named', (tester) async {
      const own = BrutalThemeData.spaceGrotesk;
      final face = RawTypeface(
        family: own.family,
        package: own.package,
        capHeight: own.capHeight,
        fallback: const ['Noto Sans Arabic'],
      );
      late BuildContext inside;
      await tester.pumpWidget(
        _app(
          BrutalThemeData.light().copyWith(typeface: face),
          Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );
      final words = Theme.of(inside).textTheme.bodyMedium!;
      expect(words.fontFamily, _registered(own));
      expect(words.fontFamilyFallback, ['Noto Sans Arabic']);
      expect(BrutalTheme.of(inside).textTheme.body.fontFamilyFallback, [
        'Noto Sans Arabic',
      ]);
    });
  });
}

/// [typeface]'s family as the engine has it: a package's face under
/// `packages/<package>/`.
String _registered(RawTypeface typeface) => typeface.fontFamily!;
