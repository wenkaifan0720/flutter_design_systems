// A destructive key stands apart from the key beside it and from the main
// key, by day and by night, in every palette: its cap is graphite warmed by
// the danger light, and its lamp is red.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'palettes.dart';

Future<StudioDecoration> _cap(
  WidgetTester tester,
  StudioThemeData theme,
  StudioButton key,
) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: StudioTheme(
        data: theme,
        child: Center(child: key),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester
      .widget<AnimatedStudioSurface>(
        find
            .descendant(
              of: find.byType(StudioButton),
              matching: find.byType(AnimatedStudioSurface),
            )
            .first,
      )
      .decoration;
}

void main() {
  for (final palette in studioPalettes) {
    for (final brightness in Brightness.values) {
      final at =
          '${palette.label} by ${brightness == Brightness.dark ? 'night' : 'day'}';
      testWidgets('Delete stands apart from Keep and from Save: $at', (
        tester,
      ) async {
        final theme = paletteTheme(palette.id, brightness);
        final keep = await _cap(
          tester,
          theme,
          StudioButton(const Text('Keep'), onPressed: () {}),
        );
        final save = await _cap(
          tester,
          theme,
          StudioButton.lit(const Text('Save'), onPressed: () {}),
        );
        final delete = await _cap(
          tester,
          theme,
          StudioButton.lit(
            const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        );
        final plainDelete = await _cap(
          tester,
          theme,
          StudioButton(
            const Text('Delete'),
            isDestructiveAction: true,
            onPressed: () {},
          ),
        );
        expect(
          DesignToneCheck.distance(delete.fill, keep.fill),
          greaterThanOrEqualTo(24),
          reason: 'Delete ${delete.fill} beside Keep ${keep.fill}',
        );
        expect(
          DesignToneCheck.distance(delete.fill, save.fill),
          greaterThanOrEqualTo(24),
          reason: 'Delete ${delete.fill} beside Save ${save.fill}',
        );
        expect(plainDelete.foreground, isNot(keep.foreground));
      });
    }
  }
}
