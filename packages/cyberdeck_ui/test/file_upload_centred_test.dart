// An upload well's heading and help line stand centred over its key: a
// help line that wraps keeps each line to the middle.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the help line is centred as the heading is', (tester) async {
    await tester.pumpWidget(
      CyberdeckApp(
        home: Center(
          child: SizedBox(
            width: 340,
            child: CyberdeckFileUpload(
              title: const Text('Add files'),
              subtitle: const Text(
                'Proofs, photos from the site: whatever the task needs.',
              ),
              buttonLabel: const Text('Add files'),
              onPick: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    RenderParagraph para(Finder text) => tester.renderObject<RenderParagraph>(
      find.descendant(of: text, matching: find.byType(RichText)),
    );
    final help = para(
      find.text('Proofs, photos from the site: whatever the task needs.'),
    );
    expect(help.textAlign, TextAlign.center);
    final heading = para(find.text('ADD FILES').first);
    expect(heading.textAlign, TextAlign.center);
  });
}
