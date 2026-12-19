// A chip's words keep the room a key's do from its frame, and its check
// stands clear of them.
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

void main() {
  testWidgets('room either side of the words, and after the check', (
    tester,
  ) async {
    await tester.pumpWidget(
      PixelApp(
        home: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelChip(
                label: const Text('Planning'),
                selected: true,
                onSelected: (_) {},
              ),
              PixelChip(label: const Text('Review'), onSelected: (_) {}),
            ],
          ),
        ),
      ),
    );
    // The chip's own grid: its words are set in device pixels inside it.
    final art = PixelGrid.of(tester.element(find.byType(PixelChip).first))
        .art(1);
    for (final words in ['Planning', 'Review']) {
      final chip = tester.getRect(
        find.ancestor(of: find.text(words), matching: find.byType(PixelChip)),
      );
      final text = tester.getRect(find.text(words));
      expect(chip.right - text.right, greaterThanOrEqualTo(6 * art - .5));
      if (words == 'Review') {
        expect(text.left - chip.left, greaterThanOrEqualTo(6 * art - .5));
      }
    }
    // The check: 7 art pixels, then 3 clear before the words.
    final planning = tester.getRect(
      find.ancestor(
        of: find.text('Planning'),
        matching: find.byType(PixelChip),
      ),
    );
    final words = tester.getRect(find.text('Planning'));
    expect(
      words.left - planning.left,
      greaterThanOrEqualTo((6 + 7 + 3) * art - .5),
    );
  });
}
