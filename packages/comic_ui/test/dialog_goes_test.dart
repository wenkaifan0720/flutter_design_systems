// A dialog and a sheet in the middle go when their movement has arrived. They don't stand there for a while first.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Comic writes a title in capitals.
final _words = find.textContaining(RegExp('details', caseSensitive: false));

void main() {
  for (final (name, open, most) in <(String, void Function(BuildContext), int)>[
    (
      'a dialog',
      (context) => showComicDialog<void>(
        context,
        builder: (context) => const ComicDialog(title: Text('Details')),
      ),
      112,
    ),
    (
      'a sheet',
      (context) => showComicBottomSheet<void>(
        context,
        builder: (context) => const ComicBottomSheet(child: Text('Details')),
      ),
      160,
    ),
  ]) {
    testWidgets('$name is gone within $most ms', (tester) async {
      await tester.pumpWidget(
        ComicApp(
          home: Center(
            child: Builder(
              builder: (context) => ComicButton(
                onPressed: () => open(context),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(ComicButton));
      await tester.pumpAndSettle();
      expect(_words, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      var time = 0;
      while (_words.evaluate().isNotEmpty && time < 1000) {
        await tester.pump(const Duration(milliseconds: 16));
        time += 16;
      }
      expect(time, greaterThan(48), reason: 'It moves first.');
      expect(time, lessThanOrEqualTo(most));
    });
  }
}
