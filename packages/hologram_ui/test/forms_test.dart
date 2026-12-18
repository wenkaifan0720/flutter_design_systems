// The form parts of several controls: the multi-select and the input group.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

Widget _wide(Widget child) => SizedBox(width: 360, child: child);

void main() {
  setUpAll(loadSora);

  group('multi-select', () {
    Widget select(Set<String> values, ValueChanged<Set<String>>? onChanged) =>
        _wide(
          HologramMultiSelect<String>(
            labelText: 'Clients',
            hintText: 'Any client',
            options: const ['Atlas', 'Field study', 'Northwind'],
            values: values,
            labelOf: (s) => s,
            onChanged: onChanged,
          ),
        );

    testWidgets('a press opens the options; each press flips one and the '
        'panel stays', (tester) async {
      var values = <String>{'Atlas'};
      await pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) =>
              select(values, (v) => setState(() => values = v)),
        ),
      );
      expect(find.text('Atlas'), findsOneWidget);
      expect(find.text('Northwind'), findsNothing);
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(find.text('Northwind'), findsOneWidget);
      await tester.tap(find.text('Northwind'));
      await tester.pumpAndSettle();
      expect(values, {'Atlas', 'Northwind'});
      // Still open: a second choice needs no second press.
      await tester.tap(find.text('Field study'));
      await tester.pumpAndSettle();
      expect(values, {'Atlas', 'Northwind', 'Field study'});
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      // The chosen stand as tags, in the options' order.
      final tags = [
        for (final name in ['Atlas', 'Field study', 'Northwind'])
          tester.getCenter(find.text(name)).dx,
      ];
      expect(tags, orderedEquals([...tags]..sort()));
    });

    testWidgets('a screen reader hears the label and the choice; a checked '
        'option undoes it', (tester) async {
      final handle = tester.ensureSemantics();
      var values = <String>{'Atlas', 'Northwind'};
      await pumpHost(
        tester,
        StatefulBuilder(
          builder: (context, setState) =>
              select(values, (v) => setState(() => values = v)),
        ),
      );
      // The field names it; what is chosen is its value.
      final node = tester
          .getSemantics(find.bySemanticsLabel(RegExp('Clients')).last)
          .getSemanticsData();
      expect(node.label, contains('Clients'));
      expect(node.value, 'Atlas, Northwind');
      await tester.tap(find.text('Atlas'));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel('Northwind').last),
        isSemantics(label: 'Northwind', hasCheckedState: true, isChecked: true),
      );
      await tester.tap(find.text('Atlas').last);
      await tester.pumpAndSettle();
      expect(values, {'Northwind'});
      handle.dispose();
    });

    testWidgets('empty, it shows its hint; off, it opens nothing', (
      tester,
    ) async {
      await pumpHost(tester, select(const {}, null));
      expect(find.text('Any client'), findsOneWidget);
      await tester.tap(find.text('Any client'));
      await tester.pumpAndSettle();
      expect(find.text('Northwind'), findsNothing);
    });
  });

  group('input group', () {
    testWidgets('the words go between the add-ons, which mirror right to '
        'left', (tester) async {
      for (final direction in TextDirection.values) {
        final text = TextEditingController();
        addTearDown(text.dispose);
        await pumpHost(
          tester,
          _wide(
            HologramInputGroup(
              labelText: 'Rate',
              leading: const Text('€'),
              trailing: const Text('/ h'),
              controller: text,
            ),
          ),
          direction: direction,
        );
        await tester.enterText(find.byType(EditableText), '85');
        expect(text.text, '85');
        final euro = tester.getCenter(find.text('€')).dx;
        final words = tester.getCenter(find.byType(EditableText)).dx;
        final unit = tester.getCenter(find.text('/ h')).dx;
        if (direction == TextDirection.ltr) {
          expect(euro < words && words < unit, isTrue);
        } else {
          expect(euro > words && words > unit, isTrue);
        }
      }
    });

    testWidgets('a key in it works; the frame lights while the words have '
        'focus', (tester) async {
      var copied = 0;
      await pumpHost(
        tester,
        _wide(
          HologramInputGroup(
            leading: const Text('https://'),
            trailing: HologramFieldButton(
              icon: const ExcludeSemantics(child: Text('⧉')),
              semanticLabel: 'Copy',
              onPressed: () => copied++,
            ),
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Copy'));
      expect(copied, 1);
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      final frame = tester.widget<HologramSurface>(
        find
            .byWidgetPredicate(
              (w) =>
                  w is HologramSurface && w.kind == HologramSurfaceKind.control,
            )
            .first,
      );
      expect(frame.states, contains(WidgetState.focused));
    });
  });

  testWidgets('an address group keeps left to right in a right-to-left '
      'page; its label keeps the page\'s', (tester) async {
    await pumpHost(
      tester,
      _wide(
        const HologramInputGroup(
          labelText: 'رابط',
          textDirection: TextDirection.ltr,
          leading: Text('https://'),
        ),
      ),
      direction: TextDirection.rtl,
    );
    final scheme = tester.getCenter(find.text('https://')).dx;
    final words = tester.getCenter(find.byType(EditableText)).dx;
    expect(scheme, lessThan(words));
    expect(
      tester.getTopRight(find.text('رابط')).dx,
      greaterThan(tester.getTopRight(find.byType(EditableText)).dx - 1),
    );
  });

  testWidgets('a text field with a most counts what is typed, and says '
      'what remains', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpHost(
      tester,
      _wide(const HologramTextField(labelText: 'Notes', maxLength: 10)),
    );
    expect(find.text('0/10'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'abc');
    await tester.pump();
    expect(find.text('3/10'), findsOneWidget);
    expect(find.bySemanticsLabel('7 characters remaining'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('joined keys hold together where a column stretches them', (
    tester,
  ) async {
    await pumpHost(
      tester,
      SizedBox(
        width: 400,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            HologramButtonGroup(
              items: [
                HologramButtonGroupItem(label: 'Cut', onPressed: () {}),
                HologramButtonGroupItem(label: 'Copy', onPressed: () {}),
              ],
            ),
          ],
        ),
      ),
    );
    final frame = tester.getSize(
      find
          .byWidgetPredicate(
            (w) =>
                w is HologramSurface && w.kind == HologramSurfaceKind.control,
          )
          .first,
    );
    expect(frame.width, lessThan(240));
  });

  testWidgets(
    'joined keys too wide for their row share it and wrap, never overflow',
    (tester) async {
      Size key(String label) => tester.getSize(
        find
            .ancestor(
              of: find.text(label),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is HologramSurface &&
                    w.kind == HologramSurfaceKind.segment,
              ),
            )
            .first,
      );
      await pumpHost(
        tester,
        SizedBox(
          width: 300,
          child: HologramSegmentedButton<String>(
            options: const [
              HologramToggleOption(value: 'a', label: 'Low'),
              HologramToggleOption(
                value: 'b',
                label: 'Ask the whole studio before it goes out',
              ),
              HologramToggleOption(value: 'c', label: 'High'),
            ],
            value: 'a',
            semanticLabel: 'Priority',
            onChanged: (_) {},
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      final frame = tester.getSize(
        find
            .byWidgetPredicate(
              (w) =>
                  w is HologramSurface && w.kind == HologramSurfaceKind.control,
            )
            .first,
      );
      expect(frame.width, lessThanOrEqualTo(300));
      // The short keys keep their own width; the long one wraps its words.
      expect(key('Low').width, lessThan(key('High').width + 1));
      expect(key('Low').width, lessThan(100));
      final long = key('Ask the whole studio before it goes out');
      expect(long.height, greaterThan(key('Low').height - 1));
      expect(
        tester
            .getSize(find.text('Ask the whole studio before it goes out'))
            .height,
        greaterThan(60),
      );
    },
  );
}
