import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'support.dart';

void main() {
  // The words stand by their letters, not by their box.
  setUpAll(() => loadFontManifest(package: 'streamline_ui'));

  testWidgets('a field that grows from one line has all on that line', (
    tester,
  ) async {
    final words = TextEditingController();
    addTearDown(words.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: StreamlineTextField(
            controller: words,
            minLines: 1,
            maxLines: 5,
            hintText: 'Write a message',
            leading: const StreamlineIcon(StreamlineIcons.search),
            trailing: StreamlineFieldButton(
              icon: const StreamlineIcon(StreamlineIcons.send),
              semanticLabel: 'Send',
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    Rect of(Finder part) => tester.getRect(part);
    final field = of(find.byType(StreamlineTextField));
    expect(field.height, 50);
    for (final part in [
      find.text('Write a message'),
      find.byType(StreamlineFieldButton),
      find.byType(StreamlineIcon).first,
    ]) {
      expect(of(part).center.dy, moreOrLessEquals(field.center.dy, epsilon: 1));
    }
    // Longer, it grows, and its key keeps to the last line.
    words.text = List.filled(
      4,
      'The guide goes to the printer today.',
    ).join(' ');
    await tester.pumpAndSettle();
    final grown = of(find.byType(StreamlineTextField));
    expect(grown.height, greaterThan(90));
    expect(
      grown.bottom - of(find.byType(StreamlineFieldButton)).bottom,
      moreOrLessEquals(field.bottom - field.center.dy - 20, epsilon: 1),
    );
    expect(tester.takeException(), isNull);
  });
}
