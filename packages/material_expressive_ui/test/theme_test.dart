/// Theme presets, foundation resolution, inherited scope and host behavior.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'palette_fixtures.dart';

import 'package:material_expressive_ui/src/material_expressive/parts/behaviour_platform.dart';

void main() {
  testWidgets('a root scope replaces the fallback text style; a nested one '
      'keeps the style it is given', (tester) async {
    final theme = ExpressiveThemeData.baseline(Brightness.light);
    // MaterialApp hands WidgetsApp this error style; a bare WidgetsApp none.
    const error = TextStyle(
      color: Color(0xD0FF0000),
      fontSize: 48,
      decoration: TextDecoration.underline,
      decorationColor: Color(0xFFFFFF00),
      decorationStyle: TextDecorationStyle.double,
    );
    for (final ground in <TextStyle?>[error, null]) {
      await tester.pumpWidget(
        WidgetsApp(
          key: ValueKey(ground),
          color: const Color(0xFF000000),
          textStyle: ground,
          builder: (context, _) =>
              ExpressiveTheme(data: theme, child: const Text('Words')),
        ),
      );
      final style = tester
          .renderObject<RenderParagraph>(find.text('Words'))
          .text
          .style!;
      expect(style.decoration, isNot(TextDecoration.underline));
      expect(style.fontSize, theme.type.bodyLarge.fontSize);
      expect(style.color, theme.colors.onSurface);
    }
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 11, letterSpacing: 2),
          child: ExpressiveTheme(data: theme, child: const Text('Words')),
        ),
      ),
    );
    final nested = tester
        .renderObject<RenderParagraph>(find.text('Words'))
        .text
        .style!;
    expect(nested.fontSize, 11);
    expect(nested.letterSpacing, 2);
    expect(nested.color, theme.colors.onSurface);
  });

  test('the shape scheme is the one way to an app\'s corners', () {
    final base = ExpressiveThemeData.baseline(Brightness.light);
    const low = RawShapeScheme(
      corners: RawCornerScale(
        extraSmall: 0,
        small: 4,
        medium: 8,
        large: 12,
        extraLarge: 20,
      ),
    );
    final themed = base.copyWith(shapeScheme: low);
    double at(ExpressiveThemeData t, ExpressiveCorner step) =>
        t.shapes.corner(step).topStart.resolve(const Size(100, 40));
    expect(
      [
        for (final step in const [
          ExpressiveCorner.none,
          ExpressiveCorner.extraSmall,
          ExpressiveCorner.small,
          ExpressiveCorner.medium,
          ExpressiveCorner.large,
          ExpressiveCorner.extraLarge,
          ExpressiveCorner.full,
        ])
          at(themed, step),
      ],
      [0, 0, 4, 8, 12, 20, 20],
    );
    expect(themed, base.copyWith(shapeScheme: low));
    expect(themed.hashCode, base.copyWith(shapeScheme: low).hashCode);
    expect(themed, isNot(base));
    expect(themed.copyWith().shapeScheme, low);
    expect(
      at(ExpressiveThemeData.lerp(base, themed, .5), ExpressiveCorner.medium),
      (at(base, ExpressiveCorner.medium) + 8) / 2,
    );
    expect(themed.toDiagnosticsNode().toStringDeep(), contains('shapeScheme'));
  });

  test('a nested outline subtracts the actual inset in rounded and square outlines', () {
    const rect = Rect.fromLTWH(0, 0, 100, 40);
    for (final radius in [0.0, 8.0, 28.0]) {
      final outer = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
      );
      final inner = ExpressiveInsetBorder(outer, inset: 4);
      final expected = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          (radius - 4).clamp(0, double.infinity),
        ),
      );
      final actualPath = inner.getOuterPath(rect);
      final expectedPath = expected.getOuterPath(rect);
      for (var y = .25; y < rect.height; y += .5) {
        for (var x = .25; x < rect.width; x += .5) {
          final point = Offset(x, y);
          expect(
            actualPath.contains(point),
            expectedPath.contains(point),
            reason: '$radius at $point',
          );
        }
      }
    }
  });

  group('the test themes', () {
    test('offers the test themes, baseline first', () {
      expect(testThemeIds.first, 'baseline');
    });

    test('carries the theme record in the brightness asked for', () {
      for (final brightness in Brightness.values) {
        final t = ExpressiveThemeData.baseline(brightness);
        expect(t.id, 'baseline');
        expect(t.brightness, brightness);
        expect(ExpressiveThemeData.baseline(brightness), t);
      }
    });

    // Each part is its foundation's resolver's, in the brightness asked
    // for, and has value equality (the scope's updateShouldNotify reads
    // it). What each part holds is pinned in its foundation's own test.
    test('every theme wears the one type scale and the corner scale', () {
      for (final id in testThemeIds) {
        for (final brightness in Brightness.values) {
          final t = testTheme(id, brightness);
          final baseline = ExpressiveThemeData.baseline(brightness);
          expect(t.type, baseline.type);
          expect(t.shapes, baseline.shapes);
        }
      }
    });

    test('refuses a theme it does not have', () {
      expect(() => testTheme('nope', Brightness.light), throwsArgumentError);
    });
  });

  group('context.expressiveTheme', () {
    testWidgets('reads the nearest scope', (tester) async {
      final dark = ExpressiveThemeData.baseline(Brightness.dark);
      late ExpressiveThemeData read;
      await tester.pumpWidget(
        ExpressiveTheme(
          data: dark,
          child: Builder(
            builder: (context) {
              read = context.expressiveTheme;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read, dark);
    });

    testWidgets('outside any scope, wears the default preset', (tester) async {
      late ExpressiveThemeData read;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            read = context.expressiveTheme;
            return const SizedBox.shrink();
          },
        ),
      );
      expect(read.id, testThemeIds.first);
    });
  });

  // A retinted page (Earshot's Show wears its cover's scheme inside the
  // app's host) must take the retint's ink: uncoloured text and glyphs
  // under a nested scope read its onSurface, not the ink of the theme the
  // host set around it.
  group('ExpressiveTheme ink', () {
    testWidgets('uncoloured ExpressiveText and glyphs inside a scope take '
        "the scope's onSurface", (tester) async {
      final app = ExpressiveThemeData.baseline(Brightness.light);
      final page = testTheme('bloom', Brightness.dark);
      expect(page.colors.onSurface, isNot(app.colors.onSurface));
      await tester.pumpWidget(
        ExpressiveHost(
          theme: app,
          brightness: Brightness.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: ExpressiveTheme(
              data: page,
              child: const Column(
                children: <Widget>[
                  ExpressiveText.headline('Slow Groove'),
                  ExpressiveIcon(ExpressiveSymbols.check),
                ],
              ),
            ),
          ),
        ),
      );
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(ExpressiveText),
          matching: find.byType(Text),
        ),
      );
      expect(text.style?.color, page.colors.onSurface);
      final glyph = tester.element(find.byType(ExpressiveIcon));
      expect(IconTheme.of(glyph).color, page.colors.onSurface);
    });

    testWidgets("a surface's content colour inside the scope still wins", (
      tester,
    ) async {
      final page = testTheme('bloom', Brightness.light);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: ExpressiveTheme(
            data: page,
            child: ExpressiveSurface(
              shape: page.shapes.medium,
              color: page.colors.primary,
              contentColor: page.colors.onPrimary,
              child: const ExpressiveText.body('On primary'),
            ),
          ),
        ),
      );
      final text = tester.widget<Text>(
        find.descendant(
          of: find.byType(ExpressiveText),
          matching: find.byType(Text),
        ),
      );
      expect(text.style?.color, page.colors.onPrimary);
    });
  });

  group('ExpressiveHost', () {
    testWidgets('mounts the theme in the brightness asked for', (tester) async {
      late ExpressiveThemeData read;
      await tester.pumpWidget(
        ExpressiveHost(
          brightness: Brightness.dark,
          child: Builder(
            builder: (context) {
              read = context.expressiveTheme;
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(read.brightness, Brightness.dark);
    });

    testWidgets('follows the platform it is given (a preview\'s register)', (
      tester,
    ) async {
      for (final platform in <TargetPlatform>[
        TargetPlatform.android,
        TargetPlatform.iOS,
      ]) {
        late TargetPlatform read;
        await tester.pumpWidget(
          ExpressiveHost(
            platform: platform,
            child: Builder(
              builder: (context) {
                read = ExpressiveBehaviourPlatform.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(read, platform);
      }
    });
  });
}
