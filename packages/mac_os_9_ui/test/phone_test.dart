// What the parts of a phone's page do.
import 'dart:ui' as ui;

import 'package:mac_os_9_ui/mac_os_9_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

const _icon = MacOs9Icon(MacOs9Icons.add);

Widget _wide(Widget child, {double width = 360, TextDirection? direction}) =>
    SizedBox(
      width: width,
      child: direction == null
          ? child
          : Directionality(textDirection: direction, child: child),
    );

void main() {
  useWholePixels();
  void press() {}

  group('the title bar of a page', () {
    testWidgets('goes back from a page that was opened', (tester) async {
      await tester.pumpWidget(
        MacOs9App(
          home: Builder(
            builder: (context) => Column(
              children: [
                const MacOs9AppBar(title: Text('Today')),
                MacOs9Button(
                  onPressed: () => Navigator.push(
                    context,
                    MacOs9PageRoute<void>(
                      builder: (_) => const Column(
                        children: [MacOs9AppBar(title: Text('A task'))],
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
      expect(tester.getSize(find.byType(MacOs9IconButton)), const Size(40, 40));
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
        const MacOs9App(
          home: Column(children: [MacOs9AppBar(title: Text('Today'))]),
        ),
      );
      final bar = tester.getRect(find.byType(MacOs9AppBar));
      expect((bar.top, bar.height), (0, 91));
      expect(tester.getRect(find.text('Today')).top, greaterThan(50));
      expect(
        tester.getSemantics(find.text('Today')),
        isSemantics(label: 'Today', isHeader: true),
      );
    }, variant: phone);
  });

  testWidgets('a page stays above the keyboard, without the places', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 800);
    await tester.pumpWidget(
      MacOs9App(
        home: MacOs9Scaffold(
          appBar: const MacOs9AppBar(title: Text('Chat')),
          body: const Align(
            alignment: Alignment.bottomCenter,
            child: MacOs9TextField(hintText: 'Message'),
          ),
          navigationBar: MacOs9NavigationBar(
            destinations: const [
              MacOs9Destination(icon: _icon, label: 'Today'),
              MacOs9Destination(icon: _icon, label: 'Chats'),
            ],
            selectedIndex: 1,
            onDestinationSelected: (_) {},
          ),
        ),
      ),
    );
    final field = find.byType(MacOs9TextField);
    final places = tester.getRect(find.byType(MacOs9NavigationBar));
    expect(places.bottom, 800);
    expect(tester.getRect(field).bottom, places.top);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(tester.getRect(field).bottom, 500);
    expect(find.byType(MacOs9NavigationBar), findsNothing);
    expect(tester.getRect(find.byType(MacOs9AppBar)).top, 0);
  }, variant: phone);

  group('the bar with the main pages', () {
    Widget bar(int first, {double width = 402}) => Kept<int>(
      first,
      width: width,
      (value, change) => MacOs9NavigationBar(
        destinations: const [
          MacOs9Destination(icon: _icon, label: 'Today', badge: '3'),
          MacOs9Destination(icon: _icon, label: 'Tasks'),
          MacOs9Destination(icon: _icon, label: 'Time'),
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
                of: find.byType(MacOs9NavigationBar),
                matching: find.byType(MacOs9Paint).first,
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

    testWidgets('has labels that fit with large pixels', (tester) async {
      addTearDown(tester.view.reset);
      for (final ratio in const [1.0, 3.0]) {
        tester.view
          ..devicePixelRatio = ratio
          ..physicalSize = const Size(402, 874) * ratio;
        await tester.pumpWidget(
          MacOs9App(
            theme: MacOs9ThemeData(pixelSize: 2),
            home: Align(
              alignment: Alignment.bottomCenter,
              child: MacOs9NavigationBar(
                destinations: const [
                  MacOs9Destination(icon: _icon, label: 'Today'),
                  MacOs9Destination(icon: _icon, label: 'Tasks'),
                  MacOs9Destination(icon: _icon, label: 'Projects'),
                  MacOs9Destination(icon: _icon, label: 'Chats'),
                  MacOs9Destination(icon: _icon, label: 'Time'),
                ],
                selectedIndex: 0,
                onDestinationSelected: (_) {},
              ),
            ),
          ),
        );
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.text('Projects'),
            matching: find.byType(RichText),
          ),
        );
        expect(paragraph.didExceedMaxLines, isFalse, reason: '$ratio');
        expect(
          paragraph.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(paragraph.size.width),
        );
      }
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
    testWidgets('opens with a press, and its checkbox checks', (tester) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 360,
            (value, change) => MacOs9List(
              semanticLabel: 'Plan',
              children: [
                MacOs9ListTile(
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
      final row = tester.getRect(find.byType(MacOs9ListTile));
      expect(row.height, 47);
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
            (value, change) => MacOs9ListTile(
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
  });

  testWidgets('a section has a heading, and a narrow one its end below', (
    tester,
  ) async {
    Widget header(double width) => app(
      _wide(
        width: width,
        const MacOs9SectionHeader(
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
    expect(tester.getRect(find.text('1 of 4 done')).right, 360);
    await tester.pumpWidget(header(110));
    expect(
      tester.getRect(find.text('1 of 4 done')).top,
      greaterThanOrEqualTo(tester.getRect(find.text("Today's plan")).bottom),
    );
  }, variant: phone);

  group('a switch', () {
    Widget kept({TextDirection direction = TextDirection.ltr}) => Kept<bool>(
      false,
      width: 66,
      (value, change) => Directionality(
        textDirection: direction,
        child: MacOs9Switch(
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
      await tester.tap(find.byType(MacOs9Switch));
      await tester.pumpAndSettle();
      expect(valueOf<bool>(tester), isTrue);
    }, variant: phone);

    for (final direction in TextDirection.values) {
      testWidgets('turns with a push to its end, ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(app(kept(direction: direction)));
        final to = direction == TextDirection.ltr ? 1.0 : -1.0;
        await tester.drag(find.byType(MacOs9Switch), Offset(-40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isFalse);
        await tester.drag(find.byType(MacOs9Switch), Offset(40 * to, 0));
        await tester.pumpAndSettle();
        expect(valueOf<bool>(tester), isTrue);
      }, variant: phone);
    }

    testWidgets('is there at once with Reduce Motion', (tester) async {
      await tester.pumpWidget(app(kept(), reduceMotion: true));
      await tester.tap(find.byType(MacOs9Switch));
      await tester.pump();
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);
      expect(valueOf<bool>(tester), isTrue);
    }, variant: phone);

    testWidgets('has signs that need no translation without words', (
      tester,
    ) async {
      await tester.pumpWidget(app(kept()));
      expect(
        find.descendant(
          of: find.byType(MacOs9Switch),
          matching: find.byType(RichText),
        ),
        findsNothing,
      );
      expect(tester.getSize(find.byType(MacOs9Switch)), const Size(66, 40));
    }, variant: phone);

    testWidgets('is as wide as its words need', (tester) async {
      Widget words(String on, String off) => app(
        Align(
          alignment: Alignment.topLeft,
          child: MacOs9Switch(
            value: true,
            onText: on,
            offText: off,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpWidget(words('On', 'Off'));
      expect(tester.getSize(find.byType(MacOs9Switch)), const Size(66, 40));
      await tester.pumpWidget(words('Включено', 'Выключено'));
      expect(
        tester.getSize(find.byType(MacOs9Switch)).width,
        greaterThan(tester.getSize(find.text('Выключено')).width + 32),
      );
    }, variant: phone);
  });

  testWidgets('a card is as high as what is in it', (tester) async {
    await tester.pumpWidget(
      app(
        _wide(
          const MacOs9Card(
            title: Text('Pin asks'),
            child: SizedBox(height: 100),
          ),
        ),
      ),
    );
    // The title, the space round the child and the child, and the lower frame
    // with its shadow.
    expect(
      tester.getSize(find.byType(MacOs9Card)).height,
      30 + 12 + 100 + 12 + 7,
    );
    expect(
      tester.getSemantics(find.text('Pin asks')),
      isSemantics(label: 'Pin asks', isHeader: true),
    );
  }, variant: phone);

  testWidgets('the face of a person is large in a list that opens', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        Kept<String>(
          'Maya Reed',
          width: 240,
          (value, change) => MacOs9Select<String>(
            semanticLabel: 'Assignee',
            items: [
              for (final name in const ['Maya Reed', 'Sam Ortiz'])
                MacOs9SelectItem(
                  value: name,
                  label: name,
                  icon: MacOs9Avatar(initials: name.substring(0, 1)),
                ),
            ],
            value: value,
            onChanged: change,
          ),
        ),
      ),
    );
    expect(tester.getSize(find.byType(MacOs9Select<String>)).height, 40);
    final face = tester.getRect(find.byType(MacOs9Avatar));
    expect((face.size, face.top), (const Size(28, 28), 6));
    await tester.tap(find.byType(MacOs9Select<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sam Ortiz'));
    await tester.pumpAndSettle();
    expect(valueOf<String>(tester), 'Sam Ortiz');
  }, variant: phone);

  group('a chip', () {
    testWidgets('is on or off', (tester) async {
      await tester.pumpWidget(
        app(
          Kept<bool>(
            false,
            width: 200,
            (value, change) => Align(
              child: MacOs9Chip(
                label: const Text('In Work'),
                selected: value,
                onSelected: change,
              ),
            ),
          ),
        ),
      );
      final off = tester.getSize(find.byType(MacOs9Chip));
      await tester.tap(find.text('In Work'));
      await tester.pump();
      expect(valueOf<bool>(tester), isTrue);
      expect(
        tester.getSize(find.byType(MacOs9Chip)).width,
        greaterThan(off.width),
      );
      expect(
        tester.getSemantics(find.text('In Work')),
        isSemantics(isButton: true, isSelected: true),
      );
    }, variant: both);

    testWidgets('is taken away by its cross', (tester) async {
      var gone = 0, pressed = 0;
      await tester.pumpWidget(
        app(
          MacOs9Chip(
            label: const Text('Field guide'),
            onPressed: () => pressed++,
            onDeleted: () => gone++,
          ),
        ),
      );
      await tester.tap(find.bySemanticsLabel('Delete Field guide'));
      expect((pressed, gone), (0, 1));
      await tester.tap(find.text('Field guide'));
      expect((pressed, gone), (1, 1));
    }, variant: both);
  });

  testWidgets('a search field is cleared by its button and by Escape', (
    tester,
  ) async {
    final heard = <String>[];
    await tester.pumpWidget(
      app(
        _wide(
          MacOs9SearchField(hintText: 'Find a task', onChanged: heard.add),
          width: 240,
        ),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'map');
    await tester.pump();
    final field = tester.getSize(find.byType(MacOs9SearchField));
    await tester.tap(find.bySemanticsLabel('Clear'));
    await tester.pump();
    expect(tester.getSize(find.byType(MacOs9SearchField)), field);
    expect(find.bySemanticsLabel('Clear'), findsNothing);
    await tester.enterText(find.byType(EditableText), 'map');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(heard, ['map', '', 'map', '']);
  }, variant: both);

  group('a message in a small window', () {
    Widget page({VoidCallback? undo}) => MacOs9App(
      home: Builder(
        builder: (context) => Center(
          child: MacOs9Button(
            onPressed: () => showMacOs9Toast(
              context,
              const Text('Print attendance sheets'),
              title: const Text('Task done'),
              actionLabel: undo == null ? null : const Text('Undo'),
              onAction: undo,
            ),
            child: const Text('Done'),
          ),
        ),
      ),
    );

    testWidgets('goes by itself', (tester) async {
      await tester.pumpWidget(page());
      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Task done'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('Task done'), findsNothing);
    }, variant: both);

    testWidgets('closes with its box', (tester) async {
      await tester.pumpWidget(page());
      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Task done'), findsNothing);
    }, variant: both);

    testWidgets('can be taken back', (tester) async {
      var undone = 0;
      await tester.pumpWidget(page(undo: () => undone++));
      await tester.tap(find.text('Done'));
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Task done'), findsNothing);
    }, variant: both);
  });

  group('a message', () {
    final at = DateTime(2026, 11, 20, 9, 14);

    testWidgets('is read with its sender and time', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 380,
            child: MacOs9ChatBubble(
              side: MacOs9ChatSide.incoming,
              sender: 'Quill',
              avatar: const MacOs9Avatar.agent(initials: 'Q'),
              text: 'Three plants have a newer name.',
              time: at,
            ),
          ),
        ),
      );
      expect(
        find.bySemanticsLabel(
          RegExp('Quill.*Three plants have a newer name.*9:14', dotAll: true),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('9:14'), findsOneWidget);
    }, variant: both);

    testWidgets('is at the end when it is yours', (tester) async {
      for (final direction in TextDirection.values) {
        for (final side in MacOs9ChatSide.values) {
          await tester.pumpWidget(
            app(
              Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 380,
                  child: MacOs9ChatBubble(side: side, text: 'Yes'),
                ),
              ),
            ),
          );
          final onRight = tester.getRect(find.text('Yes')).center.dx > 190;
          expect(
            onRight,
            (side == MacOs9ChatSide.outgoing) ==
                (direction == TextDirection.ltr),
            reason: '$direction $side',
          );
        }
      }
    }, variant: both);

    testWidgets('can be sent again when it failed', (tester) async {
      var again = 0;
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 380,
            child: MacOs9ChatBubble(
              side: MacOs9ChatSide.outgoing,
              text: 'Which one is on the map?',
              status: MacOs9ChatStatus.failed,
              onRetry: () => again++,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Try again'));
      expect(again, 1);
    }, variant: both);

    testWidgets('has one picture for several', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 380,
            child: Column(
              children: [
                for (final (text, position) in const [
                  ('One', MacOs9ChatRunPosition.first),
                  ('Two', MacOs9ChatRunPosition.last),
                ])
                  MacOs9ChatBubble(
                    side: MacOs9ChatSide.incoming,
                    sender: 'Quill',
                    avatar: const MacOs9Avatar.agent(initials: 'Q'),
                    text: text,
                    position: position,
                  ),
              ],
            ),
          ),
        ),
      );
      expect(
        tester.getRect(find.text('One')).left,
        tester.getRect(find.text('Two')).left,
      );
      expect(find.text('Quill'), findsOneWidget);
      expect(
        [
          for (final picture in tester.widgetList<Visibility>(
            find.byType(Visibility),
          ))
            picture.visible,
        ],
        [true, false],
      );
    }, variant: both);

    testWidgets('breaks a long text and fits with large letters', (
      tester,
    ) async {
      for (final scale in const [1.0, 2.0, 3.0]) {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 320,
              child: MacOs9ChatBubble(
                side: MacOs9ChatSide.incoming,
                sender: 'Somebody with a long name',
                avatar: const MacOs9Avatar(initials: 'SO'),
                text:
                    'Describe the pictures for the field guide. One line each.',
                time: at,
              ),
            ),
            textScale: scale,
          ),
        );
        expect(tester.takeException(), isNull, reason: '$scale');
        expect(
          tester.getRect(find.byType(MacOs9ChatBubble)).width,
          lessThanOrEqualTo(320),
        );
      }
    }, variant: both);
  });

  testWidgets('a face has the same colours for the same letters', (
    tester,
  ) async {
    Future<Set<Color>> groundsOf(List<String> names) async {
      final grounds = <Color>{};
      for (final name in names) {
        await tester.pumpWidget(
          app(RepaintBoundary(child: MacOs9Avatar(initials: name))),
        );
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find
              .ancestor(
                of: find.byType(MacOs9Avatar),
                matching: find.byType(RepaintBoundary),
              )
              .first,
        );
        await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          grounds.add(Color(data.getUint32((3 * image.width + 3) * 4)));
          image.dispose();
        });
      }
      return grounds;
    }

    expect(await groundsOf(['MR', 'SO', 'NH', 'IP', 'LS']), hasLength(5));
    expect(await groundsOf(['MR', 'MR']), hasLength(1));
  }, variant: desktop);

  testWidgets('a sign for work says its state, or nothing when it is written', (
    tester,
  ) async {
    final labels = <String>{};
    for (final state in MacOs9WorkState.values) {
      await tester.pumpWidget(app(MacOs9WorkMark(state: state)));
      labels.add(tester.getSemantics(find.byType(MacOs9WorkMark)).label);
      expect(tester.getSize(find.byType(MacOs9WorkMark)), const Size(16, 16));
    }
    expect(labels, hasLength(MacOs9WorkState.values.length));
    expect(labels, isNot(contains('')));
    await tester.pumpWidget(
      app(const MacOs9WorkMark(state: MacOs9WorkState.done, semanticLabel: '')),
    );
    expect(tester.getSemantics(find.byType(MacOs9WorkMark)).label, '');
  }, variant: both);

  group('every part fits', () {
    final search = TextEditingController(text: 'map');
    tearDownAll(search.dispose);
    final parts = <String, Widget Function()>{
      'bar': () => MacOs9AppBar(
        title: const Text('Proof the studio map'),
        leading: MacOs9IconButton(
          icon: _icon,
          semanticLabel: 'Back',
          onPressed: press,
        ),
        actions: [
          MacOs9IconButton(icon: _icon, semanticLabel: 'Add', onPressed: press),
        ],
      ),
      'places': () => MacOs9NavigationBar(
        destinations: const [
          MacOs9Destination(icon: _icon, label: 'Today', badge: '12'),
          MacOs9Destination(icon: _icon, label: 'Projects'),
          MacOs9Destination(icon: _icon, label: 'Chats'),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
      'row': () => MacOs9ListTile(
        title: const Text('Hang the signs in the courtyard'),
        description: const Text('Open studio, 22 November'),
        trailing: const MacOs9Avatar(initials: 'MR'),
        onSelectedChanged: (_) {},
        onPressed: press,
      ),
      'heading': () => const MacOs9SectionHeader(
        title: Text('Next Week'),
        trailing: Text('22 tasks'),
      ),
      'card': () => MacOs9Card(
        title: const Text('Pin asks a long question'),
        icon: _icon,
        child: MacOs9Button(
          icon: _icon,
          onPressed: press,
          child: const Text('Send Now'),
        ),
      ),
      'switch': () => MacOs9Switch(
        value: true,
        label: const Text('Visible to the client'),
        onChanged: (_) {},
      ),
      'search': () =>
          MacOs9SearchField(controller: search, labelText: 'Search'),
      'chip': () => MacOs9Chip(
        label: const Text('Due this week'),
        selected: true,
        onSelected: (_) {},
        onDeleted: press,
      ),
      'progress': () => const MacOs9ProgressBar(value: .4),
    };
    for (final MapEntry(key: name, value: build) in parts.entries) {
      testWidgets(name, (tester) async {
        for (final ratio in const [1.0, 1.5, 2.625, 3.0]) {
          tester.view
            ..devicePixelRatio = ratio
            ..physicalSize = Size(360 * ratio, 800 * ratio);
          for (final direction in TextDirection.values) {
            for (final scale in const [1.0, 2.0, 3.0]) {
              await tester.pumpWidget(
                app(
                  SingleChildScrollView(
                    child: _wide(build(), width: 320, direction: direction),
                  ),
                  textScale: scale,
                ),
              );
              expect(
                tester.takeException(),
                isNull,
                reason: '$ratio $direction $scale',
              );
            }
          }
        }
      }, variant: both);
    }
  });

  group('is the same picture on every screen', () {
    final picture = GlobalKey();
    Future<List<int>> draw(
      WidgetTester tester,
      Widget part,
      int width,
      int height,
      double ratio,
    ) async {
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
              child: Align(alignment: Alignment.topLeft, child: part),
            ),
          ),
        ),
      );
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
      'switch on': (66, 40, () => MacOs9Switch(value: true, onChanged: (_) {})),
      'switch off': (
        66,
        40,
        () => MacOs9Switch(value: false, onChanged: (_) {}),
      ),
      'icon button': (
        40,
        40,
        () => MacOs9IconButton(
          icon: _icon,
          semanticLabel: 'Add',
          onPressed: press,
        ),
      ),
      'row': (
        240,
        47,
        () => MacOs9ListTile(
          title: const Text('Hang the signs'),
          description: const Text('Open studio'),
          isSelected: true,
          onSelectedChanged: (_) {},
          onPressed: press,
        ),
      ),
      'title': (
        300,
        41,
        () => MacOs9AppBar(
          title: const Text('Today'),
          actions: [
            MacOs9IconButton(
              icon: _icon,
              semanticLabel: 'Add',
              onPressed: press,
            ),
          ],
        ),
      ),
      'places': (
        300,
        60,
        () => MacOs9NavigationBar(
          destinations: const [
            MacOs9Destination(icon: _icon, label: 'Today', badge: '3'),
            MacOs9Destination(icon: _icon, label: 'Tasks'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
        ),
      ),
      'chip on': (
        100,
        40,
        () => MacOs9Chip(
          label: const Text('In Work'),
          selected: true,
          onSelected: (_) {},
        ),
      ),
      'chip off': (
        110,
        40,
        () => MacOs9Chip(
          label: const Text('Needs You'),
          icon: _icon,
          onPressed: press,
        ),
      ),
      'person': (32, 32, () => const MacOs9Avatar(initials: 'MR')),
      'agent': (32, 32, () => const MacOs9Avatar.agent(initials: 'Q')),
      'small agent': (
        16,
        16,
        () => const MacOs9Avatar.agent(initials: 'Q', size: 16),
      ),
      'search field': (
        200,
        40,
        () => const MacOs9SearchField(hintText: 'Find a task'),
      ),
      'button with an icon': (
        160,
        40,
        () => MacOs9Button(
          icon: _icon,
          onPressed: press,
          child: const Text('New Task'),
        ),
      ),
      'card': (
        300,
        100,
        () => const MacOs9Card(
          title: Text('Pin asks'),
          child: SizedBox(height: 20),
        ),
      ),
      'message': (
        300,
        100,
        () => const MacOs9ChatBubble(
          side: MacOs9ChatSide.incoming,
          sender: 'Quill',
          avatar: MacOs9Avatar.agent(initials: 'Q'),
          text: 'Three plants have a newer name.',
        ),
      ),
      'message of your own': (
        240,
        100,
        () => const MacOs9ChatBubble(
          side: MacOs9ChatSide.outgoing,
          text: 'Describe the pictures. One line for each of them.',
        ),
      ),
      'progress': (120, 17, () => const MacOs9ProgressBar(value: .6)),
      'signs for work': (
        120,
        16,
        () => Row(
          children: [
            for (final state in MacOs9WorkState.values)
              MacOs9WorkMark(state: state),
          ],
        ),
      ),
    };
    for (final MapEntry(key: name, value: (width, height, build))
        in parts.entries) {
      testWidgets(name, (tester) async {
        final one = await draw(tester, build(), width, height, 1);
        for (final ratio in const [2.0, 3.0, 4.0]) {
          final block = ratio.round();
          final other = await draw(tester, build(), width, height, ratio);
          final wrong = <String>[
            for (var y = 0; y < height * block; y++)
              for (var x = 0; x < width * block; x++)
                if (other[y * width * block + x] !=
                    one[(y ~/ block) * width + x ~/ block])
                  '$x,$y',
          ];
          expect(wrong, isEmpty, reason: '$name at $ratio: ${wrong.length}');
        }
      }, variant: phone);
    }
  });
}
