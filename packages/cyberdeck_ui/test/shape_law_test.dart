// Cyberdeck's open corners and edges, under its shape law: the theme's cut
// pattern (all four, the top pair, the bottom pair, a diagonal pair), mirrored
// right to left; a style's corners held symmetric; the edge's line (solid,
// dashed, doubled) kept through copyWith, scale and lerp, and drawn; a brand's
// face condensed, centred on its own capitals and falling back to the Arabic
// face; a dialog's icon and an app bar's leading widget; a toast's least time.
import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_parts.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// A border's corners as drawn in [direction]: top left, top right, bottom
// left, bottom right.
List<double> _radii(
  RawCornerBorder border, [
  TextDirection direction = TextDirection.ltr,
]) {
  final r = border.borderRadius.resolve(direction);
  return [r.topLeft.x, r.topRight.x, r.bottomLeft.x, r.bottomRight.x];
}

const _white = BorderSide(color: Color(0xFFFFFFFF));

void main() {
  final night = CyberdeckThemeData.night();

  test('each cut pattern cuts its corners, mirrored right to left', () {
    const expected = {
      CyberdeckCuts.all: [10.0, 10.0, 10.0, 10.0],
      CyberdeckCuts.top: [10.0, 10.0, 0.0, 0.0],
      CyberdeckCuts.bottom: [0.0, 0.0, 10.0, 10.0],
      CyberdeckCuts.diagonal: [10.0, 0.0, 0.0, 10.0],
    };
    for (final MapEntry(key: cuts, value: ltr) in expected.entries) {
      final border = cyberdeckBorder(
        night.copyWith(cuts: cuts),
        RawCorner.medium,
      );
      expect(_radii(border), ltr, reason: '$cuts');
      expect(_radii(border, TextDirection.rtl), [
        ltr[1],
        ltr[0],
        ltr[3],
        ltr[2],
      ], reason: '$cuts right to left');
    }
  });

  test('a part cut on some corners by design keeps them under any pattern', () {
    const tab = RawCorners.only(
      topStart: RawCorner.small,
      topEnd: RawCorner.small,
    );
    for (final cuts in CyberdeckCuts.values) {
      final border = cyberdeckCut(
        night.copyWith(cuts: cuts),
        RawCorner.small,
        own: tab,
      ).border;
      expect(_radii(border), [6.0, 6.0, 0.0, 0.0], reason: '$cuts');
    }
  });

  test("a style's corners are held symmetric", () {
    List<double> drawn(RawCorners corners) =>
        _radii(cyberdeckBorder(night, RawCorner.medium, corners: corners));
    // Symmetric as given: kept, across the part, top for bottom, about the
    // middle.
    expect(
      drawn(
        const RawCorners(
          bottomStart: RawCorner.none,
          bottomEnd: RawCorner.none,
        ),
      ),
      [10.0, 10.0, 0.0, 0.0],
    );
    expect(
      drawn(
        const RawCorners(topEnd: RawCorner.none, bottomEnd: RawCorner.none),
      ),
      [10.0, 0.0, 10.0, 0.0],
    );
    expect(
      drawn(
        const RawCorners(topEnd: RawCorner.none, bottomStart: RawCorner.none),
      ),
      [10.0, 0.0, 0.0, 10.0],
    );
    // One corner given: its mirror across the part follows.
    expect(drawn(const RawCorners(topEnd: RawCorner.none)), [
      0.0,
      0.0,
      10.0,
      10.0,
    ]);
    expect(drawn(const RawCorners(bottomStart: RawCorner.large)), [
      10.0,
      10.0,
      16.0,
      16.0,
    ]);
    // Every corner given, uneven: the start side's win.
    expect(
      drawn(
        const RawCorners(
          topStart: RawCorner.medium,
          topEnd: RawCorner.none,
          bottomStart: RawCorner.small,
          bottomEnd: RawCorner.large,
        ),
      ),
      [10.0, 10.0, 6.0, 6.0],
    );
  });

  test('copyWith, scale and lerp keep the line', () {
    final dashed = cyberdeckBorder(
      night.copyWith(lineStyle: CyberdeckLineStyle.dashed),
      RawCorner.medium,
    );
    final solid = cyberdeckBorder(night, RawCorner.medium);
    expect(dashed, isNot(solid));
    // Unequal from either side, so a change of line repaints.
    expect(solid == dashed, isFalse);
    expect(dashed == solid, isFalse);
    expect(dashed.copyWith(side: _white), dashed.copyWith(side: _white));
    expect(dashed.copyWith(side: _white), isNot(solid.copyWith(side: _white)));
    expect(dashed.scale(2), isNot(solid.scale(2)));
    expect(
      dashed.lerpTo(dashed.scale(2), 0.3),
      isNot(solid.lerpTo(solid.scale(2), 0.3)),
    );
    expect(
      CyberdeckThemeData.from(brightness: Brightness.dark).lineStyle,
      CyberdeckLineStyle.solid,
    );
  });

  testWidgets('a dashed edge breaks, a doubled one runs twice', (tester) async {
    // The edge's ink along row [y] of a 200 by 60 part, past its cuts.
    Future<List<int>> row(CyberdeckLineStyle line, int y) async {
      final border = cyberdeckBorder(
        night.copyWith(lineStyle: line),
        RawCorner.medium,
      ).copyWith(side: _white);
      final recorder = ui.PictureRecorder();
      border.paint(
        Canvas(recorder),
        const Rect.fromLTWH(0, 0, 200, 60),
        textDirection: TextDirection.ltr,
      );
      final picture = recorder.endRecording();
      final image = await picture.toImage(200, 60);
      picture.dispose();
      final data = (await image.toByteData())!;
      image.dispose();
      return [
        for (var x = 20; x < 180; x++) data.getUint8((y * 200 + x) * 4 + 3),
      ];
    }

    await tester.runAsync(() async {
      expect(
        (await row(CyberdeckLineStyle.solid, 0)).every((a) => a > 200),
        isTrue,
      );
      expect(
        (await row(CyberdeckLineStyle.solid, 2)).every((a) => a < 20),
        isTrue,
      );
      final dashed = await row(CyberdeckLineStyle.dashed, 0);
      expect(dashed.where((a) => a < 20).length, greaterThan(40));
      expect(dashed.where((a) => a > 200).length, greaterThan(60));
      expect(
        (await row(CyberdeckLineStyle.doubled, 2)).every((a) => a > 200),
        isTrue,
      );
    });
  });

  test('the theme carries its cuts and line through copyWith, lerp and ==', () {
    final other = night.copyWith(
      cuts: CyberdeckCuts.diagonal,
      lineStyle: CyberdeckLineStyle.doubled,
    );
    expect(night == other, isFalse);
    expect(
      other,
      night.copyWith(
        cuts: CyberdeckCuts.diagonal,
        lineStyle: CyberdeckLineStyle.doubled,
      ),
    );
    expect(CyberdeckThemeData.lerp(night, other, 0.4).cuts, CyberdeckCuts.all);
    expect(
      CyberdeckThemeData.lerp(night, other, 0.6).lineStyle,
      CyberdeckLineStyle.doubled,
    );
  });

  test(
    "a brand's face condenses, centres on its capitals, keeps the Arabic face",
    () {
      final brand = CyberdeckThemeData.from(
        brightness: Brightness.dark,
        fontFamily: 'Jost',
        fontCapHeight: 0.7,
        fontFamilyFallback: const ['Noto Sans'],
        cuts: CyberdeckCuts.top,
        lineStyle: CyberdeckLineStyle.dashed,
      );
      expect(brand.capHeightFactor, 0.7);
      expect(brand.cuts, CyberdeckCuts.top);
      expect(brand.lineStyle, CyberdeckLineStyle.dashed);
      final label = brand.textTheme.label;
      expect(label.fontFamily, 'Jost');
      expect(label.fontVariations, contains(const FontVariation('wdth', 78)));
      expect(label.fontFamilyFallback, [
        'Noto Sans',
        'packages/cyberdeck_ui/Noto Kufi Arabic',
      ]);
      expect(night.capHeightFactor, 0.688);
      expect(
        CyberdeckTextTheme.lerp(
          night.textTheme,
          brand.textTheme,
          0.5,
        ).capHeightFactor,
        closeTo(0.694, 1e-9),
      );
    },
  );

  testWidgets('a dialog takes an icon, an app bar a leading widget', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        home: Column(
          children: [
            CyberdeckAppBar(
              title: 'Deck',
              leading: CyberdeckIconButton(
                icon: const Icon(LucideIcons.menu),
                semanticLabel: 'Menu',
                onPressed: () {},
              ),
              onBack: () {},
            ),
            const CyberdeckDialog(
              title: 'Purge the cache?',
              icon: Icon(LucideIcons.trash2, key: Key('icon')),
            ),
          ],
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.menu), findsOneWidget);
    expect(find.byIcon(LucideIcons.arrowLeft), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('icon'))),
      const Size.square(20),
    );
  });

  testWidgets('a toast stays 4 s at least, 10 s with an action', (
    tester,
  ) async {
    late BuildContext at;
    await tester.pumpWidget(
      CyberdeckApp(
        home: Builder(
          builder: (context) {
            at = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showCyberdeckToast(at, 'Saved', duration: const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 3));
    expect(find.textContaining('Saved'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved'), findsNothing);
    showCyberdeckToast(
      at,
      'Deleted',
      actionLabel: 'Undo',
      onAction: () {},
      duration: const Duration(seconds: 4),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(seconds: 8));
    expect(find.textContaining('Deleted'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.textContaining('Deleted'), findsNothing);
  });
}
