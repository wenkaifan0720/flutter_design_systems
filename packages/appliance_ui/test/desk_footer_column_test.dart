// On a desk a page's act stands at the end of the page's column, under the
// body's end, not at the window's far corner: the bar, the body and the
// footer keep one measure. Right to left the act stands at the column's
// other end. On a phone the footer keeps the screen's gutters.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _save = ValueKey('save');
const _last = ValueKey('last');

Future<void> _at(
  WidgetTester tester, {
  double width = 1440,
  double maxWidth = 640,
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => Directionality(
        textDirection: direction,
        child: ApplianceHost(child: child!),
      ),
      home: ApplianceScreen(
        maxWidth: maxWidth,
        topBar: const ApplianceAppBar(title: Text('New book')),
        body: const ApplianceForm(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ApplianceTextFormField(labelText: 'Title'),
              ApplianceTextFormField(key: _last, labelText: 'Author'),
            ],
          ),
        ),
        footer: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ApplianceButton.filled(
            key: _save,
            onPressed: () {},
            child: const Text('Save'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("a form's Save ends where its fields end", (tester) async {
    await _at(tester);
    final last = tester.getRect(find.byKey(_last));
    final save = tester.getRect(find.byKey(_save));
    expect(save.right, closeTo(last.right, 0.5));
    expect(save.right, lessThan(1440 - 300));
  });

  testWidgets('right to left, from the other side', (tester) async {
    await _at(tester, direction: TextDirection.rtl);
    final last = tester.getRect(find.byKey(_last));
    final save = tester.getRect(find.byKey(_save));
    expect(save.left, closeTo(last.left, 0.5));
  });

  testWidgets("another page's act ends on its 1200 column", (tester) async {
    await _at(tester, maxWidth: 1200);
    final last = tester.getRect(find.byKey(_last));
    final save = tester.getRect(find.byKey(_save));
    expect(save.right, closeTo(last.right, 0.5));
  });

  testWidgets("on a phone Save keeps the screen's end gutter", (tester) async {
    await _at(tester, width: 390);
    final last = tester.getRect(find.byKey(_last));
    final save = tester.getRect(find.byKey(_save));
    expect(save.right, closeTo(last.right, 0.5));
  });
}
