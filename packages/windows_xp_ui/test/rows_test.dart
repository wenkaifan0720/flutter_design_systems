// Rows, cards, switches and the small parts beside them.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:windows_xp_ui/windows_xp_ui.dart';

import 'app.dart';

const _icon = WinXpIcon(WinXpIcons.add);

Widget _wide(Widget child, {double width = 360}) =>
    SizedBox(width: width, child: child);

Color _ink(WidgetTester tester, String words) => tester
    .widget<RichText>(
      find.descendant(of: find.text(words), matching: find.byType(RichText)),
    )
    .text
    .style!
    .color!;

void main() {
  useWholePixels();

  final pressed = <String, (Widget Function(VoidCallback act), Finder)>{
    'an icon button': (
      (act) =>
          WinXpIconButton(icon: _icon, semanticLabel: 'Add', onPressed: act),
      find.byType(WinXpIconButton),
    ),
    'a chip': (
      (act) => WinXpChip(label: const Text('Mine'), onSelected: (_) => act()),
      find.byType(WinXpChip),
    ),
    'a switch': (
      (act) => WinXpSwitch(value: false, onChanged: (_) => act()),
      find.byType(WinXpSwitch),
    ),
  };
  for (final MapEntry(key: name, value: (build, finder)) in pressed.entries) {
    testWidgets('$name acts when it is let go on it, and not beside it', (
      tester,
    ) async {
      var acted = 0;
      await tester.pumpWidget(
        app(
          Padding(
            padding: const EdgeInsets.all(60),
            child: build(() => acted++),
          ),
        ),
      );
      final inside = tester.getCenter(finder);
      final mouse = await tester.startGesture(
        inside,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      expect(acted, 0);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(acted, 1);
      final other = await tester.startGesture(
        inside,
        kind: PointerDeviceKind.mouse,
      );
      await other.moveTo(inside + const Offset(0, 50));
      await other.up();
      await tester.pumpAndSettle();
      expect(acted, 1);
    }, variant: desktop);
  }

  group('a row', () {
    testWidgets('opens with a press, and its checkbox checks', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 360,
            (value, change) => WinXpList(
              semanticLabel: 'Plan',
              children: [
                WinXpListTile(
                  title: const Text('Hang the signs'),
                  description: const Text('Open studio'),
                  isSelected: value,
                  onSelectedChanged: change,
                  onPressed: () => opened++,
                ),
              ],
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(WinXpListTile));
      expect(row.height, 46);
      await tester.tapAt(row.centerLeft + const Offset(32, 0));
      await tester.pump();
      expect((valueOf<bool>(tester), opened), (true, 0));
      await tester.tap(find.text('Hang the signs'));
      await tester.pump();
      expect((valueOf<bool>(tester), opened), (true, 1));
    }, variant: phone);

    testWidgets('without anything to open checks with a press anywhere', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 360,
            (value, change) => WinXpListTile(
              title: const Text('Tell the client'),
              isSelected: value,
              onSelectedChanged: change,
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tell the client')),
        isSemantics(
          hasCheckedState: true,
          isChecked: false,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('Tell the client'));
      await tester.pump();
      expect(valueOf<bool>(tester), isTrue);
    }, variant: both);

    testWidgets('has the colours of a selection while it is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          _wide(
            WinXpListTile(
              title: const Text('Hang the signs'),
              description: const Text('Open studio'),
              onPressed: () {},
            ),
          ),
        ),
      );
      const c = WinXpColors.light();
      (Color, Color) inks() =>
          (_ink(tester, 'Hang the signs'), _ink(tester, 'Open studio'));
      expect(inks(), (c.text, c.secondaryText));
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(WinXpListTile)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(inks(), (c.onSelection, c.onSelection));
      await finger.up();
      await tester.pumpAndSettle();
      expect(inks(), (c.text, c.secondaryText));
    }, variant: phone);

    testWidgets('begins where the title of its card does', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          app(
            textDirection: direction,
            _wide(
              const WinXpCard(
                title: Text('Today'),
                child: WinXpList(
                  children: [WinXpListTile(title: Text('Call the printer'))],
                ),
              ),
            ),
          ),
        );
        final title = tester.getRect(find.text('Today'));
        final row = tester.getRect(find.text('Call the printer'));
        expect(
          direction == TextDirection.ltr
              ? row.left - title.left
              : title.right - row.right,
          inInclusiveRange(-1, 1),
          reason: '$direction',
        );
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: both);
  });

  group('a switch', () {
    Widget kept({TextDirection direction = TextDirection.ltr}) => Kept<bool>(
      false,
      width: 66,
      (value, change) => Directionality(
        textDirection: direction,
        child: WinXpSwitch(
          value: value,
          semanticLabel: 'Remind me',
          onChanged: change,
        ),
      ),
    );

    testWidgets('turns with a press', (tester) async {
      await tester.pumpWidget(app(kept()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Remind me')),
        isSemantics(hasToggledState: true, isToggled: false),
      );
      await tester.tap(find.byType(WinXpSwitch));
      await tester.pumpAndSettle();
      expect(valueOf<bool>(tester), isTrue);
    }, variant: both);

    for (final direction in TextDirection.values) {
      testWidgets('turns with a push to its end, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(app(kept(direction: direction)));
        final to = direction == TextDirection.ltr ? 1.0 : -1.0;
        await tester.drag(find.byType(WinXpSwitch), Offset(-40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isFalse);
        await tester.drag(find.byType(WinXpSwitch), Offset(40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isTrue);
      }, variant: phone);
    }

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(app(kept(), reduceMotion: true));
      await tester.tap(find.byType(WinXpSwitch));
      await tester.pump();
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(valueOf<bool>(tester), isTrue);
    }, variant: phone);

    testWidgets('is as wide as its words need', (tester) async {
      Widget words(String on, String off) => app(
        WinXpSwitch(value: true, onText: on, offText: off, onChanged: (_) {}),
      );
      await tester.pumpWidget(words('On', 'Off'));
      expect(
        tester.getSize(find.byType(WinXpSwitch)),
        defaultTargetPlatform == TargetPlatform.android
            ? const Size(66, 40)
            : const Size(48, 21),
      );
      await tester.pumpWidget(words('Включено', 'Выключено'));
      expect(
        tester.getSize(find.byType(WinXpSwitch)).width,
        greaterThan(tester.getSize(find.text('Выключено')).width + 21),
      );
    }, variant: both);
  });

  testWidgets('a card is as high as what is in it', (tester) async {
    await tester.pumpWidget(
      app(
        _wide(
          const WinXpCard(
            title: Text('Pin asks'),
            trailing: Text('9:53 AM'),
            child: SizedBox(height: 100),
          ),
        ),
      ),
    );
    // The title, and the space round the child.
    expect(tester.getSize(find.byType(WinXpCard)).height, 36 + 12 + 100 + 12);
    expect(
      tester.getSemantics(find.text('Pin asks')),
      isSemantics(label: 'Pin asks', isHeader: true),
    );
  }, variant: phone);

  testWidgets('a line between two panes is dragged', (tester) async {
    await tester.pumpWidget(
      app(
        const SizedBox(
          width: 600,
          height: 200,
          child: WinXpSplitView(
            first: SizedBox.expand(key: Key('first')),
            second: SizedBox.expand(),
          ),
        ),
      ),
    );
    double width() => tester.getSize(find.byKey(const Key('first'))).width;
    final before = width();
    await tester.dragFrom(
      Offset(before + 2, 50),
      const Offset(50, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();
    expect(width(), closeTo(before + 50, 2));
  }, variant: desktop);

  testWidgets('a menu has a note at the end of a row', (tester) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          textDirection: direction,
          SizedBox(
            width: 300,
            child: WinXpMenu(
              entries: [
                WinXpMenuEntry(
                  label: '&Field guide',
                  detail: '8 of 12',
                  onPressed: () {},
                ),
                WinXpMenuEntry(label: 'Workshop', onPressed: () {}),
              ],
              builder: (context, menu) => WinXpButton(
                onPressed: menu.toggle,
                child: const Text('Projects'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Projects'));
      await tester.pumpAndSettle();
      final name = tester.getRect(find.text('Field guide'));
      final note = tester.getRect(find.text('8 of 12'));
      expect(
        direction == TextDirection.ltr
            ? note.left - name.right
            : name.left - note.right,
        greaterThanOrEqualTo(12),
      );
      expect(find.bySemanticsLabel('Field guide, 8 of 12'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: both);

  testWidgets('everything has room for large letters, in dark mode and from '
      'right to left', (tester) async {
    tester.view.physicalSize = const Size(402, 2400);
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        app(
          textScale: 2,
          textDirection: direction,
          WinXpTheme(
            data: WinXpThemeData.dark(),
            child: _wide(
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WinXpCard(
                    title: const Text('What the printer needs from us'),
                    trailing: const Text('9:53 AM'),
                    child: WinXpList(
                      children: [
                        WinXpListTile(
                          title: const Text('Print the attendance sheets'),
                          description: const Text('Workshop, tomorrow'),
                          onSelectedChanged: (_) {},
                          trailing: const WinXpAvatar(initials: 'MR'),
                        ),
                      ],
                    ),
                  ),
                  Wrap(
                    children: [
                      WinXpChip(
                        label: const Text('Field guide'),
                        selected: true,
                        onSelected: (_) {},
                      ),
                      WinXpChip(
                        label: const Text('Workshop'),
                        onDeleted: () {},
                      ),
                      WinXpSwitch(value: true, onChanged: (_) {}),
                      WinXpIconButton(
                        icon: _icon,
                        semanticLabel: 'Add',
                        onPressed: () {},
                      ),
                    ],
                  ),
                  WinXpSearchField(hintText: 'Search', onChanged: (_) {}),
                  WinXpTimeField(
                    value: const RawTimeOfDay(hour: 9, minute: 30),
                    onChanged: (_) {},
                  ),
                  WinXpCalendar.range(
                    selectedRange: WinXpDateRange(
                      start: DateTime(2027, 1, 12),
                      end: DateTime(2027, 1, 21),
                    ),
                    currentDate: DateTime(2027, 1, 12),
                    onRangeChanged: (_) {},
                  ),
                  const WinXpSkeleton.text(semanticLabel: 'Loading'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$direction');
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: both);
}
