import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'scene.dart';

void main() {
  testWidgets('who', (t) async {
    await ready(t, size: const Size(402, 874));
    await t.pumpWidget(GlassApp(home: Center(child: GlassButton(key: const ValueKey('One'), size: GlassButtonSize.small, onPressed: () {}, child: const Text('One')))));
    await t.pump(const Duration(milliseconds: 600));
    final box = t.getRect(find.byKey(const ValueKey('One')));
    final r = HitTestResult();
    t.binding.hitTestInView(r, Offset(box.center.dx, box.top - 10), t.view.viewId);
    debugPrint('BOX ${box}');
    for (final HitTestEntry(:target) in r.path) {
      if (target is! RenderObject) { debugPrint('- ${target.runtimeType}'); continue; }
      final takes = switch (target) {
        RenderPointerListener(onPointerDown: _?) => 'LISTENS',
        RenderSemanticsGestureHandler(:final onTap, :final onLongPress) => 'SEM tap=${onTap != null} long=${onLongPress != null}',
        RenderSemanticsAnnotations(:final properties) => 'ANN tap=${properties.onTap != null}',
        _ => '',
      };
      final up = <String>[]; RenderObject? p = target.parent; for (var i = 0; i < 4 && p != null; i++) { up.add('${p.runtimeType}'); p = p.parent; }
      debugPrint('- ${target.runtimeType} $takes < ${up.join(' < ')} :: ${takes == '' ? '' : '${target.debugCreator}'.split(' ← ').take(7).join(' ← ')}');
    }
  });
}
