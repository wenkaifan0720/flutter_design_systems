@Tags(['goldens'])
library;

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A picture of a pane, of a group with a dyed pane, of a tab bar and of the lens, over a page of lines that show where the glass bends it. After a change
// that is meant to change them, look at the new ones: flutter test --update-goldens test/look_test.dart
void main() {
  SceneBinding.instance;

  Future<void> expectPicture(WidgetTester t, String name) async {
    final seen = await see(t), kept = File('test/pictures/$name.png');
    await t.runAsync(() async {
      if (autoUpdateGoldenFiles) {
        final raw = ui.ImageDescriptor.raw(
          await ui.ImmutableBuffer.fromUint8List(seen.rgba),
          width: seen.width,
          height: seen.height,
          pixelFormat: ui.PixelFormat.rgba8888,
        );
        final frame = await (await raw.instantiateCodec()).getNextFrame();
        final png = await frame.image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        kept.parent.createSync(recursive: true);
        kept.writeAsBytesSync(Uint8List.sublistView(png!));
        return;
      }
      final codec = await ui.instantiateImageCodec(kept.readAsBytesSync());
      final image = (await codec.getNextFrame()).image;
      final was = Uint8List.sublistView((await image.toByteData())!);
      expect(was.length, seen.rgba.length);
      // A level or two may come of another machine's arithmetic.
      var far = 0, most = 0;
      for (var i = 0; i < was.length; i++) {
        final apart = (was[i] - seen.rgba[i]).abs();
        if (apart > 2) far++;
        if (apart > most) most = apart;
      }
      expect(
        far,
        lessThan(20),
        reason: '$name: values more than 2 apart; the most is $most',
      );
    });
  }

  Widget page(Widget child) => stage(
    CustomPaint(
      painter: const _Lines(),
      child: SizedBox.expand(child: Center(child: child)),
    ),
    size: const Size(240, 140),
  );

  testWidgets('a pane', (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        const SizedBox(
          width: 160,
          height: 80,
          child: Glass(shape: GlassShape.rounded(28), child: SizedBox.expand()),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectPicture(t, 'pane');
  });

  testWidgets('a group with a dyed pane', (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        const GlassGroup(
          spacing: 12,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              SizedBox(
                width: 90,
                height: 56,
                child: Glass(child: SizedBox.expand()),
              ),
              SizedBox(
                width: 72,
                height: 56,
                child: Glass(tint: Color(0xFF0088FF), child: SizedBox.expand()),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectPicture(t, 'group');
  });

  testWidgets("the lens a finger holds over a tab bar's icons", (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        SizedBox(
          width: 220,
          child: GlassTabBar(
            tabs: [
              for (final (name, color) in const [
                ('One', Color(0xFFD0402B)),
                ('Two', Color(0xFF208040)),
                ('Three', Color(0xFF3050C0)),
              ])
                GlassTab(
                  label: name,
                  icon: SizedBox.square(
                    dimension: 24,
                    child: ColoredBox(color: color),
                  ),
                ),
            ],
            index: 0,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final finger = await t.startGesture(t.getCenter(find.text('One').first));
    await t.pump();
    // At rest over the edge of the second icon.
    await finger.moveBy(const Offset(30, 0));
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    await expectPicture(t, 'lens');
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets('a tab bar that nobody touches', (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        SizedBox(
          width: 220,
          child: GlassTabBar(
            tabs: [
              for (final name in const ['One', 'Two', 'Three'])
                GlassTab(
                  label: name,
                  icon: Builder(
                    builder: (context) => SizedBox.square(
                      dimension: 24,
                      child: ColoredBox(color: IconTheme.of(context).color!),
                    ),
                  ),
                ),
            ],
            index: 1,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectPicture(t, 'bar');
  });

  testWidgets("the lens a finger holds over a strip's names", (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        GlassTabBar.strip(
          tabs: const [
            GlassTab(label: 'One'),
            GlassTab(label: 'Two'),
          ],
          index: 0,
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    final finger = await t.startGesture(t.getCenter(find.text('One').first));
    await t.pump();
    await finger.moveBy(const Offset(30, 0));
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    await expectPicture(t, 'strip');
    await finger.up();
    await t.pumpAndSettle();
  });

  testWidgets("the lens a finger holds over a rail's icons", (t) async {
    await ready(t, size: const Size(240, 140));
    await t.pumpWidget(
      page(
        GlassTabBar.rail(
          tabs: [
            for (final (name, color) in const [
              ('One', Color(0xFFD0402B)),
              ('Two', Color(0xFF3050C0)),
            ])
              GlassTab(
                label: name,
                icon: SizedBox.square(
                  dimension: 24,
                  child: ColoredBox(color: color),
                ),
              ),
          ],
          index: 0,
          onChanged: (_) {},
        ),
      ),
    );
    await t.pumpAndSettle();
    final finger = await t.startGesture(t.getCenter(find.text('One').first));
    await t.pump();
    // At rest over the edge of the second icon.
    await finger.moveBy(const Offset(0, 24));
    for (var i = 0; i < 120; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    await expectPicture(t, 'rail');
    await finger.up();
    await t.pumpAndSettle();
  });
}

class _Lines extends CustomPainter {
  const _Lines();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE8B04A), Color(0xFF2F6F8F)],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, paint);
    paint
      ..shader = null
      ..color = const Color(0xFF1B2B34);
    for (var x = 5.0; x < size.width; x += 15) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, size.height), paint);
    }
    paint.color = const Color(0xFFFFFFFF);
    for (var y = 5.0; y < size.height; y += 15) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 3), paint);
    }
  }

  @override
  bool shouldRepaint(_Lines old) => false;
}
