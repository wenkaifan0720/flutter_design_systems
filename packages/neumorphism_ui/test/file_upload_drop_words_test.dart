// NeumorphicFileUpload invites a drop only where the app takes one: with
// acceptsDrops false (a phone) its default 'Drop files here' title is left
// out, the hint and the button keep their places, and a title the app gives
// still shows.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

import 'support.dart';

Future<String> _pump(
  WidgetTester tester, {
  required bool acceptsDrops,
  Widget? title,
}) async {
  await tester.pumpWidget(
    neumorphicApp(
      Padding(
        padding: const EdgeInsets.all(20),
        child: NeumorphicFileUpload(
          title: title,
          hint: const Text('Photos or PDFs'),
          acceptsDrops: acceptsDrops,
          onPressed: () {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return NeumorphicLocalizations.of(
    tester.element(find.byType(NeumorphicFileUpload)),
  ).dropFiles;
}

void main() {
  setUpAll(loadNeumorphicFonts);

  testWidgets('a well that takes drops says so', (tester) async {
    final drop = await _pump(tester, acceptsDrops: true);
    expect(find.text(drop), findsOneWidget);
    expect(find.text('Photos or PDFs'), findsOneWidget);
  });

  testWidgets('a well that takes none leaves the invitation out', (
    tester,
  ) async {
    final drop = await _pump(tester, acceptsDrops: false);
    expect(find.text(drop), findsNothing);
    expect(find.text('Photos or PDFs'), findsOneWidget);
    expect(find.byType(NeumorphicButton), findsOneWidget);
  });

  testWidgets('a title the app gives shows either way', (tester) async {
    await _pump(
      tester,
      acceptsDrops: false,
      title: const Text('Add a receipt'),
    );
    expect(find.text('Add a receipt'), findsOneWidget);
  });
}
