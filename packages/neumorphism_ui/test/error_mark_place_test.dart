// Sibling fields read a failure alike (state audit round 2, F14): every field
// in error, whatever stands at its end (nothing, an eye, a chevron, a
// calendar), shows one error mark, leading the message under it and never in
// the field itself. Right to left the mark leads from the right.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:neumorphism_ui/src/neumorphism/helpers/error_mark.dart';

import 'support.dart';
import 'support/plain_page.dart';

const _message = 'Enter a valid value.';

void main() {
  setUpAll(loadNeumorphicFonts);
  final fields = <String, Widget>{
    'a text field': const NeumorphicTextField(
      labelText: 'Title',
      errorText: _message,
    ),
    'a text area': const NeumorphicTextField(
      labelText: 'Notes',
      maxLines: 4,
      errorText: _message,
    ),
    'a password field': const NeumorphicPasswordField(
      labelText: 'Password',
      errorText: _message,
    ),
    'a select': NeumorphicSelect<String>(
      labelText: 'Size',
      options: const [NeumorphicMenuItem('s', label: Text('Small'))],
      errorText: _message,
      onChanged: (_) {},
    ),
    'a date field': NeumorphicDateField(
      labelText: 'Started',
      value: null,
      errorText: _message,
      onChanged: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final direction in TextDirection.values) {
      testWidgets('$name leads its message with the one mark '
          '(${direction.name})', (tester) async {
        tester.view
          ..physicalSize = const Size(600, 500)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: neumorphicPages,
            home: NeumorphicTheme(
              data: NeumorphicThemeData.light(),
              child: Directionality(
                textDirection: direction,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(width: 360, child: field),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final mark = find.byType(NeumorphicErrorMark);
        expect(mark, findsOneWidget);
        expect(
          find.descendant(of: find.byType(NeumorphicFieldBox), matching: mark),
          findsNothing,
          reason: 'the mark stands in the field',
        );
        final words = tester.getRect(find.text(_message));
        final at = tester.getRect(mark);
        expect((at.center.dy - words.center.dy).abs(), lessThan(8));
        if (direction == TextDirection.ltr) {
          expect(at.right, lessThanOrEqualTo(words.left));
        } else {
          expect(at.left, greaterThanOrEqualTo(words.right));
        }
      });
    }
  }
}
