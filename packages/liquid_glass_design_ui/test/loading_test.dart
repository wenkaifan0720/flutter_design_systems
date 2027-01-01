@Tags(['alone'])
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, MaterialApp, MaterialPageRoute;

import 'scene.dart';

// Glass whose shaders come late or have no page. What starts without any shader is in loading_fails_test, in a process of its own.
void main() {
  SceneBinding.instance;

  const middle = Offset(220, 240);
  Widget glass(Widget? child) => Center(
    child: Glass(
      shape: const GlassShape.rounded(20),
      child: SizedBox(width: 200, height: 100, child: child),
    ),
  );

  testWidgets(
    'a page opened from a running app has its glass, menus included',
    (t) async {
      await ready(t);
      await t.pumpWidget(
        const MaterialApp(home: Center(child: CircularProgressIndicator())),
      );
      await t.pump(const Duration(milliseconds: 100));
      t
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (context) => GlassHost(
                child: Center(
                  child: GlassMenu(
                    semanticLabel: 'More',
                    items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
                    child: const Text('More'),
                  ),
                ),
              ),
            ),
          );
      await t.pumpAndSettle();
      expect(PageLayer.captures, greaterThan(0));
      await t.tap(find.text('More'));
      await t.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('glass without a page says so', (t) async {
    await ready(t);
    await t.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: glass(null)),
    );
    expect(
      t.takeException(),
      isFlutterError.having(
        (e) => e.toString(),
        'text',
        allOf(contains('No GlassScope found'), contains('GlassHost')),
      ),
    );
  });

  testWidgets('a picture an app takes of a part of its page has the glass', (
    t,
  ) async {
    await ready(t);
    final part = GlobalKey();
    for (final group in [false, true]) {
      const pane = Glass(
        shape: GlassShape.rounded(20),
        tint: Color(0xFF0088FF),
        child: SizedBox(width: 200, height: 100),
      );
      await t.pumpWidget(
        stage(
          RepaintBoundary(
            key: part,
            child: group ? const GlassGroup(child: pane) : pane,
          ),
        ),
      );
      final seen = await see(t);
      final image =
          (part.currentContext!.findRenderObject()! as RenderRepaintBoundary)
              .toImageSync();
      final data = (await t.runAsync(() => image.toByteData()))!;
      final at = (50 * image.width + 100) * 4, there = seen.colour(middle);
      for (var i = 0; i < 3; i++) {
        expect(
          data.getUint8(at + i),
          closeTo(there[i], 2),
          reason: group ? 'in a group' : 'on its own',
        );
      }
      image.dispose();
    }
  });
}
