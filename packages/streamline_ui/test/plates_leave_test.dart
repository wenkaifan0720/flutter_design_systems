// A menu, a list, a popover and the command palette fade as they leave: they don't stand there whole and then vanish.
import 'package:flutter/rendering.dart' show RenderOpacity;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  for (final (name, part) in [
    (
      'a select',
      StreamlineSelect<String>(
        items: const [
          StreamlineSelectItem(value: 'a', label: 'First'),
          StreamlineSelectItem(value: 'b', label: 'Second'),
        ],
        value: 'b',
        onChanged: (_) {},
      ),
    ),
    (
      'a menu',
      StreamlineMenu(
        entries: [StreamlineMenuEntry(label: 'First', onPressed: () {})],
        builder: (context, anchor) => StreamlineButton(
          onPressed: anchor.toggle,
          child: const Text('Sort'),
        ),
      ),
    ),
    (
      'a popover',
      StreamlinePopover(
        content: (context, close) => const Text('First'),
        builder: (context, anchor) => StreamlineButton(
          onPressed: anchor.toggle,
          child: const Text('Sort'),
        ),
      ),
    ),
    (
      'the command palette',
      Builder(
        builder: (context) => StreamlineButton(
          onPressed: () => showStreamlineCommandPalette(
            context,
            commands: const [StreamlineCommand(label: 'First')],
          ),
          child: const Text('Sort'),
        ),
      ),
    ),
    (
      'a toast',
      Builder(
        builder: (context) => StreamlineButton(
          onPressed: () => showStreamlineToast(context, const Text('First')),
          child: const Text('Sort'),
        ),
      ),
    ),
  ]) {
    testWidgets('$name fades as it leaves', (tester) async {
      await tester.pumpWidget(StreamlineApp(home: Center(child: part)));
      await tester.pump();
      await tester.tap(
        name == 'a select'
            ? find.text('Second')
            : find.byType(StreamlineButton),
      );
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      final first = find.text('First');
      expect(first, findsOneWidget);
      // How much of it is seen, through all that fades it.
      double seen() {
        var seen = 1.0;
        for (
          var box = first.evaluate().single.renderObject;
          box != null;
          box = box.parent
        ) {
          if (box is RenderOpacity) seen *= box.opacity;
        }
        return seen;
      }

      expect(seen(), 1);
      if (name == 'a toast') {
        await tester.tap(find.bySemanticsLabel('Close'));
      } else {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      await tester.pump();
      var last = 1.0;
      for (var i = 0; i < 60 && first.evaluate().isNotEmpty; i++) {
        expect(seen(), lessThanOrEqualTo(last));
        last = seen();
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(first, findsNothing);
      expect(last, lessThan(.15));
    });
  }
}
