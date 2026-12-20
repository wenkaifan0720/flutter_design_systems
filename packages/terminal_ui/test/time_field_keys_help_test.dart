// A time field's help names the arrow keys that step it only where keys
// are shown: under touch there are none to press.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'faces.dart';
import 'support/plain_page.dart';

Widget _field(RawInput input) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: termPages,
  debugShowCheckedModeBanner: false,
  home: TermTheme(
    data: TermThemeData.light(),
    child: Builder(
      builder: (context) => RawTapTargetScope(
        targets: RawTapTargets.of(context).copyWith(input: input),
        child: Center(
          child: SizedBox(
            width: 320,
            child: TermTimeField(
              labelText: 'reminder',
              value: const TermTime(hour: 9, minute: 30),
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadFaces);

  testWidgets('with a pointer the help names the arrow keys', (tester) async {
    await tester.pumpWidget(_field(RawInput.pointer));
    expect(find.textContaining('↑↓', findRichText: true), findsOneWidget);
    expect(find.textContaining('00:00', findRichText: true), findsOneWidget);
  });

  testWidgets('under touch the help gives the times only', (tester) async {
    await tester.pumpWidget(_field(RawInput.touch));
    expect(find.textContaining('↑↓', findRichText: true), findsNothing);
    expect(find.textContaining('00:00', findRichText: true), findsOneWidget);
  });
}
