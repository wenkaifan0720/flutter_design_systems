// The donut, the plain table, the timeline and the chat bubble: what they
// pick and say, the keyboard, right to left, large text, every language, and
// nothing ticking at rest.
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/status.dart' show toneColors;
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'support.dart';

double _ratio(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _settled(WidgetTester tester) async {
  await tester.pumpAndSettle();
  expect(tester.binding.hasScheduledFrame, isFalse, reason: 'it ticks');
  expect(tester.takeException(), isNull);
}

void main() {
  setUpAll(streamlineLoadFonts);

  group('donut', () {
    Widget donut({
      List<StreamlinePieSlice> slices = const [
        StreamlinePieSlice(label: 'Fare', value: 50),
        StreamlinePieSlice(label: 'Sleeper', value: 30),
        StreamlinePieSlice(label: 'Meals', value: 20),
      ],
      ValueChanged<int?>? onPick,
      bool rtl = false,
      double textScale = 1,
      double width = 500,
    }) => host(
      rtl: rtl,
      textScale: textScale,
      SizedBox(
        width: width,
        child: StreamlineDonutChart(
          semanticLabel: 'Cost of the trip',
          slices: slices,
          formatValue: (v) => '€${v.round()}',
          center: const Text('€100'),
          onActiveSliceChanged: onPick,
        ),
      ),
    );

    for (final rtl in [false, true]) {
      testWidgets('the pointer picks a slice${rtl ? ', right to left' : ''}', (
        tester,
      ) async {
        int? at;
        await tester.pumpWidget(donut(rtl: rtl, onPick: (i) => at = i));
        await _settled(tester);
        expect(find.text('€100'), findsOneWidget);
        final dial = tester.getRect(find.byType(RawPieChart));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        // The first slice is the half before six o'clock.
        await mouse.moveTo(dial.center + Offset(rtl ? -75 : 75, 0));
        await _settled(tester);
        expect(at, 0);
        expect(find.text('€100'), findsNothing);
        expect(find.text('50%'), findsOneWidget);
        // The middle picks nothing.
        await mouse.moveTo(dial.center);
        await _settled(tester);
        expect(at, isNull);
        expect(find.text('€100'), findsOneWidget);
      });
    }

    testWidgets('the arrow keys go round, Escape lets go', (tester) async {
      int? at;
      await tester.pumpWidget(donut(onPick: (i) => at = i));
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await _settled(tester);
      }

      await press(LogicalKeyboardKey.tab);
      await press(LogicalKeyboardKey.arrowRight);
      expect(at, 0);
      await press(LogicalKeyboardKey.arrowRight);
      expect(at, 1);
      expect(find.text('30%'), findsOneWidget);
      await press(LogicalKeyboardKey.end);
      expect(at, 2);
      await press(LogicalKeyboardKey.escape);
      expect(at, isNull);
    });

    testWidgets('its key prints each value, beside the dial or under it', (
      tester,
    ) async {
      await tester.pumpWidget(donut());
      await _settled(tester);
      final dial = find.byType(RawPieChart);
      expect(find.text('€50'), findsOneWidget);
      expect(
        tester.getRect(find.text('Meals')).left,
        greaterThan(tester.getRect(dial).right),
      );
      await tester.pumpWidget(donut(width: 300));
      await _settled(tester);
      expect(
        tester.getRect(find.text('Fare')).top,
        greaterThan(tester.getRect(dial).bottom),
      );
    });

    testWidgets('no slices, nothing spent, one slice, a sliver', (
      tester,
    ) async {
      for (final values in const <List<double>>[
        [],
        [0, 0],
        [4],
        [0, 4],
        [100000, 1],
      ]) {
        await tester.pumpWidget(
          donut(
            slices: [
              for (final (i, v) in values.indexed)
                StreamlinePieSlice(label: 'Slice $i', value: v),
            ],
          ),
        );
        await _settled(tester);
      }
    });

    testWidgets('at 200 % text, long names keep to the width', (tester) async {
      await tester.pumpWidget(
        donut(
          width: 328,
          textScale: 2,
          slices: const [
            StreamlinePieSlice(
              label: 'Reservierungsgebühren und Zuschläge',
              value: 148,
            ),
            StreamlinePieSlice(label: 'Verpflegung', value: 62),
          ],
        ),
      );
      await _settled(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await _settled(tester);
      expect(
        tester.getSize(find.byType(StreamlineDonutChart)).width,
        lessThanOrEqualTo(328),
      );
    });

    testWidgets('a screen reader hears its name and the picked share', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(donut());
      await _settled(tester);
      expect(find.semantics.byLabel(RegExp('Cost of the trip')), findsOne);
      // The key is for the eye: the slices say it already.
      expect(find.semantics.byLabel('Fare'), findsNothing);
      semantics.dispose();
    });
  });

  group('table', () {
    Widget table({
      double width = 480,
      bool rtl = false,
      double textScale = 1,
      bool card = false,
    }) {
      const table = StreamlineTable(
        semanticLabel: 'Fares',
        columns: [
          StreamlineTableColumn('Class', flex: 2),
          StreamlineTableColumn('Berths', numeric: true),
          StreamlineTableColumn('Fare', numeric: true),
        ],
        rows: [
          [Text('First'), Text('2'), Text('€148')],
          [Text('Second'), Text('6'), Text('€62')],
        ],
      );
      return host(
        rtl: rtl,
        textScale: textScale,
        SizedBox(
          width: width,
          child: card ? const StreamlineCard(child: table) : table,
        ),
      );
    }

    testWidgets('is read by row and by cell', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(table());
      await _settled(tester);
      final roles = <SemanticsRole, int>{};
      void count(SemanticsNode node) {
        final role = node.getSemanticsData().role;
        roles[role] = (roles[role] ?? 0) + 1;
        node.visitChildren((child) {
          count(child);
          return true;
        });
      }

      count(tester.getSemantics(find.byType(StreamlineTable)));
      expect(roles[SemanticsRole.row], 3);
      expect(roles[SemanticsRole.columnHeader], 3);
      expect(roles[SemanticsRole.cell], 6);
      // In capitals for the eye, not for the ear.
      expect(find.text('BERTHS'), findsOneWidget);
      expect(find.semantics.byLabel('Berths'), findsOne);
      semantics.dispose();
    });

    for (final rtl in [false, true]) {
      testWidgets('figures line up at the end${rtl ? ', right to left' : ''}', (
        tester,
      ) async {
        await tester.pumpWidget(table(rtl: rtl));
        await _settled(tester);
        double end(String words) {
          final r = tester.getRect(find.text(words));
          return rtl ? r.left : r.right;
        }

        expect(end('€148'), moreOrLessEquals(end('€62'), epsilon: 0.5));
        double start(String words) {
          final r = tester.getRect(find.text(words));
          return rtl ? r.right : r.left;
        }

        expect(start('First'), moreOrLessEquals(start('Second')));
        expect(start('First') < start('2'), !rtl);
      });
    }

    testWidgets('where it has no room, it slides sideways', (tester) async {
      for (final card in [false, true]) {
        await tester.pumpWidget(table(width: 320, textScale: 2, card: card));
        await _settled(tester);
        final sheet = find.byType(SingleChildScrollView);
        expect(sheet, findsOneWidget);
        final before = tester.getRect(find.text('First')).left;
        await tester.drag(sheet, const Offset(-120, 0));
        await _settled(tester);
        expect(tester.getRect(find.text('First')).left, lessThan(before - 60));
      }
      await tester.pumpWidget(table());
      await _settled(tester);
      expect(find.byType(SingleChildScrollView), findsNothing);
    });
  });

  group('timeline', () {
    Widget line({
      List<StreamlineTimelineEntry>? entries,
      double width = 360,
      double textScale = 1,
      bool rtl = false,
    }) => host(
      rtl: rtl,
      textScale: textScale,
      SizedBox(
        width: width,
        child: StreamlineTimeline(
          entries:
              entries ??
              const [
                StreamlineTimelineEntry(title: 'Paris', time: '20:05'),
                StreamlineTimelineEntry(
                  title: 'Dijon',
                  subtitle: 'Platform 3',
                  time: '22:41',
                  status: StreamlineTimelineStatus.current,
                ),
                StreamlineTimelineEntry(
                  title: 'Milano',
                  time: '05:35',
                  status: StreamlineTimelineStatus.upcoming,
                ),
              ],
        ),
      ),
    );

    testWidgets('a screen reader hears what is done and what is under way', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(line());
      await _settled(tester);
      SemanticsNode entry(String title) =>
          tester.getSemantics(find.text(title));
      expect(entry('Paris'), isSemantics(label: 'Paris\n20:05', value: 'Done'));
      expect(
        entry('Dijon'),
        isSemantics(label: 'Dijon\n22:41\nPlatform 3', isSelected: true),
      );
      expect(entry('Milano'), isSemantics(value: '', isSelected: false));
      // All of it done needs no word on each.
      await tester.pumpWidget(
        line(entries: const [StreamlineTimelineEntry(title: 'Packed')]),
      );
      await _settled(tester);
      expect(entry('Packed'), isSemantics(value: ''));
      semantics.dispose();
    });

    testWidgets('a problem is where it stands', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        line(
          entries: const [
            StreamlineTimelineEntry(title: 'Collected'),
            StreamlineTimelineEntry(
              title: 'Held at customs',
              status: StreamlineTimelineStatus.problem,
            ),
          ],
        ),
      );
      await _settled(tester);
      expect(
        tester.getSemantics(find.text('Held at customs')),
        isSemantics(label: 'Held at customs', value: 'Error', isSelected: true),
      );
      semantics.dispose();
    });

    testWidgets('a key under an entry is its own', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0;
      await tester.pumpWidget(
        line(
          entries: [
            StreamlineTimelineEntry(
              title: 'Held at customs',
              child: StreamlineButton(
                onPressed: () => pressed++,
                child: const Text('Open'),
              ),
            ),
          ],
        ),
      );
      await _settled(tester);
      expect(find.semantics.byLabel('Held at customs'), findsOne);
      await tester.tap(find.byType(StreamlineButton));
      await _settled(tester);
      expect(pressed, 1);
      semantics.dispose();
    });

    for (final rtl in [false, true]) {
      testWidgets('the time stands across from the title, or under it'
          '${rtl ? ', right to left' : ''}', (tester) async {
        await tester.pumpWidget(line(rtl: rtl));
        await _settled(tester);
        Rect at(String words) => tester.getRect(find.text(words));
        expect(at('Paris').top, at('20:05').top);
        expect(at('Paris').left < at('20:05').left, !rtl);
        await tester.pumpWidget(
          line(
            rtl: rtl,
            textScale: 2,
            width: 320,
            entries: const [
              StreamlineTimelineEntry(
                title: 'Venezia Santa Lucia',
                time: 'Yesterday, 08:14',
              ),
            ],
          ),
        );
        await _settled(tester);
        expect(
          at('Yesterday, 08:14').top,
          greaterThanOrEqualTo(at('Venezia Santa Lucia').bottom),
        );
      });
    }
  });

  group('chat bubble', () {
    final sent = DateTime(2026, 11, 12, 18, 4);

    testWidgets('yours stands at the end, theirs at the start', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            rtl: rtl,
            const SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StreamlineChatBubble(
                    side: StreamlineChatSide.incoming,
                    sender: 'Ana',
                    text: 'Tonight?',
                  ),
                  StreamlineChatBubble(
                    side: StreamlineChatSide.outgoing,
                    text: 'Yes',
                  ),
                ],
              ),
            ),
          ),
        );
        await _settled(tester);
        expect(find.text('Ana'), findsOneWidget);
        final theirs = tester.getCenter(find.text('Tonight?')).dx;
        final yours = tester.getCenter(find.text('Yes')).dx;
        expect(theirs < yours, !rtl);
      }
    });

    testWidgets('a message reads in its own direction', (tester) async {
      for (final rtl in [false, true]) {
        for (final (text, direction) in [
          ('Tonight?', TextDirection.ltr),
          ('الليلة؟', TextDirection.rtl),
          ('18:04', rtl ? TextDirection.rtl : TextDirection.ltr),
        ]) {
          await tester.pumpWidget(
            host(
              rtl: rtl,
              StreamlineChatBubble(
                side: StreamlineChatSide.incoming,
                text: text,
              ),
            ),
          );
          await _settled(tester);
          expect(tester.widget<Text>(find.text(text)).textDirection, direction);
        }
      }
    });

    testWidgets('it is heard as one sentence', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          StreamlineChatBubble(
            side: StreamlineChatSide.outgoing,
            text: 'See you there',
            time: sent,
            status: StreamlineChatStatus.read,
          ),
        ),
      );
      await _settled(tester);
      expect(
        find.semantics.byLabel(RegExp('You, See you there, .*Read')),
        findsOne,
      );
      semantics.dispose();
    });

    testWidgets('a failed one is sent again by its link or the keyboard', (
      tester,
    ) async {
      var tries = 0;
      await tester.pumpWidget(
        host(
          StreamlineChatBubble(
            side: StreamlineChatSide.outgoing,
            text: 'Track 12?',
            // In the middle of a run it still says so.
            position: StreamlineChatRunPosition.middle,
            status: StreamlineChatStatus.failed,
            onRetry: () => tries++,
          ),
        ),
      );
      await _settled(tester);
      expect(find.text('Not sent'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await _settled(tester);
      expect(tries, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await _settled(tester);
      expect(tries, 2);
    });

    testWidgets('its words stand clear of the plaque, as far as any', (
      tester,
    ) async {
      for (final scale in [1.0, 2.0]) {
        Future<double> under(StreamlineChatStatus status) async {
          await tester.pumpWidget(
            host(
              textScale: scale,
              SizedBox(
                width: 340,
                child: StreamlineChatBubble(
                  side: StreamlineChatSide.outgoing,
                  text: 'The umbrella is at the office',
                  time: DateTime(2026, 11, 12, 18, 11),
                  status: status,
                  onRetry: () {},
                ),
              ),
            ),
          );
          await _settled(tester);
          final time = tester.getRect(find.textContaining('6:11'));
          final words = tester.getRect(find.textContaining('umbrella'));
          return time.top - words.bottom - 12;
        }

        final sent = await under(StreamlineChatStatus.sent);
        final failed = await under(StreamlineChatStatus.failed);
        expect(sent, moreOrLessEquals(5, epsilon: 0.5), reason: 'x$scale');
        expect(failed, moreOrLessEquals(5, epsilon: 1), reason: 'x$scale');
      }
    });

    testWidgets('its lamp comes on as it is sent, at once when still', (
      tester,
    ) async {
      Widget bubble(StreamlineChatStatus status, {required bool reduce}) =>
          host(
            reduce: reduce,
            StreamlineChatBubble(
              side: StreamlineChatSide.outgoing,
              text: 'Track 12?',
              status: status,
            ),
          );
      for (final reduce in [false, true]) {
        await tester.pumpWidget(
          bubble(StreamlineChatStatus.sending, reduce: reduce),
        );
        await _settled(tester);
        expect(find.text('Sending'), findsOneWidget);
        await tester.pumpWidget(
          bubble(StreamlineChatStatus.sent, reduce: reduce),
        );
        await _settled(tester);
        expect(find.text('Sent'), findsOneWidget);
      }
    });

    test('its words stand at 4.5:1 on the custard, and the error', () {
      for (final c in const [
        StreamlineColors.day(),
        StreamlineColors.night(),
      ]) {
        expect(_ratio(c.onNeutral, c.neutral), greaterThanOrEqualTo(4.5));
        for (final ground in [c.page, c.enamel]) {
          expect(_ratio(c.error, ground), greaterThanOrEqualTo(4.5));
          expect(
            _ratio(toneColors(c, StreamlineTone.neutral).ink, ground),
            greaterThanOrEqualTo(4.5),
          );
        }
      }
    });
  });

  testWidgets('in every language, on a phone and at 200 % text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final locale in RawWidgetsLocalizations.supportedLocales) {
      for (final textScale in [1.0, 2.0]) {
        await tester.pumpWidget(
          KeyedSubtree(
            key: ValueKey((locale, textScale)),
            child: host(
              locale: locale,
              rtl: const {'ar', 'fa', 'he', 'ur'}.contains(locale.languageCode),
              textScale: textScale,
              Builder(
                builder: (context) {
                  final words = RawWidgetsLocalizations.of(context);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        StreamlineDonutChart(
                          semanticLabel: words.doneButtonLabel,
                          slices: [
                            StreamlinePieSlice(
                              label: words.chatMessageDeliveredLabel,
                              value: 3,
                            ),
                            StreamlinePieSlice(
                              label: words.chatMessageFailedLabel,
                              value: 1,
                            ),
                          ],
                        ),
                        StreamlineTable(
                          columns: [
                            StreamlineTableColumn(words.doneButtonLabel),
                            StreamlineTableColumn(
                              words.retryButtonLabel,
                              numeric: true,
                            ),
                          ],
                          rows: [
                            [Text(words.noResultsLabel), const Text('12')],
                          ],
                        ),
                        StreamlineTimeline(
                          entries: [
                            StreamlineTimelineEntry(
                              title: words.chatMessageDeliveredLabel,
                              subtitle: words.noResultsLabel,
                              time: words.formatMediumDate(sentOn),
                            ),
                          ],
                        ),
                        StreamlineChatBubble(
                          side: StreamlineChatSide.outgoing,
                          text: words.noResultsLabel,
                          time: sentOn,
                          status: StreamlineChatStatus.failed,
                          onRetry: () {},
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$locale at $textScale');
      }
    }
  });
}

final sentOn = DateTime(2026, 11, 12, 18, 4);
