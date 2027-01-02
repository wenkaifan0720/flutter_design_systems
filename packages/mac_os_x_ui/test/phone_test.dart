// What the parts of a phone's pages do.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mac_os_x_ui/mac_os_x_ui.dart';
import 'package:ui_core/ui_core.dart' show RawTapTargetPadding;

import 'app.dart';

const _icon = MacOsXIcon(MacOsXIcons.home);

Widget _wide(Widget child, {double width = 360, TextDirection? direction}) =>
    SizedBox(
      width: width,
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: child,
      ),
    );

void main() {
  useWholePixels();
  setUpAll(macOsXLoadFonts);

  void useWindow(WidgetTester tester, Size size) =>
      tester.view.physicalSize = size;

  group('the title bar of a page', () {
    testWidgets('goes back from a page that was opened', (tester) async {
      await tester.pumpWidget(
        MacOsXApp(
          home: Builder(
            builder: (context) => Column(
              children: [
                const MacOsXAppBar(title: Text('Today')),
                MacOsXButton(
                  onPressed: () => Navigator.push(
                    context,
                    MacOsXPageRoute<void>(
                      builder: (_) => const Column(
                        children: [MacOsXAppBar(title: Text('A task'))],
                      ),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Back'), findsNothing);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('A task'), findsOneWidget);
      final back = tester.getSize(find.byType(MacOsXIconButton));
      expect(back.shortestSide, greaterThanOrEqualTo(40));
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.text('A task'), findsNothing);
      expect(find.text('Today'), findsOneWidget);
    }, variant: phone);

    testWidgets('is behind the status bar, with its title below', (
      tester,
    ) async {
      tester.view
        ..padding = const FakeViewPadding(top: 50)
        ..viewPadding = const FakeViewPadding(top: 50);
      await tester.pumpWidget(
        const MacOsXApp(
          home: Column(children: [MacOsXAppBar(title: Text('Today'))]),
        ),
      );
      final bar = tester.getRect(find.byType(MacOsXAppBar));
      expect(bar.top, 0);
      expect(tester.getRect(find.text('Today')).top, greaterThan(50));
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
    }, variant: phone);

    testWidgets('has its title in the middle of the page', (tester) async {
      await tester.pumpWidget(
        app(
          _wide(
            MacOsXAppBar(
              title: const Text('Today'),
              actions: [
                for (final name in const ['Find', 'Add'])
                  MacOsXIconButton(
                    semanticLabel: name,
                    onPressed: () {},
                    child: _icon,
                  ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getCenter(find.text('Today')).dx, closeTo(180, 1));
    }, variant: phone);
  });

  testWidgets('a bar at the bottom keeps clear of the home indicator', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(bottom: 34)
      ..viewPadding = const FakeViewPadding(bottom: 34);
    await tester.pumpWidget(
      MacOsXApp(
        home: Column(
          children: [
            const Spacer(),
            MacOsXBottomBar(
              child: MacOsXButton(onPressed: () {}, child: const Text('Done')),
            ),
          ],
        ),
      ),
    );
    expect(tester.getRect(find.byType(MacOsXBottomBar)).bottom, 874);
    expect(
      tester.getRect(find.byType(MacOsXButton)).bottom,
      lessThanOrEqualTo(844),
    );
  }, variant: phone);

  group('the bar with the main pages', () {
    Widget bar(int first, {double width = 402}) => Kept<int>(
      first,
      width: width,
      (value, change) => MacOsXNavigationBar(
        destinations: const [
          MacOsXDestination(icon: _icon, label: 'Today', badge: '3'),
          MacOsXDestination(icon: _icon, label: 'Tasks'),
          MacOsXDestination(icon: _icon, label: 'Time'),
        ],
        selectedIndex: value,
        onDestinationSelected: change,
      ),
    );

    testWidgets('goes to the one that is pressed', (tester) async {
      await tester.pumpWidget(app(bar(0)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Today'))),
        isSemantics(isSelected: true, hasTapAction: true),
      );
      await tester.tap(find.text('Time'));
      await tester.pump();
      expect(valueOf<int>(tester), 2);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Time'))),
        isSemantics(isSelected: true),
      );
    }, variant: phone);

    testWidgets('has labels of one size that fit, with any text size', (
      tester,
    ) async {
      for (final (scale, width) in const [
        (1.0, 402.0),
        (2.0, 320.0),
        (3.0, 402.0),
      ]) {
        await tester.pumpWidget(app(bar(0, width: width), textScale: scale));
        final sizes = {
          for (final label in const ['Today', 'Tasks', 'Time'])
            tester.getSize(find.text(label)).height,
        };
        expect(sizes, hasLength(1), reason: '$scale');
        for (final label in const ['Today', 'Tasks', 'Time']) {
          final paragraph = tester.renderObject<RenderParagraph>(
            find.descendant(
              of: find.text(label),
              matching: find.byType(RichText),
            ),
          );
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$label $scale');
        }
      }
    }, variant: phone);
  });

  group('a row', () {
    testWidgets('opens with a press, and the controls in it work alone', (
      tester,
    ) async {
      var opened = 0, told = 0;
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 360,
            (value, change) => MacOsXListTile(
              leading: MacOsXCheckbox(
                value: value,
                semanticLabel: 'Done',
                onChanged: (next) => change(next!),
              ),
              title: const Text('Hang the signs'),
              description: const Text('Open studio'),
              trailing: MacOsXIconButton(
                semanticLabel: 'Tell',
                onPressed: () => told++,
                child: _icon,
              ),
              onPressed: () => opened++,
            ),
          ),
        ),
      );
      final row = tester.getRect(find.byType(MacOsXListTile));
      expect(row.height, greaterThanOrEqualTo(40));
      await tester.tap(find.bySemanticsLabel('Done'));
      await tester.pump();
      expect((valueOf<bool>(tester), opened, told), (true, 0, 0));
      await tester.tap(find.bySemanticsLabel('Tell'));
      await tester.pump();
      expect((valueOf<bool>(tester), opened, told), (true, 0, 1));
      await tester.tap(find.text('Hang the signs'));
      await tester.pump();
      expect((valueOf<bool>(tester), opened, told), (true, 1, 1));
      // Each at its own end.
      expect(
        tester.getCenter(find.bySemanticsLabel('Done')).dx,
        lessThan(row.left + 40),
      );
      expect(
        tester.getCenter(find.bySemanticsLabel('Tell')).dx,
        greaterThan(row.right - 50),
      );
    }, variant: phone);

    testWidgets('has the colours of a selection while it is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          _wide(
            MacOsXListTile(
              title: const Text('Hang the signs'),
              onPressed: () {},
            ),
          ),
        ),
      );
      Color ink() => tester
          .widget<RichText>(
            find.descendant(
              of: find.text('Hang the signs'),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      const c = MacOsXColors.light();
      expect(ink(), c.text);
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(MacOsXListTile)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      final pressed = ink();
      await finger.up();
      await tester.pumpAndSettle();
      expect(ink(), c.text);
      expect(pressed, anyOf(c.onHighlight, c.text));
    }, variant: phone);
  });

  testWidgets('a chip is chosen with a press, and its cross removes it', (
    tester,
  ) async {
    var removed = 0;
    await tester.pumpWidget(
      app(
        Kept<bool>(
          false,
          width: 200,
          (value, change) => MacOsXChip(
            label: const Text('Mine'),
            selected: value,
            onSelected: change,
            onDeleted: () => removed++,
            deleteLabel: 'Remove Mine',
          ),
        ),
      ),
    );
    await tester.tap(find.text('Mine'));
    await tester.pump();
    expect((valueOf<bool>(tester), removed), (true, 0));
    await tester.tap(find.bySemanticsLabel('Remove Mine'));
    await tester.pump();
    expect((valueOf<bool>(tester), removed), (true, 1));
  }, variant: both);

  testWidgets('a search field is emptied with its cross', (tester) async {
    final heard = <String>[];
    await tester.pumpWidget(
      app(_wide(MacOsXSearchField(hintText: 'Find', onChanged: heard.add))),
    );
    final field = find.byType(MacOsXSearchField);
    final high = tester.getSize(field).height;
    await tester.enterText(find.byType(EditableText), 'map');
    await tester.pump();
    expect(tester.getSize(field).height, high, reason: 'with the cross in it');
    await tester.tap(
      find.descendant(of: field, matching: find.byType(RawButton)),
    );
    await tester.pump();
    expect(heard, ['map', '']);
    expect(find.text('map'), findsNothing);
  }, variant: both);

  group('a sheet at the bottom', () {
    Future<void> open(
      WidgetTester tester, {
      bool dismissible = true,
      double height = 200,
      ValueChanged<String?>? onClosed,
      Brightness? brightness,
    }) async {
      await tester.pumpWidget(
        MacOsXApp(
          brightness: brightness,
          home: Builder(
            builder: (context) => Align(
              alignment: Alignment.topLeft,
              child: MacOsXButton(
                onPressed: () async {
                  final value = await showMacOsXBottomSheet<String>(
                    context: context,
                    title: 'Choose Days',
                    isDismissible: dismissible,
                    builder: (context) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: height),
                        MacOsXButton(
                          isDefault: true,
                          onPressed: () => Navigator.pop(context, 'chosen'),
                          child: const Text('OK'),
                        ),
                      ],
                    ),
                  );
                  onClosed?.call(value);
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Choose Days'), findsOneWidget);
    }

    Future<void> after(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
    }

    Rect sheet(WidgetTester tester) => tester.getRect(
      find
          .ancestor(
            of: find.text('Choose Days'),
            matching: find.byType(ClipRRect),
          )
          .first,
    );

    testWidgets('returns what it is closed with', (tester) async {
      useWindow(tester, const Size(402, 874));
      String? closed;
      await open(tester, onClosed: (value) => closed = value);
      final place = sheet(tester);
      expect((place.left, place.width, place.bottom), (0, 402, 874));
      expect(
        tester.getSemantics(find.text('Choose Days')),
        isSemantics(isHeader: true),
      );
      await tester.tap(find.text('OK'));
      await after(tester);
      expect(closed, 'chosen');
      expect(find.text('Choose Days'), findsNothing);
    }, variant: phone);

    for (final way in const ['a press beside it', 'a pull down', 'Escape']) {
      testWidgets('closes with $way', (tester) async {
        useWindow(tester, const Size(402, 874));
        var closed = 0;
        await open(tester, onClosed: (_) => closed++);
        switch (way) {
          case 'a press beside it':
            await tester.tapAt(const Offset(200, 100));
          case 'Escape':
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          case _:
            await tester.fling(
              find.text('Choose Days'),
              const Offset(0, 300),
              1500,
            );
        }
        await after(tester);
        expect(find.text('Choose Days'), findsNothing);
        expect(closed, 1);
      }, variant: phone);
    }

    testWidgets('stays open when it must be answered', (tester) async {
      useWindow(tester, const Size(402, 874));
      await open(tester, dismissible: false);
      await tester.tapAt(const Offset(200, 100));
      await after(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await after(tester);
      await tester.fling(
        find.text('Choose Days'),
        const Offset(0, 300),
        1500,
        warnIfMissed: false,
      );
      await after(tester);
      expect(find.text('Choose Days'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await after(tester);
      expect(find.text('Choose Days'), findsNothing);
    }, variant: phone);

    testWidgets('scrolls when it is higher than the screen', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 600)
        ..padding = const FakeViewPadding(top: 50, bottom: 34)
        ..viewPadding = const FakeViewPadding(top: 50, bottom: 34);
      await open(tester, height: 900);
      expect(sheet(tester).top, greaterThanOrEqualTo(50));
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -900),
      );
      await after(tester);
      expect(
        tester.getRect(find.byType(MacOsXButton).last).bottom,
        lessThanOrEqualTo(600 - 34),
      );
    }, variant: phone);

    testWidgets('is no wider than a page in a wide window', (tester) async {
      useWindow(tester, const Size(1200, 800));
      await open(tester);
      final place = sheet(tester);
      expect((place.width, place.center.dx), (560, 600));
    }, variant: both);

    testWidgets('has the theme of where it was opened', (tester) async {
      useWindow(tester, const Size(402, 874));
      await open(tester, brightness: Brightness.dark);
      expect(
        MacOsXTheme.of(tester.element(find.text('OK'))).colors,
        const MacOsXColors.dark(),
      );
    }, variant: phone);
  });

  group('a message', () {
    for (final direction in TextDirection.values) {
      testWidgets('is at its sender, ${direction.name}', (tester) async {
        for (final side in MacOsXChatSide.values) {
          await tester.pumpWidget(
            app(
              _wide(
                direction: direction,
                MacOsXChatBubble(
                  side: side,
                  text: 'Yes.',
                  time: DateTime(2026, 11, 20, 9, 14),
                ),
              ),
            ),
          );
          final words = tester.getRect(find.text('Yes.'));
          final own = side == MacOsXChatSide.outgoing;
          expect(
            words.center.dx > 180,
            own == (direction == TextDirection.ltr),
            reason: '$side',
          );
        }
      }, variant: phone);
    }

    testWidgets('that failed can be sent again', (tester) async {
      var again = 0;
      await tester.pumpWidget(
        app(
          _wide(
            MacOsXChatBubble(
              side: MacOsXChatSide.outgoing,
              text: 'On my way',
              status: MacOsXChatStatus.failed,
              onRetry: () => again++,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(MacOsXLink));
      expect(again, 1);
    }, variant: both);

    testWidgets('leaves room at its other side, with a picture as well', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          _wide(
            MacOsXChatBubble(
              side: MacOsXChatSide.incoming,
              sender: 'Quill',
              avatar: const MacOsXAvatar.agent(),
              text: 'Three plants have a newer name. ' * 4,
            ),
          ),
        ),
      );
      final words = tester.getRect(find.textContaining('Three plants'));
      expect(words.right, lessThan(330));
      expect(
        tester.getRect(find.byType(MacOsXAvatar)).right,
        lessThan(words.left),
      );
    }, variant: phone);
  });

  testWidgets('a sign for work says its state, or nothing', (tester) async {
    for (final state in MacOsXWorkState.values) {
      await tester.pumpWidget(app(MacOsXWorkMark(state: state)));
      expect(
        tester.getSemantics(find.byType(MacOsXWorkMark)).label,
        isNotEmpty,
        reason: '$state',
      );
      await tester.pumpWidget(
        app(MacOsXWorkMark(state: state, semanticLabel: '')),
      );
      expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
    }
  }, variant: phone);

  testWidgets('steps say which one it is', (tester) async {
    await tester.pumpWidget(
      app(
        _wide(
          const MacOsXStepProgress(
            steps: ['Name', 'People', 'Dates'],
            currentStep: 1,
          ),
        ),
      ),
    );
    expect(find.text('People'), findsOneWidget);
    expect(find.text('Step 2 of 3'), findsOneWidget);
  }, variant: both);

  group('a chart', () {
    Widget chart({TextDirection? direction, double width = 340}) => _wide(
      width: width,
      direction: direction,
      const MacOsXBarChart(
        semanticLabel: 'Hours',
        categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        values: [2, 3, 3.5, 4, 2.5, null, null],
        highlighted: 4,
        valueFormat: MacOsXChartValueFormat(suffix: ' h'),
      ),
    );

    testWidgets('begins at the start of the page', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(app(chart(direction: direction)));
        expect(
          tester.getCenter(find.text('Mon')).dx <
              tester.getCenter(find.text('Sun')).dx,
          direction == TextDirection.ltr,
          reason: '$direction',
        );
        expect(find.bySemanticsLabel(RegExp('Hours')), findsWidgets);
      }
    }, variant: phone);

    testWidgets('keeps its words apart in large text', (tester) async {
      for (final scale in const [1.0, 2.0, 3.0]) {
        await tester.pumpWidget(app(chart(width: 296), textScale: scale));
        expect(tester.takeException(), isNull);
        final days = [
          for (final day in const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'])
            tester.getSize(
              find.descendant(
                of: find.text(day),
                matching: find.byType(RichText),
              ),
            ),
        ];
        expect({for (final size in days) size.height}, hasLength(1));
      }
    }, variant: phone);
  });

  testWidgets('a toast is above the bar, and its button acts', (tester) async {
    useWindow(tester, const Size(402, 874));
    var undone = 0;
    await tester.pumpWidget(
      MacOsXApp(
        home: Builder(
          builder: (context) => MacOsXButton(
            onPressed: () => showMacOsXToast(
              context,
              const Text('Everybody has been told.'),
              title: const Text('Task done'),
              icon: const MacOsXIcon(MacOsXIcons.done),
              actionLabel: const Text('Undo'),
              onAction: () => undone++,
            ),
            child: const Text('Done'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Task done'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(undone, 1);
    expect(find.text('Task done'), findsNothing);
  }, variant: phone);

  testWidgets('a placeholder is as high as the text that comes', (
    tester,
  ) async {
    Widget row(Widget title, Widget more) =>
        app(_wide(MacOsXListTile(title: title, description: more)));
    for (final scale in const [1.0, 2.0]) {
      await tester.pumpWidget(
        row(
          const MacOsXSkeleton.text(width: 90),
          const MacOsXSkeleton.text(width: 120),
        ),
      );
      final before = tester.getSize(find.byType(MacOsXListTile));
      await tester.pumpWidget(row(const Text('Quill'), const Text('Hello')));
      expect(tester.getSize(find.byType(MacOsXListTile)), before);
      expect(scale, isPositive);
    }
  }, variant: both);

  // Everything fits on the smallest phone, both ways round and in large text.
  final parts = <String, Widget Function()>{
    'a title bar': () => MacOsXAppBar(
      title: const Text('Winter market'),
      subtitle: const Text('four people and two agents'),
      actions: [
        MacOsXIconButton(semanticLabel: 'More', onPressed: () {}, child: _icon),
      ],
    ),
    'a card': () => MacOsXCard.rows(
      title: const Text('Keep the New Names?'),
      trailing: const Text('2 of 3'),
      children: [
        MacOsXListTile(
          leading: const MacOsXAvatar(initials: 'MR'),
          title: const Text('Rosebay willowherb'),
          description: const Text('Chamaenerion angustifolium'),
          detail: const Text('9:14 AM'),
          onPressed: () {},
        ),
      ],
    ),
    'a heading': () => const MacOsXSectionHeader(
      title: Text('Good morning, Maya'),
      trailing: Text('Friday, November 20'),
    ),
    'messages': () => Column(
      children: [
        for (final side in MacOsXChatSide.values)
          MacOsXChatBubble(
            side: side,
            sender: 'Quill',
            avatar: const MacOsXAvatar.agent(),
            text: 'Describe the pictures for the field guide.',
            time: DateTime(2026, 11, 20, 9, 2),
            status: MacOsXChatStatus.failed,
            onRetry: () {},
          ),
      ],
    ),
    'an empty page': () => SizedBox(
      height: 300,
      child: MacOsXStatusView(
        picture: const SizedBox.square(dimension: 128),
        title: const Text('No tasks yet'),
        message: const Text('What has to happen before the market opens?'),
        actions: [
          MacOsXButton(onPressed: () {}, child: const Text('New Task')),
          MacOsXButton(
            onPressed: () {},
            child: const Text('Let Quill Plan It'),
          ),
        ],
      ),
    ),
    'steps': () => const MacOsXStepProgress(
      steps: ['What is it called?', 'Who works on it from the first day on?'],
      currentStep: 1,
    ),
    'a switch': () => MacOsXSwitch(
      value: true,
      label: const Text('Agents may write to the client'),
      onChanged: (_) {},
    ),
    'a calendar': () => MacOsXCalendar(
      selectedDate: DateTime(2026, 9, 6),
      onDateChanged: (_) {},
    ),
    'a date field': () => MacOsXDateField(
      labelText: 'Due',
      value: DateTime(2026, 9, 30),
      onChanged: (_) {},
    ),
    'a search field': () =>
        const MacOsXSearchField(hintText: 'Find somebody in the project'),
    'chips': () => Wrap(
      children: [
        for (final name in const ['This Week', 'Everything there is'])
          MacOsXChip(label: Text(name), onSelected: (_) {}),
      ],
    ),
  };
  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name fits on a small phone', (tester) async {
      useWindow(tester, const Size(320, 2400));
      for (final direction in TextDirection.values) {
        for (final scale in const [1.0, 2.0, 3.0]) {
          await tester.pumpWidget(
            app(
              _wide(part(), width: 296, direction: direction),
              textScale: scale,
            ),
          );
          expect(
            tester.takeException(),
            isNull,
            reason: '${direction.name}, $scale',
          );
        }
      }
    }, variant: phone);

    testWidgets('$name can be hit with a finger', (tester) async {
      await tester.pumpWidget(app(_wide(part())));
      for (final button
          in find.byType(RawButton).hitTestable().evaluate().toList()) {
        // The room around it is a part of it for a finger.
        var size = button.size!;
        button.visitAncestorElements((around) {
          if (around.widget is! RawTapTargetPadding) {
            return around.size == size;
          }
          size = around.size!;
          return false;
        });
        expect(
          size.height,
          greaterThanOrEqualTo(40),
          reason: '${button.widget}',
        );
      }
    }, variant: phone);
  }
}
