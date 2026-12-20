// The comment field's Send key: off, and drawn off, until there are words
// to send. The field's decorator gives its suffix keys one colour whatever
// their state, so the key has to name its own off colour.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_material/stint_material.dart';

void main() {
  const w = StintWords();
  testWidgets('Send is drawn off until there are words to send', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      StintMaterial(
        launch: StintLaunch.fromUri(
          Uri.parse('https://stint.example/?page=detail'),
        ),
        repository: StintRepository(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(Tab, w.comments).first);
    await tester.pumpAndSettle();

    final send = find.byTooltip(w.send);
    Color ink() => IconTheme.of(
      tester.element(find.descendant(of: send, matching: find.byType(Icon))),
    ).color!;
    final scheme = Theme.of(tester.element(send)).colorScheme;

    expect(
      tester
          .widget<IconButton>(
            find.ancestor(of: send, matching: find.byType(IconButton)).first,
          )
          .onPressed,
      isNull,
    );
    expect(ink(), scheme.onSurface.withValues(alpha: 0.38));

    await tester.enterText(
      find.widgetWithText(TextField, w.writeComment),
      'On my way',
    );
    await tester.pumpAndSettle();
    expect(ink(), isNot(scheme.onSurface.withValues(alpha: 0.38)));
    expect(ink().a, 1);
  });
}
