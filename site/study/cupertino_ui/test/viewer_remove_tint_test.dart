// The file viewer's Remove file in Cupertino: iOS's bordered destructive
// button, red words on a red tint, in light and dark.
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_cupertino/stint_cupertino.dart';

void main() {
  const w = StintWords();
  for (final theme in ['day', 'night']) {
    testWidgets('Remove file is red on a red tint ($theme)', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 2400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        StintCupertino(
          launch: StintLaunch.fromUri(
            Uri.parse('https://stint.example/?page=detail&theme=$theme'),
          ),
          repository: StintRepository(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('studio-map-v3.png'));
      await tester.pumpAndSettle();
      final button = find.ancestor(
        of: find.text(w.removeFile),
        matching: find.byType(CupertinoButton),
      );
      final context = tester.element(button);
      final red = CupertinoColors.systemRed.resolveFrom(context);
      expect(
        CupertinoTheme.brightnessOf(context),
        theme == 'day' ? Brightness.light : Brightness.dark,
      );
      final words = tester.renderObject<RenderParagraph>(
        find.text(w.removeFile),
      );
      expect(words.text.style?.color, red);
      final fills = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: button, matching: find.byType(DecoratedBox)),
          )
          .map(
            (b) => switch (b.decoration) {
              final BoxDecoration d => d.color,
              final ShapeDecoration d => d.color,
              _ => null,
            },
          )
          .nonNulls
          .toList();
      expect(fills, isNotEmpty);
      // The tint is the red's own, not the accent's blue.
      expect(fills.first.withAlpha(255), red.withAlpha(255));
    });
  }
}
