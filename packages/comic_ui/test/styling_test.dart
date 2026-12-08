import 'package:flutter_test/flutter_test.dart';
import 'package:comic_ui/comic_ui.dart';

import 'support.dart' show comicRounded;

void main() {
  test('corner scales are value objects and preserve caller outlines', () {
    final square = const ComicShapes();
    final round = comicRounded(8);
    expect(square.capsule, const RoundedRectangleBorder());
    expect(round.capsule, const StadiumBorder());
    const full = ComicShapes(full: CircleBorder());
    expect(round.copyWith(), round);
    expect(round.copyWith().hashCode, round.hashCode);
    expect(ComicShapes.lerp(square, round, 0), same(square));
    expect(ComicShapes.lerp(square, round, 1), same(round));
    final middle = ComicShapes.lerp(square, round, .5);
    expect(
      (middle.small as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(4),
    );
    expect(
      round.copyWith(small: const BeveledRectangleBorder()).small,
      const BeveledRectangleBorder(),
    );
    for (final scale in [square, round, full]) {
      for (final shape in [
        scale.small,
        scale.medium,
        scale.large,
        scale.capsule,
        scale.full,
      ]) {
        for (final direction in TextDirection.values) {
          final path = shape.getOuterPath(
            const Rect.fromLTWH(0, 0, 160, 80),
            textDirection: direction,
          );
          expect(path.contains(const Offset(80, 40)), isTrue);
          expect(path.getBounds().isFinite, isTrue);
        }
      }
    }
  });
  test(
    'state styles fall through only when the earlier layer resolves null',
    () {
      final own = ComicStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) =>
              s.contains(WidgetState.pressed) ? const Color(0xFFF44336) : null,
        ),
      );
      const component = ComicStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFF2196F3)),
      );
      expect(
        ComicStyleOf([own, component], const {}).backgroundColor,
        const Color(0xFF2196F3),
      );
      expect(
        ComicStyleOf(
          [own, component],
          const {WidgetState.pressed},
        ).backgroundColor,
        const Color(0xFFF44336),
      );
      expect(own.copyWith(), own);
      expect(own.merge(component).backgroundColor, own.backgroundColor);
    },
  );
  test(
    'forwarded styles retain state fall-through and freeze their layers',
    () {
      final pressed = ComicStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.pressed)
              ? const Color(0xFFF44336)
              : null,
        ),
      );
      const fallback = ComicStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFF2196F3)),
        foregroundColor: WidgetStatePropertyAll(Color(0xFFFFFFFF)),
        sideColor: WidgetStatePropertyAll(Color(0xFF000000)),
        overlayColor: WidgetStatePropertyAll(Color(0x00000000)),
        side: WidgetStatePropertyAll(BorderSide(width: 3)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(6)),
          ),
        ),
        padding: WidgetStatePropertyAll(EdgeInsets.all(12)),
        minimumSize: WidgetStatePropertyAll(Size(56, 48)),
        textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 18)),
        iconSize: WidgetStatePropertyAll(20),
      );
      final layers = <ComicStyle?>[null, pressed, fallback];
      final forwarded = ComicStyle.layered(layers);
      layers.clear();
      final rest = ComicStyleOf([forwarded], const {});
      expect(rest.backgroundColor, const Color(0xFF2196F3));
      expect(rest.foregroundColor, const Color(0xFFFFFFFF));
      expect(rest.sideColor, const Color(0xFF000000));
      expect(rest.overlayColor!.resolve({}), const Color(0x00000000));
      expect(rest.side, const BorderSide(width: 3));
      expect(
        rest.shape,
        const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
      );
      expect(rest.padding(TextDirection.ltr), const EdgeInsets.all(12));
      expect(rest.minimumSize, const Size(56, 48));
      expect(rest.textStyle, const TextStyle(fontSize: 18));
      expect(rest.iconSize, 20);
      expect(
        rest.at({WidgetState.pressed}).backgroundColor,
        const Color(0xFFF44336),
      );
      expect(ComicStyle.layered([null]).isEmpty, isTrue);
      expect(
        ComicStyle.layered([pressed]).backgroundColor,
        same(pressed.backgroundColor),
      );
      expect(
        ComicStyle.layered([pressed, pressed]).backgroundColor!.resolve({}),
        isNull,
      );
    },
  );
  test('style and stroke interpolation preserves unset endpoint slots', () {
    const unset = ComicStyle();
    const styled = ComicStyle(
      backgroundColor: WidgetStatePropertyAll(Color(0xFFF44336)),
    );
    expect(ComicStyle.lerp(unset, styled, 0), same(unset));
    expect(ComicStyle.lerp(unset, styled, 1), same(styled));
    expect(ComicStyle.lerp(null, styled, 0), isNull);
    expect(ComicStyle.lerp(styled, null, 1), isNull);
    expect(
      ComicStyle.lerp(unset, styled, .75)!.backgroundColor!.resolve({}),
      const Color(0xFFF44336),
    );
    final own = ComicThemeData.offset();
    final heavy = own.copyWith(
      shapeScheme: comicShapeScheme.copyWith(stroke: 4),
    );
    expect(ComicThemeData.lerp(own, heavy, 0), same(own));
    expect(ComicThemeData.lerp(own, heavy, 1), same(heavy));
    expect(ComicThemeData.lerp(own, heavy, .5).stroke, 3.25);
    const ownComponents = ComicComponentThemes();
    const themed = ComicComponentThemes(chipStyle: styled);
    expect(
      ComicComponentThemes.lerp(ownComponents, themed, 0),
      same(ownComponents),
    );
    expect(ComicComponentThemes.lerp(ownComponents, themed, 1), same(themed));
  });
  test('all derived themes retain typography, outlines, motion and component settings', () {
    final theme =
        (ComicThemeData.offset().copyWith(
          shapeScheme: comicShapeScheme.copyWith(stroke: 4),
          density: ComicDensity.compact,
          typeface: const ComicTypeface(
            display: RawTypeface(family: 'Display'),
            text: RawTypeface(family: 'Text'),
          ),
          components: const ComicComponentThemes(
            chipStyle: ComicStyle(
              backgroundColor: WidgetStatePropertyAll(Color(0xFFF44336)),
            ),
          ),
        )).copyWith(
          shapes: comicRounded(9),
          motion: const ComicMotion(state: Duration(milliseconds: 270)),
        );
    expect(theme.copyWith(), theme);
    expect(theme.copyWith().hashCode, theme.hashCode);
    for (final derived in [
      theme.atWidth(1200),
      theme.dotted,
      theme.lettersOn(const Color(0xFFFFFFFF)),
    ]) {
      expect(derived.shapes, theme.shapes);
      expect(derived.shapeScheme, theme.shapeScheme);
      expect(derived.density, theme.density);
      expect(derived.typeface, theme.typeface);
      expect(derived.components, theme.components);
      expect(derived.motion, theme.motion);
      expect(derived.type.body.fontFamily, 'Text');
      expect(derived.type.body.fontSize, 16);
      expect(derived.focus.width, 4.8);
    }
    final plain = ComicThemeData.offset();
    expect(ComicThemeData.lerp(plain, theme, 0), plain);
    expect(ComicThemeData.lerp(plain, theme, 1), theme);
    expect(
      ComicThemeData.lerp(plain, theme, .5).motion.state.inMilliseconds,
      195,
    );
  });
  for (final (name, act, caption, shade, ground) in [
    (
      'plum',
      const Color(0xff802651),
      const Color(0xffeed36a),
      const Color(0xff276c99),
      const Color(0xfff7eadb),
    ),
    (
      'pale',
      const Color(0xffeeeeee),
      const Color(0xFFFFFFFF),
      const Color(0xffdddddd),
      const Color(0xFFFFFFFF),
    ),
    (
      'grey',
      const Color(0xff777777),
      const Color(0xff777777),
      const Color(0xff777777),
      const Color(0xff777777),
    ),
  ]) {
    for (final brightness in Brightness.values) {
      test('from $name ${brightness.name} prints the colours it is given', () {
        final theme = ComicThemeData.from(
          primary: act,
          caption: caption,
          shade: shade,
          background: ground,
          brightness: brightness,
        );
        final c = theme.colors;
        expect(c.primary, act);
        expect(c.caption, caption);
        expect(c.shade, shade);
        expect(c.series, hasLength(6));
        const tones = ComicTones(
          info: Color(0xff123456),
          success: Color(0xff1a5c2a),
          warning: Color(0xff7a4a00),
          danger: Color(0xff9c1c24),
        );
        final given = ComicThemeData.from(
          primary: act,
          brightness: brightness,
          tones: tones,
        );
        expect(given.colors.status, tones);
      });
    }
  }
  testWidgets(
    'ComicTheme is captured as an InheritedTheme and applies motion',
    (tester) async {
      final data = ComicThemeData.offset().copyWith(
        motion: const ComicMotion(state: Duration(milliseconds: 270)),
      );
      final theme = ComicTheme(data: data, child: const SizedBox());
      expect(theme, isA<InheritedTheme>());
      await tester.pumpWidget(
        ComicApp(
          home: ComicTheme(
            data: data,
            child: Builder(
              builder: (context) {
                expect(
                  ComicMotion.of(context).state,
                  const Duration(milliseconds: 270),
                );
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
