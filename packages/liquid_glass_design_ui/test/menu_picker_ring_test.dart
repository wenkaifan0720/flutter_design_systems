import 'package:flutter/rendering.dart' show RenderCustomPaint;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  testWidgets(
    'the keyboard ring of a menu picker on the page lies round its words, clear of the first letter and the chevrons',
    (t) async {
      await t.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF0088FF),
          debugShowCheckedModeBanner: false,
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => Directionality(
            textDirection: TextDirection.ltr,
            child: GlassScope(child: child!),
          ),
          home: Center(
            child: GlassMenuPicker<String>(
              value: 'System',
              options: const ['System', 'Light', 'Dark'],
              onChanged: (_) {},
              semanticLabel: 'Theme',
            ),
          ),
        ),
      );
      await t.sendKeyEvent(LogicalKeyboardKey.tab);
      await t.pumpAndSettle();
      final rings = find
          .ancestor(of: find.text('System'), matching: find.byType(CustomPaint))
          .evaluate()
          .map((e) => e.renderObject! as RenderCustomPaint)
          .where((r) => r.foregroundPainter != null)
          .toList();
      expect(rings, hasLength(1));
      final ring = rings.single,
          words = t.getRect(find.text('System')),
          box = MatrixUtils.transformRect(
            ring.getTransformTo(null),
            Offset.zero & ring.size,
          );
      // The words start at the button's start: the ring's path runs 8 past it on each side, so its 4 points of colour end before them.
      expect(words.left - box.left, lessThan(1));
      final middle = box.height / 2;
      expect(
        ring,
        paints
          // The chevrons, then the ring.
          ..path()
          ..path()
          ..path(
            includes: [Offset(-6, middle), Offset(box.width + 6, middle)],
            excludes: [Offset(-10, middle), Offset(box.width + 10, middle)],
          ),
      );
    },
  );
}
