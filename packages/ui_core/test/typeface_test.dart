// ui_core 2.0.0 step 3: RawTypeface, RawTypefaceScope, RawCapCenter's
// lookup by the label's own family, and RawLabel.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A font file of the two tables RawCapCenter.capHeightFactorOf reads.
ByteData _font({int unitsPerEm = 1000, int capHeight = 700}) {
  const head = 12 + 2 * 16;
  const os2 = head + 54;
  return ByteData(os2 + 96)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, 2)
    ..setUint32(12, 0x68656164) // head
    ..setUint32(20, head)
    ..setUint32(24, 54)
    ..setUint32(28, 0x4F532F32) // OS/2
    ..setUint32(36, os2)
    ..setUint32(40, 96)
    ..setUint16(head + 18, unitsPerEm)
    ..setUint16(os2, 4)
    ..setInt16(os2 + 88, capHeight);
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.bytes);

  final ByteData bytes;
  final loaded = <String>[];

  @override
  Future<ByteData> load(String key) async {
    loaded.add(key);
    return bytes;
  }
}

// How far RawCapCenter moves a 17 px label in [family] (null: the platform's
// face), given [factor], under [around]. The test font draws every family
// alike, so two labels move alike exactly when they centre by one factor.
Future<double> _move(
  WidgetTester tester, {
  String? family,
  double? factor,
  Widget Function(Widget child)? around,
}) async {
  Widget child = Align(
    alignment: Alignment.topLeft,
    child: Padding(
      padding: const EdgeInsets.only(top: 10.3),
      child: RawCapCenter(
        capHeightFactor: factor,
        child: SizedBox(
          height: 48,
          child: Text('Hg', style: TextStyle(fontSize: 17, fontFamily: family)),
        ),
      ),
    ),
  );
  child = around?.call(child) ?? child;
  await tester.pumpWidget(
    Directionality(textDirection: TextDirection.ltr, child: child),
  );
  return tester.getTopLeft(find.text('Hg')).dy -
      tester.getTopLeft(find.byType(RawCapCenter)).dy;
}

Future<double> _by(WidgetTester tester, double factor) =>
    _move(tester, family: 'NoSuchFace', factor: factor);

RenderCapCenter _render(WidgetTester tester) =>
    tester.renderObject<RenderCapCenter>(find.byType(RawCapCenter));

void main() {
  group('RawTypeface', () {
    test('names its family as a TextStyle does', () {
      expect(const RawTypeface().fontFamily, isNull);
      expect(const RawTypeface(family: 'Inter').fontFamily, 'Inter');
      expect(
        const RawTypeface(family: 'Inter', package: 'look_ui').fontFamily,
        'packages/look_ui/Inter',
      );
      const packaged = RawTypeface(family: 'Inter', package: 'look_ui');
      expect(packaged.names('packages/look_ui/Inter'), isTrue);
      expect(packaged.names('Inter'), isTrue);
      expect(packaged.names('Lato'), isFalse);
      expect(packaged.names(null), isFalse);
      expect(const RawTypeface().names(null), isTrue);
    });

    test('apply sets the family and fallbacks, nothing else', () {
      const style = TextStyle(
        fontSize: 14,
        fontFamily: 'Was',
        fontFamilyFallback: ['WasToo'],
      );
      final inter = const RawTypeface(
        family: 'Inter',
        package: 'look_ui',
        fallback: ['Noto Sans'],
      ).apply(style);
      expect(inter.fontFamily, 'packages/look_ui/Inter');
      expect(inter.fontFamilyFallback, ['Noto Sans']);
      expect(inter.fontSize, 14);
      final platform = const RawTypeface().apply(style);
      expect(platform.fontFamily, 'Was');
      expect(platform.fontFamilyFallback, ['WasToo']);
    });

    test('fromAsset reads the cap height from the file', () async {
      final bundle = _Bundle(_font(capHeight: 712));
      final face = await RawTypeface.fromAsset(
        'assets/fonts/Mine-Regular.ttf',
        family: 'Mine',
        package: 'mine_ui',
        fallback: const ['Roboto'],
        bundle: bundle,
      );
      expect(bundle.loaded, ['assets/fonts/Mine-Regular.ttf']);
      expect(face.capHeight, closeTo(0.712, 1e-9));
      expect(face.family, 'Mine');
      expect(face.package, 'mine_ui');
      expect(face.fallback, ['Roboto']);
      final none = await RawTypeface.fromAsset(
        'a.woff',
        family: 'Web',
        bundle: _Bundle(ByteData(8)),
      );
      expect(none.capHeight, isNull);
    });

    test('lerp steps, equality is by value, diagnostics name the face', () {
      const a = RawTypeface(family: 'A', capHeight: 0.7);
      const b = RawTypeface(family: 'B');
      expect(RawTypeface.lerp(a, b, 0.49), same(a));
      expect(RawTypeface.lerp(a, b, 0.5), same(b));
      final fallback = ['X'];
      expect(
        const RawTypeface(family: 'A', fallback: ['X'], capHeight: 0.7),
        RawTypeface(family: 'A', fallback: fallback, capHeight: 0.7),
      );
      expect(
        const RawTypeface(family: 'A', fallback: ['X']).hashCode,
        RawTypeface(family: 'A', fallback: fallback).hashCode,
      );
      expect(a, isNot(const RawTypeface(family: 'A', capHeight: 0.71)));
      expect(
        a,
        isNot(const RawTypeface(family: 'A', package: 'p', capHeight: 0.7)),
      );
      final props = <String, Object?>{
        for (final p in a.toDiagnosticsNode().getProperties()) p.name!: p.value,
      };
      expect(props['family'], 'A');
      expect(props['capHeight'], 0.7);
    });
  });

  group('RawTypefaceScope', () {
    testWidgets('capHeightOf finds a face by its family', (tester) async {
      late BuildContext inside;
      await tester.pumpWidget(
        RawTypefaceScope(
          typefaces: const [
            RawTypeface(family: 'Body', package: 'look_ui', capHeight: 0.7),
            RawTypeface(family: 'NoHeight'),
          ],
          child: Builder(
            builder: (context) {
              inside = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(
        RawTypefaceScope.capHeightOf(inside, 'packages/look_ui/Body'),
        0.7,
      );
      expect(RawTypefaceScope.capHeightOf(inside, 'Body'), 0.7);
      expect(RawTypefaceScope.capHeightOf(inside, 'NoHeight'), isNull);
      expect(RawTypefaceScope.capHeightOf(inside, 'Other'), isNull);
    });

    testWidgets("merge puts an app's faces over its look's", (tester) async {
      late BuildContext inside;
      await tester.pumpWidget(
        RawTypefaceScope(
          typefaces: const [
            RawTypeface(family: 'Body', capHeight: 0.7),
            RawTypeface(family: 'Display', capHeight: 0.72),
          ],
          child: RawTypefaceScope.merge(
            typefaces: const [RawTypeface(family: 'Body', capHeight: 0.66)],
            child: Builder(
              builder: (context) {
                inside = context;
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(RawTypefaceScope.capHeightOf(inside, 'Body'), 0.66);
      expect(RawTypefaceScope.capHeightOf(inside, 'Display'), 0.72);
      expect(RawTypefaceScope.maybeOf(inside)!.typefaces.map((f) => f.family), [
        'Body',
        'Body',
        'Display',
      ]);
    });

    test('notifies when its faces change', () {
      const child = SizedBox();
      const a = RawTypefaceScope(
        typefaces: [RawTypeface(family: 'A')],
        child: child,
      );
      expect(
        a.updateShouldNotify(
          const RawTypefaceScope(
            typefaces: [RawTypeface(family: 'A')],
            child: child,
          ),
        ),
        isFalse,
      );
      expect(
        a.updateShouldNotify(
          const RawTypefaceScope(
            typefaces: [RawTypeface(family: 'B')],
            child: child,
          ),
        ),
        isTrue,
      );
    });
  });

  group("RawCapCenter finds the label's capitals by its family", () {
    testWidgets("a scope's face wins over the table and the factor", (
      tester,
    ) async {
      final scoped = await _move(
        tester,
        family: 'Inter',
        factor: 0.8,
        around: (child) => RawTypefaceScope(
          typefaces: const [RawTypeface(family: 'Inter', capHeight: 0.5)],
          child: child,
        ),
      );
      expect(_render(tester).effectiveCapHeightFactor, 0.5);
      expect(scoped, await _by(tester, 0.5));
    });

    testWidgets("a packaged face's name finds the table's entry", (
      tester,
    ) async {
      final inter = await _move(
        tester,
        family: 'packages/google_fonts/Inter',
        factor: 0.5,
      );
      expect(_render(tester).effectiveCapHeightFactor, 0.728);
      expect(inter, await _by(tester, 0.728));
    });

    testWidgets('a face no scope or table lists takes the factor', (
      tester,
    ) async {
      await _move(tester, family: 'Mine', factor: 0.66);
      expect(_render(tester).effectiveCapHeightFactor, 0.66);
    });

    testWidgets("no factor: the platform face's", (tester) async {
      final android = await _move(tester);
      expect(_render(tester).effectiveCapHeightFactor, 1456 / 2048);
      expect(android, await _by(tester, 1456 / 2048));
      for (final (platform, factor) in [
        (TargetPlatform.iOS, 0.705),
        (TargetPlatform.macOS, 0.705),
        (TargetPlatform.fuchsia, 1456 / 2048),
        (TargetPlatform.windows, 0.700),
        (TargetPlatform.linux, 0.714),
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        final moved = await _move(tester, family: 'Mine');
        expect(_render(tester).effectiveCapHeightFactor, factor);
        debugDefaultTargetPlatformOverride = null;
        expect(moved, await _by(tester, factor), reason: '$platform');
      }
    });

    testWidgets('a scope that changes moves a const label again', (
      tester,
    ) async {
      const label = Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: EdgeInsets.only(top: 10.3),
          child: RawCapCenter(
            child: SizedBox(
              height: 48,
              child: Text(
                'Hg',
                style: TextStyle(fontSize: 17, fontFamily: 'Mine'),
              ),
            ),
          ),
        ),
      );
      Future<double> under(double capHeight) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RawTypefaceScope(
              typefaces: [RawTypeface(family: 'Mine', capHeight: capHeight)],
              child: label,
            ),
          ),
        );
        return tester.getTopLeft(find.text('Hg')).dy -
            tester.getTopLeft(find.byType(RawCapCenter)).dy;
      }

      final low = await under(0.6);
      final high = await under(0.8);
      expect(_render(tester).typefaces.single.capHeight, 0.8);
      expect(low, await _by(tester, 0.6));
      expect(high, await _by(tester, 0.8));
    });

    testWidgets("a text entry's family is read from its style", (tester) async {
      final controller = TextEditingController(text: 'Hg');
      final node = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                child: RawCapCenter(
                  child: EditableText(
                    controller: controller,
                    focusNode: node,
                    style: const TextStyle(fontSize: 17, fontFamily: 'Lato'),
                    cursorColor: const Color(0xFF000000),
                    backgroundCursorColor: const Color(0xFF808080),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(_render(tester).effectiveCapHeightFactor, 0.717);
    });

    test('the table holds the doc tables, each its capitals', () {
      const doc = {
        'SF Pro': 0.705, 'SF Compact': 0.667, 'Roboto': 1456 / 2048,
        'Segoe UI': 0.700, 'Ubuntu Sans': 0.693, 'Adwaita Sans': 0.728,
        'Cantarell': 0.694, 'Noto Sans': 0.714, 'DejaVu Sans': 0.729,
        'Inter': 0.728, 'Lato': 0.717, 'Merriweather': 0.743,
        'Montserrat': 0.700, 'Playfair Display': 0.708, 'Open Sans': 0.714,
        'Poppins': 0.698, 'Lora': 0.700, 'Raleway': 0.710,
        'Noto Serif': 0.714, 'Source Sans 3': 0.660, 'Source Serif 4': 0.670,
        'IBM Plex Sans': 0.698, 'Work Sans': 0.660, 'Instrument Serif': 0.720,
        'DM Sans': 0.700, 'Manrope': 0.720, 'Roboto Mono': 0.711,
        'Plus Jakarta Sans': 0.745, 'Geist': 0.710, 'JetBrains Mono': 0.730,
        'Space Grotesk': 0.700, 'Public Sans': 0.723, 'IBM Plex Mono': 0.698,
        'Figtree': 0.700, 'Outfit': 0.676, 'Rubik': 0.700, 'Sora': 0.730,
        'Jost': 0.700, 'Barlow': 0.700, 'Atkinson Hyperlegible Next': 0.668,
        'Bricolage Grotesque': 0.660, 'Jersey 15': 0.556,
        // Where the file's sCapHeight is not its capitals' height, the
        // capitals: Nunito's H, Caveat's, Bangers'.
        'Nunito': 0.711, 'Caveat': 0.720, 'Bangers': 0.740,
      };
      for (final MapEntry(:key, :value) in doc.entries) {
        expect(RawCapCenter.knownCapHeights[key], value, reason: key);
      }
    });

    testWidgets('diagnostics show the factor and the faces', (tester) async {
      await _move(
        tester,
        family: 'Mine',
        factor: 0.7,
        around: (child) => RawTypefaceScope(
          typefaces: const [RawTypeface(family: 'Mine', capHeight: 0.66)],
          child: child,
        ),
      );
      final text = _render(tester).toStringDeep();
      expect(text, contains('capHeightFactor: 0.7'));
      expect(text, contains('typefaces'));
      expect(
        const RawCapCenter(child: Text('x')).toStringShallow(),
        isNot(contains('capHeightFactor')),
      );
    });
  });

  group('RawLabel', () {
    testWidgets('cap-centres words and lays anything else out as given', (
      tester,
    ) async {
      for (final (label, centred) in <(Widget, bool)>[
        (const Text('Save'), true),
        (RichText(text: const TextSpan(text: 'Save')), true),
        (const Row(children: [SizedBox(width: 8), Text('Save')]), false),
        (const SizedBox.square(dimension: 8), false),
      ]) {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(child: RawLabel(capHeightFactor: 0.7, child: label)),
          ),
        );
        expect(
          find.byType(RawCapCenter),
          centred ? findsOneWidget : findsNothing,
          reason: '${label.runtimeType}',
        );
        if (centred) {
          expect(
            tester
                .widget<RawCapCenter>(find.byType(RawCapCenter))
                .capHeightFactor,
            0.7,
          );
        }
      }
    });

    testWidgets('a Text label moves as RawCapCenter moves it', (tester) async {
      Future<Offset> at(Widget Function(Widget) wrap) async {
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.only(top: 10.3),
                child: wrap(
                  const SizedBox(
                    height: 48,
                    child: Text('Hg', style: TextStyle(fontSize: 17)),
                  ),
                ),
              ),
            ),
          ),
        );
        return tester.getTopLeft(find.text('Hg'));
      }

      final byLabel = await at(
        (child) => RawLabel(capHeightFactor: 0.6, child: child),
      );
      final byCap = await at(
        (child) => RawCapCenter(capHeightFactor: 0.6, child: child),
      );
      // A SizedBox is no Text: RawLabel draws it as given.
      final asGiven = await at((child) => child);
      expect(byLabel, asGiven);
      expect(byCap, isNot(asGiven));
      final textLabel = await at(
        (_) => const RawLabel(
          capHeightFactor: 0.6,
          child: Text('Hg', style: TextStyle(fontSize: 17)),
        ),
      );
      expect(textLabel, isNot(asGiven));
    });

    test('diagnostics name the factor', () {
      expect(
        const RawLabel(
          capHeightFactor: 0.7,
          child: Text('x'),
        ).toStringShallow(),
        contains('capHeightFactor: 0.7'),
      );
    });
  });

  // ui_core 2.0.1: apply on a style that names a package (a look's packaged
  // face) puts the new face on it once: the old package's prefix neither
  // wraps the new family nor reaches the fallbacks.
  group('RawTypeface.apply on a packaged style', () {
    const packaged = TextStyle(
      fontSize: 15,
      fontFamily: 'Old',
      fontFamilyFallback: ['OldFallback'],
      package: 'look',
    );

    test("a packaged face takes its own package's prefix, once", () {
      final style = const RawTypeface(
        family: 'Face',
        package: 'brand',
        fallback: ['Noto Sans'],
      ).apply(packaged);
      expect(style.fontFamily, 'packages/brand/Face');
      expect(style.fontFamilyFallback, ['Noto Sans']);
      expect(style.fontSize, 15);
    });

    test("an app's own face takes no prefix", () {
      final style = const RawTypeface(family: 'Mine').apply(packaged);
      expect(style.fontFamily, 'Mine');
      expect(style.fontFamilyFallback, ['packages/look/OldFallback']);
    });

    test("the platform's face leaves the style's family as it was", () {
      final style = const RawTypeface().apply(packaged);
      expect(style.fontFamily, 'packages/look/Old');
      expect(style.fontFamilyFallback, ['packages/look/OldFallback']);
      expect(style, packaged);
    });

    test('a style with no package reads as before', () {
      const plain = TextStyle(fontSize: 15, fontFamily: 'Old');
      const face = RawTypeface(
        family: 'Face',
        package: 'brand',
        fallback: ['Noto Sans'],
      );
      expect(
        face.apply(plain),
        plain.copyWith(
          fontFamily: 'packages/brand/Face',
          fontFamilyFallback: ['Noto Sans'],
        ),
      );
    });

    test('every other field carries over', () {
      TextStyle full({required String fontFamily, String? package}) =>
          TextStyle(
            inherit: false,
            color: const Color(0xFF102030),
            backgroundColor: const Color(0xFF405060),
            fontSize: 13,
            fontWeight: FontWeight.w600,
            fontStyle: FontStyle.italic,
            letterSpacing: 0.4,
            wordSpacing: 1.5,
            textBaseline: TextBaseline.ideographic,
            height: 1.3,
            leadingDistribution: TextLeadingDistribution.even,
            locale: const Locale('de'),
            shadows: const [Shadow(blurRadius: 2)],
            fontFeatures: const [FontFeature.tabularFigures()],
            fontVariations: const [FontVariation.weight(600)],
            decoration: TextDecoration.underline,
            decorationColor: const Color(0xFF708090),
            decorationStyle: TextDecorationStyle.dashed,
            decorationThickness: 2,
            debugLabel: 'full',
            fontFamily: fontFamily,
            package: package,
            overflow: TextOverflow.fade,
          );
      final style = const RawTypeface(family: 'Face')
          .apply(full(fontFamily: 'Old', package: 'look'));
      expect(style, full(fontFamily: 'Face'));
    });
  });
}
