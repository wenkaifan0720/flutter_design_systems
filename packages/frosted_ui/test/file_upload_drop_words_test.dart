// FrostedFileUpload invites a drop only where the app takes one: with
// acceptsDrops false (a phone) the well offers Choose a file alone, and
// its hint says what the files are for.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

Future<String> _pump(WidgetTester tester, {required bool acceptsDrops}) async {
  await tester.pumpWidget(
    FrostedApp(
      home: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 360,
          child: FrostedFileUpload(
            labelText: 'Attachments',
            hintText: 'Photos or PDFs',
            acceptsDrops: acceptsDrops,
            onPressed: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return FrostedLocalizations.of(tester.element(find.byType(FrostedFileUpload)))
      .dropFile;
}

void main() {
  testWidgets('a well that takes drops invites one', (tester) async {
    final drop = await _pump(tester, acceptsDrops: true);
    expect(find.text(drop), findsOneWidget);
    expect(find.text('Photos or PDFs'), findsOneWidget);
  });

  testWidgets('a well that takes none offers Choose a file alone', (
    tester,
  ) async {
    final drop = await _pump(tester, acceptsDrops: false);
    expect(find.text(drop), findsNothing);
    expect(
      find.text(
        FrostedLocalizations.of(tester.element(find.byType(FrostedFileUpload)))
            .chooseFile,
      ),
      findsOneWidget,
    );
    expect(find.text('Photos or PDFs'), findsOneWidget);
  });
}
