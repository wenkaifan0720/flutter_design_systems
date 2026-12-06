// A row's action, swiped open, is a Gloss key: the danger key's ruby gel (jade
// for one that keeps), its glaze, its rim and its lens, raised. It stands 4
// in from the strip the row uncovers, its corners concentric with the well's,
// so in the first and the last row it follows the well's corners: never a
// flat, square block filling the strip. By day and by night, both ways round.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _frame = ValueKey('frame');
const _titles = ['Dune', 'Middlemarch', 'Beloved'];

class _Shot {
  _Shot(this.rgba, this.width);
  final Uint8List rgba;
  final int width;

  String at(Offset p) {
    final i = (p.dy.floor() * width + p.dx.floor()) * 4;
    return '(${rgba[i]}, ${rgba[i + 1]}, ${rgba[i + 2]}) at $p';
  }

  /// How far the pixel at [p] leans to [gel]'s hue: its strongest channel
  /// in the gel over the other two.
  bool tinted(Offset p, Color gel) {
    final i = (p.dy.floor() * width + p.dx.floor()) * 4;
    final rgb = [rgba[i], rgba[i + 1], rgba[i + 2]];
    final g = [gel.r, gel.g, gel.b];
    final lead = [0, 1, 2].reduce((a, b) => g[a] >= g[b] ? a : b);
    final others = [0, 1, 2].where((c) => c != lead).map((c) => rgb[c]);
    return rgb[lead] - others.reduce((a, b) => a > b ? a : b) > 30;
  }
}

Future<_Shot> _shot(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_frame),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final shot = _Shot(data!.buffer.asUint8List(), image.width);
    image.dispose();
    return shot;
  }))!;
}

Rect _inFrame(WidgetTester tester, Rect rect) =>
    rect.shift(-tester.getTopLeft(find.byKey(_frame)));

Widget _app(Brightness brightness, TextDirection direction) => MaterialApp(
  builder: (context, child) => Directionality(
    textDirection: direction,
    child: GlossHost(brightness: brightness, child: child!),
  ),
  home: GlossScreen(
    body: RepaintBoundary(
      key: _frame,
      child: Builder(
        builder: (context) => ColoredBox(
          color: GlossTheme.of(context).colors.page,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: GlossWell(
              children: [
                for (final title in _titles)
                  GlossSwipeRow(
                    startActions: [
                      GlossSwipeAction(
                        label: const Text('Pin'),
                        onPressed: () {},
                      ),
                    ],
                    endActions: [
                      GlossSwipeAction(
                        label: const Text('Delete'),
                        isDestructiveAction: true,
                        onPressed: () {},
                      ),
                    ],
                    child: GlossListTile(
                      title: Text(title),
                      subtitle: const Text('Mary Ann Evans'),
                      onTap: () {},
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  for (final brightness in Brightness.values) {
    for (final direction in TextDirection.values) {
      final rtl = direction == TextDirection.rtl;
      for (final (index, title) in _titles.indexed) {
        for (final end in [true, false]) {
          // The end's ruby key in every row; the start's jade key in the
          // middle one.
          if (!end && index != 1) continue;
          // Only the open row's actions are built.
          final label = end ? 'Delete' : 'Pin';
          testWidgets('${brightness.name}, ${direction.name}, row $index: '
              '"$label" is a key seated in its strip', (tester) async {
            tester.view.physicalSize = const Size(390, 400);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.pumpWidget(_app(brightness, direction));
            await tester.pumpAndSettle();
            final theme = GlossTheme.of(tester.element(find.text(title)));
            final c = theme.colors;
            // A swipe toward the row's start shows its end; it settles open.
            final towardStart = (end ? -1.0 : 1.0) * (rtl ? -1 : 1);
            await tester.drag(find.text(title), Offset(150 * towardStart, 0));
            await tester.pumpAndSettle();

            final key = find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(AnimatedGlossSurface),
                )
                .first;
            final face = tester.widget<AnimatedGlossSurface>(key).decoration;
            final gel = end
                ? GlossSurfaceDecoration.ruby(c)
                : GlossSurfaceDecoration.gel(c);
            // The key's own gel, rim and lens, raised as a key is.
            expect(face.top, gel.top, reason: 'its gel');
            expect(face.middle, gel.middle, reason: 'its gel');
            expect(face.bottom, gel.bottom, reason: 'its gel');
            expect(face.edge, gel.edge, reason: "the key's rim");
            expect(face.glow, gel.glow, reason: 'the light in its foot');
            expect(face.lens, gel.lens, reason: 'its lens');
            expect(face.lift, gel.lift, reason: 'raised, not flat');
            // Corners concentric with the well's, 4 inside it.
            final corner = theme.shapeScheme.corners.medium;
            expect(
              face.radius,
              closeTo(corner - 4, 0.01),
              reason: 'concentric',
            );

            // It stands 4 in from the strip the row uncovers: the row's
            // edge on the side, the well's wall at the row's end.
            final row = tester.getRect(
              find.ancestor(
                of: find.text(title),
                matching: find.byType(GlossSwipeRow),
              ),
            );
            final atLeft = end == rtl;
            final strip = atLeft
                ? Rect.fromLTRB(row.left, row.top, row.left + 88, row.bottom)
                : Rect.fromLTRB(row.right - 88, row.top, row.right, row.bottom);
            final plate = tester.getRect(key);
            for (final (side, got, want) in [
              ('left', plate.left, strip.left + 4),
              ('top', plate.top, strip.top + 4),
              ('right', plate.right, strip.right - 4),
              ('bottom', plate.bottom, strip.bottom - 4),
            ]) {
              expect(got, closeTo(want, 0.5), reason: 'its $side inset');
            }

            // Drawn so: its body the gel, the strip round it and its
            // rounded corners the well's.
            final shot = await _shot(tester);
            final p = _inFrame(tester, plate);
            final s = _inFrame(tester, strip);
            expect(
              shot.tinted(
                Offset(p.left + 8, p.top + p.height * 0.72),
                gel.middle,
              ),
              isTrue,
              // Under its words, above the light in its foot.
              reason:
                  'its body is the gel: ${shot.at(Offset(p.left + 8, p.top + p.height * 0.72))}',
            );
            for (final (where, at) in [
              (
                'the strip at its outer side',
                Offset(atLeft ? s.left + 1.5 : s.right - 1.5, s.center.dy),
              ),
              (
                'the strip at its inner side',
                Offset(atLeft ? s.right - 1.5 : s.left + 1.5, s.center.dy),
              ),
              ('the strip above it', Offset(s.center.dx, s.top + 1.5)),
              ('its top left corner', Offset(p.left + 1.5, p.top + 1.5)),
              ('its top right corner', Offset(p.right - 1.5, p.top + 1.5)),
              ('its bottom left corner', Offset(p.left + 1.5, p.bottom - 1.5)),
              (
                'its bottom right corner',
                Offset(p.right - 1.5, p.bottom - 1.5),
              ),
            ]) {
              expect(
                shot.tinted(at, gel.middle),
                isFalse,
                reason: '$where shows the well, not the gel',
              );
            }
          });
        }
      }
    }
  }
}
