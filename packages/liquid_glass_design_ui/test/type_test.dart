import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/type.dart';

// The spacing is Apple's published tracking table for SF Pro (Human Interface Guidelines, Typography).
void main() {
  test("the space after a letter is the published table's", () {
    for (final (size, space) in const [
      (6.0, .24),
      (11.0, .06),
      (12.0, 0.0),
      (13.0, -.08),
      (15.0, -.23),
      (16.0, -.31),
      (17.0, -.43),
      (20.0, -.45),
      (22.0, -.26),
      (24.0, .07),
      (28.0, .38),
      (34.0, .40),
      (44.0, .37),
      (54.0, .32),
      (80.0, 0.0),
      (96.0, 0.0),
    ]) {
      expect(systemLetterSpacing(size), closeTo(space, 1e-9), reason: '$size');
    }
    // Between two sizes it lies between; past the sizes it holds one by one it keeps to the table within a twentieth of a point.
    expect(systemLetterSpacing(16.5), closeTo(-.37, 1e-9));
    for (final (size, space) in const [
      (56.0, .30),
      (60.0, .26),
      (66.0, .19),
      (72.0, .14),
      (76.0, .07),
    ]) {
      expect(systemLetterSpacing(size), closeTo(space, .05), reason: '$size');
    }
    expect(systemLetterSpacing(2), .24);
  });

  const words = 'Hamburg onion';
  Widget app(
    Widget child, {
    TextStyle? style,
    double scale = 1,
    bool bold = false,
    TextDirection way = TextDirection.ltr,
  }) => MediaQuery(
    data: MediaQueryData(
      size: const Size(800, 600),
      textScaler: TextScaler.linear(scale),
      boldText: bold,
    ),
    child: Directionality(
      textDirection: way,
      child: GlassHost(
        toasts: false,
        textStyle: style,
        child: Center(child: child),
      ),
    ),
  );

  // How much wider than its letters the line is, by the letter: the test font's are as wide as their size.
  double space(WidgetTester t, double size) {
    final line = t.renderObject<RenderParagraph>(find.text(words));
    return line.getMaxIntrinsicWidth(double.infinity) / words.length - size;
  }

  testWidgets(
    "an app's own Text is spaced for the size it shows at",
    (t) async {
      for (final size in [11.0, 13.0, 17.0, 20.0, 28.0, 34.0]) {
        final child = Text(words, style: TextStyle(fontSize: size));
        await t.pumpWidget(app(child));
        expect(space(t, size), closeTo(systemLetterSpacing(size), .01));
        await t.pumpWidget(app(child, scale: 2));
        expect(space(t, size * 2), closeTo(systemLetterSpacing(size * 2), .01));
        await t.pumpWidget(app(child, bold: true));
        expect(space(t, size), closeTo(systemLetterSpacing(size), .01));
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('it is drawn in the letterforms of its size', (t) async {
    String drawn(double size, [double scale = 1]) =>
        DefaultTextStyle.of(t.element(find.text(words))).style
            .merge(TextStyle(fontSize: size))
            .getTextStyle(textScaler: TextScaler.linear(scale))
            .toString();
    await t.pumpWidget(app(const Text(words)));
    for (final (size, scale, cut) in const [
      (11.0, 1.0, 17),
      (17.0, 1.0, 17),
      (22.0, 1.0, 22),
      (34.0, 1.0, 28),
      (11.0, 2.0, 22),
    ]) {
      expect(
        drawn(size, scale),
        contains('${FontVariation.opticalSize(cut.toDouble())}'),
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("the parts' words have it, a field's and a chart's too", (
    t,
  ) async {
    await t.pumpWidget(
      app(
        Overlay.wrap(
          child: SingleChildScrollView(
            child: Column(
              children: [
                GlassButton(onPressed: () {}, child: const Text('Save')),
                GlassSegmentedControl<int>(
                  value: 0,
                  children: const {0: Text('Day'), 1: Text('Week')},
                  onChanged: (_) {},
                ),
                const GlassTextField(hintText: 'Name'),
                const GlassListSection(
                  header: Text('Studio'),
                  footer: Text('Four people'),
                  children: [
                    GlassListRow(
                      title: Text('Ana'),
                      subtitle: Text('Design'),
                      additionalInfo: Text('12 h'),
                    ),
                  ],
                ),
                const GlassChartCallout(title: 'June', value: '42'),
              ],
            ),
          ),
        ),
      ),
    );
    var words = 0;
    void visit(RenderObject o) {
      final span = switch (o) {
        final RenderParagraph p => p.text,
        final RenderEditable e => e.text,
        _ => null,
      };
      if (span != null) {
        words++;
        expect(span.style, isA<SystemTextStyle>(), reason: '$span');
      }
      o.visitChildren(visit);
    }

    visit(t.renderObject(find.byType(GlassHost)));
    expect(words, greaterThan(10));
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a spacing or a font of its own is left alone', (t) async {
    for (final (style, spacing) in const [
      (TextStyle(letterSpacing: 2), 2.0),
      (TextStyle(letterSpacing: 0), 0.0),
      (TextStyle(fontFamily: 'Mine'), 0.0),
      (TextStyle(fontFamily: 'Mine', package: 'theirs'), 0.0),
      (TextStyle(fontFamilyFallback: ['Mine']), 0.0),
    ]) {
      await t.pumpWidget(app(Text(words, style: style)));
      expect(space(t, 17), closeTo(spacing, .001), reason: '$style');
      await t.pumpWidget(app(const Text(words), style: style));
      expect(
        space(t, 17),
        closeTo(spacing, .001),
        reason: '$style, the app\'s',
      );
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
    'an app from right to left names the font, for its Hebrew and Arabic',
    (t) async {
      TextStyle of(String s) =>
          t.renderObject<RenderParagraph>(find.text(s)).text.style!;
      Future<void> show(TextDirection way) => t.pumpWidget(
        app(
          way: way,
          const Column(
            children: [
              Text(words),
              Text('large', style: TextStyle(fontSize: 34)),
              Text('mine', style: TextStyle(fontFamily: 'Mine')),
            ],
          ),
        ),
      );
      await show(TextDirection.rtl);
      final apple = defaultTargetPlatform != TargetPlatform.android;
      for (final s in [words, 'large']) {
        expect(of(s).fontFamily, apple ? '.AppleSystemUIFont' : null);
        expect(of(s), isA<SystemTextStyle>());
      }
      expect(of('mine').fontFamily, 'Mine');
      expect(of('mine'), isNot(isA<SystemTextStyle>()));
      await show(TextDirection.ltr);
      expect(of(words).fontFamily, null);
      expect(of(words), isA<SystemTextStyle>());
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    "elsewhere the font isn't Apple's, and the words stay as they are",
    (t) async {
      await t.pumpWidget(app(const Text(words)));
      // Words without a size are 13 points on a desktop and 17 on a phone.
      final size = defaultTargetPlatform == TargetPlatform.android
          ? 17.0
          : 13.0;
      expect(space(t, size), closeTo(0, .001));
      expect(
        DefaultTextStyle.of(t.element(find.text(words))).style
            .getTextStyle()
            .toString(),
        isNot(contains('opsz')),
      );
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );
}
