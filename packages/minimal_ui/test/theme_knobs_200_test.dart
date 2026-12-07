// 2.0's theme knobs: what an app sets on the theme reaches the parts.
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:minimal_ui/minimal_ui.dart';

import 'support/column_host.dart';

class _Brand extends RawThemeExtension<_Brand> {
  const _Brand(this.hue);
  final Color hue;
  @override
  _Brand copyWith({Color? hue}) => _Brand(hue ?? this.hue);
  @override
  _Brand lerp(_Brand? other, double t) =>
      other == null ? this : _Brand(Color.lerp(hue, other.hue, t)!);
}

void main() {
  final light = MinimalThemeData.standard();

  BoxDecoration face(WidgetTester tester) {
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalCard),
            matching: find.byType(Container),
          )
          .first,
    );
    return box.decoration! as BoxDecoration;
  }

  BoxDecoration? rim(WidgetTester tester) {
    final box = tester.widget<Container>(
      find
          .descendant(
            of: find.byType(MinimalCard),
            matching: find.byType(Container),
          )
          .first,
    );
    return box.foregroundDecoration as BoxDecoration?;
  }

  group('card treatment', () {
    testWidgets('the theme sets every card; a card names its own', (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalCard(child: Text('a')),
          theme: light.copyWith(cardTreatment: MinimalCardTreatment.raised),
        ),
      );
      expect(face(tester).boxShadow, light.shadowSm);
      expect(rim(tester)?.border, isNull, reason: 'a raised card has no rim');

      await tester.pumpWidget(
        columnHost(
          const MinimalCard(
            treatment: MinimalCardTreatment.tinted,
            child: Text('a'),
          ),
          theme: light.copyWith(cardTreatment: MinimalCardTreatment.raised),
        ),
      );
      await tester.pumpAndSettle();
      expect(face(tester).color, light.primarySubtle);
      expect(face(tester).boxShadow, isNull);
    });

    testWidgets('inset sinks the fill inside the rim', (tester) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalCard(
            treatment: MinimalCardTreatment.inset,
            child: Text('a'),
          ),
        ),
      );
      expect(face(tester).color, light.sunken);
      expect(rim(tester)?.border, isNotNull);
    });
  });

  group('lines', () {
    test('a hairline of 0 is no rule', () {
      expect(light.copyWith(hairline: 0).rule, BorderSide.none);
      expect(light.copyWith(hairline: .5).rule.width, .5);
    });

    testWidgets('a rim of 0 draws no rim on a card', (tester) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalCard(child: Text('a')),
          theme: light.copyWith(borderWidth: 0),
        ),
      );
      expect(rim(tester)?.border, isNull);
    });
  });

  group('motion', () {
    testWidgets("parts read the theme's timings, and none under Reduce "
        'Motion', (tester) async {
      const slow = MinimalMotion(base: Duration(milliseconds: 400));
      late MinimalMotion read;
      Widget probe() => Builder(
        builder: (context) {
          read = MinimalMotion.of(context);
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        columnHost(probe(), theme: light.copyWith(motion: slow)),
      );
      expect(read, slow);
      await tester.pumpWidget(
        columnHost(
          RawMotionScope(mode: RawMotionMode.off, child: probe()),
          theme: light.copyWith(motion: slow),
        ),
      );
      expect(read, MinimalMotion.off);
    });

    test('timings blend between themes', () {
      final halfway = MinimalMotion.lerp(
        MinimalMotion.standard,
        const MinimalMotion(base: Duration(milliseconds: 220)),
        .5,
      );
      expect(halfway.base, const Duration(milliseconds: 170));
    });
  });

  group('glyphs', () {
    testWidgets("an app's glyph reaches the parts that draw that role", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalGlyph(RawGlyph.close),
          theme: light.copyWith(
            glyphs: MinimalGlyphs.lucide.merge(
              RawGlyphs({RawGlyph.close: (context) => const Text('×')}),
            ),
          ),
        ),
      );
      expect(find.text('×'), findsOneWidget);
    });

    testWidgets("a role the theme's set lacks falls back to Lucide's", (
      tester,
    ) async {
      await tester.pumpWidget(
        columnHost(
          const MinimalGlyph(RawGlyph.check),
          theme: light.copyWith(glyphs: RawGlyphs.empty),
        ),
      );
      expect(find.byType(Icon), findsOneWidget);
    });
  });

  test("an app's extension rides on the theme and blends", () {
    final a = light.copyWith(
      extensions: RawThemeExtensions([const _Brand(Color(0xFF000000))]),
    );
    final b = light.copyWith(
      extensions: RawThemeExtensions([const _Brand(Color(0xFFFFFFFF))]),
    );
    expect(a.extension<_Brand>()?.hue, const Color(0xFF000000));
    expect(
      MinimalThemeData.lerp(a, b, .5).extension<_Brand>()?.hue,
      Color.lerp(const Color(0xFF000000), const Color(0xFFFFFFFF), .5),
    );
  });

  test("the look's shadows are recast by night; an app's stay", () {
    final night = MinimalThemeData.standard(Brightness.dark);
    expect(
      light.copyWith(colors: night.colors).elevation,
      MinimalElevation.of(Brightness.dark),
    );
    expect(
      light
          .copyWith(elevation: MinimalElevation.none)
          .copyWith(colors: night.colors)
          .elevation,
      MinimalElevation.none,
    );
  });

  testWidgets('a disabled control fades to the theme\'s opacity', (
    tester,
  ) async {
    await tester.pumpWidget(
      columnHost(
        const MinimalButton(onPressed: null, child: Text('Save')),
        theme: light.copyWith(disabledOpacity: .3),
      ),
    );
    final fade = tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.text('Save'),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(fade.opacity, .3);
  });
}
