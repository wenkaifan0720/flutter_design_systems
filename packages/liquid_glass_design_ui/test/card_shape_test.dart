import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
// ignore: implementation_imports
import 'package:liquid_glass_design_ui/src/programs.dart';

// The engine of a web build without WebAssembly fills an eased corner anew in every frame, on the processor. There a card has plain round
// corners, and all that lies along its edge has them too: nothing of one shows beside the other.
void main() {
  tearDown(() => GlassPrograms.withoutWasm = false);

  // Whether the outlines drawn along [box] turn round its lower left corner as a plain round one does. The two shapes part by a fraction of a
  // point; these are places between them.
  Set<bool> round(RenderObject from, Rect box) {
    final plain = Path()
          ..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(26))),
        eased = Path()
          ..addRSuperellipse(
            RSuperellipse.fromRectAndRadius(box, const Radius.circular(26)),
          );
    final between = [
      for (var x = 0.0; x < 40; x += .25)
        for (var y = 0.0; y < 40; y += .25)
          if (box.bottomLeft + Offset(x, -y) case final p
              when plain.contains(p) != eased.contains(p))
            p,
    ];
    expect(between, isNotEmpty);
    final canvas = TestRecordingCanvas();
    from.paint(TestRecordingPaintingContext(canvas), Offset.zero);
    final found = <bool>{};
    for (final RecordedInvocation(:invocation) in canvas.invocations) {
      final path = switch (invocation.positionalArguments.firstOrNull) {
        final Path path => path,
        final RRect r => Path()..addRRect(r),
        final RSuperellipse r => Path()..addRSuperellipse(r),
        _ => null,
      };
      if (path == null ||
          (path.getBounds().bottomLeft - box.bottomLeft).distance > .01) {
        continue;
      }
      found.addAll([
        for (final p in between) path.contains(p) == plain.contains(p),
      ]);
    }
    return found;
  }

  const area = Rect.fromLTWH(0, 0, 300, 200);
  for (final without in [true, false]) {
    final build = without ? 'without WebAssembly' : 'elsewhere';

    testWidgets('a card and its content have one outline $build', (t) async {
      GlassPrograms.withoutWasm = without;
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox.fromSize(
              size: area.size,
              child: GlassCard(
                autofocus: true,
                onPressed: () {},
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );
      final press = await t.startGesture(area.center);
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(round(t.renderObject(find.byType(GlassCard)), area), {without});
      await press.up();
      await t.pumpAndSettle();
    });

    testWidgets('a list and its rows have one outline $build', (t) async {
      GlassPrograms.withoutWasm = without;
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 300,
              child: GlassListSection(
                margin: EdgeInsets.zero,
                children: [
                  for (final name in ['One', 'Two', 'Three'])
                    GlassListRow(title: Text(name), onTap: () {}),
                ],
              ),
            ),
          ),
        ),
      );
      final press = await t.startGesture(t.getCenter(find.text('Three')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      final rows = find.byType(GlassListRow),
          card = t.getRect(rows.first).expandToInclude(t.getRect(rows.last));
      expect(round(t.renderObject(find.byType(GlassListSection)), card), {
        without,
      });
      await press.up();
      await t.pumpAndSettle();
    });
  }
}
