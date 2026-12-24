import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/page.dart' show PageLayer;
import 'package:liquid_glass_design_ui/src/programs.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, MaterialApp, MaterialPageRoute;

import 'scene.dart';

// Glass whose shaders come late, fail to load or have no page. The tests share the shaders of this file's process, so the order matters:
// the first two start without them.
void main() {
  SceneBinding.instance;

  const middle = Offset(220, 240);
  Widget glass(Widget? child) => Center(
    child: Glass(
      shape: const GlassShape.rounded(20),
      child: SizedBox(width: 200, height: 100, child: child),
    ),
  );
  void phone(WidgetTester t) {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(440, 480);
    addTearDown(t.view.reset);
  }

  testWidgets(
    'shaders that fail to load are reported once, and asked for until they come',
    (t) async {
      phone(t);
      GlassPrograms.folder = 'nowhere';
      GlassPrograms.awaited = true;
      final told = <FlutterErrorDetails>[], before = FlutterError.onError;
      FlutterError.onError = told.add;
      final binding = RendererBinding.instance;
      // Black under white glass, so that the fill shows.
      await t.pumpWidget(
        stage(
          glass(const DefaultGlassTextTone(tone: .secondary, child: Text('A'))),
          color: const Color(0xFF000000),
        ),
      );
      await t.pump(const Duration(milliseconds: 2900));
      expect(binding.sendFramesToEngine, isFalse);
      await t.pump(
        const Duration(milliseconds: 1100),
      ); // tried again after 1 and 2 s
      expect(
        binding.sendFramesToEngine,
        isTrue,
        reason: 'three seconds at most',
      );
      binding.scheduleFrame(); // which that does by itself outside a test
      FlutterError.onError = before;
      expect(told, hasLength(1));
      expect(told.single.library, 'liquid_glass_design_ui');
      expect(GlassPrograms.ready, isFalse);

      final plain = await see(t);
      expect(plain.at(middle), greaterThan(200), reason: 'a fill until then');
      expect(plain.at(const Offset(40, 240)), 0);
      expect(PageLayer.captures, 0, reason: 'and none of the page is captured');

      GlassPrograms.folder = 'shaders';
      await t.pump(const Duration(seconds: 8));
      expect(GlassPrograms.ready, isTrue);
      final there = await see(t);
      expect(PageLayer.captures, greaterThan(0));
      expect(there.at(middle), lessThan(plain.at(middle) - 40));
    },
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
                    items: [GlassMenuItem(label: 'Copy', onSelected: () {})],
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
