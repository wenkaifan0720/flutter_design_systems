// The frame options' proofs, golden-free: the inlay bands lie at their
// pitch inside their band, the corner mounts stand at every corner alike and
// mirror right to left, the split rail breaks the inner string at each
// side's middle, and each drops where it has no place (a card in a list, a
// card inside another, a surface too small, the quiet presets).
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

// A frame's pixels: its alpha and colour, row by row.
class _Shot {
  _Shot(this.bytes, this.w, this.h);

  final ByteData bytes;
  final int w, h;

  int alpha(int x, int y) => bytes.getUint8(4 * (y * w + x) + 3);

  bool inked(int x, int y) => alpha(x, y) > 96;

  int rgba(int x, int y) => bytes.getUint32(4 * (y * w + x));

  // The pixels where this and [other] differ, as (x, y).
  List<(int, int)> diff(_Shot other, {int tolerance = 24}) => [
    for (var y = 0; y < h; y++)
      for (var x = 0; x < w; x++)
        if ([0, 1, 2, 3].any(
          (k) =>
              (bytes.getUint8(4 * (y * w + x) + k) -
                      other.bytes.getUint8(4 * (y * w + x) + k))
                  .abs() >
              tolerance,
        ))
          (x, y),
  ];
}

Future<_Shot> _paint(
  WidgetTester tester,
  LacquerFrame frame, {
  Size size = const Size(600, 220),
  LacquerColors colors = LacquerColors.dark,
  LacquerPitch pitch = LacquerPitch.open,
  LacquerMount mount = LacquerMount.none,
  LacquerStructure structure = LacquerStructure.standard,
  bool foot = true,
  bool quiet = false,
  bool single = false,
  TextDirection direction = TextDirection.ltr,
}) async {
  final recorder = ui.PictureRecorder();
  lacquerPaintFrame(
    Canvas(recorder),
    Offset.zero & size,
    12,
    colors,
    frame,
    fill: colors.surface,
    foot: foot,
    quiet: quiet,
    single: single,
    direction: direction,
    pitch: pitch,
    mount: mount,
    structure: structure,
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(size.width.ceil(), size.height.ceil());
  picture.dispose();
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final shot = _Shot(bytes, image.width, image.height);
  image.dispose();
  return shot;
}

Future<_Shot> _paintBand(
  WidgetTester tester,
  LacquerFrame frame, {
  LacquerPitch pitch = LacquerPitch.open,
  LacquerStructure structure = LacquerStructure.standard,
}) async {
  const c = LacquerColors.dark;
  final size = Size(600, lacquerFrameBandHeight(frame));
  final recorder = ui.PictureRecorder();
  lacquerPaintFrameBand(
    Canvas(recorder),
    Offset.zero & size,
    c,
    frame,
    fill: c.background,
    pitch: pitch,
    structure: structure,
  );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(600, size.height.ceil());
  picture.dispose();
  final bytes = (await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
  ))!;
  final shot = _Shot(bytes, image.width, image.height);
  image.dispose();
  return shot;
}

// A fret of an app's own with no keystone.
class _NoStone extends LacquerFramePainter {
  const _NoStone();

  @override
  Path run(double from, double to, double top, double bottom) => Path();
}

// The lag in [from, to] at which [row] best repeats itself over [span].
int _period(List<int> row, int start, int span, int from, int to) {
  var best = from;
  var bestScore = double.infinity;
  for (var lag = from; lag <= to; lag++) {
    var sum = 0;
    for (var x = start; x < start + span; x++) {
      sum += (row[x] - row[x + lag]).abs();
    }
    final score = sum / span;
    if (score < bestScore - 1e-9) {
      bestScore = score;
      best = lag;
    }
  }
  return best;
}

void main() {
  group('inlay bands', () {
    for (final (frame, open, dense) in [
      (LacquerFrame.diamondChain, 28, 18),
      (LacquerFrame.cloudScroll, 40, 27),
    ]) {
      for (final (pitch, period) in [
        (LacquerPitch.open, open),
        (LacquerPitch.dense, dense),
      ]) {
        testWidgets('${frame.name} ${pitch.name} repeats every $period', (
          tester,
        ) async {
          final shot = await _paint(tester, frame, pitch: pitch);
          // Along the band's axis on the top edge, right of the keystone.
          final row = [for (var x = 0; x < shot.w; x++) shot.alpha(x, 7)];
          final start = 300 + 12;
          expect(_period(row, start, 2 * period, 12, 46), period);
          // The motifs fill the band from the keystone out: ink on the
          // axis in every period.
          for (var k = 0; k < 3; k++) {
            final from = start + k * period;
            expect(
              [for (var x = from; x < from + period; x++) row[x]]
                  .any((a) => a > 96),
              isTrue,
              reason: 'period $k',
            );
          }
        });
      }

      for (final colors in [LacquerColors.dark, LacquerColors.light]) {
        testWidgets('${frame.name} keeps inside its band by '
            '${colors.brightness.name}', (tester) async {
          final shot = await _paint(tester, frame, colors: colors);
          final reach = LacquerFrameMetrics.reach(frame);
          // Away from the corners, nothing stands deeper than the reach.
          var deep = 0, ink = 0;
          for (var y = 40; y < shot.h - 40; y++) {
            for (var x = 40; x < shot.w - 40; x++) {
              if (shot.alpha(x, y) > 26) deep++;
            }
          }
          for (var x = 40; x < shot.w - 40; x++) {
            for (var y = 0; y < reach; y++) {
              if (shot.inked(x, y)) ink++;
            }
          }
          expect(deep, 0);
          expect(ink, greaterThan(400));
          expect(reach, 13);
        });
      }

      testWidgets('${frame.name} band stands 14 with its motifs', (
        tester,
      ) async {
        expect(lacquerFrameBandHeight(frame), 14);
        final shot = await _paintBand(tester, frame);
        final row = [for (var x = 0; x < shot.w; x++) shot.alpha(x, 7)];
        final period = frame == LacquerFrame.diamondChain ? 28 : 40;
        expect(_period(row, 312, 2 * period, 12, 46), period);
      });

      testWidgets('${frame.name} on a list card keeps its keystones only', (
        tester,
      ) async {
        final full = await _paint(tester, frame);
        final quiet = await _paint(tester, frame, quiet: true);
        // The keystone at the middle, the run beside it left out.
        expect(quiet.inked(300, 7), isTrue);
        var run = 0;
        for (var x = 330; x < 520; x++) {
          if (quiet.inked(x, 7)) run++;
        }
        expect(run, 0);
        expect(full.diff(quiet).length, greaterThan(500));
      });
    }

    test('the frames as drawn keep their pitch-free reach', () {
      expect(LacquerFrameMetrics.reach(LacquerFrame.ribbed), 6.75);
      expect(LacquerFrameMetrics.reach(LacquerFrame.chevron), 9);
      expect(lacquerFrameBandHeight(LacquerFrame.ribbed), 9);
      expect(lacquerFrameBandHeight(LacquerFrame.chevron), 9);
    });
  });

  group('corner mounts', () {
    for (final mount in [LacquerMount.palmette, LacquerMount.mitredCap]) {
      for (final colors in [LacquerColors.dark, LacquerColors.light]) {
        testWidgets('${mount.name} stands at all four corners alike by '
            '${colors.brightness.name}', (tester) async {
          final bare = await _paint(
            tester,
            LacquerFrame.ribbed,
            colors: colors,
            structure: LacquerStructure.splitRail,
          );
          final shot = await _paint(
            tester,
            LacquerFrame.ribbed,
            colors: colors,
            mount: mount,
            structure: LacquerStructure.splitRail,
          );
          final changed = shot.diff(bare);
          // Only the corners change, each of the four.
          const zone = 72;
          bool near(int v, int n) => v < zone || v >= n - zone;
          expect(
            changed.where((p) => !near(p.$1, shot.w) || !near(p.$2, shot.h)),
            isEmpty,
          );
          final corners = <(bool, bool), int>{};
          for (final (x, y) in changed) {
            final key = (x < shot.w / 2, y < shot.h / 2);
            corners[key] = (corners[key] ?? 0) + 1;
          }
          expect(corners.length, 4);
          // Every corner holds the same shape: the top left's mask, turned
          // to each corner.
          final counts = corners.values.toList();
          expect(
            counts.reduce(math.max) - counts.reduce(math.min),
            lessThan(counts.reduce(math.max) ~/ 10),
          );
          var mismatched = 0, inked = 0;
          for (var y = 0; y < zone; y++) {
            for (var x = 0; x < zone; x++) {
              final a = shot.inked(x, y);
              if (a) inked++;
              for (final (mx, my) in [
                (shot.w - 1 - x, y),
                (x, shot.h - 1 - y),
                (shot.w - 1 - x, shot.h - 1 - y),
              ]) {
                if (a != shot.inked(mx, my)) mismatched++;
              }
            }
          }
          expect(mismatched, lessThan(inked ~/ 8));
        });
      }

      testWidgets('${mount.name} mirrors right to left, its light too', (
        tester,
      ) async {
        final ltr = await _paint(tester, LacquerFrame.ribbed, mount: mount);
        final rtl = await _paint(
          tester,
          LacquerFrame.ribbed,
          mount: mount,
          direction: TextDirection.rtl,
        );
        var off = 0;
        for (var y = 0; y < ltr.h; y++) {
          for (var x = 0; x < ltr.w; x++) {
            if (ltr.rgba(x, y) != rtl.rgba(ltr.w - 1 - x, y)) {
              final a = ltr.bytes.buffer.asUint8List(4 * (y * ltr.w + x), 4);
              final b = rtl.bytes.buffer.asUint8List(
                4 * (y * ltr.w + ltr.w - 1 - x),
                4,
              );
              if ([0, 1, 2, 3].any((k) => (a[k] - b[k]).abs() > 24)) off++;
            }
          }
        }
        expect(off, lessThan(40));
        if (mount == LacquerMount.mitredCap) {
          // Its plates take the light from the reading start: the lit arm
          // and the shaded arm change places.
          final left = ltr.diff(rtl).where((p) => p.$1 < 72).length;
          expect(left, greaterThan(20));
        }
      });

      testWidgets('${mount.name} goes where it has no place', (tester) async {
        Future<void> same(
          String why, {
          Size size = const Size(600, 220),
          bool quiet = false,
          bool single = false,
          LacquerFrame frame = LacquerFrame.ribbed,
        }) async {
          final bare = await _paint(
            tester,
            frame,
            size: size,
            quiet: quiet,
            single: single,
          );
          final shot = await _paint(
            tester,
            frame,
            size: size,
            quiet: quiet,
            single: single,
            mount: mount,
          );
          expect(shot.diff(bare), isEmpty, reason: why);
        }

        await same('a card in a list', quiet: true);
        await same('a card in a list', quiet: true, frame: LacquerFrame.pearl);
        await same('a card inside another', single: true);
        await same('a surface too small', size: const Size(110, 70));
      });
    }

    testWidgets('a mount on the older frets keeps their run clear', (
      tester,
    ) async {
      final bare = await _paint(tester, LacquerFrame.chevron);
      final shot = await _paint(
        tester,
        LacquerFrame.chevron,
        mount: LacquerMount.palmette,
      );
      final changed = shot.diff(bare);
      expect(changed, isNotEmpty);
      // The run stops short of the mount: past 72 from a corner nothing
      // changes.
      expect(changed.where((p) => p.$1 >= 72 && p.$1 < shot.w - 72), isEmpty);
      // And no fret is drawn under the mount's reach on the top edge.
      var run = 0;
      for (var x = 40; x < 60; x++) {
        for (var y = 2; y < 8; y++) {
          if (bare.inked(x, y) && !shot.inked(x, y)) run++;
        }
      }
      expect(run, greaterThan(0));
    });
  });

  group('split rail', () {
    for (final frame in [
      LacquerFrame.ribbed,
      LacquerFrame.diamondChain,
      LacquerFrame.chevron,
    ]) {
      testWidgets('${frame.name}: the inner string breaks at each side', (
        tester,
      ) async {
        final shot = await _paint(
          tester,
          frame,
          structure: LacquerStructure.splitRail,
        );
        final whole = await _paint(tester, frame);
        final inner = frame == LacquerFrame.chevron ? 8 : 12;
        // The ribbed strings move out to the wide band for the rail.
        final drawn = frame == LacquerFrame.ribbed ? 6 : inner;
        final mid = shot.h ~/ 2;
        for (final x in [inner, shot.w - 1 - inner]) {
          // The string runs above and below, not across the middle.
          expect(shot.inked(x, mid - 30), isTrue);
          expect(shot.inked(x, mid + 30), isTrue);
          expect(
            whole.inked(x == inner ? drawn : shot.w - 1 - drawn, mid),
            isTrue,
          );
          var across = 0;
          for (var y = mid - 6; y <= mid + 6; y++) {
            if (shot.inked(x, y)) across++;
          }
          expect(across, 0, reason: 'x $x');
        }
        // The tips: a bar across the gap between the strings on each side.
        expect(shot.inked((inner * 0.44).round(), mid), isTrue);
        expect(shot.inked(shot.w - 1 - (inner * 0.44).round(), mid), isTrue);
      });
    }

    testWidgets('the older frets leave the break bare of a keystone', (
      tester,
    ) async {
      final shot = await _paint(
        tester,
        LacquerFrame.chevron,
        structure: LacquerStructure.splitRail,
      );
      final bare = await _paint(
        tester,
        const LacquerFrame.custom(_NoStone()),
        structure: LacquerStructure.splitRail,
      );
      // Each side's middle holds the rail's tips alone, as a fret with no
      // keystone has them.
      final mid = shot.h ~/ 2;
      final off = shot
          .diff(bare)
          .where(
            (p) =>
                (p.$2 - mid).abs() < 20 && (p.$1 < 14 || p.$1 >= shot.w - 14),
          );
      expect(off, isEmpty);
    });

    testWidgets('an open foot keeps both lower rails', (tester) async {
      final shot = await _paint(
        tester,
        LacquerFrame.ribbed,
        structure: LacquerStructure.splitRail,
        foot: false,
      );
      final y = shot.h - 3;
      expect(shot.inked(12, y), isTrue);
      expect(shot.inked(shot.w - 13, y), isTrue);
    });

    testWidgets('a short surface keeps its string whole', (tester) async {
      final whole = await _paint(
        tester,
        LacquerFrame.ribbed,
        size: const Size(600, 100),
      );
      final shot = await _paint(
        tester,
        LacquerFrame.ribbed,
        size: const Size(600, 100),
        structure: LacquerStructure.splitRail,
      );
      // The frame as drawn, its strings where they were.
      expect(shot.diff(whole), isEmpty);
    });

    for (final frame in [LacquerFrame.ribbed, LacquerFrame.chevron]) {
      testWidgets('${frame.name} band breaks its lower string at the middle', (
        tester,
      ) async {
        final shot = await _paintBand(
          tester,
          frame,
          structure: LacquerStructure.splitRail,
        );
        final whole = await _paintBand(tester, frame);
        final y = shot.h - 2;
        expect(whole.inked(300 - 10, y), isTrue);
        expect(shot.inked(300 - 10, y), isFalse);
        expect(shot.inked(300 - 40, y), isTrue);
        expect(shot.inked(300 + 40, y), isTrue);
        // The upper string runs whole.
        expect(shot.inked(300, 1), isTrue);
      });
    }
  });

  group('theme and parts', () {
    test('the frame as drawn is unchanged', () {
      const o = LacquerOrnament();
      expect(o.frame, LacquerFrame.ribbed);
      expect(o.pitch, LacquerPitch.open);
      expect(o.mount, LacquerMount.none);
      expect(o.structure, LacquerStructure.standard);
      for (final preset in LacquerOrnament.presets.values) {
        expect(preset.mount, LacquerMount.none);
        expect(preset.structure, LacquerStructure.standard);
      }
    });

    test('the ornament carries pitch, mount and structure', () {
      final a = LacquerOrnament.full.copyWith(
        frame: LacquerFrame.cloudScroll,
        pitch: LacquerPitch.dense,
        mount: LacquerMount.mitredCap,
        structure: LacquerStructure.splitRail,
      );
      expect(a.pitch, LacquerPitch.dense);
      expect(a.mount, LacquerMount.mitredCap);
      expect(a.structure, LacquerStructure.splitRail);
      expect(a, isNot(LacquerOrnament.full));
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
      for (final other in [
        a.copyWith(pitch: LacquerPitch.open),
        a.copyWith(mount: LacquerMount.palmette),
        a.copyWith(structure: LacquerStructure.standard),
      ]) {
        expect(other, isNot(a));
      }
      expect(
        LacquerOrnament.lerp(LacquerOrnament.full, a, 0.4).mount,
        LacquerMount.none,
      );
      expect(
        LacquerOrnament.lerp(LacquerOrnament.full, a, 0.6).mount,
        LacquerMount.mitredCap,
      );
      expect(
        LacquerOrnament.lerp(LacquerOrnament.full, a, 0.6).pitch,
        LacquerPitch.dense,
      );
      expect(
        LacquerOrnament.lerp(LacquerOrnament.full, a, 0.6).structure,
        LacquerStructure.splitRail,
      );
      expect(a.toString(), contains('mitredCap'));
      expect(LacquerMount.all, [
        LacquerMount.none,
        LacquerMount.palmette,
        LacquerMount.mitredCap,
      ]);
      expect(LacquerStructure.all, [
        LacquerStructure.standard,
        LacquerStructure.splitRail,
      ]);
      expect(
        LacquerFrame.all,
        containsAll([LacquerFrame.diamondChain, LacquerFrame.cloudScroll]),
      );
    });

    test("a part's slots win over the theme's", () {
      final theme = LacquerOrnament.full.copyWith(mount: LacquerMount.palmette);
      final choice = LacquerFrameChoice.of(
        theme,
        RawStyleOf([
          const LacquerStyle(
            slots: {
              LacquerFrameSlots.frame: WidgetStatePropertyAll<LacquerFrame>(
                LacquerFrame.diamondChain,
              ),
              LacquerFrameSlots.structure:
                  WidgetStatePropertyAll<LacquerStructure>(
                    LacquerStructure.splitRail,
                  ),
            },
          ),
        ], const {}),
      );
      expect(choice.frame, LacquerFrame.diamondChain);
      expect(choice.mount, LacquerMount.palmette);
      expect(choice.structure, LacquerStructure.splitRail);
      expect(choice.unmounted.mount, LacquerMount.none);
      expect(
        LacquerFrameChoice.of(
          LacquerOrnament.full,
          RawStyleOf([LacquerStyle(slots: choice.slots)], const {}),
        ),
        choice,
      );
    });

    Future<Rect> place(
      WidgetTester tester,
      Widget part, {
      LacquerOrnament ornament = LacquerOrnament.full,
      TextDirection direction = TextDirection.ltr,
    }) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        Directionality(
          textDirection: direction,
          child: LacquerTheme(
            data: LacquerThemeData.dark().copyWith(ornament: ornament),
            child: Center(child: SizedBox(width: 500, child: part)),
          ),
        ),
      );
      await tester.pump();
      final part0 = tester.getRect(find.byWidget(part));
      final words = tester.getRect(find.text('Words'));
      return Rect.fromLTRB(
        words.left - part0.left,
        words.top - part0.top,
        part0.right - words.right,
        part0.bottom - words.bottom,
      );
    }

    for (final mount in [LacquerMount.palmette, LacquerMount.mitredCap]) {
      testWidgets('a card makes room for a ${mount.name}', (tester) async {
        final room = LacquerFrameMetrics.mountRoom(
          mount,
          12,
          LacquerStep.setback,
        );
        expect(room, mount == LacquerMount.palmette ? 39 : 24);
        const card = LacquerCard(child: Text('Words'));
        final gap = await place(
          tester,
          card,
          ornament: LacquerOrnament.full.copyWith(mount: mount),
        );
        expect(gap.left, greaterThanOrEqualTo(room));
        expect(gap.top, greaterThanOrEqualTo(room));
        final bare = await place(tester, card);
        expect(bare.left, 24);
      });

      testWidgets('a dialog makes room for a ${mount.name}', (tester) async {
        final room = LacquerFrameMetrics.mountRoom(
          mount,
          16,
          LacquerStep.setback,
        );
        const dialog = LacquerDialog(content: Text('Words'));
        final gap = await place(
          tester,
          dialog,
          ornament: LacquerOrnament.full.copyWith(mount: mount),
        );
        expect(gap.left, greaterThanOrEqualTo(room));
        expect(gap.right, greaterThanOrEqualTo(room));
        final bare = await place(tester, dialog);
        expect(bare.left, 28);
      });
    }

    testWidgets('a card given less room than its mount goes without', (
      tester,
    ) async {
      Future<Uint8List> shoot(LacquerOrnament ornament) async {
        final key = GlobalKey();
        await place(
          tester,
          RepaintBoundary(
            key: key,
            // Tall and wide enough for the mount: only the room is short.
            child: const LacquerCard(
              padding: EdgeInsets.all(12),
              child: SizedBox(height: 160, child: Text('Words')),
            ),
          ),
          ornament: ornament,
        );
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = boundary.toImageSync();
        final bytes = (await tester.runAsync(
          () => image.toByteData(format: ui.ImageByteFormat.rawRgba),
        ))!;
        image.dispose();
        return bytes.buffer.asUint8List();
      }

      final bare = await shoot(LacquerOrnament.full);
      final mounted = await shoot(
        LacquerOrnament.full.copyWith(mount: LacquerMount.palmette),
      );
      expect(mounted, bare);
    });

    testWidgets('the band under an app bar stands its frame', (tester) async {
      await place(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [LacquerFrameBand(), Text('Words')],
        ),
        ornament: LacquerOrnament.full.copyWith(
          frame: LacquerFrame.diamondChain,
        ),
      );
      expect(tester.getSize(find.byType(LacquerFrameBand)).height, 14);
      await place(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [LacquerFrameBand(), Text('Words')],
        ),
      );
      expect(tester.getSize(find.byType(LacquerFrameBand)).height, 9);
    });
  });
}
