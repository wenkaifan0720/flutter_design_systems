// What the parts of a phone's page do.
import 'dart:ui' as ui;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

const _icon = Win95Icon(Win95Icons.add);

Widget _wide(Widget child, {double width = 360, TextDirection? direction}) =>
    SizedBox(
      width: width,
      child: direction == null
          ? child
          : Directionality(textDirection: direction, child: child),
    );

void main() {
  for (final year in Win95Year.values) {
    testWidgets('the bar of a page has a title of the year ${year.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        Win95App(
          theme: Win95ThemeData(year: year),
          home: const Column(children: [Win95AppBar(title: Text('Today'))]),
        ),
      );
      // One colour and the line below it, or a step for each colour between two.
      final plain = paintsExactlyCountTimes(#drawRect, 2);
      expect(
        find
            .descendant(
              of: find.byType(Win95AppBar),
              matching: find.byType(Win95Paint),
            )
            .first,
        year == Win95Year.y1995 ? plain : isNot(plain),
      );
    });
  }

  useWholePixels();
  void press() {}

  group('the title bar of a page', () {
    testWidgets('goes back from a page that was opened', (tester) async {
      await tester.pumpWidget(
        Win95App(
          home: Builder(
            builder: (context) => Column(
              children: [
                const Win95AppBar(title: Text('Today')),
                Win95Button(
                  onPressed: () => Navigator.push(
                    context,
                    Win95PageRoute<void>(
                      builder: (_) => const Column(
                        children: [Win95AppBar(title: Text('A task'))],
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
      expect(tester.getSize(find.byType(Win95IconButton)), const Size(40, 40));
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
        const Win95App(
          home: Column(children: [Win95AppBar(title: Text('Today'))]),
        ),
      );
      final bar = tester.getRect(find.byType(Win95AppBar));
      expect((bar.top, bar.height), (0, 94));
      expect(tester.getRect(find.text('Today')).top, greaterThan(50));
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
    }, variant: phone);
  });

  group('the bar with the main pages', () {
    Widget bar(int first, {double width = 402}) => Kept<int>(
      first,
      width: width,
      (value, change) => Win95NavigationBar(
        destinations: const [
          Win95Destination(icon: _icon, label: 'Today', badge: '3'),
          Win95Destination(icon: _icon, label: 'Tasks'),
          Win95Destination(icon: _icon, label: 'Time'),
        ],
        selectedIndex: value,
        onDestinationSelected: change,
      ),
    );

    testWidgets('goes to the one that is pressed', (tester) async {
      await tester.pumpWidget(app(bar(0)));
      expect(
        tester
            .getSize(
              find.descendant(
                of: find.byType(Win95NavigationBar),
                matching: find.byType(Win95Paint).first,
              ),
            )
            .width,
        402,
        reason: 'the line above reaches from edge to edge',
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Today, 3'))),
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

    testWidgets('has labels of one size that fit, with any text size and any '
        'size of a pixel', (tester) async {
      for (final (scale, width, pixels) in const [
        (1.0, 402.0, 1.0),
        (2.0, 320.0, 1.0),
        (3.0, 402.0, 1.0),
        (1.0, 241.0, 2.0),
      ]) {
        tester.view.devicePixelRatio = pixels > 1 ? 3 : 1;
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          app(
            Win95Theme(
              data: Win95ThemeData(pixelSize: pixels),
              child: bar(0, width: width),
            ),
            textScale: scale,
          ),
        );
        final sizes = {
          for (final label in const ['Today', 'Tasks', 'Time'])
            tester.getSize(find.text(label)).height,
        };
        expect(sizes, hasLength(1), reason: '$scale');
        expect(
          tester.getRect(find.text('3')).bottom,
          lessThanOrEqualTo(tester.getRect(find.text('Today')).top),
          reason: 'the number is clear of the name at $scale',
        );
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
    testWidgets('opens with a press, and its checkbox checks', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 360,
            (value, change) => Win95List(
              semanticLabel: 'Plan',
              children: [
                Win95ListTile(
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
      final row = tester.getRect(find.byType(Win95ListTile));
      expect(row.height, 45);
      await tester.tapAt(row.centerLeft + const Offset(36, 0));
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
            (value, change) => Win95ListTile(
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
    }, variant: phone);

    testWidgets('has the colours of a selection while it is pressed', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          _wide(
            Win95ListTile(
              title: const Text('Hang the signs'),
              description: const Text('Open studio'),
              onPressed: press,
            ),
          ),
        ),
      );
      Color ink(String words) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(words),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style!
          .color!;
      const c = Win95Colors.light();
      expect(
        (ink('Hang the signs'), ink('Open studio')),
        (c.fieldText, c.secondaryText),
      );
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(Win95ListTile)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        (ink('Hang the signs'), ink('Open studio')),
        (c.onSelection, c.onSelection),
      );
      await finger.up();
      await tester.pumpAndSettle();
      expect(ink('Hang the signs'), c.fieldText);
    }, variant: phone);
  });

  testWidgets('a section has a heading, and a narrow one its end below', (
    tester,
  ) async {
    Widget header(double width) => app(
      _wide(
        width: width,
        const Win95SectionHeader(
          title: Text("Today's plan"),
          trailing: Text('1 of 4 done'),
        ),
      ),
    );
    await tester.pumpWidget(header(360));
    expect(
      tester.getSemantics(find.text("Today's plan")),
      isSemantics(label: "Today's plan", isHeader: true),
    );
    expect(tester.getRect(find.text('1 of 4 done')).right, 358);
    await tester.pumpWidget(header(110));
    expect(
      tester.getRect(find.text('1 of 4 done')).top,
      greaterThanOrEqualTo(tester.getRect(find.text("Today's plan")).bottom),
    );
  }, variant: phone);

  testWidgets('a menu stays clear of the edge', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.topRight,
          child: Win95Menu(
            entries: [
              Win95MenuEntry(label: '&Remove from the list', onPressed: () {}),
            ],
            builder: (context, menu) => Win95IconButton(
              icon: const Win95Icon(Win95Icons.more),
              semanticLabel: 'More',
              onPressed: menu.toggle,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(Win95IconButton));
    await tester.pumpAndSettle();
    // The row is 3 pixels within the edge of the menu.
    final row = find.ancestor(
      of: find.text('Remove from the list'),
      matching: find.byWidgetPredicate(
        (widget) => '${widget.runtimeType}' == 'RawMenuRow',
      ),
    );
    expect(tester.getRect(row).right, 402 - 8 - 3);
  }, variant: phone);

  testWidgets(
    'no letter is underlined for a finger',
    (tester) async {
      await tester.pumpWidget(app(const Win95AccessText('&Apply')));
      final words = tester.renderObject(find.byType(Win95AccessText));
      defaultTargetPlatform == TargetPlatform.windows
          ? expect(words, paints..rect())
          : expect(words, isNot(paints..rect()));
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );

  group('a switch', () {
    Widget kept({TextDirection direction = TextDirection.ltr}) => Kept<bool>(
      false,
      width: 62,
      (value, change) => Directionality(
        textDirection: direction,
        child: Win95Switch(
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
      await tester.tap(find.byType(Win95Switch));
      await tester.pumpAndSettle();
      expect(valueOf<bool>(tester), isTrue);
    }, variant: phone);

    for (final direction in TextDirection.values) {
      testWidgets('turns with a push to its end, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(app(kept(direction: direction)));
        final to = direction == TextDirection.ltr ? 1.0 : -1.0;
        await tester.drag(find.byType(Win95Switch), Offset(-40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isFalse);
        await tester.drag(find.byType(Win95Switch), Offset(40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isTrue);
      }, variant: phone);
    }

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(app(kept(), reduceMotion: true));
      await tester.tap(find.byType(Win95Switch));
      await tester.pump();
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(valueOf<bool>(tester), isTrue);
    }, variant: phone);

    testWidgets('is as wide as its words need', (tester) async {
      Widget words(String on, String off) => app(
        Align(
          alignment: Alignment.topLeft,
          child: Win95Switch(
            value: true,
            onText: on,
            offText: off,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpWidget(words('On', 'Off'));
      expect(tester.getSize(find.byType(Win95Switch)), const Size(62, 40));
      await tester.pumpWidget(words('Включено', 'Выключено'));
      expect(
        tester.getSize(find.byType(Win95Switch)).width,
        greaterThan(tester.getSize(find.text('Выключено')).width + 32),
      );
    }, variant: phone);
  });

  testWidgets('a card is as high as what is in it', (tester) async {
    await tester.pumpWidget(
      app(
        _wide(
          const Win95Card(
            title: Text('Pin asks'),
            trailing: Text('9:53 AM'),
            child: SizedBox(height: 100),
          ),
        ),
      ),
    );
    // Its edges, the title, a line, the space round the child and the child.
    expect(
      tester.getSize(find.byType(Win95Card)).height,
      3 + 26 + 1 + 7 + 100 + 7 + 3,
    );
    expect(find.text('9:53 AM'), findsOneWidget);
  }, variant: phone);

  testWidgets('a list shows a picture before the text, closed and open', (
    tester,
  ) async {
    Widget picture(String name) => SizedBox.square(
      key: ValueKey(name),
      dimension: 28,
      child: const ColoredBox(color: Color(0xFF800080)),
    );
    await tester.pumpWidget(
      app(
        Kept<String>(
          'maya',
          width: 240,
          (value, change) => Win95Select<String>(
            semanticLabel: 'Assignee',
            items: [
              Win95SelectItem(
                value: 'maya',
                label: 'Maya Reed',
                icon: picture('maya'),
              ),
              Win95SelectItem(
                value: 'sam',
                label: 'Sam Ortiz',
                icon: picture('sam'),
              ),
            ],
            value: value,
            onChanged: change,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(Win95Select<String>)).height, 40);
    final inField = tester.getRect(find.byKey(const ValueKey('maya')));
    expect((inField.top, inField.left), (6, 6));
    final words = tester.getRect(find.text('Maya Reed')).left;
    await tester.tap(find.byType(Win95Select<String>));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Sam Ortiz')).left, closeTo(words, 1));
    await tester.tap(find.text('Sam Ortiz'));
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'sam');
    expect(find.byKey(const ValueKey('sam')), findsOneWidget);
  }, variant: phone);

  group('is the same picture on every screen', () {
    final picture = GlobalKey();
    Future<List<int>> draw(
      WidgetTester tester,
      Widget part,
      int width,
      int height,
      double ratio, {
      String? press,
    }) async {
      final block = ratio.round();
      tester.view
        ..physicalSize = Size(width * block + 100, height * block + 100)
        ..devicePixelRatio = ratio;
      await tester.pumpWidget(
        RepaintBoundary(
          key: picture,
          child: app(
            SizedBox(
              width: width * block / ratio,
              height: height * block / ratio,
              child: ColoredBox(
                color: const Win95Colors.light().face,
                child: Align(alignment: Alignment.topLeft, child: part),
              ),
            ),
          ),
        ),
      );
      if (press != null) await tester.tap(find.text(press));
      await tester.pumpAndSettle();
      return (await tester.runAsync(() async {
        final boundary =
            picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: ratio);
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final seen = <int>[
          for (var y = 0; y < height * block; y++)
            for (var x = 0; x < width * block; x++)
              data.getUint32((y * image.width + x) * 4),
        ];
        image.dispose();
        return seen;
      }))!;
    }

    final parts = <String, (int, int, Widget Function())>{
      'switch on': (62, 40, () => Win95Switch(value: true, onChanged: (_) {})),
      'switch off': (
        62,
        40,
        () => Win95Switch(value: false, onChanged: (_) {}),
      ),
      'icon button': (
        40,
        40,
        () => Win95IconButton(
          icon: _icon,
          semanticLabel: 'Add',
          onPressed: press,
        ),
      ),
      'checkbox': (
        120,
        40,
        () => Win95Checkbox(
          value: true,
          label: const Text('Remind me'),
          onChanged: (_) {},
        ),
      ),
      'radio button': (
        120,
        40,
        () => Win95Radio<int>(
          value: 1,
          groupValue: 1,
          label: const Text('High'),
          onChanged: (_) {},
        ),
      ),
      'row': (
        240,
        45,
        () => Win95ListTile(
          title: const Text('Hang the signs'),
          description: const Text('Open studio'),
          isSelected: true,
          onSelectedChanged: (_) {},
          onPressed: press,
        ),
      ),
      'bar': (
        300,
        56,
        () => Win95NavigationBar(
          destinations: const [
            Win95Destination(icon: _icon, label: 'Today', badge: '3'),
            Win95Destination(icon: _icon, label: 'Tasks'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
      'chip on': (
        100,
        40,
        () => Win95Chip(
          label: const Text('In work'),
          selected: true,
          onSelected: (_) {},
        ),
      ),
      'chip off': (
        100,
        40,
        () => Win95Chip(
          label: const Text('Needs you'),
          icon: _icon,
          onPressed: press,
        ),
      ),
      'person': (32, 32, () => const Win95Avatar(initials: 'MR')),
      'agent': (32, 32, () => const Win95Avatar.agent(initials: 'Q')),
      'search field': (
        200,
        40,
        () => const Win95SearchField(hintText: 'Find a task'),
      ),
      'link': (
        60,
        40,
        () => Win95Link(onPressed: press, child: const Text('Undo')),
      ),
      'button with an icon': (
        160,
        40,
        () => Win95Button(
          icon: _icon,
          onPressed: press,
          child: const Text('New task'),
        ),
      ),
      'message': (
        300,
        100,
        () => const Win95ChatBubble(
          side: Win95ChatSide.incoming,
          sender: 'Quill',
          avatar: Win95Avatar.agent(initials: 'Q'),
          text: 'Three plants have a newer name.',
        ),
      ),
      'message of your own': (
        240,
        100,
        () => const Win95ChatBubble(
          side: Win95ChatSide.outgoing,
          text: 'Describe the pictures. One line for each of them.',
        ),
      ),
      'placeholders': (
        140,
        60,
        () => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Win95Skeleton.text(width: 120),
            Win95Skeleton(width: 33, height: 33),
          ],
        ),
      ),
      'empty page': (
        300,
        200,
        () => Win95StatusView(
          picture: const SizedBox(width: 33, height: 33),
          title: const Text('No tasks yet'),
          message: const Text(
            'What has to happen before the market opens on December 5?',
          ),
          actions: [
            Win95Button(onPressed: press, child: const Text('New Task')),
          ],
        ),
      ),
      'steps': (
        300,
        60,
        () => const Win95StepProgress(
          steps: ['Name', 'Who works on it?', 'Dates', 'Budget'],
          currentStep: 1,
        ),
      ),
      'signs for work': (
        120,
        16,
        () => Row(
          children: [
            for (final state in Win95WorkState.values)
              Win95WorkMark(state: state),
          ],
        ),
      ),
      'chart': (
        300,
        170,
        () => const Win95BarChart(
          semanticLabel: 'Hours',
          categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
          values: [2.5, 3, 3.5, 4, 2.75, null],
          highlighted: 4,
        ),
      ),
      'menu with a banner': (
        300,
        230,
        () => Win95Menu(
          banner: const Text('Stint'),
          entries: [
            Win95MenuEntry(label: 'New task', icon: _icon, onPressed: press),
            const Win95MenuEntry(
              label: 'Projects',
              icon: _icon,
              children: [Win95MenuEntry(label: 'One')],
            ),
            const Win95MenuEntry.divider(),
            Win95MenuEntry(
              label: 'Agents',
              icon: _icon,
              shortcut: '2 at work',
              onPressed: press,
            ),
          ],
          builder: (context, anchor) =>
              Win95Button(onPressed: anchor.toggle, child: const Text('Start')),
        ),
      ),
    };
    const pressed = {'menu with a banner': 'Start'};
    for (final MapEntry(key: name, value: (width, height, build))
        in parts.entries) {
      testWidgets(name, (tester) async {
        final open = pressed[name];
        final one = await draw(tester, build(), width, height, 1, press: open);
        for (final ratio in const [2.0, 3.0, 4.0]) {
          final block = ratio.round();
          // A menu that is still open would close.
          await tester.pumpWidget(const SizedBox());
          final other = await draw(
            tester,
            build(),
            width,
            height,
            ratio,
            press: open,
          );
          final wrong = <String>[
            for (var y = 0; y < height * block; y++)
              for (var x = 0; x < width * block; x++)
                if (other[y * width * block + x] !=
                    one[(y ~/ block) * width + x ~/ block])
                  '$x,$y',
          ];
          expect(wrong, isEmpty, reason: '$name at $ratio: ${wrong.length}');
        }
        // Where the letters have no soft rim on the computer that tests, either.
      }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
    }
  });
}
