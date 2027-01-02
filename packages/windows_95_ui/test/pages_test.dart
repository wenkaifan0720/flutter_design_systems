// What a phone's pages are made of: the menu with a banner, the sheet, messages,
// and what a page shows while it loads, when it is empty and in several steps.
import 'dart:ui' as ui;

import 'package:windows_95_ui/windows_95_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

const _icon = Win95Icon(Win95Icons.add);

void main() {
  useWholePixels();

  void useWindow(WidgetTester tester, Size size) =>
      tester.view.physicalSize = size;

  group('a menu with a banner', () {
    Widget menu(List<String> heard, {TextDirection? direction}) =>
        Directionality(
          textDirection: direction ?? TextDirection.ltr,
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Win95Menu(
              banner: const Text('Stint'),
              entries: [
                Win95MenuEntry(
                  label: '&New task',
                  icon: _icon,
                  onPressed: () => heard.add('new'),
                ),
                Win95MenuEntry(
                  label: '&Projects',
                  icon: _icon,
                  children: [
                    Win95MenuEntry(
                      label: '&Open studio',
                      icon: _icon,
                      onPressed: () => heard.add('studio'),
                    ),
                  ],
                ),
                const Win95MenuEntry.divider(),
                Win95MenuEntry(
                  label: '&Settings',
                  icon: _icon,
                  onPressed: () => heard.add('settings'),
                ),
              ],
              builder: (context, anchor) => Win95Button(
                onPressed: anchor.toggle,
                child: const Text('Start'),
              ),
            ),
          ),
        );

    Rect rowOf(WidgetTester tester, String words) => tester.getRect(
      find
          .ancestor(of: find.text(words), matching: find.byType(Win95Paint))
          .first,
    );

    testWidgets('has large rows', (tester) async {
      await tester.pumpWidget(app(menu([])));
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      final touched = defaultTargetPlatform == TargetPlatform.android;
      expect(rowOf(tester, 'Settings').height, touched ? 52 : 36);
      expect(
        rowOf(tester, 'Settings').top - rowOf(tester, 'Projects').bottom,
        8,
        reason: 'the line between them',
      );
      expect(find.text('Stint'), findsOneWidget);
    }, variant: both);

    testWidgets('closes with a command in a submenu', (tester) async {
      final heard = <String>[];
      await tester.pumpWidget(app(menu(heard)));
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projects'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Open studio'));
      await tester.pumpAndSettle();
      expect(heard, ['studio']);
      expect(find.text('Open studio'), findsNothing);
      expect(find.text('Settings'), findsNothing);
    }, variant: both);

    testWidgets('can be used with the keys', (tester) async {
      final heard = <String>[];
      await tester.pumpWidget(app(menu(heard)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyP);
      await tester.pumpAndSettle();
      expect(find.text('Open studio'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Open studio'), findsNothing);
      expect(find.text('Settings'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.pumpAndSettle();
      expect(heard, ['settings']);
      expect(find.text('Settings'), findsNothing);
    }, variant: desktop);

    testWidgets('leaves the letters to an open submenu', (tester) async {
      final heard = <String>[];
      await tester.pumpWidget(app(menu(heard)));
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Projects'));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyS);
      await tester.pumpAndSettle();
      expect(heard, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyO);
      await tester.pumpAndSettle();
      expect(heard, ['studio']);
    }, variant: desktop);

    testWidgets('has its banner at the start', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(app(menu([], direction: direction)));
        await tester.tap(find.text('Start'));
        await tester.pumpAndSettle();
        final banner = tester.getRect(find.text('Stint')).center.dx;
        final words = tester.getRect(find.text('Settings')).center.dx;
        expect(
          banner < words,
          direction == TextDirection.ltr,
          reason: '$direction',
        );
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: both);

    testWidgets('closes with a press beside it, which does nothing else', (
      tester,
    ) async {
      var pressed = 0;
      await tester.pumpWidget(
        app(
          Stack(
            children: [
              menu([]),
              Align(
                alignment: Alignment.topRight,
                child: Win95Button(
                  onPressed: () => pressed++,
                  child: const Text('Add'),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Start'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsNothing);
      expect(pressed, 0);
    }, variant: phone);
  });

  testWidgets('the menu of a navigation bar takes the place of the page', (
    tester,
  ) async {
    final heard = <String>[];
    useWindow(tester, const Size(402, 874));
    await tester.pumpWidget(
      app(
        Align(
          alignment: Alignment.bottomCenter,
          child: Win95NavigationBar(
            menu: Win95NavigationMenu(
              icon: _icon,
              label: 'Start',
              banner: const Text('Stint'),
              entries: [
                Win95MenuEntry(
                  label: 'Settings',
                  icon: _icon,
                  onPressed: () => heard.add('settings'),
                ),
              ],
            ),
            destinations: const [
              Win95Destination(icon: _icon, label: 'Today'),
              Win95Destination(icon: _icon, label: 'Tasks'),
            ],
            selectedIndex: 0,
            onDestinationSelected: (index) => heard.add('$index'),
          ),
        ),
      ),
    );
    FontWeight? weightOf(String label) => tester
        .widget<RichText>(
          find.descendant(
            of: find.text(label),
            matching: find.byType(RichText),
          ),
        )
        .text
        .style!
        .fontWeight;
    expect(
      (weightOf('Start'), weightOf('Today')),
      (FontWeight.w400, FontWeight.w700),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    expect(
      (weightOf('Start'), weightOf('Today')),
      (FontWeight.w700, FontWeight.w400),
      reason: 'one button is pressed at a time',
    );
    // To a screen reader the page is still the current one.
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('^Today'))),
      isSemantics(isSelected: true),
    );
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(heard, ['settings']);
    expect(weightOf('Today'), FontWeight.w700);
  }, variant: phone);

  group('a sheet', () {
    Future<void> open(
      WidgetTester tester, {
      List<double>? snapSizes,
      bool dismissible = true,
      ValueChanged<String?>? onClosed,
    }) async {
      await tester.pumpWidget(
        Win95App(
          home: Builder(
            builder: (context) => Align(
              alignment: Alignment.topLeft,
              child: Win95Button(
                onPressed: () async {
                  final value = await showWin95BottomSheet<String>(
                    context: context,
                    title: const Text('Choose days'),
                    snapSizes: snapSizes,
                    barrierDismissible: dismissible,
                    actions: [
                      Builder(
                        builder: (context) => Win95Button(
                          isDefault: true,
                          onPressed: () => Navigator.pop(context, 'chosen'),
                          child: const Text('OK'),
                        ),
                      ),
                    ],
                    builder: (context) => const SizedBox(
                      height: 200,
                      child: Win95Text('What is in it'),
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
      await tester.pumpAndSettle();
      expect(find.text('What is in it'), findsOneWidget);
    }

    testWidgets('comes from the bottom and returns what it is closed with', (
      tester,
    ) async {
      useWindow(tester, const Size(402, 874));
      String? closed;
      await open(tester, onClosed: (value) => closed = value);
      final sheet = tester.getRect(find.byType(Win95Sheet));
      expect((sheet.left, sheet.width, sheet.bottom), (0, 402, 874));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(closed, 'chosen');
      expect(find.byType(Win95Sheet), findsNothing);
    }, variant: phone);

    for (final way in const ['its button', 'a press beside it', 'a drag']) {
      testWidgets('closes with $way', (tester) async {
        useWindow(tester, const Size(402, 874));
        var closed = 0;
        await open(tester, onClosed: (_) => closed++);
        switch (way) {
          case 'its button':
            await tester.tap(find.bySemanticsLabel('Close'));
          case 'a press beside it':
            await tester.tapAt(const Offset(200, 100));
          case _:
            await tester.fling(
              find.text('Choose days'),
              const Offset(0, 300),
              1500,
            );
        }
        await tester.pumpAndSettle();
        expect(find.byType(Win95Sheet), findsNothing);
        expect(closed, 1);
      }, variant: phone);
    }

    testWidgets('closes with Escape', (tester) async {
      await open(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(Win95Sheet), findsNothing);
    }, variant: both);

    testWidgets('stays open when it must be answered', (tester) async {
      useWindow(tester, const Size(402, 874));
      await open(tester, dismissible: false);
      await tester.tapAt(const Offset(200, 100));
      await tester.pumpAndSettle();
      expect(find.byType(Win95Sheet), findsOneWidget);
    }, variant: phone);

    testWidgets('is dragged from one height to the next', (tester) async {
      useWindow(tester, const Size(402, 874));
      await open(tester, snapSizes: const [.5, 1]);
      final half = tester.getRect(find.byType(Win95Sheet)).top;
      expect(half, closeTo(874 / 2, 1));
      await tester.drag(find.text('Choose days'), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byType(Win95Sheet)).top, lessThan(60));
    }, variant: phone);

    testWidgets('is a dialog in the middle of a wide window', (tester) async {
      useWindow(tester, const Size(1000, 800));
      await open(tester);
      final sheet = tester.getRect(find.byType(Win95Sheet));
      expect(sheet.center.dx, closeTo(500, 1));
      expect(sheet.center.dy, closeTo(400, 1));
      expect(
        tester.getSemantics(find.text('Choose days')),
        isSemantics(label: 'Choose days', isHeader: true, namesRoute: true),
      );
    }, variant: both);

    testWidgets('leaves the page its colours between the dots', (tester) async {
      useWindow(tester, const Size(402, 874));
      const ground = Color(0xFF008080);
      final picture = GlobalKey();
      late BuildContext page;
      await tester.pumpWidget(
        RepaintBoundary(
          key: picture,
          child: Win95App(
            home: Builder(
              builder: (context) {
                page = context;
                return const ColoredBox(color: ground);
              },
            ),
          ),
        ),
      );
      showWin95BottomSheet<void>(
        context: page,
        builder: (context) => const SizedBox(height: 200),
      ).ignore();
      await tester.pumpAndSettle();
      final colours = (await tester.runAsync(() async {
        final boundary =
            picture.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        final image = await boundary.toImage();
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        final seen = <int>[
          for (var y = 100; y < 104; y++)
            for (var x = 100; x < 104; x++)
              data.getUint32((y * image.width + x) * 4),
        ];
        image.dispose();
        return seen;
      }))!;
      const dot = 0x000000FF, free = 0x008080FF;
      expect(colours, [
        free, dot, free, dot, //
        dot, free, dot, free,
        free, dot, free, dot,
        dot, free, dot, free,
      ]);
    }, variant: phone);
  });

  group('a message', () {
    final at = DateTime(2026, 11, 20, 9, 14);

    testWidgets('is read with its sender and time', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 380,
            child: Win95ChatBubble(
              side: Win95ChatSide.incoming,
              sender: 'Quill',
              avatar: const Win95Avatar.agent(initials: 'Q'),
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
        for (final side in Win95ChatSide.values) {
          await tester.pumpWidget(
            app(
              Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 380,
                  child: Win95ChatBubble(side: side, text: 'Yes'),
                ),
              ),
            ),
          );
          final onRight = tester.getRect(find.text('Yes')).center.dx > 190;
          expect(
            onRight,
            (side == Win95ChatSide.outgoing) ==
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
            child: Win95ChatBubble(
              side: Win95ChatSide.outgoing,
              text: 'Which one is on the map?',
              status: Win95ChatStatus.failed,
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
                  ('One', Win95ChatRunPosition.first),
                  ('Two', Win95ChatRunPosition.last),
                ])
                  Win95ChatBubble(
                    side: Win95ChatSide.incoming,
                    sender: 'Quill',
                    avatar: const Win95Avatar.agent(initials: 'Q'),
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
              child: Win95ChatBubble(
                side: Win95ChatSide.incoming,
                sender: 'Somebody with a long name',
                avatar: const Win95Avatar(initials: 'SO'),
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
          tester.getRect(find.byType(Win95ChatBubble)).width,
          lessThanOrEqualTo(320),
        );
      }
    }, variant: both);
  });

  group('a chart', () {
    Widget chart({
      ValueChanged<int?>? onActive,
      VoidCallback? onTable,
      TextDirection direction = TextDirection.ltr,
      double textScale = 1,
    }) => app(
      textScale: textScale,
      Directionality(
        textDirection: direction,
        child: SizedBox(
          width: 360,
          child: Win95BarChart(
            semanticLabel: 'Hours this week',
            categories: const ['Mon', 'Tue', 'Wed'],
            values: const [2, 4, null],
            highlighted: 1,
            valueFormat: const Win95ChartValueFormat(suffix: ' h'),
            onActiveChanged: onActive,
            onShowTable: onTable,
            autofocus: true,
          ),
        ),
      ),
    );

    testWidgets('says what it shows', (tester) async {
      await tester.pumpWidget(chart());
      expect(find.bySemanticsLabel(RegExp('Hours this week')), findsOneWidget);
      expect(find.text('2 h'), findsOneWidget);
      expect(find.text('4 h'), findsOneWidget);
      expect(
        tester.getRect(find.text('4 h')).top,
        lessThan(tester.getRect(find.text('2 h')).top),
      );
    }, variant: both);

    testWidgets('draws no line through a value', (tester) async {
      for (final direction in TextDirection.values) {
        final key = GlobalKey();
        await tester.pumpWidget(
          app(
            Directionality(
              textDirection: direction,
              child: RepaintBoundary(
                key: key,
                child: const SizedBox(
                  width: 360,
                  child: Win95BarChart(
                    semanticLabel: 'Hours',
                    categories: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                    values: [2.5, 3, 3.5, 4, null],
                  ),
                ),
              ),
            ),
          ),
        );
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final line = Win95Theme.of(key.currentContext!).colors.shadow;
        final (width, bytes) = (await tester.runAsync(() async {
          final image = await boundary.toImage();
          final data = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final width = image.width;
          image.dispose();
          return (width, data!.buffer.asUint8List());
        }))!;
        final origin = tester.getTopLeft(find.byKey(key));
        bool isLine(int x, int y) {
          final at = (y * width + x) * 4;
          return Color.fromARGB(
                bytes[at + 3],
                bytes[at],
                bytes[at + 1],
                bytes[at + 2],
              ) ==
              line;
        }

        var lines = 0;
        for (var i = 0; i < bytes.length ~/ 4; i++) {
          // The frame has the same colour.
          final x = i % width, y = i ~/ width;
          if (x > 3 && x < width - 3 && y > 3 && isLine(x, y)) lines++;
        }
        expect(lines, greaterThan(300), reason: 'The chart has lines.');
        for (final value in ['2.5', '3', '3.5', '4']) {
          final words = tester.getRect(find.text(value)).shift(-origin);
          for (var y = words.top.ceil(); y < words.bottom; y++) {
            for (var x = words.left.ceil(); x < words.right; x++) {
              expect(
                isLine(x, y),
                isFalse,
                reason: '$value has a line at $x, $y, $direction',
              );
            }
          }
        }
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: both);

    testWidgets('is read with the arrow keys, from the start', (tester) async {
      for (final direction in TextDirection.values) {
        final seen = <int?>[];
        await tester.pumpWidget(
          chart(onActive: seen.add, direction: direction),
        );
        await tester.pump();
        final next = direction == TextDirection.ltr
            ? LogicalKeyboardKey.arrowRight
            : LogicalKeyboardKey.arrowLeft;
        await tester.sendKeyEvent(next);
        await tester.pump();
        await tester.sendKeyEvent(next);
        await tester.pump();
        expect(seen, [0, 1], reason: '$direction');
        expect(
          tester.getRect(find.text('Mon')).center.dx <
              tester.getRect(find.text('Tue')).center.dx,
          direction == TextDirection.ltr,
        );
        await tester.pumpWidget(const SizedBox());
      }
    }, variant: desktop);

    testWidgets('tells which column a finger is on', (tester) async {
      final seen = <int?>[];
      await tester.pumpWidget(chart(onActive: seen.add));
      await tester.tapAt(
        tester.getRect(find.text('Tue')).topCenter - const Offset(0, 40),
      );
      await tester.pump();
      expect(seen.first, 1);
    }, variant: phone);

    testWidgets('writes only as many names as have room', (tester) async {
      const months = [
        ...['January', 'February', 'March', 'April', 'May', 'June', 'July'],
        ...['August', 'September', 'October', 'November', 'December'],
      ];
      for (final width in [240.0, 480.0, 960.0]) {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: width,
              child: Win95BarChart(
                semanticLabel: 'Hours',
                categories: months,
                values: [for (final name in months) name.length.toDouble()],
              ),
            ),
          ),
        );
        final written = [
          for (final name in months)
            if (find.text(name).evaluate().isNotEmpty)
              tester.getRect(find.text(name)),
        ];
        expect(written.length, width == 960 ? 12 : lessThan(12));
        for (var i = 1; i < written.length; i++) {
          expect(written[i].left, greaterThan(written[i - 1].right));
        }
        expect(written.last.right, lessThanOrEqualTo(width));
        for (final paragraph in tester.renderObjectList<RenderParagraph>(
          find.byType(RichText),
        )) {
          expect(paragraph.didExceedMaxLines, isFalse);
        }
      }
    }, variant: both);

    testWidgets('fits with large letters', (tester) async {
      await tester.pumpWidget(chart(textScale: 2));
      expect(tester.takeException(), isNull);
    }, variant: both);
  });

  testWidgets('a placeholder is as high as the text that comes', (
    tester,
  ) async {
    for (final scale in const [1.0, 2.0]) {
      await tester.pumpWidget(
        app(
          const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Win95Skeleton.text(width: 120, semanticLabel: 'Loading'),
              Win95Text('Sam', style: null),
              Win95Skeleton(width: 32, height: 32),
            ],
          ),
          textScale: scale,
        ),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(
        tester.getSize(find.byType(Win95Skeleton).last),
        const Size(32, 32),
      );
      expect(tester.getSize(find.byType(Win95Skeleton).first).width, 120);
    }
  }, variant: both);

  group('an empty page', () {
    Widget view({double textScale = 1, VoidCallback? add}) => app(
      textScale: textScale,
      Win95StatusView(
        picture: const SizedBox(width: 88, height: 74),
        title: const Text('No tasks yet'),
        message: const Text(
          'What has to happen before the market opens on December 5?',
        ),
        actions: [
          Win95Button(onPressed: add ?? () {}, child: const Text('New Task')),
        ],
      ),
    );

    testWidgets('is in the middle and says what to do', (tester) async {
      useWindow(tester, const Size(402, 600));
      var added = 0;
      await tester.pumpWidget(view(add: () => added++));
      expect(
        tester.getSemantics(find.text('No tasks yet')),
        isSemantics(label: 'No tasks yet', isHeader: true),
      );
      expect(
        tester.getRect(find.text('No tasks yet')).center.dx,
        closeTo(201, 1),
      );
      await tester.tap(find.text('New Task'));
      expect(added, 1);
    }, variant: both);

    testWidgets('scrolls when it has no room', (tester) async {
      useWindow(tester, const Size(320, 240));
      await tester.pumpWidget(view(textScale: 3));
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('New Task'));
      await tester.pumpAndSettle();
      expect(find.text('New Task').hitTestable(), findsOneWidget);
    }, variant: both);
  });

  testWidgets(
    'the steps say which one it is',
    (tester) async {
      for (final (step, name, number) in const [
        (0, 'Name', '1 of 3'),
        (1, 'People', '2 of 3'),
        (3, 'Dates', '3 of 3'),
      ]) {
        await tester.pumpWidget(
          app(
            SizedBox(
              width: 300,
              child: Win95StepProgress(
                steps: const ['Name', 'People', 'Dates'],
                currentStep: step,
              ),
            ),
          ),
        );
        final read = tester.getSemantics(find.byType(Win95StepProgress));
        expect(read, isSemantics(isHeader: true));
        expect(read.label, allOf(contains(name), contains(number)));
      }
    },
    variant: both,
    skip: false,
  );

  testWidgets('a sign for work says its state, or nothing when it is written', (
    tester,
  ) async {
    final labels = <String>{};
    for (final state in Win95WorkState.values) {
      await tester.pumpWidget(app(Win95WorkMark(state: state)));
      labels.add(tester.getSemantics(find.byType(Win95WorkMark)).label);
      expect(tester.getSize(find.byType(Win95WorkMark)), const Size(16, 16));
    }
    expect(labels, hasLength(Win95WorkState.values.length));
    expect(labels, isNot(contains('')));
    await tester.pumpWidget(
      app(const Win95WorkMark(state: Win95WorkState.done, semanticLabel: '')),
    );
    expect(tester.getSemantics(find.byType(Win95WorkMark)).label, '');
  }, variant: both);
}
