// The theme layer: a theme built in full from its public constructor, Neumorphism's day and night, the relief (its
// form, distance, intensity, blur and light) on the theme and in a part's style, an app's own extensions, and the light
// stood wherever the relief puts it, mirrored right to left.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
// The light's own math and the depth the painters read, which the main library keeps to the look.
import 'package:neumorphism_ui/src/neumorphism/helpers/relief.dart';
import 'package:neumorphism_ui/src/neumorphism/theme.dart'
    show NeumorphicLightPlacement;

class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.stripe);
  final double stripe;

  @override
  _Brand copyWith({double? stripe}) => _Brand(stripe ?? this.stripe);

  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(stripe + (other.stripe - stripe) * t);
}

/// The theme in scope under [theme] in [direction].
Future<NeumorphicThemeData> _scoped(
  WidgetTester tester,
  NeumorphicThemeData theme,
  TextDirection direction,
) async {
  late NeumorphicThemeData seen;
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: NeumorphicTheme(
        data: theme,
        child: Builder(
          builder: (context) {
            seen = NeumorphicTheme.of(context);
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return seen;
}

void main() {
  final porcelain = NeumorphicThemeData.porcelain();

  test('light and dark are porcelain by day and by night', () {
    expect(NeumorphicThemeData.light(), porcelain);
    expect(
      NeumorphicThemeData.dark(),
      NeumorphicThemeData.porcelain(Brightness.dark),
    );
    expect(NeumorphicThemeData.dark().dark, isTrue);
  });

  test('a theme built from its constructor holds every value as given', () {
    const relief = NeumorphicReliefStyle(
      form: NeumorphicForm.concave,
      distance: 1.6,
      intensity: 1.4,
      blur: .5,
      light: AlignmentDirectional.topEnd,
    );
    const button = NeumorphicStyle(iconSize: WidgetStatePropertyAll(30));
    final theme = NeumorphicThemeData(
      colors: porcelain.colors,
      relief: relief,
      motion: NeumorphicMotion.off,
      buttonStyle: button,
      extensions: RawThemeExtensions(const [_Brand(3)]),
    );
    expect(theme.relief, relief);
    expect(theme.motion, NeumorphicMotion.off);
    expect(theme.buttonStyle, button);
    expect(theme.cardStyle, isNull);
    expect(theme.glyphs, NeumorphicThemeData.lucide);
    expect(theme.extension<_Brand>()?.stripe, 3);
    expect(theme.reliefDepth.depth, 1.6);
    expect(theme.reliefDepth.strength, 1.4);
    expect(theme.textTheme, same(theme.textTheme));
  });

  test(
    'copyWith, lerp and equality carry the relief, glyphs and part styles',
    () {
      const a = NeumorphicReliefStyle(distance: 1, intensity: 1, blur: 1);
      const b = NeumorphicReliefStyle(
        form: NeumorphicForm.convex,
        distance: 2,
        intensity: 0,
        blur: 3,
      );
      final one = porcelain.copyWith(
        relief: a,
        chipStyle: const NeumorphicStyle(iconSize: WidgetStatePropertyAll(10)),
      );
      final two = porcelain.copyWith(
        relief: b,
        chipStyle: const NeumorphicStyle(iconSize: WidgetStatePropertyAll(30)),
      );
      expect(one, one.copyWith());
      expect(one.hashCode, one.copyWith().hashCode);
      expect(one == two, isFalse);
      final mid = NeumorphicThemeData.lerp(one, two, .5);
      expect(mid.relief.distance, 1.5);
      expect(mid.relief.intensity, .5);
      expect(mid.relief.blur, 2);
      expect(mid.relief.form, NeumorphicForm.convex);
      expect(mid.chipStyle?.iconSize?.resolve(const {}), 20);
      expect(NeumorphicReliefStyle.lerp(a, b, .25).form, isNull);
      expect(a.merge(b), b);
      expect(b.merge(const NeumorphicReliefStyle(blur: 9)).blur, 9);
      expect(b.copyWith(form: NeumorphicForm.dome).form, NeumorphicForm.dome);
    },
  );

  test("a part's style gives its own relief over the theme's, per state", () {
    final style = NeumorphicStyle(
      slots: {
        NeumorphicReliefStyle.slot: WidgetStateProperty.resolveWith(
          (states) => NeumorphicReliefStyle(
            form: states.contains(WidgetState.pressed)
                ? NeumorphicForm.concave
                : NeumorphicForm.convex,
          ),
        ),
      },
    );
    final under = const NeumorphicReliefStyle(blur: 2).asStyle();
    expect(
      RawStyleOf([style, under], const {}).relief,
      const NeumorphicReliefStyle(form: NeumorphicForm.convex, blur: 2),
    );
    expect(
      RawStyleOf([style, under], const {WidgetState.pressed}).relief?.form,
      NeumorphicForm.concave,
    );
    expect(const RawStyleOf([null], {}).relief, isNull);
  });

  testWidgets(
    'the light stands where the relief puts it, mirrored right to left',
    (tester) async {
      const throwDown = Offset(4, 6);
      // Neumorphism's own: the top start.
      var seen = await _scoped(tester, porcelain, TextDirection.ltr);
      expect(seen.colors.lit(throwDown), throwDown);
      seen = await _scoped(tester, porcelain, TextDirection.rtl);
      expect(seen.colors.lit(throwDown), const Offset(-4, 6));
      expect(seen.colors.litAngle(145), closeTo(215, 1e-9));
      // At the top end: the mirror of the top start.
      final end = porcelain.copyWith(
        relief: const NeumorphicReliefStyle(light: AlignmentDirectional.topEnd),
      );
      seen = await _scoped(tester, end, TextDirection.ltr);
      expect(seen.colors.lit(throwDown), const Offset(-4, 6));
      seen = await _scoped(tester, end, TextDirection.rtl);
      expect(seen.colors.lit(throwDown), throwDown);
      // Straight overhead: the shadow falls straight down, a gradient runs top to bottom.
      final top = porcelain.copyWith(
        relief: const NeumorphicReliefStyle(light: Alignment.topCenter),
      );
      seen = await _scoped(tester, top, TextDirection.ltr);
      expect(seen.colors.lit(throwDown), const Offset(0, 6));
      expect(seen.colors.litAngle(145), closeTo(180, 1e-9));
      // From below: the shadow throws up.
      final low = porcelain.copyWith(
        relief: const NeumorphicReliefStyle(light: Alignment.bottomLeft),
      );
      seen = await _scoped(tester, low, TextDirection.ltr);
      expect(seen.colors.lit(throwDown), const Offset(4, -6));
      expect(seen.colors.litDown(.25), .75);
    },
  );
}
