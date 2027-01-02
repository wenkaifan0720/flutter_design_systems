import 'dart:async' show unawaited;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Return presses the button of a sheet's bar that the app has marked, as it does a GlassButton; and in a choice of actions never a red one that
// nobody went to.
void main() {
  final told = <String>[];
  setUp(told.clear);

  Future<void> key(WidgetTester t, LogicalKeyboardKey key) async {
    await t.sendKeyEvent(key);
    await t.pumpAndSettle();
  }

  const enter = LogicalKeyboardKey.enter, space = LogicalKeyboardKey.space;

  // A page with a bar on a sheet: Cancel, then the marked ones, a field and one of several lines.
  Widget page({
    List<String> marked = const ['Done'],
    List<String> others = const [],
    bool on = true,
  }) => Column(
    children: [
      GlassNavigationBar(
        title: const Text('New walk'),
        leading: [
          GlassButtonGroup(
            items: [
              GlassBarItem(
                label: const Text('Cancel'),
                onPressed: () => told.add('Cancel'),
              ),
            ],
          ),
        ],
        trailing: [
          GlassButtonGroup(
            items: [
              for (final words in others)
                GlassBarItem(
                  label: Text(words),
                  onPressed: () => told.add(words),
                ),
              for (final words in marked)
                GlassBarItem(
                  label: Text(words),
                  isDefaultAction: true,
                  priority: GlassBarItemPriority.low,
                  onPressed: on ? () => told.add(words) : null,
                ),
            ],
          ),
        ],
      ),
      const GlassTextField(key: ValueKey('title')),
      const GlassTextField(key: ValueKey('notes'), maxLines: 3),
    ],
  );

  Future<void> show(WidgetTester t, GlassDevice device, Widget content) async {
    await ready(t, size: const Size(1000, 800));
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassSheet(
          open: true,
          onOpenChanged: (_) {},
          content: (_) => content,
          child: const SizedBox.expand(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> into(WidgetTester t, String field) async {
    await t.tap(find.byKey(ValueKey(field)));
    await t.pumpAndSettle();
  }

  for (final (name, device) in [
    ("a Mac's sizes", GlassDevice.desktop),
    ("an iPad's sizes", GlassDevice.mobile),
  ]) {
    group('with $name', () {
      testWidgets("Return presses the marked button of a sheet's bar", (
        t,
      ) async {
        await show(t, device, page());
        await key(t, enter);
        expect(told, ['Done'], reason: 'with the keyboard nowhere in it');
        await into(t, 'title');
        await key(t, enter);
        expect(told, ['Done', 'Done'], reason: 'from a field');
        await into(t, 'notes');
        await key(t, enter);
        expect(told, hasLength(2), reason: 'a field of several lines keeps it');
      });

      testWidgets('of two that are marked the last', (t) async {
        await show(t, device, page(marked: ['Draft', 'Send']));
        await key(t, enter);
        expect(told, ['Send']);
      });

      testWidgets('also while it is in the menu of a narrow bar', (t) async {
        final others = [for (var i = 0; i < 8; i++) 'Photograph $i'];
        await show(t, device, page(others: others));
        expect(find.text('Photograph 0').hitTestable(), findsOneWidget);
        expect(find.text('Done').hitTestable(), findsNothing);
        await key(t, enter);
        expect(told, ['Done']);
      });

      testWidgets('none while it is off', (t) async {
        await show(t, device, page(on: false));
        await into(t, 'title');
        await key(t, enter);
        expect(told, isEmpty);
      });

      for (final (kind, under) in [
        (
          'a button',
          GlassButton(
            isDefaultAction: true,
            onPressed: () => told.add('Done'),
            child: const Text('Done'),
          ),
        ),
        ("a bar's", null),
      ]) {
        testWidgets('on a page over another in the sheet, not $kind of the '
            'one under it', (t) async {
          final pages = GlobalKey<NavigatorState>();
          await show(
            t,
            device,
            SizedBox(
              height: 400,
              child: Navigator(
                key: pages,
                onGenerateRoute: (_) => GlassPageRoute<void>(
                  builder: (_) => under == null
                      ? page()
                      : Column(
                          children: [
                            const GlassTextField(key: ValueKey('title')),
                            under,
                          ],
                        ),
                ),
              ),
            ),
          );
          unawaited(
            pages.currentState!.push(
              GlassPageRoute<void>(
                builder: (_) => const Column(
                  children: [GlassTextField(key: ValueKey('place'))],
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          await into(t, 'place');
          await key(t, enter);
          expect(told, isEmpty);
          pages.currentState!.pop();
          await t.pumpAndSettle();
          await into(t, 'title');
          await key(t, enter);
          expect(told, ['Done'], reason: 'back on it, its own again');
        });
      }
    });
  }

  Future<void> ask(
    WidgetTester t,
    GlassDevice device,
    Map<String, bool> answers,
  ) async {
    var open = false;
    await ready(t, size: const Size(1000, 800));
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: Center(
          child: StatefulBuilder(
            builder: (context, set) => GlassConfirmationDialog(
              open: open,
              onOpenChanged: (on) => set(() => open = on),
              title: 'Delete this walk?',
              actions: [
                for (final MapEntry(key: words, value: red) in answers.entries)
                  GlassAlertAction(
                    label: words,
                    isDestructiveAction: red,
                    onPressed: () => told.add(words),
                  ),
                GlassAlertAction(
                  label: 'Cancel',
                  cancel: true,
                  onPressed: () => told.add('Cancel'),
                ),
              ],
              child: GlassButton(
                autofocus: true,
                onPressed: () => set(() => open = true),
                child: const Text('Delete'),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('a choice opened by a key starts on its first answer that is not '
      'red', (t) async {
    await ask(t, GlassDevice.mobile, {
      'Delete Walk': true,
      'Archive': false,
      'Hide': false,
    });
    await key(t, space);
    await key(t, enter);
    expect(told, ['Archive']);
  });

  for (final device in GlassDevice.values) {
    testWidgets('with red answers alone two Returns delete nothing, '
        '${device.name}', (t) async {
      await ask(t, device, {'Delete Walk': true, 'Delete All': true});
      await key(t, enter);
      expect(find.text('Delete Walk'), findsWidgets);
      await key(t, enter);
      expect(told, isEmpty);
      await key(t, LogicalKeyboardKey.tab);
      await key(t, space);
      expect(told, hasLength(1), reason: 'Tab goes to one, and Space presses');
    });
  }
}
