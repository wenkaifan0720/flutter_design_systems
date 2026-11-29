// Under a top bar a page starts a small step below it, the bar holding
// the room under its title itself: on a phone the first group's header
// stands about 50 px under the title, where about 70 px of ground had stood
// between them. With no bar it starts a large step below the status bar.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp;

const _body = Key('body');

Future<void> _pump(WidgetTester tester, {required bool bar}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  tester.view.padding = const FakeViewPadding(top: 47);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, app) =>
          ClayTheme(data: ClayThemeData.clay(Brightness.light), child: app!),
      home: ClayScreen(
        topBar: bar ? const ClayTopBar(title: 'Books') : null,
        body: const ClayGroup(
          key: _body,
          header: '12 books',
          children: [ClayListTile(title: 'Middlemarch')],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(clayLoadFonts);

  testWidgets('under a bar the page starts a small step below it', (
    tester,
  ) async {
    await _pump(tester, bar: true);
    final bar = tester.getRect(find.byType(ClayTopBar));
    final body = tester.getRect(find.byKey(_body));
    expect(body.top - bar.bottom, moreOrLessEquals(ClaySpacing.small));
    final title = tester.getRect(find.text('Books'));
    final header = tester.getRect(find.text('12 books'));
    final ground = header.top - title.bottom;
    expect(ground, lessThan(56), reason: '${ground.round()} px of ground');
  });

  testWidgets('with no bar the page starts a large step below the status bar', (
    tester,
  ) async {
    await _pump(tester, bar: false);
    final body = tester.getRect(find.byKey(_body));
    expect(body.top, moreOrLessEquals(47 + ClaySpacing.large));
  });
}
