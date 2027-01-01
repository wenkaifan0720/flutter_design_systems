import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_fluent2_design/stint_fluent2_design.dart';

import '../../stint_core/test/support/screen.dart';
import 'fonts.dart';

// High contrast draws a line round every face, as Fluent does; elsewhere a
// face's colour says where it ends, and no line is seen.
void main() {
  final studio = StudioTester(
    (launch, repository) =>
        StintFluent2Design(launch: launch, repository: repository),
    loadFonts: loadFonts,
  );
  for (final (preset, line) in [('high_contrast', isTrue), ('', isFalse)]) {
    testWidgets('a face has a line: "$preset"', (tester) async {
      await studio.open(tester, 'page=today&preset=$preset', width: 1440);
      final faces = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(
            of: find.byWidgetPredicate(
              (w) => w.runtimeType.toString() == '_Face',
            ),
            matching: find.byType(DecoratedBox),
          ),
        ))
          box.decoration as BoxDecoration,
      ];
      expect(faces, isNotEmpty);
      for (final face in faces) {
        final side = face.border?.top;
        expect(side != null && side.color.a > 0, line);
      }
    });
  }
}
