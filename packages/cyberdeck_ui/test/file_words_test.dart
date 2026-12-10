// A file zone's own words (its label, title or hint) are read as their own,
// beside its button, with an error or without: the button says the error and
// that the files are wrong.
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_parts.dart';

void main() {
  for (final error in [null, 'Pick a smaller file']) {
    testWidgets(
      'a file zone reads its words beside its button (${error == null ? 'no error' : 'in error'})',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          CyberdeckApp(
            home: Center(
              child: SizedBox(
                width: 360,
                child: CyberdeckFileUpload(
                  title: const Text('Attachment'),
                  buttonLabel: const Text('Choose file'),
                  files: const [],
                  errorText: error,
                  onPick: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Read on a node of its own, not with the button's.
        expect(
          tester
              .getSemantics(
                find.bySemanticsLabel(
                  RegExp(r'^Attachment$', caseSensitive: false),
                ),
              )
              .getSemanticsData()
              .label,
          matches(RegExp(r'^Attachment$', caseSensitive: false)),
        );
        final button = tester
            .getSemantics(find.bySemanticsLabel('Choose file'))
            .getSemanticsData();
        expect(button.label, 'Choose file');
        expect(button.flagsCollection.isButton, isTrue);
        if (error == null) {
          expect(button.hint, isEmpty);
          expect(button.validationResult, SemanticsValidationResult.none);
        } else {
          expect(button.hint, contains(error));
          expect(button.validationResult, SemanticsValidationResult.invalid);
        }
        handle.dispose();
      },
    );
  }
}
