// The Windows flavour's laws: every WinUI token is its XAML value, every
// metric its resource, the web flavour stays 0.9.1's, the flavour moves only
// what is its own, and the accent holds its contrast on every palette.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_parts.dart';

import 'palette_fixtures.dart';

import 'package:material_ui/material_ui.dart' show MaterialApp;

// microsoft-ui-xaml (MIT), controls/dev/CommonStyles/Common_themeresources_any.xaml:
// the Light dictionary's value, then the Default (dark) one's.
const _sourced = <String, (int, int)>{
  'textFillColorPrimary': (0xE4000000, 0xFFFFFFFF),
  'textFillColorSecondary': (0x9E000000, 0xC5FFFFFF),
  'textFillColorTertiary': (0x72000000, 0x87FFFFFF),
  'textFillColorDisabled': (0x5C000000, 0x5DFFFFFF),
  'textFillColorInverse': (0xFFFFFFFF, 0xE4000000),
  'textOnAccentFillColorPrimary': (0xFFFFFFFF, 0xFF000000),
  'textOnAccentFillColorSecondary': (0xB3FFFFFF, 0x80000000),
  'textOnAccentFillColorDisabled': (0xFFFFFFFF, 0x87FFFFFF),
  'controlFillColorDefault': (0xB3FFFFFF, 0x0FFFFFFF),
  'controlFillColorSecondary': (0x80F9F9F9, 0x15FFFFFF),
  'controlFillColorTertiary': (0x4DF9F9F9, 0x08FFFFFF),
  'controlFillColorDisabled': (0x4DF9F9F9, 0x0BFFFFFF),
  'controlFillColorInputActive': (0xFFFFFFFF, 0xB31E1E1E),
  'controlStrongFillColorDefault': (0x72000000, 0x8BFFFFFF),
  'controlStrongFillColorDisabled': (0x51000000, 0x3FFFFFFF),
  'controlSolidFillColorDefault': (0xFFFFFFFF, 0xFF454545),
  'subtleFillColorSecondary': (0x09000000, 0x0FFFFFFF),
  'subtleFillColorTertiary': (0x06000000, 0x0AFFFFFF),
  'controlAltFillColorSecondary': (0x06000000, 0x19000000),
  'controlAltFillColorTertiary': (0x0F000000, 0x0BFFFFFF),
  'controlAltFillColorQuarternary': (0x18000000, 0x12FFFFFF),
  'accentFillColorDisabled': (0x37000000, 0x28FFFFFF),
  'controlStrokeColorDefault': (0x0F000000, 0x12FFFFFF),
  'controlStrokeColorSecondary': (0x29000000, 0x18FFFFFF),
  'controlStrokeColorOnAccentDefault': (0x14FFFFFF, 0x14FFFFFF),
  'controlStrokeColorOnAccentSecondary': (0x66000000, 0x23000000),
  'controlStrongStrokeColorDefault': (0x72000000, 0x8BFFFFFF),
  'controlStrongStrokeColorDisabled': (0x37000000, 0x28FFFFFF),
  'cardStrokeColorDefault': (0x0F000000, 0x19000000),
  'surfaceStrokeColorDefault': (0x66757575, 0x66757575),
  'surfaceStrokeColorFlyout': (0x0F000000, 0x33000000),
  'dividerStrokeColorDefault': (0x0F000000, 0x15FFFFFF),
  'cardBackgroundFillColorDefault': (0xB3FFFFFF, 0x0DFFFFFF),
  'cardBackgroundFillColorSecondary': (0x80F6F6F6, 0x08FFFFFF),
  'layerFillColorDefault': (0x80FFFFFF, 0x4C3A3A3A),
  'layerFillColorAlt': (0xFFFFFFFF, 0x0DFFFFFF),
  'smokeFillColorDefault': (0x4D000000, 0x4D000000),
  'solidBackgroundFillColorBase': (0xFFF3F3F3, 0xFF202020),
  'solidBackgroundFillColorBaseAlt': (0xFFDADADA, 0xFF0A0A0A),
  'solidBackgroundFillColorTertiary': (0xFFF9F9F9, 0xFF282828),
  'systemFillColorSuccess': (0xFF0F7B0F, 0xFF6CCB5F),
  'systemFillColorCaution': (0xFF9D5D00, 0xFFFCE100),
  'systemFillColorCritical': (0xFFC42B1C, 0xFFFF99A4),
  'systemFillColorAttentionBackground': (0x80F6F6F6, 0x08FFFFFF),
  'systemFillColorSuccessBackground': (0xFFDFF6DD, 0xFF393D1B),
  'systemFillColorCautionBackground': (0xFFFFF4CE, 0xFF433519),
  'systemFillColorCriticalBackground': (0xFFFDE7E9, 0xFF442726),
  'focusStrokeColorOuter': (0xE4000000, 0xFFFFFFFF),
  'focusStrokeColorInner': (0xB3FFFFFF, 0xB3000000),
  'subtleFillColorTransparent': (0x00FFFFFF, 0x00FFFFFF),
  'controlAltFillColorDisabled': (0x00FFFFFF, 0x00FFFFFF),
};

Map<String, Color> _tokens(Fluent2WinColors c) => {
  'textFillColorPrimary': c.textFillColorPrimary,
  'textFillColorSecondary': c.textFillColorSecondary,
  'textFillColorTertiary': c.textFillColorTertiary,
  'textFillColorDisabled': c.textFillColorDisabled,
  'textFillColorInverse': c.textFillColorInverse,
  'textOnAccentFillColorPrimary': c.textOnAccentFillColorPrimary,
  'textOnAccentFillColorSecondary': c.textOnAccentFillColorSecondary,
  'textOnAccentFillColorDisabled': c.textOnAccentFillColorDisabled,
  'controlFillColorDefault': c.controlFillColorDefault,
  'controlFillColorSecondary': c.controlFillColorSecondary,
  'controlFillColorTertiary': c.controlFillColorTertiary,
  'controlFillColorDisabled': c.controlFillColorDisabled,
  'controlFillColorInputActive': c.controlFillColorInputActive,
  'controlStrongFillColorDefault': c.controlStrongFillColorDefault,
  'controlStrongFillColorDisabled': c.controlStrongFillColorDisabled,
  'controlSolidFillColorDefault': c.controlSolidFillColorDefault,
  'subtleFillColorSecondary': c.subtleFillColorSecondary,
  'subtleFillColorTertiary': c.subtleFillColorTertiary,
  'controlAltFillColorSecondary': c.controlAltFillColorSecondary,
  'controlAltFillColorTertiary': c.controlAltFillColorTertiary,
  'controlAltFillColorQuarternary': c.controlAltFillColorQuarternary,
  'accentFillColorDisabled': c.accentFillColorDisabled,
  'controlStrokeColorDefault': c.controlStrokeColorDefault,
  'controlStrokeColorSecondary': c.controlStrokeColorSecondary,
  'controlStrokeColorOnAccentDefault': c.controlStrokeColorOnAccentDefault,
  'controlStrokeColorOnAccentSecondary': c.controlStrokeColorOnAccentSecondary,
  'controlStrongStrokeColorDefault': c.controlStrongStrokeColorDefault,
  'controlStrongStrokeColorDisabled': c.controlStrongStrokeColorDisabled,
  'cardStrokeColorDefault': c.cardStrokeColorDefault,
  'surfaceStrokeColorDefault': c.surfaceStrokeColorDefault,
  'surfaceStrokeColorFlyout': c.surfaceStrokeColorFlyout,
  'dividerStrokeColorDefault': c.dividerStrokeColorDefault,
  'cardBackgroundFillColorDefault': c.cardBackgroundFillColorDefault,
  'cardBackgroundFillColorSecondary': c.cardBackgroundFillColorSecondary,
  'layerFillColorDefault': c.layerFillColorDefault,
  'layerFillColorAlt': c.layerFillColorAlt,
  'smokeFillColorDefault': c.smokeFillColorDefault,
  'solidBackgroundFillColorBase': c.solidBackgroundFillColorBase,
  'solidBackgroundFillColorBaseAlt': c.solidBackgroundFillColorBaseAlt,
  'solidBackgroundFillColorTertiary': c.solidBackgroundFillColorTertiary,
  'systemFillColorSuccess': c.systemFillColorSuccess,
  'systemFillColorCaution': c.systemFillColorCaution,
  'systemFillColorCritical': c.systemFillColorCritical,
  'systemFillColorAttentionBackground': c.systemFillColorAttentionBackground,
  'systemFillColorSuccessBackground': c.systemFillColorSuccessBackground,
  'systemFillColorCautionBackground': c.systemFillColorCautionBackground,
  'systemFillColorCriticalBackground': c.systemFillColorCriticalBackground,
  'focusStrokeColorOuter': c.focusStrokeColorOuter,
  'focusStrokeColorInner': c.focusStrokeColorInner,
  'subtleFillColorTransparent': c.subtleFillColorTransparent,
  'controlAltFillColorDisabled': c.controlAltFillColorDisabled,
};

void main() {
  test('every Windows token is its XAML value, by day and by night', () {
    for (final (dark, c) in [
      (false, Fluent2WinColors.light),
      (true, Fluent2WinColors.dark),
    ]) {
      final got = _tokens(c);
      expect(got.keys.toSet(), _sourced.keys.toSet());
      for (final MapEntry(:key, :value) in _sourced.entries) {
        expect(
          got[key]!.toARGB32(),
          dark ? value.$2 : value.$1,
          reason: '$key ${dark ? 'dark' : 'light'}',
        );
      }
    }
  });

  test('every Windows metric is its resource', () {
    // ControlCornerRadius, OverlayCornerRadius (Common_themeresources.xaml).
    expect(Fluent2WinMetrics.controlCorner, 4);
    expect(Fluent2WinMetrics.overlayCorner, 8);
    // ToggleSwitch_themeresources.xaml.
    expect(Fluent2WinMetrics.switchTrack, const Size(40, 20));
    expect(Fluent2WinMetrics.knobRest, 12);
    expect(Fluent2WinMetrics.knobHover, 14);
    expect(Fluent2WinMetrics.knobPressed, const Size(17, 14));
    // CheckBox_themeresources.xaml, RadioButton_themeresources.xaml.
    expect(Fluent2WinMetrics.checkBox, 20);
    expect(Fluent2WinMetrics.checkGlyph, 12);
    expect(Fluent2WinMetrics.checkDash, const Size(8, 1));
    expect(Fluent2WinMetrics.radio, 20);
    expect(Fluent2WinMetrics.radioDot, 12);
    expect(Fluent2WinMetrics.radioDotHover, 14);
    expect(Fluent2WinMetrics.radioDotPressed, 10);
    // Slider_themeresources.xaml.
    expect(Fluent2WinMetrics.sliderThumb, 18);
    expect(Fluent2WinMetrics.sliderInner, 12);
    expect(Fluent2WinMetrics.sliderInnerRest, 0.86);
    expect(Fluent2WinMetrics.sliderInnerHover, 1.167);
    expect(Fluent2WinMetrics.sliderInnerPressed, 0.71);
    expect(Fluent2WinMetrics.sliderTrack, 4);
    // NavigationView_rs1_themeresources.xaml.
    expect(Fluent2WinMetrics.paneItem, 36);
    expect(Fluent2WinMetrics.paneIndicator, const Size(3, 16));
    // InfoBar, ContentDialog, TeachingTip, ListViewItem resources.
    expect(Fluent2WinMetrics.infoBarMinHeight, 48);
    expect(Fluent2WinMetrics.dialogPadding, 24);
    expect(Fluent2WinMetrics.dialogButtonSpacing, 8);
    expect(Fluent2WinMetrics.dialogMinWidth, 320);
    expect(Fluent2WinMetrics.dialogMaxWidth, 548);
    expect(Fluent2WinMetrics.dialogTitleGap, 12);
    expect(Fluent2WinMetrics.teachingTipMinWidth, 320);
    expect(Fluent2WinMetrics.teachingTipMaxWidth, 336);
    expect(Fluent2WinMetrics.teachingTipPadding, 12);
    expect(Fluent2WinMetrics.listItem, 40);
    // ControlFasterAnimationDuration, ControlFastAnimationDuration,
    // ControlNormalAnimationDuration, ControlFastOutSlowInKeySpline.
    expect(Fluent2WinMetrics.faster, const Duration(milliseconds: 83));
    expect(Fluent2WinMetrics.fast, const Duration(milliseconds: 167));
    expect(Fluent2WinMetrics.normal, const Duration(milliseconds: 250));
    expect(Fluent2WinMetrics.fastOutSlowIn, const Cubic(0, 0, 0, 1));
  });

  test('the web flavour is the default and 0.9.1\'s', () {
    for (final p in testPalettes) {
      for (final b in Brightness.values) {
        final web = testTheme(p.id, b);
        expect(web.flavor, Fluent2Flavor.web);
        expect(identical(web, testTheme(p.id, b)), isTrue);
        expect(web.typeface, Fluent2Typeface.look);
        expect(web.shapeScheme, Fluent2ThemeData.defaultShapeScheme);
        expect(web.radiusMedium, 4);
      }
    }
  });

  test('the Windows preset: Mica fallback, Segoe UI Variable, 4 and 8', () {
    for (final b in Brightness.values) {
      final win = testTheme(testPalettes.first.id, b, Fluent2Flavor.windows);
      expect(win.flavor, Fluent2Flavor.windows);
      expect(
        win.background.toARGB32(),
        b == Brightness.dark ? 0xFF202020 : 0xFFF3F3F3,
      );
      expect(win.typeface, Fluent2Typeface.windows);
      expect(win.shapeScheme, Fluent2ThemeData.windowsShapeScheme);
      expect(win.radiusMedium, 4);
      expect(win.radiusXLarge, 8);
      // Segoe UI Variable's optical sizes: Small to 12, Text below 20,
      // Display from 20.
      for (final (size, face) in [
        (12.0, 'Segoe UI Variable Small'),
        (14.0, 'Segoe UI Variable Text'),
        (20.0, 'Segoe UI Variable Display'),
      ]) {
        expect(
          Fluent2Typeface.windows
              .style(size, size + 4, 400, const Color(0xFF000000))
              .fontFamily,
          face,
        );
      }
    }
  });

  test('the flavour moves only its own values, and back', () {
    final web = testTheme(testPalettes.first.id, Brightness.light);
    expect(
      web
          .copyWith(flavor: Fluent2Flavor.windows)
          .copyWith(flavor: Fluent2Flavor.web),
      web,
    );
    const clear = Color(0x00000000);
    final own = web
        .copyWith(background: clear)
        .copyWith(flavor: Fluent2Flavor.windows);
    expect(own.background, clear);
    final win = web.copyWith(flavor: Fluent2Flavor.windows);
    expect(win.copyWith(background: clear).background, clear);
    expect(
      win
          .copyWith(shapeScheme: Fluent2ThemeData.defaultShapeScheme)
          .shapeScheme,
      Fluent2ThemeData.defaultShapeScheme,
    );
  });

  test('adaptivePlatformFlavor: Windows on Windows, the web elsewhere', () {
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      expect(
        Fluent2Flavor.adaptivePlatformFlavor,
        platform == TargetPlatform.windows
            ? Fluent2Flavor.windows
            : Fluent2Flavor.web,
      );
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Fluent2Host(flavor:) themes what it holds', (tester) async {
    late Fluent2ThemeData theme;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) =>
            Fluent2Host(flavor: Fluent2Flavor.windows, child: child!),
        home: Builder(
          builder: (context) {
            theme = context.fluent2Theme;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(theme.flavor, Fluent2Flavor.windows);
    expect(theme.shapeScheme, Fluent2ThemeData.windowsShapeScheme);
  });

  testWidgets('Fluent2Host(flavor:) turns the themes it is given', (
    tester,
  ) async {
    late Fluent2ThemeData theme;
    final id = testPalettes[1].id;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => Fluent2Host(
          flavor: Fluent2Flavor.windows,
          light: testTheme(id, Brightness.light),
          dark: testTheme(id, Brightness.dark),
          child: child!,
        ),
        home: Builder(
          builder: (context) {
            theme = context.fluent2Theme;
            return const SizedBox();
          },
        ),
      ),
    );
    expect(theme.flavor, Fluent2Flavor.windows);
    expect(theme, testTheme(id, Brightness.light, Fluent2Flavor.windows));
  });

  test('the accent holds 4.5:1 on every palette and brand', () {
    final themes = <String, Fluent2ThemeData Function(Brightness)>{
      for (final p in testPalettes)
        p.id: (b) => testTheme(p.id, b, Fluent2Flavor.windows),
      // Brands whose ramps sit light or dark: Windows' gold, teal, mint
      // and violet accents.
      for (final c in const [
        Color(0xFFFFB900),
        Color(0xFF00B7C3),
        Color(0xFF00CC6A),
        Color(0xFF8764B8),
      ])
        '$c': (b) => Fluent2ThemeData.from(
          brand: c,
          brightness: b,
          flavor: Fluent2Flavor.windows,
        ),
    };
    for (final MapEntry(key: id, value: make) in themes.entries) {
      for (final b in Brightness.values) {
        final t = make(b);
        final p = (id: id);
        final a = Fluent2WinAccent.of(t);
        final w = Fluent2WinColors.of(t);
        final on = b == Brightness.dark
            ? const Color(0xFF000000)
            : const Color(0xFFFFFFFF);
        expect(
          RawPalette.contrastRatio(on, a.fill),
          greaterThanOrEqualTo(4.5),
          reason: '${p.id} $b fill',
        );
        expect(
          RawPalette.contrastRatio(a.text, w.solidBackgroundFillColorBase),
          greaterThanOrEqualTo(4.5),
          reason: '${p.id} $b text',
        );
      }
    }
  });

  // What the comparison with Microsoft's images moved: read off the drawn
  // widgets, in both flavours.
  Future<void> pumpIn(
    WidgetTester tester,
    Fluent2Flavor flavor,
    Widget child,
  ) => tester.pumpWidget(
    MaterialApp(
      builder: (context, c) =>
          Fluent2Host(flavor: flavor, brightness: Brightness.light, child: c!),
      home: Center(child: child),
    ),
  );

  for (final flavor in Fluent2Flavor.values) {
    final windows = flavor == Fluent2Flavor.windows;
    testWidgets(
      'a ${flavor.name} menu row: glyph column ${windows ? 'kept' : 'dropped'}, '
      'clear at rest ${windows ? 'yes' : 'no'}',
      (tester) async {
        await pumpIn(
          tester,
          flavor,
          Fluent2Menu<String>(
            onSelected: (_) {},
            items: const [
              Fluent2MenuItem('copy', 'Copy', icon: Fluent2Icons.copy),
              Fluent2MenuItem('rename', 'Rename'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        final copy = tester.getTopLeft(find.text('Copy')).dx;
        final rename = tester.getTopLeft(find.text('Rename')).dx;
        expect(rename, windows ? copy : lessThan(copy));
        final row = tester.widget<Container>(
          find
              .ancestor(
                of: find.text('Rename'),
                matching: find.byWidgetPredicate(
                  (w) =>
                      w is Container &&
                      w.decoration is BoxDecoration &&
                      (w.decoration! as BoxDecoration).borderRadius != null,
                ),
              )
              .first,
        );
        expect((row.decoration! as BoxDecoration).color!.a, windows ? 0 : 1);
      },
    );

    testWidgets('a ${flavor.name} InfoBar sets its message '
        '${windows ? '12' : 'a space'} after its title', (tester) async {
      await pumpIn(
        tester,
        flavor,
        const SizedBox(
          width: 600,
          child: Fluent2MessageBar(title: 'Title', body: 'Body'),
        ),
      );
      final words = tester
          .widget<RichText>(
            find.byWidgetPredicate(
              (w) =>
                  w is RichText &&
                  w.text
                      .toPlainText(includePlaceholders: false)
                      .endsWith('Body'),
            ),
          )
          .text;
      final spans = <InlineSpan>[];
      words.visitChildren((span) {
        spans.add(span);
        return true;
      });
      final gaps = spans.whereType<WidgetSpan>().map((s) => s.child);
      if (windows) {
        expect((gaps.single as SizedBox).width, 12);
        expect(
          spans.whereType<TextSpan>().map((s) => s.text),
          contains('Title'),
        );
      } else {
        expect(gaps, isEmpty);
        expect(
          spans.whereType<TextSpan>().map((s) => s.text),
          contains('Title '),
        );
      }
    });
  }

  testWidgets('a Windows mixed check box draws the 8 x 1 dash', (tester) async {
    await pumpIn(
      tester,
      Fluent2Flavor.windows,
      Fluent2Checkbox(value: null, label: 'Mixed', onChanged: (_) {}),
    );
    expect(
      find.byWidgetPredicate(
        (w) => w is SizedBox && w.width == 8 && w.height == 1,
      ),
      findsOneWidget,
    );
  });

  bool shadowed(WidgetTester tester, Finder of) => tester
      .widgetList(
        find.descendant(of: of, matching: find.byWidgetPredicate((w) => true)),
      )
      .any((w) {
        final d = switch (w) {
          Container(:final decoration) => decoration,
          DecoratedBox(:final decoration) => decoration,
          _ => null,
        };
        return switch (d) {
          BoxDecoration(:final boxShadow?) => boxShadow.isNotEmpty,
          ShapeDecoration(:final shadows?) => shadows.isNotEmpty,
          _ => false,
        };
      });

  for (final flavor in Fluent2Flavor.values) {
    final windows = flavor == Fluent2Flavor.windows;
    testWidgets('a ${flavor.name} list group and stat card '
        '${windows ? 'cast no shadow (WinUI cards)' : 'stand on shadows'}', (
      tester,
    ) async {
      await pumpIn(
        tester,
        flavor,
        const SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Fluent2ListGroup(children: [Fluent2ListItem(title: 'Row')]),
              Fluent2Stat(label: 'Open', value: '30'),
            ],
          ),
        ),
      );
      expect(shadowed(tester, find.byType(Fluent2ListGroup)), !windows);
      expect(shadowed(tester, find.byType(Fluent2Stat)), !windows);
    });

    testWidgets('a ${flavor.name} chosen list row '
        '${windows ? 'wears' : 'goes without'} the selection pill', (
      tester,
    ) async {
      await pumpIn(
        tester,
        flavor,
        SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Fluent2ListItem(title: 'Chosen', selected: true, onTap: () {}),
              Fluent2ListItem(title: 'Other', onTap: () {}),
            ],
          ),
        ),
      );
      final pill = find.byWidgetPredicate(
        (w) =>
            w is Container &&
            w.constraints ==
                const BoxConstraints.tightFor(width: 3, height: 16),
      );
      expect(pill, windows ? findsOneWidget : findsNothing);
      if (windows) {
        final chosen = tester.getRect(find.byType(Fluent2ListItem).first);
        final at = tester.getRect(pill);
        expect(at.left, chosen.left);
        expect(at.center.dy, moreOrLessEquals(chosen.center.dy));
      }
    });
  }

  for (final brightness in Brightness.values) {
    testWidgets('a Windows card themed apart from its page (${brightness.name} '
        'on the other) lays its fill over its own ground', (tester) async {
      final theme = testTheme('lapis', brightness, Fluent2Flavor.windows);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, c) => Fluent2Host(
            flavor: Fluent2Flavor.windows,
            brightness: brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
            child: c!,
          ),
          home: Center(
            child: Fluent2Theme(
              data: theme,
              child: const SizedBox(
                width: 300,
                child: Fluent2Card(children: [Text('Members save 10%')]),
              ),
            ),
          ),
        ),
      );
      final fill = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(Fluent2Card),
              matching: find.byType(Container),
            ),
          )
          .map(
            (c) => switch (c.decoration) {
              BoxDecoration(:final color?) => color,
              ShapeDecoration(:final color?) => color,
              _ => null,
            },
          )
          .nonNulls
          .first;
      expect(fill.a, 1.0);
      final a = theme.colors.neutralForeground1.computeLuminance();
      final b = fill.computeLuminance();
      final ratio = a > b ? (a + 0.05) / (b + 0.05) : (b + 0.05) / (a + 0.05);
      expect(ratio, greaterThanOrEqualTo(4.5));
    });
  }
}
