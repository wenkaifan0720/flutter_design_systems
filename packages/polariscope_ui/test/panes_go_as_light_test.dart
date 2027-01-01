// What opens over the page comes on and goes out as light does, and isn't there
// and gone at once.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/parts/turned_light.dart';

import 'support.dart';

void main() {
  Widget button(void Function(BuildContext context) open) => Builder(
    builder: (context) => PolariscopeButton(
      onPressed: () => open(context),
      child: const Text('Open'),
    ),
  );

  final parts = <String, ({Widget opener, String shows})>{
    'a menu': (
      opener: PolariscopeMenu(
        entries: [PolariscopeMenuEntry(label: 'Rename', onPressed: () {})],
        builder: (context, anchor) => PolariscopeButton(
          onPressed: anchor.toggle,
          child: const Text('Open'),
        ),
      ),
      shows: 'Rename',
    ),
    'a popover': (
      opener: PolariscopePopover(
        builder: (context, anchor) => PolariscopeButton(
          onPressed: anchor.toggle,
          child: const Text('Open'),
        ),
        content: (context, close) => const Text('Only open tasks'),
      ),
      shows: 'Only open tasks',
    ),
    'a dialog': (
      opener: button(
        (context) => showPolariscopeDialog<void>(
          context: context,
          builder: (context) =>
              const PolariscopeDialog(title: Text('Draft details')),
        ).ignore(),
      ),
      shows: 'Draft details',
    ),
    'a command palette': (
      opener: button(
        (context) => showPolariscopeCommandPalette(
          context,
          commands: [
            PolariscopeCommand(label: 'Review note', onPressed: () {}),
          ],
        ).ignore(),
      ),
      shows: 'Review note',
    ),
    'a toast': (
      opener: button(
        (context) => showPolariscopeToast(
          context,
          const Text('Entry deleted'),
          duration: const Duration(seconds: 2),
        ),
      ),
      shows: 'Entry deleted',
    ),
  };

  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name comes on and goes out', (tester) async {
      await tester.pumpWidget(host(part.opener));
      await tester.pumpAndSettle();

      /// How bright the pane is, from 0 to 1; null while it isn't there.
      double? light() {
        final words = find.text(part.shows, findRichText: true);
        if (words.evaluate().isEmpty) return null;
        final pane = find.ancestor(
          of: words.first,
          matching: find.byType(TurnedLight),
        );
        if (pane.evaluate().isEmpty) return 1;
        final layer = tester.renderObject(pane.first).debugLayer;
        return layer is OpacityLayer ? layer.alpha! / 255 : 1;
      }

      Future<List<double>> frames({int count = 120}) async {
        final seen = <double>[];
        for (var i = 0; i < count; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (light() case final now?) seen.add(now);
        }
        return seen;
      }

      Matcher between = inExclusiveRange(.05, .95);
      await tester.tap(find.text('Open', findRichText: true).first);
      final coming = await frames(count: 60);
      expect(coming, contains(between), reason: 'coming');
      expect(coming.last, 1);

      if (name != 'a toast') {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      }
      final going = await frames();
      expect(light(), isNull);
      expect(going, contains(between), reason: 'going');
      expect(going.last, lessThan(.1), reason: 'gone at ${going.last}');
    });
  }
}
