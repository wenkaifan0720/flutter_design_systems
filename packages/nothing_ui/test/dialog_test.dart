import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

import 'support.dart';

NothingFace _faceOf(WidgetTester tester, Finder part) => tester
    .widget<NothingSurface>(
      find.descendant(of: part, matching: find.byType(NothingSurface)).first,
    )
    .face;

void main() {
  Widget field() {
    final words = TextEditingController(text: 'Field guide');
    addTearDown(words.dispose);
    return NothingTextField(labelText: 'Name', controller: words);
  }

  testWidgets('a dialog has its title at the start and its buttons at the '
      'end', (tester) async {
    await show(
      tester,
      NothingDialog(
        title: const Text('New project'),
        content: field(),
        actions: [
          NothingButton(onPressed: () {}, child: const Text('Cancel')),
          NothingButton.primary(onPressed: () {}, child: const Text('OK')),
        ],
      ),
    );
    final dialog = tester.getRect(find.byType(NothingDialog));
    expect(tester.getRect(find.text('New project')).left - dialog.left, 25);
    expect(
      dialog.right - tester.getRect(find.byType(NothingButton).last).right,
      25,
    );
    final cancel = _faceOf(tester, find.byType(NothingButton).first);
    expect(cancel.line, NothingColors.dark.rim);
  });

  testWidgets('words over wide buttons stand in the middle', (tester) async {
    await show(
      tester,
      NothingDialog(
        title: const Text('Sign out?'),
        actions: [
          NothingButton.primary(
            expand: true,
            onPressed: () {},
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    expect(
      tester.getRect(find.text('Sign out?')).center.dx,
      moreOrLessEquals(
        tester.getRect(find.byType(NothingDialog)).center.dx,
        epsilon: 1,
      ),
    );
  });

  testWidgets('a field is a line in a dialog and a box in a form', (
    tester,
  ) async {
    await show(
      tester,
      NothingDialog(title: const Text('New project'), content: field()),
    );
    final line = _faceOf(tester, find.byType(NothingTextField));
    expect((line.fill.a, line.line), (0, null));
    expect(line.underline, NothingColors.dark.rim);
    await tester.tap(find.byType(NothingTextField));
    await tester.pumpAndSettle();
    expect(
      _faceOf(tester, find.byType(NothingTextField)).underline,
      NothingColors.dark.main,
    );

    await show(tester, field());
    final box = _faceOf(tester, find.byType(NothingTextField));
    expect((box.underline, box.line), (null, NothingColors.dark.rim));
  });

  testWidgets('a field with a ground of its own keeps it in a dialog', (
    tester,
  ) async {
    const own = Color(0xFF102030);
    await show(
      tester,
      const NothingDialog(
        title: Text('New project'),
        content: NothingTextField(
          style: NothingStyle(backgroundColor: WidgetStatePropertyAll(own)),
        ),
      ),
    );
    final face = _faceOf(tester, find.byType(NothingTextField));
    expect((face.fill, face.underline), (own, null));
  });

  testWidgets('an empty page speaks in large grey letters', (tester) async {
    await show(tester, const NothingStatusView(title: Text('No projects')));
    final style = DefaultTextStyle.of(tester.element(find.text('No projects')))
        .style;
    expect(style.fontSize, 26);
    expect(style.color, NothingColors.dark.inkMuted);
    expect(
      style.fontFamily,
      NothingThemeData.dark().textTheme.headline.fontFamily,
    );
  });
}
