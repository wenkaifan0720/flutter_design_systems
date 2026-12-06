// The slots ui_core 2.0's RawStyle opens, on Expressive's component style:
// each is drawn on a part as given (a filled button here, through the
// pressable every Expressive button stands on), and each survives copyWith,
// merge, layering and lerp. Also the theme's glyphs, extensions and faces.
library;

import 'dart:io';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

import 'gallery_support.dart' show loadExpressiveFonts, settle;

/// Compare reference images when they are available in the test bundle.
final bool _recorded =
    autoUpdateGoldenFiles || Directory('test/goldens').existsSync();

const _red = Color(0xFFB3261E);

Widget _app(Widget child, {ExpressiveThemeData? theme}) => ExpressiveApp(
  debugShowCheckedModeBanner: false,
  theme: theme ?? ExpressiveThemeData.baseline(),
  home: Center(child: child),
);

Widget _button(ExpressiveComponentThemeData style, {String label = 'Book'}) =>
    ExpressiveFilledButton(
      onPressed: () {},
      icon: const ExpressiveIcon(ExpressiveSymbols.add),
      style: style,
      child: Text(label),
    );

Finder get _face => find
    .descendant(
      of: find.byType(ExpressiveFilledButton),
      matching: find.byType(ExpressiveSurface),
    )
    .first;

final class _Brand extends RawThemeExtension<_Brand> {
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

void main() {
  setUpAll(loadExpressiveFonts);

  final full = ExpressiveComponentThemeData(
    iconColor: const WidgetStatePropertyAll(_red),
    borderRadius: const WidgetStatePropertyAll(
      BorderRadius.all(Radius.circular(6)),
    ),
    maximumSize: const WidgetStatePropertyAll(Size(300, 80)),
    fixedSize: const WidgetStatePropertyAll(Size(200, 56)),
    alignment: AlignmentDirectional.centerStart,
    mouseCursor: const WidgetStatePropertyAll(SystemMouseCursors.help),
    elevation: const WidgetStatePropertyAll(6),
    shadows: const WidgetStatePropertyAll([
      // Offset: tests draw shadows unblurred (debugDisableShadows).
      BoxShadow(color: _red, offset: Offset(0, 4), blurRadius: 4),
    ]),
    tapTargetSize: const Size(64, 64),
    motion: RawMotion.none,
    backgroundBuilder: (context, states, child) => const SizedBox.expand(),
    foregroundBuilder: (context, states, child) => child!,
  );

  test('every slot survives copyWith, merge, layering and lerp', () {
    expect(full.copyWith(), full);
    expect(full.isEmpty, isFalse);
    expect(const ExpressiveComponentThemeData().merge(full), full);
    final under = ExpressiveComponentThemeData.layered([
      const ExpressiveComponentThemeData(),
      full,
    ]);
    const none = <WidgetState>{};
    expect(under.iconColor!.resolve(none), _red);
    expect(under.fixedSize!.resolve(none), const Size(200, 56));
    expect(under.alignment, AlignmentDirectional.centerStart);
    expect(under.tapTargetSize, const Size(64, 64));
    expect(under.motion, RawMotion.none);
    expect(under.backgroundBuilder, isNotNull);
    final half = ExpressiveComponentThemeData.lerp(
      const ExpressiveComponentThemeData(
        elevation: WidgetStatePropertyAll(0),
        fixedSize: WidgetStatePropertyAll(Size(100, 40)),
      ),
      full,
      .5,
    );
    expect(half.elevation!.resolve(none), 3);
    expect(half.fixedSize!.resolve(none), const Size(150, 48));
  });

  testWidgets('borderRadius draws in the theme\'s corner style, as given', (
    tester,
  ) async {
    const radius = WidgetStatePropertyAll<BorderRadiusGeometry?>(
      BorderRadius.all(Radius.circular(6)),
    );
    await tester.pumpWidget(
      _app(_button(const ExpressiveComponentThemeData(borderRadius: radius))),
    );
    final round = tester.widget<ExpressiveSurface>(_face).shape;
    expect(round, isA<RoundedRectangleBorder>());
    expect(
      (round as RoundedRectangleBorder).borderRadius,
      const BorderRadius.all(Radius.circular(6)),
    );
    final base = ExpressiveThemeData.baseline();
    final c = base.shapeScheme.corners;
    final bevel = base.copyWith(
      shapeScheme: base.shapeScheme.copyWith(
        corners: RawCornerScale(
          style: RawCornerStyle.bevel,
          extraSmall: c.extraSmall,
          small: c.small,
          medium: c.medium,
          large: c.large,
          extraLarge: c.extraLarge,
        ),
      ),
    );
    await tester.pumpWidget(
      _app(
        _button(const ExpressiveComponentThemeData(borderRadius: radius)),
        theme: bevel,
      ),
    );
    // Past the theme's spring from the last pump's theme.
    await settle(tester);
    final cut = tester.widget<ExpressiveSurface>(_face).shape;
    expect(cut, isA<RawCornerBorder>());
    expect((cut as RawCornerBorder).style, RawCornerStyle.bevel);
  });

  testWidgets('fixed and most sizes hold the face; alignment places the '
      'content in it', (tester) async {
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(
            fixedSize: WidgetStatePropertyAll(Size(260, 64)),
            alignment: AlignmentDirectional.centerStart,
          ),
        ),
      ),
    );
    expect(tester.getSize(_face), const Size(260, 64));
    final face = tester.getRect(_face);
    final label = tester.getRect(find.text('Book'));
    expect(label.center.dx, lessThan(face.center.dx));
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(
            maximumSize: WidgetStatePropertyAll(Size(140, double.infinity)),
          ),
          label: 'A label far longer than the face may hold',
        ),
      ),
    );
    expect(tester.getSize(_face).width, lessThanOrEqualTo(140));
  });

  testWidgets('iconColor tints the glyphs, not the label', (tester) async {
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(
            iconColor: WidgetStatePropertyAll(_red),
          ),
        ),
      ),
    );
    final glyph = tester.element(find.byType(ExpressiveIcon));
    expect(IconTheme.of(glyph).color, _red);
    final label = tester.renderObject<RenderParagraph>(find.text('Book'));
    expect(label.text.style?.color, isNot(_red));
  });

  testWidgets('mouseCursor is the cursor over the part', (tester) async {
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(
            mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.help),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(_face));
    addTearDown(mouse.removePointer);
    await tester.pump();
    expect(
      RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
      SystemMouseCursors.help,
    );
  });

  testWidgets('tapTargetSize is the area a tap reaches', (tester) async {
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(tapTargetSize: Size(64, 64)),
        ),
      ),
    );
    expect(tester.getSize(find.byType(ExpressiveFilledButton)).height, 64);
    await tester.pumpWidget(
      _app(
        _button(const ExpressiveComponentThemeData(tapTargetSize: Size.zero)),
      ),
    );
    expect(
      tester.getSize(find.byType(ExpressiveFilledButton)),
      tester.getSize(_face),
    );
  });

  testWidgets('each button kind takes its own kind theme, and only its own', (
    tester,
  ) async {
    const red = ExpressiveComponentThemeData(
      backgroundColor: WidgetStatePropertyAll(_red),
    );
    final base = ExpressiveThemeData.baseline();
    final kinds = <String, (ExpressiveThemeData, Widget)>{
      'filled': (
        base.copyWith(filledButtonTheme: red),
        ExpressiveFilledButton(onPressed: () {}, child: const Text('Book')),
      ),
      'tonal': (
        base.copyWith(tonalButtonTheme: red),
        ExpressiveFilledButton.tonal(
          onPressed: () {},
          child: const Text('Book'),
        ),
      ),
      'outlined': (
        base.copyWith(outlinedButtonTheme: red),
        ExpressiveOutlinedButton(onPressed: () {}, child: const Text('Book')),
      ),
      'elevated': (
        base.copyWith(elevatedButtonTheme: red),
        ExpressiveElevatedButton(onPressed: () {}, child: const Text('Book')),
      ),
      'text': (
        base.copyWith(textButtonTheme: red),
        ExpressiveTextButton(onPressed: () {}, child: const Text('Book')),
      ),
    };
    Color? ground() => tester
        .widget<ExpressivePressable>(find.byType(ExpressivePressable).first)
        .color;
    for (final MapEntry(key: kind, value: (theme, button)) in kinds.entries) {
      await tester.pumpWidget(_app(button, theme: theme));
      await tester.pumpAndSettle();
      expect(ground(), _red, reason: '$kind takes its kind theme');
      for (final (other, _) in kinds.values) {
        if (identical(other, theme)) continue;
        await tester.pumpWidget(_app(button, theme: other));
        await tester.pumpAndSettle();
        expect(ground(), isNot(_red), reason: '$kind ignores the others');
      }
    }
  });

  testWidgets('elevation and shadows reach the face', (tester) async {
    await tester.pumpWidget(
      _app(
        _button(
          const ExpressiveComponentThemeData(
            elevation: WidgetStatePropertyAll(6),
          ),
        ),
      ),
    );
    final lifted = tester.widget<ExpressiveSpringValue>(
      find
          .descendant(of: _face, matching: find.byType(ExpressiveSpringValue))
          .first,
    );
    expect(lifted.value, 6);
    await tester.pumpWidget(
      _app(_button(ExpressiveComponentThemeData(shadows: full.shadows))),
    );
    expect(
      tester.widget<ExpressiveSurface>(_face).componentStyle?.shadows,
      full.shadows,
    );
  });

  testWidgets('the builders draw under and round the content', (tester) async {
    const under = Key('under');
    const round = Key('round');
    await tester.pumpWidget(
      _app(
        _button(
          ExpressiveComponentThemeData(
            backgroundBuilder: (context, states, child) {
              expect(child, isNull);
              return const ColoredBox(key: under, color: _red);
            },
            foregroundBuilder: (context, states, child) =>
                KeyedSubtree(key: round, child: child!),
          ),
        ),
      ),
    );
    expect(find.byKey(under), findsOneWidget);
    expect(tester.getSize(find.byKey(under)), tester.getSize(_face));
    expect(
      find.ancestor(of: find.text('Book'), matching: find.byKey(round)),
      findsOneWidget,
    );
  });

  testWidgets('motion: RawMotion.none lands at once, a timed one runs its '
      'time', (tester) async {
    Widget shown(double value, RawMotion token) => _app(
      ExpressiveSpringValue(
        value: value,
        motion: ExpressiveMotionKey.defaultSpatial,
        token: token,
        builder: (context, v, _) => Text('${v.round()}'),
      ),
    );
    await tester.pumpWidget(shown(0, RawMotion.none));
    await tester.pumpWidget(shown(100, RawMotion.none));
    await tester.pump();
    expect(find.text('100'), findsOneWidget);
    const timed = RawMotion.timed(
      duration: Duration(milliseconds: 200),
      curve: Curves.linear,
    );
    await tester.pumpWidget(shown(0, timed));
    await tester.pumpAndSettle();
    expect(find.text('0'), findsOneWidget);
    await tester.pumpWidget(shown(100, timed));
    // The first frame starts the clock.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('50'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('100'), findsOneWidget);
  });

  testWidgets("the theme's glyphs draw every part's, and a merge replaces "
      'one', (tester) async {
    final base = ExpressiveThemeData.baseline();
    expect(base.glyphs, ExpressiveGlyphs.symbols);
    final theme = base.copyWith(
      glyphs: base.glyphs.merge(
        const RawGlyphs.icons({RawGlyph.close: ExpressiveSymbols.cancel}),
      ),
    );
    await tester.pumpWidget(
      _app(const ExpressiveGlyph(RawGlyph.close), theme: theme),
    );
    expect(
      tester.widget<Icon>(find.byType(Icon)).icon,
      ExpressiveSymbols.cancel,
    );
    expect(theme.copyWith(), theme);
  });

  test("extensions ride on the theme, through copyWith and lerp", () {
    final base = ExpressiveThemeData.baseline();
    expect(base.extension<_Brand>(), isNull);
    final a = base.copyWith(
      extensions: RawThemeExtensions(const [_Brand(Color(0xFF000000))]),
    );
    final b = base.copyWith(
      extensions: RawThemeExtensions(const [_Brand(Color(0xFFFFFFFF))]),
    );
    expect(a.extension<_Brand>(), const _Brand(Color(0xFF000000)));
    expect(a.copyWith(), a);
    expect(
      ExpressiveThemeData.lerp(a, b, 1).extension<_Brand>(),
      const _Brand(Color(0xFFFFFFFF)),
    );
  });

  testWidgets("the theme lists its faces, so labels centre by their own "
      'capitals', (tester) async {
    final base = ExpressiveThemeData.baseline();
    final theme = base.copyWith(
      type: base.type.copyWith(
        text: const RawTypeface(family: 'Brand', capHeight: .66),
      ),
    );
    late BuildContext inside;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            inside = context;
            return const SizedBox.shrink();
          },
        ),
        theme: theme,
      ),
    );
    expect(RawTypefaceScope.capHeightOf(inside, 'Brand'), .66);
    expect(
      RawTypefaceScope.capHeightOf(inside, theme.type.displayLarge.fontFamily),
      .711,
    );
  });

  testWidgets(
    'a styled button, by day (goldens/style_slots)',
    (tester) async {
      tester.view.physicalSize = const Size(320, 160) * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _app(
          _button(
            ExpressiveComponentThemeData(
              iconColor: full.iconColor,
              borderRadius: full.borderRadius,
              fixedSize: full.fixedSize,
              alignment: full.alignment,
              shadows: full.shadows,
              backgroundBuilder: (context, states, child) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0x00FFFFFF), Color(0x40FFFFFF)],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await settle(tester);
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/style_slots/button_day.png'),
      );
    },
    tags: const ['goldens'],
    skip: !_recorded,
  );
}
