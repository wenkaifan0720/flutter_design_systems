// Messages and charts, and what a page shows while it loads, when it is empty and
// in several steps.
import 'dart:ui' as ui;

import 'package:windows_xp_ui/windows_xp_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app.dart';

void main() {
  useWholePixels();

  void useWindow(WidgetTester tester, Size size) =>
      tester.view.physicalSize = size;

  group('a message', () {
    final at = DateTime(2026, 11, 20, 9, 14);

    testWidgets('is read with its sender and time', (tester) async {
      await tester.pumpWidget(
        app(
          SizedBox(
            width: 380,
            child: WinXpChatBubble(
              side: WinXpChatSide.incoming,
              sender: 'Quill',
              avatar: const WinXpAvatar.agent(initials: 'Q'),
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
        for (final side in WinXpChatSide.values) {
          await tester.pumpWidget(
            app(
              Directionality(
                textDirection: direction,
                child: SizedBox(
                  width: 380,
                  child: WinXpChatBubble(side: side, text: 'Yes'),
                ),
              ),
            ),
          );
          final onRight = tester.getRect(find.text('Yes')).center.dx > 190;
          expect(
            onRight,
            (side == WinXpChatSide.outgoing) ==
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
            child: WinXpChatBubble(
              side: WinXpChatSide.outgoing,
              text: 'Which one is on the map?',
              status: WinXpChatStatus.failed,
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
                  ('One', WinXpChatRunPosition.first),
                  ('Two', WinXpChatRunPosition.last),
                ])
                  WinXpChatBubble(
                    side: WinXpChatSide.incoming,
                    sender: 'Quill',
                    avatar: const WinXpAvatar.agent(initials: 'Q'),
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
              child: WinXpChatBubble(
                side: WinXpChatSide.incoming,
                sender: 'Somebody with a long name',
                avatar: const WinXpAvatar(initials: 'SO'),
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
          tester.getRect(find.byType(WinXpChatBubble)).width,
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
          child: WinXpBarChart(
            semanticLabel: 'Hours this week',
            categories: const ['Mon', 'Tue', 'Wed'],
            values: const [2, 4, null],
            highlighted: 1,
            valueFormat: const WinXpChartValueFormat(suffix: ' h'),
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
                  child: WinXpBarChart(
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
        const c = WinXpColors.light();
        final line = Color.lerp(c.field, c.fieldText, .12)!.withAlpha(255);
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
          if (isLine(i % width, i ~/ width)) lines++;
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
              WinXpSkeleton.text(width: 120, semanticLabel: 'Loading'),
              WinXpText('Sam', style: null),
              WinXpSkeleton(width: 32, height: 32),
            ],
          ),
          textScale: scale,
        ),
      );
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      expect(
        tester.getSize(find.byType(WinXpSkeleton).last),
        const Size(32, 32),
      );
      expect(tester.getSize(find.byType(WinXpSkeleton).first).width, 120);
    }
  }, variant: both);

  group('an empty page', () {
    Widget view({double textScale = 1, VoidCallback? add}) => app(
      textScale: textScale,
      WinXpStatusView(
        picture: const SizedBox(width: 88, height: 74),
        title: const Text('No tasks yet'),
        message: const Text(
          'What has to happen before the market opens on December 5?',
        ),
        actions: [
          WinXpButton(onPressed: add ?? () {}, child: const Text('New Task')),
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
              child: WinXpStepProgress(
                steps: const ['Name', 'People', 'Dates'],
                currentStep: step,
              ),
            ),
          ),
        );
        final read = tester.getSemantics(find.byType(WinXpStepProgress));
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
    for (final state in WinXpWorkState.values) {
      await tester.pumpWidget(app(WinXpWorkMark(state: state)));
      labels.add(tester.getSemantics(find.byType(WinXpWorkMark)).label);
      expect(tester.getSize(find.byType(WinXpWorkMark)), const Size(16, 16));
    }
    expect(labels, hasLength(WinXpWorkState.values.length));
    expect(labels, isNot(contains('')));
    await tester.pumpWidget(
      app(const WinXpWorkMark(state: WinXpWorkState.done, semanticLabel: '')),
    );
    expect(tester.getSemantics(find.byType(WinXpWorkMark)).label, '');
  }, variant: both);
}
