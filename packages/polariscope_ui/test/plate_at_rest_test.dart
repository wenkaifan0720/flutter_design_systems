// A plate at rest with nothing on it takes a short way through the program
// (plate() in polariscope.frag). It has to end where the long way begins: as a
// finger comes, the colour of the whole plate may not jump.
@Tags(['alone'])
library;

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/program.dart';
import 'package:ui_core_test/shader_pixels.dart';

void main() {
  setUpAll(() async {
    programAsset = 'shaders/polariscope.frag';
    await warmUpPolariscope();
    expect(PolariscopeMaterial.isLoaded, isTrue);
  });

  // A plate of [size] at [ratio] device pixels, its own colour [bands] strong,
  // under a load of [force].
  Future<Uint8List> plate(
    Size size, {
    required bool light,
    required double ratio,
    required double outline,
    required double bands,
    double force = 0,
  }) async {
    final shader = PolariscopeMaterial.programOrNull!.fragmentShader();
    final Size(:width, :height) = size;
    final ground = light ? 0.92 : 0.03;
    final numbers = <int, List<double>>{
      0: [width, height, 14, 0],
      4: [1.4, light ? 1 : 0, ratio, 1],
      8: [4, 4, 1, 1],
      12: [ground, ground, ground, 1],
      16: [0, 2.1, outline, 0],
      32: [-1, -1, -1, -1],
      36: [0.12, 7, 1.3, 0.3],
      48: [width / 2, height / 2, force, -12],
      92: [1, 1],
      96: [bands, 20, 0.1, -0.2],
      100: [width, height, 0, 0],
      104: [14, 37, 120, 0.7],
    };
    for (var i = 0; i < PolariscopeMaterial.uniformFloats; i++) {
      shader.setFloat(i, 0);
    }
    numbers.forEach((at, values) {
      for (final (i, value) in values.indexed) {
        shader.setFloat(at + i, value);
      }
    });
    shader.setImageSampler(
      0,
      PolariscopeMaterial.colorTableOrNull!,
      filterQuality: FilterQuality.low,
    );
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..scale(ratio)
      ..drawRect(
        Rect.fromLTWH(3, 3, width + 2, height + 2),
        PolariscopePaint.forShader(shader),
      );
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      ((width + 8) * ratio).ceil(),
      ((height + 8) * ratio).ceil(),
    );
    final bytes = await image.toByteData();
    picture.dispose();
    image.dispose();
    shader.dispose();
    return bytes!.buffer.asUint8List();
  }

  for (final (mode, light) in [('dark', false), ('light', true)]) {
    testWidgets('no colour jumps as a load comes, in $mode mode', (
      tester,
    ) async {
      await tester.runAsync(() async {
        const size = Size(90, 42);
        for (final ratio in [1.0, 2.0, 2.625, 3.0]) {
          for (final (outline, bands) in [(0.0, 0.6), (1.0, 0.6), (1.0, 0.0)]) {
            Future<Uint8List> under(double force) => plate(
              size,
              light: light,
              ratio: ratio,
              outline: outline,
              bands: bands,
              force: force,
            );
            final rest = await under(0), touched = await under(1e-5);
            var worst = 0;
            for (var i = 0; i < rest.length; i++) {
              final d = (rest[i] - touched[i]).abs();
              if (d > worst) worst = d;
            }
            expect(
              worst,
              lessThanOrEqualTo(1),
              reason: 'at $ratio, an outline of $outline, bands of $bands',
            );
          }
        }
      });
    });
  }

  testWidgets('a page of cards goes through the program little more than '
      'once', (tester) async {
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(402 * 3, 780 * 3);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PolariscopeApp(
        home: ListView(
          children: [
            for (final task in ['Proof the map', 'Send the guide', 'Print'])
              PolariscopeCard(
                child: Column(
                  children: [
                    SizedBox(height: 160, child: Text(task)),
                    PolariscopeButton(onPressed: () {}, child: Text(task)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(shaderScreens(tester), inInclusiveRange(0.7, 1.3));
  });
}
