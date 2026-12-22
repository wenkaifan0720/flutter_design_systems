import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'scene.dart';

// The test binding draws what an app's page may hold besides glass.
void main() {
  SceneBinding.instance;

  testWidgets('a backdrop filter and a colour filter on the page draw', (
    t,
  ) async {
    await ready(t);
    await t.pumpWidget(
      stage(
        SizedBox(
          width: 200,
          height: 100,
          child: Stack(
            children: [
              const ColoredBox(
                color: Color(0xFF2060C0),
                child: SizedBox.expand(),
              ),
              ClipRect(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                  child: const SizedBox.expand(),
                ),
              ),
              const ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Color(0x40FFFFFF),
                  BlendMode.srcOver,
                ),
                child: SizedBox(width: 50, height: 50),
              ),
            ],
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(
      (await see(t)).colour(t.getCenter(find.byType(BackdropFilter)))[2],
      greaterThan(150),
    );
  });
}
