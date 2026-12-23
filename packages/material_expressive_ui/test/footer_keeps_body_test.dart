// A screen keeps its body as a footer comes or goes (a page's tabs, one of
// them with a Save at the page's foot): the body stays scrolled where it was,
// a field keeps its words and the keyboard, and nothing in it starts anew.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';

void main() {
  for (final size in const [Size(390, 844), Size(1440, 900)]) {
    testWidgets('${size.width.toInt()} wide: the body keeps its scroll, its '
        'focus and its state as a footer comes and goes', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final footer = ValueNotifier(false);
      addTearDown(footer.dispose);
      final node = FocusNode();
      addTearDown(node.dispose);
      const field = ValueKey('field');
      await tester.pumpWidget(
        ExpressiveApp(
          home: ValueListenableBuilder(
            valueListenable: footer,
            builder: (_, shown, _) => ExpressiveScaffold(
              topBar: const ExpressiveAppBar(title: Text('Task')),
              footer: shown
                  ? const SizedBox(height: 48, child: Text('Save'))
                  : null,
              body: Column(
                children: [
                  for (var i = 0; i < 6; i++)
                    SizedBox(height: 60, child: Text('Row $i')),
                  ExpressiveTextField(key: field, focusNode: node),
                  for (var i = 6; i < 30; i++)
                    SizedBox(height: 60, child: Text('Row $i')),
                ],
              ),
            ),
          ),
        ),
      );
      ScrollPosition position() =>
          Scrollable.of(tester.element(find.text('Row 3'))).position;
      await tester.enterText(find.byKey(field), 'Proof the map');
      position().jumpTo(200);
      await tester.pumpAndSettle();
      final state = tester.state(find.byKey(field));
      for (final shown in [true, false]) {
        footer.value = shown;
        await tester.pumpAndSettle();
        expect(find.text('Save'), shown ? findsOneWidget : findsNothing);
        expect(tester.state(find.byKey(field)), same(state));
        expect(position().pixels, 200);
        expect(node.hasFocus, isTrue);
        expect(find.text('Proof the map'), findsOneWidget);
      }
    });
  }
}
