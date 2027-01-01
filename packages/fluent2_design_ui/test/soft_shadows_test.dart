// No part draws a soft shadow that the engine blurs in a browser. The first of a visit
// held the page for about a second while its programs were compiled, and as the pages
// have none it was the first menu that did.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

const _check = DesignBlurCheck(label: 'Fluent 2', mostOnWeb: 0);

/// What floats over a page, each opened by its first button or field.
final _parts = <String, Widget Function(BuildContext context)>{
  'menu': (context) => Fluent2Button(
    onPressed: () => showFluent2Menu<String>(
      context,
      items: const [Fluent2MenuItem('rename', 'Rename')],
    ),
    child: const Text('More'),
  ),
  'select': (context) => Fluent2Select<String>(
    semanticLabel: 'Channel',
    value: 'general',
    options: const [
      Fluent2Option('general', 'General'),
      Fluent2Option('design', 'Design'),
    ],
    onChanged: (_) {},
  ),
  'combobox': (context) => Fluent2Combobox<String>(
    semanticLabel: 'Channel',
    value: null,
    options: const [
      Fluent2Option('general', 'General'),
      Fluent2Option('design', 'Design'),
    ],
    onChanged: (_) {},
  ),
  'popover': (context) => Fluent2Popover(
    semanticLabel: 'Sharing',
    trigger: (context, toggle) =>
        Fluent2Button(onPressed: toggle, child: const Text('Share')),
    content: const Text('Shared with 4 people'),
  ),
  'dialog': (context) => Fluent2Button(
    onPressed: () => showFluent2Dialog<bool>(
      context,
      builder: (context) => const Fluent2Dialog(
        title: Text('Delete it?'),
        message: Text('It moves to the bin.'),
        actions: [],
      ),
    ),
    child: const Text('Delete'),
  ),
  'sheet': (context) => Fluent2Button(
    onPressed: () => showFluent2ActionSheet<String>(
      context,
      actions: const [Fluent2ActionSheetAction('delete', 'Delete')],
    ),
    child: const Text('Send'),
  ),
  'toast': (context) => Fluent2Button(
    onPressed: () => showFluent2Toast(
      context,
      'Moved',
      actionLabel: 'Undo',
      onAction: () {},
    ),
    child: const Text('Move'),
  ),
};

void main() {
  for (final device in Fluent2Device.values) {
    for (final brightness in Brightness.values) {
      Future<void> pump(WidgetTester tester, Widget child) async {
        tester.view
          ..physicalSize = const Size(1206, 2532)
          ..devicePixelRatio = 3;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Fluent2App(
            device: device,
            brightness: brightness,
            home: Center(child: child),
          ),
        );
        await tester.pumpAndSettle();
        expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
      }

      for (final MapEntry(key: name, value: part) in _parts.entries) {
        testWidgets('$name, ${device.name}, ${brightness.name}', (
          tester,
        ) async {
          const key = Key('part');
          await pump(
            tester,
            ConstrainedBox(
              key: key,
              constraints: const BoxConstraints(maxWidth: 240),
              child: Builder(builder: part),
            ),
          );
          final before = tester.allElements.length;
          await tester.tap(find.byKey(key));
          await tester.pump();
          // On its way in, too.
          await tester.pump(const Duration(milliseconds: 60));
          expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
          await tester.pump(const Duration(milliseconds: 600));
          expect(tester.allElements.length, greaterThan(before));
          expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
          // A toast goes by itself.
          await tester.pump(const Duration(seconds: 30));
          await tester.pumpAndSettle();
        });
      }

      testWidgets('what stands on a page, ${device.name}, '
          '${brightness.name}', (tester) async {
        await pump(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Fluent2Switch(
                semanticLabel: 'On',
                value: true,
                onChanged: (_) {},
              ),
              Fluent2Switch(
                semanticLabel: 'Off',
                value: false,
                onChanged: (_) {},
              ),
              Fluent2Slider(
                semanticLabel: 'Volume',
                value: .5,
                onChanged: (_) {},
              ),
              Fluent2SegmentedButton<int>(
                semanticLabel: 'View',
                value: 0,
                segments: const [
                  Fluent2ButtonSegment(0, 'Day'),
                  Fluent2ButtonSegment(1, 'Week'),
                ],
                onChanged: (_) {},
              ),
              const Fluent2Card(children: [Text('A card')]),
            ],
          ),
        );
      });
    }
  }
}
