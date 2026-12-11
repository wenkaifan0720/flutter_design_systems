import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {Brightness brightness = Brightness.light}) =>
    ApplianceApp(
      brightness: brightness,
      home: RepaintBoundary(
        key: _shot,
        child: ApplianceScreen(body: Center(child: child)),
      ),
    );

final _shot = GlobalKey();

// The luminance of the shot's pixels at [points], in logical pixels.
Future<List<double>> _lightAt(WidgetTester tester, List<Offset> points) async {
  final boundary =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final origin = boundary.localToGlobal(Offset.zero);
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      return [
        for (final at in points)
          () {
            final p = at - origin;
            final i = (p.dy.floor() * image.width + p.dx.floor()) * 4;
            return Color.fromARGB(
              255,
              bytes.getUint8(i),
              bytes.getUint8(i + 1),
              bytes.getUint8(i + 2),
            ).computeLuminance();
          }(),
      ];
    } finally {
      image.dispose();
    }
  }))!;
}

Rect _keyRect(WidgetTester tester, String words) => tester.getRect(
  find
      .ancestor(of: find.text(words), matching: find.byType(ApplianceSurface))
      .first,
);

void main() {
  testWidgets('a part stands on the housing with no ground above it', (
    tester,
  ) async {
    late ApplianceGround ground;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            ground = ApplianceGroundScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(ground, ApplianceGround.housing);
  });

  testWidgets("a panel's, a dialog's and a well's parts know their ground", (
    tester,
  ) async {
    final grounds = <String, ApplianceGround>{};
    Widget probe(String name) => Builder(
      builder: (context) {
        grounds[name] = ApplianceGroundScope.of(context);
        return Text(name);
      },
    );
    await tester.pumpWidget(
      _app(
        SingleChildScrollView(
          child: Column(
            children: [
              AppliancePanel(child: probe('panel')),
              ApplianceDialog(title: probe('dialog')),
              ApplianceSurface(
                decoration: ApplianceSurfaceDecoration.well(
                  ApplianceThemeData.light().colors,
                ),
                child: probe('well'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(grounds, {
      'panel': ApplianceGround.panel,
      'dialog': ApplianceGround.panel,
      'well': ApplianceGround.well,
    });
  });

  for (final brightness in Brightness.values) {
    testWidgets('${brightness.name}: a key casts its shade on the housing and '
        'sits in a recess on a panel', (tester) async {
      final was = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await tester.pumpWidget(
          _app(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: ApplianceButton(
                    onPressed: () {},
                    child: const Text('On the housing'),
                  ),
                ),
                AppliancePanel(
                  padding: const EdgeInsets.all(24),
                  child: ApplianceButton(
                    onPressed: () {},
                    child: const Text('On the panel'),
                  ),
                ),
              ],
            ),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        // The light just under a key against the ground further down.
        Future<(double, double)> under(String words) async {
          final key = _keyRect(tester, words);
          final light = await _lightAt(tester, [
            for (final y in [1.5, 2.5, 3.5, 14.5])
              key.bottomCenter.translate(0, y),
          ]);
          return (light.take(3).reduce(math.min), light.last);
        }

        // Darker just under the key than the ground further down: its shade.
        // In a recess the lower wall catches the light instead.
        final (housing, page) = await under('On the housing');
        expect(housing, lessThan(page * 0.9));
        final (panel, plate) = await under('On the panel');
        expect(panel, greaterThanOrEqualTo(plate * 0.98));
      } finally {
        debugDisableShadows = was;
      }
    });
  }
}
