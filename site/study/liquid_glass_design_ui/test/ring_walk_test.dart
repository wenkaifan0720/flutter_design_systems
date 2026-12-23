import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_liquid_glass_design/stint_liquid_glass_design.dart';

import '../../../../packages/liquid_glass_design_ui/example/test/support/rings.dart';
import '../../../../packages/liquid_glass_design_ui/test/roboto.dart';

// On a desktop the keyboard's ring is seen all the way round on every page, whatever clips a part or lies beside it.
void main() {
  const window = Size(1440, 900);
  for (final query in ['today', 'tasks', 'tasks&layout=table', 'detail', 'comments', 'projects', 'project', 'team', 'time', 'report', 'settings']) {
    for (final (theme, scale) in [
      ('light', 1),
      if (query == 'today') ...[('dark', 1), ('light', 2)],
    ]) {
      testWidgets('every ring is whole: $query, $theme, text x$scale', (t) async {
        t.view
          ..physicalSize = window * 2
          ..devicePixelRatio = 2;
        addTearDown(t.view.reset);
        await t.runAsync(loadGlass);
        await t.runAsync(() => loadRoboto('Roboto'));
        final launch = StintLaunch.fromUri(Uri.parse('https://stint.example/?page=$query&theme=$theme&scale=$scale'));
        final settings = StintSettings(launch);
        addTearDown(settings.dispose);
        await t.pumpWidget(
          StintLiquidGlassDesign(
            launch: launch.sharing(settings),
            repository: StintRepository(clock: () => studyMorning),
          ),
        );
        await t.pumpAndSettle();
        final (:rings, :faults) = await walkRings(
          t,
          window: window,
          accent: theme == 'dark' ? const Color(0xFF0091FF) : const Color(0xFF0088FF),
          name: _part,
          // The sidebar's place turns the accent, and so does the part of a time that is typed in, as a Mac's do.
          own: const ['GlassSidebar<Place>', 'GlassPopover in GlassDatePicker'],
        );
        expect(rings, greaterThan(2));
        expect(faults, isEmpty);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }
}

String _part(Element stop) {
  final round = <String>[];
  stop.visitAncestorElements((a) {
    final name = '${a.widget.runtimeType}';
    if (name.startsWith('Glass') && !['GlassScope', 'GlassWords', 'GlassSizes', 'GlassMotionScope'].contains(name)) round.add(name);
    return round.length < 3;
  });
  return round.join(' in ');
}
