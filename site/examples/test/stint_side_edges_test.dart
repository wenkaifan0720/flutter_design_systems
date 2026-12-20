// A sidebar's name, places and account share two edges: glyphs and
// avatars on one, words on the other. Each stood on an edge of its own, so
// the column read as three or four ragged starts. Pixel's initials need a
// disc wider than its glyphs' room, so its avatar stands on their middle and
// its name follows it.
import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

const looks = [
  'appliance',
  'brutal',
  'cyberdeck',
  'fluent2',
  'pixel_art',
  'polariscope',
  'streamline',
];

Rect _rect(RenderBox b) =>
    MatrixUtils.transformRect(b.getTransformTo(null), Offset.zero & b.size);

void main() {
  for (final look in looks) {
    testWidgets("$look: a sidebar's name, places and account on two edges", (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(1440, 960)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final app = await tester.runAsync(
        () => studies.openStudy(
          look,
          const StintLaunch(place: Place.tasks, detail: true),
        ),
      );
      await tester.pumpWidget(app!);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      Rect? text(bool Function(String) test) {
        for (final e in find.byType(RichText).evaluate()) {
          final p = e.renderObject! as RenderParagraph;
          if (!p.attached || !p.hasSize) continue;
          final r = _rect(p);
          if (r.left > 250) continue;
          if (test(p.text.toPlainText(includeSemanticsLabels: false).trim())) {
            return r;
          }
        }
        return null;
      }

      final today = text((t) => t.toLowerCase() == 'today')!;
      // The glyph: the nearest box with ink before the place's words.
      Rect? glyph;
      void visit(RenderObject o) {
        if (o is RenderBox && o.attached && o.hasSize) {
          var kids = 0;
          o.visitChildren((_) => kids++);
          final b = _rect(o);
          if (kids == 0 &&
              b.width >= 14 &&
              b.height > 0 &&
              b.right <= today.left + 0.5 &&
              b.left > today.left - 60 &&
              b.top < today.bottom &&
              b.bottom > today.top &&
              (glyph == null || b.left > glyph!.left)) {
            glyph = b;
          }
        }
        o.visitChildren(visit);
      }

      visit(tester.binding.renderViews.first);
      final glyphs = glyph!.left, words = today.left;
      final brand = text((t) => t.toLowerCase() == 'stint')!;
      expect(
        [glyphs, words].any((edge) => (brand.left - edge).abs() <= 0.5),
        isTrue,
        reason: 'name at ${brand.left}, glyphs $glyphs, words $words',
      );
      if (look == 'appliance') {
        final team = text((t) => t == 'FIELDWORK STUDIO')!;
        expect(team.left, moreOrLessEquals(glyphs, epsilon: 0.5));
      }
      final name = text((t) => t == 'Maya Reed');
      if (name == null) return; // No account at the foot.
      final avatar = [
        for (final e
            in find
                .byWidgetPredicate(
                  (w) => w.runtimeType.toString().endsWith('Avatar'),
                )
                .evaluate())
          _rect(e.renderObject! as RenderBox),
      ].lastWhere((r) => r.right <= name.left && r.bottom > name.top);
      if (look == 'pixel_art') {
        expect(
          avatar.center.dx,
          moreOrLessEquals(glyph!.center.dx, epsilon: 1),
        );
      } else {
        expect(avatar.left, moreOrLessEquals(glyphs, epsilon: 0.5));
        expect(name.left, moreOrLessEquals(words, epsilon: 0.5));
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
