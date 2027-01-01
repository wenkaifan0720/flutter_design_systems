@Tags(['alone'])
library;

import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/src/ahead.dart';
import 'package:liquid_glass_design_ui/src/ahead_where.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

void main() {
  const box = ui.Rect.fromLTWH(0, 0, 9, 9);
  ui.Paint soft() =>
      ui.Paint()..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 3);

  test('programs are made ahead in Safari and Chrome, not on Android', () {
    const chrome =
            'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/156.0.0.0 Safari/537.36',
        safari = 'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/27.2';
    for (final (name, vendor, system, touches, ahead) in [
      ('Safari', 'Apple', 'Macintosh; Intel Mac OS X 10_15_7', 0, true),
      ('an iPhone', 'Apple', 'iPhone; CPU iPhone OS 27_2 like Mac', 5, true),
      ('an iPad', 'Apple', 'Macintosh; Intel Mac OS X 10_15_7', 5, true),
      ('Chrome', 'Google', 'Macintosh; Intel Mac OS X 10_15_7', 0, true),
      ('Windows', 'Google', 'Windows NT 10.0; Win64; x64', 10, true),
      ('Linux', 'Google', 'X11; Linux x86_64', 0, true),
      ('a Chromebook', 'Google', 'X11; CrOS x86_64 14541.0.0', 10, true),
      ('Android', 'Google', 'Linux; Android 10; K', 5, false),
      ('a television', 'Google', 'Linux; Android 14; TV', 0, false),
      // A page asked for as on a computer.
      ('Android as Linux', 'Google', 'X11; Linux x86_64', 5, false),
      ('Firefox', '', 'X11; Linux x86_64; rv:152.0', 0, false),
    ]) {
      expect(
        aheadIn(
          vendor: vendor.isEmpty ? '' : '$vendor Inc.',
          userAgent:
              'Mozilla/5.0 ($system) ${vendor == 'Apple' ? safari : chrome}',
          touches: touches,
        ),
        ahead,
        reason: name,
      );
    }
  });

  test('a blurred shape is seen, in a layer and a cut as well', () {
    expect(Ahead.isSoft((c) => c.drawRect(box, ui.Paint())), isFalse);
    expect(Ahead.isSoft((c) => c.drawRect(box, soft())), isTrue);
    expect(
      Ahead.isSoft(
        (c) => c
          ..save()
          ..clipRect(box)
          ..saveLayer(box, ui.Paint())
          ..drawCircle(box.center, 3, soft())
          ..restore()
          ..restore(),
      ),
      isTrue,
    );
    expect(
      Ahead.isSoft(
        (c) => c.drawShadow(ui.Path(), const ui.Color(0xFF000000), 2, false),
      ),
      isTrue,
    );
  });

  testWidgets('all that the warm-up of a browser draws can be looked at', (
    t,
  ) async {
    WarmUp.web = true;
    addTearDown(() => WarmUp.web = false);
    // Some are drawn with the package's own shaders.
    await t.runAsync(GlassPrograms.load);
    final rec = ui.PictureRecorder();
    ui.Canvas(rec).drawPaint(ui.Paint());
    final image = rec.endRecording().toImageSync(64, 64);
    final all = [
      for (final one in WarmUp.drawings(image)) Ahead.isSoft(one.draw),
    ];
    expect(all, contains(true));
    expect(all.where((soft) => soft).length, lessThan(all.length / 4));
  });

  testWidgets('what is drawn ahead leaves no picture behind', (t) async {
    final there = <Object>{};
    ui.Picture.onCreate = there.add;
    ui.Picture.onDispose = there.remove;
    ui.Image.onCreate = there.add;
    ui.Image.onDispose = there.remove;
    addTearDown(() {
      ui.Picture.onCreate = ui.Picture.onDispose = null;
      ui.Image.onCreate = ui.Image.onDispose = null;
    });
    var drawn = 0;
    void draw(ui.Canvas canvas) {
      drawn++;
      canvas.drawRect(box, ui.Paint());
    }

    await t.runAsync(() async {
      await Ahead.drawn([draw]);
      await Ahead.drawn([draw, draw, draw], ahead: true);
    });
    expect(drawn, 4);
    expect(there, isEmpty);
  });
}
