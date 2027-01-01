@Tags(['alone'])
library;

import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/ahead.dart';
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:liquid_glass_design_ui/src/warm_up.dart';

import 'scene.dart';

// What a browser's warm-up draws on the page lies under the page's colour. An app can have nothing else there: no page of ours, a clear one, or a
// route of its own.
void main() {
  SceneBinding.instance;
  setUp(() => WarmUp.web = true);
  tearDown(() => WarmUp.web = false);

  const hello = Center(child: Text('Hello'));
  Widget host(Brightness brightness) => WidgetsApp(
    color: const Color(0xFFFFFFFF),
    builder: (_, _) => GlassHost(brightness: brightness, child: hello),
  );
  for (final MapEntry(key: name, value: app) in {
    'a host around a text': host(Brightness.light),
    'the same in dark mode': host(Brightness.dark),
    'an app': const GlassApp(home: hello),
    'an app with a clear page': const GlassApp(
      pageColor: Color(0x00000000),
      home: hello,
    ),
    'an app whose route has no ground': GlassApp(
      onGenerateRoute: (settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (_, _, _) => hello,
      ),
    ),
  }.entries) {
    testWidgets('nothing is seen of the warm-up in $name', (t) async {
      await ready(t);
      await t.runAsync(GlassPrograms.load);
      final dot = ui.PictureRecorder();
      ui.Canvas(dot).drawPaint(ui.Paint());
      final all = WarmUp.drawings(dot.endRecording().toImageSync(64, 64));
      await t.pumpWidget(app);
      for (var i = 0; i < 40; i++) {
        await pass(t);
      }
      final before = await see(t);
      addTearDown(() => GlassPrograms.trial.value = null);
      for (final (i, (program: _, :draw, :onPage)) in all.indexed) {
        for (final inLayer in [false, if (onPage) true]) {
          GlassPrograms.trial.value = (c) =>
              Ahead.underThePage(c, draw, inLayer: inLayer);
          expect(
            (await see(t)).changed(before, by: 0),
            Rect.zero,
            reason: 'drawing $i',
          );
        }
        if (!onPage) continue;
        GlassPrograms.trial.value = draw;
        expect(
          (await see(t)).changed(before, by: 0),
          Rect.zero,
          reason: 'drawing $i by itself',
        );
      }
    });
  }
}
