// Round B1 parts in Studio: the stat tile and the chat bubble on ui_core's
// RawStat and RawChatMessage. Keyboard, semantics, right to left, 200% text.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core/ui_core.dart';

Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
  double width = 440,
}) => WidgetsApp(
  color: const Color(0xFF1B1D21),
  pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
  home: StudioTheme(
    data: brightness == Brightness.dark
        ? StudioThemeData.dark()
        : StudioThemeData.light(),
    child: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: Directionality(
          textDirection: direction,
          child: SingleChildScrollView(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(width: width, child: child),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

SemanticsData _data(WidgetTester tester, Finder finder) =>
    tester.getSemantics(finder).getSemanticsData();

void main() {
  group('StudioStat', () {
    testWidgets(
      'reads as one sentence: the label, then the figure, change, comparison and footnote',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const StudioStat(
              label: 'Revenue',
              value: r'$12,400',
              delta: '12%',
              detail: 'vs last month',
              footnote: 'Updated 5 min ago',
              history: [3, 5, 4, 8],
              historySummary: 'rising for 4 weeks',
            ),
          ),
        );
        final data = _data(tester, find.bySemanticsLabel('Revenue'));
        expect(
          data.value,
          r'$12,400, up 12%, vs last month, rising for 4 weeks, Updated 5 min ago',
        );
        handle.dispose();
      },
    );

    testWidgets('a fall, a fall that is good, and no change', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              StudioStat(
                label: 'Visits',
                value: '812',
                delta: '3%',
                deltaUp: false,
              ),
              StudioStat(
                label: 'Errors',
                value: '4',
                delta: '2',
                deltaUp: false,
                deltaGood: true,
              ),
              StudioStat(label: 'Seats', value: '40'),
            ],
          ),
        ),
      );
      expect(
        _data(tester, find.bySemanticsLabel('Visits')).value,
        '812, down 3%',
      );
      expect(_data(tester, find.bySemanticsLabel('Errors')).value, '4, down 2');
      expect(_data(tester, find.bySemanticsLabel('Seats')).value, '40');
      handle.dispose();
    });

    testWidgets(
      'a unit prints smaller on the figure\'s line; the reader hears the value',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            const StudioStat(
              label: 'Sleep',
              value: '7h 45m',
              valueParts: [
                RawStatValuePart('7'),
                RawStatValuePart.unit('h'),
                RawStatValuePart(' 45'),
                RawStatValuePart.unit('m'),
              ],
            ),
          ),
        );
        final rich = tester
            .widgetList<RichText>(find.byType(RichText))
            .firstWhere((r) => r.text.toPlainText().contains('7h 45m'));
        double? sizeOf(String part) {
          double? found;
          rich.text.visitChildren((span) {
            if (span is TextSpan && span.text == part) {
              found = span.style?.fontSize;
            }
            return found == null;
          });
          return found;
        }

        final figure = (rich.text as TextSpan).style?.fontSize;
        final unit = sizeOf('h');
        expect(figure, isNotNull);
        expect(unit, isNotNull);
        expect(unit!, lessThan(figure!));
        expect(_data(tester, find.bySemanticsLabel('Sleep')).value, '7h 45m');
        handle.dispose();
      },
    );

    testWidgets('figures side by side share their baseline', (tester) async {
      await tester.pumpWidget(
        host(
          width: 420,
          const Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: StudioStat(
                  label: 'Active customers this quarter across every region',
                  value: '1,204',
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: StudioStat(label: 'Churn', value: '2%'),
              ),
            ],
          ),
        ),
      );
      final values = find.byType(RawStatValue);
      expect(values, findsNWidgets(2));
      expect(
        tester.getBottomLeft(values.at(0)).dy,
        moreOrLessEquals(tester.getBottomLeft(values.at(1)).dy, epsilon: 1),
      );
    });

    testWidgets('right to left it mirrors and keeps its sentence', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          direction: TextDirection.rtl,
          const StudioStat(
            label: 'Revenue',
            value: '12,400',
            delta: '12%',
            detail: 'vs last month',
          ),
        ),
      );
      final label = find.textContaining('Revenue'.toUpperCase());
      // The figure's readout window, which holds the figure.
      final figure = find
          .ancestor(
            of: find.byType(RawStatValue),
            matching: find.byType(StudioDisplay),
          )
          .first;
      expect(
        tester.getTopRight(label).dx,
        moreOrLessEquals(tester.getTopRight(figure).dx, epsilon: 2),
      );
      expect(
        _data(tester, find.bySemanticsLabel('Revenue')).value,
        '12,400, up 12%, vs last month',
      );
      handle.dispose();
    });

    testWidgets('200% text wraps without overflow, day and night', (
      tester,
    ) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          host(
            brightness: b,
            scale: 2,
            width: 320,
            const StudioStat(
              label: 'Revenue this month',
              value: r'$12,400',
              delta: '12%',
              detail: 'vs last month',
              footnote: 'Updated 5 min ago',
              history: [3, 5, 4, 8],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('German words for the change', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => Localizations.override(
              context: context,
              locale: const Locale('de'),
              delegates: const [RawWidgetsLocalizations.delegate],
              child: const StudioStat(
                label: 'Umsatz',
                value: '4,2k',
                delta: '12 %',
              ),
            ),
          ),
        ),
      );
      final value = _data(tester, find.bySemanticsLabel('Umsatz')).value;
      expect(value, startsWith('4,2k, '));
      expect(value, isNot(contains('up')));
      handle.dispose();
    });
  });

  group('StudioMessageBubble', () {
    final at = DateTime(2026, 12, 10, 9, 41);

    testWidgets(
      'one sentence per message, incoming and outgoing, each status',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          host(
            Column(
              children: [
                StudioMessageBubble(text: 'On my way', sender: 'Ana', time: at),
                for (final status in RawChatStatus.values)
                  StudioMessageBubble(
                    text: 'Sent as ${status.name}',
                    outgoing: true,
                    time: at,
                    status: status,
                  ),
              ],
            ),
          ),
        );
        expect(
          find.bySemanticsLabel('Ana, On my way, 9:41\u202FAM'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as sending, 9:41\u202FAM, Sending'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as sent, 9:41\u202FAM, Sent'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel(
            'You, Sent as delivered, 9:41\u202FAM, Delivered',
          ),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as read, 9:41\u202FAM, Read'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsLabel('You, Sent as failed, 9:41\u202FAM, Not sent'),
          findsOneWidget,
        );
        handle.dispose();
      },
    );

    testWidgets(
      'a failed message offers Try again, by key and to a screen reader',
      (tester) async {
        final handle = tester.ensureSemantics();
        var tries = 0;
        await tester.pumpWidget(
          host(
            StudioMessageBubble(
              text: 'See you at six',
              outgoing: true,
              time: at,
              status: RawChatStatus.failed,
              onRetry: () => tries += 1,
            ),
          ),
        );
        // One button inside the message, and no action beside it.
        expect(
          tester
              .getSemantics(
                find.bySemanticsLabel(RegExp('^You, See you at six')),
              )
              .getSemanticsData()
              .customSemanticsActionIds,
          anyOf(isNull, isEmpty),
        );
        final retry = find.semantics.byPredicate(
          (node) =>
              !node.isMergedIntoParent &&
              node.getSemanticsData().label == 'Try again',
        );
        expect(
          retry.evaluate().single.getSemanticsData().flagsCollection.isButton,
          isTrue,
        );
        tester.semantics.tap(retry);
        await tester.pump();
        expect(tries, 1);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(tries, 2);
        handle.dispose();
      },
    );

    testWidgets('a run: the name over its first, the time under its last', (
      tester,
    ) async {
      final messages = [
        (from: 'Ana', text: 'Morning', at: at),
        (from: 'Ana', text: 'Coffee?', at: at.add(const Duration(minutes: 1))),
        (from: 'me', text: 'Yes', at: at.add(const Duration(minutes: 2))),
        (from: 'Ana', text: 'Later then', at: at.add(const Duration(hours: 3))),
      ];
      final runs = RawChatMessage.runPositionsOf(
        messages,
        senderOf: (m) => m.from,
        timeOf: (m) => m.at,
      );
      expect(runs, [
        RawChatRunPosition.first,
        RawChatRunPosition.last,
        RawChatRunPosition.single,
        RawChatRunPosition.single,
      ]);
      await tester.pumpWidget(
        host(
          Column(
            children: [
              for (var i = 0; i < messages.length; i++)
                StudioMessageBubble(
                  text: messages[i].text,
                  outgoing: messages[i].from == 'me',
                  sender: messages[i].from,
                  time: messages[i].at,
                  position: runs[i],
                ),
            ],
          ),
        ),
      );
      expect(find.text('Ana'), findsNWidgets(2));
      expect(find.textContaining('9:41\u202FAM'), findsNothing);
      expect(find.textContaining('9:42\u202FAM'), findsOneWidget);
    });

    testWidgets('right to left the sides swap', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          host(
            direction: direction,
            const Column(
              children: [
                StudioMessageBubble(text: 'Hi', sender: 'Ana'),
                StudioMessageBubble(text: 'Hello', outgoing: true),
              ],
            ),
          ),
        );
        final mine = tester.getCenter(find.text('Hello')).dx;
        final theirs = tester.getCenter(find.text('Hi')).dx;
        expect(
          direction == TextDirection.ltr ? mine > theirs : mine < theirs,
          isTrue,
        );
      }
    });

    testWidgets('200% text wraps without overflow, day and night', (
      tester,
    ) async {
      for (final b in Brightness.values) {
        await tester.pumpWidget(
          host(
            brightness: b,
            scale: 2,
            width: 320,
            Column(
              children: [
                StudioMessageBubble(
                  text: 'A longer message that wraps over several lines at this size',
                  sender: 'Ana',
                  time: at,
                ),
                StudioMessageBubble(
                  text: 'Fine by me',
                  outgoing: true,
                  time: at,
                  status: RawChatStatus.failed,
                  onRetry: () {},
                ),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  // ui_core 3.5.0: a figure too long for its tile shrinks with
  // RawStatValue(fit: true), its baseline with it, so a row of tiles lined up
  // by baseline stays on one line.
  group('stat figure fit', () {
    for (final scale in [1.0, 2.0]) {
      testWidgets('a long figure shrinks on the row baseline at ${scale}x', (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            const Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: StudioStat(label: 'Revenue', value: r'$12,400'),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: StudioStat(
                    label: 'Revenue',
                    value: r'$1,234,567,890,123',
                    delta: '12%',
                  ),
                ),
              ],
            ),
            width: 320,
            scale: scale,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // The drawn figure: its height (shrunk) and its baseline on screen.
        RenderBox figure(int i) => tester.renderObject<RenderBox>(
          find
              .descendant(
                of: find.byType(RawStatValue).at(i),
                matching: find.byType(RichText),
              )
              .first,
        );
        double height(RenderBox box) =>
            box.localToGlobal(Offset(0, box.size.height)).dy -
            box.localToGlobal(Offset.zero).dy;
        double baseline(RenderBox box) {
          final text = box as RenderParagraph;
          final painter = TextPainter(
            text: text.text,
            textDirection: text.textDirection,
            textScaler: text.textScaler,
            maxLines: text.maxLines,
            strutStyle: text.strutStyle,
            textHeightBehavior: text.textHeightBehavior,
          )..layout(maxWidth: text.size.width);
          final distance = painter.computeDistanceToActualBaseline(
            TextBaseline.alphabetic,
          );
          painter.dispose();
          return box.localToGlobal(Offset(0, distance)).dy;
        }

        final short = figure(0), long = figure(1);
        expect(height(long), lessThan(height(short) - 1));
        expect(baseline(long), moreOrLessEquals(baseline(short), epsilon: 0.5));
      });
    }
  });

  testWidgets('a message in its context menu is one node with Show menu', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final at = DateTime(2026, 12, 10, 9, 41);
    await tester.pumpWidget(
      host(
        RawContextMenu(
          menuChildren: [RawMenuEntry(label: 'Copy', onPressed: () {})],
          itemBuilder: (context, entry, level, states) => Text(entry.label),
          surfaceBuilder: (context, info, items) =>
              Column(mainAxisSize: MainAxisSize.min, children: items),
          mergeSemantics: true,
          child: StudioMessageBubble(
            text: 'On my way',
            sender: 'Ana',
            time: at,
          ),
        ),
      ),
    );
    final data = tester
        .getSemantics(find.byType(StudioMessageBubble))
        .getSemanticsData();
    expect(data.label, contains('On my way'));
    expect(data.hasAction(SemanticsAction.longPress), isTrue);
    expect(data.customSemanticsActionIds, isNotEmpty, reason: 'Show menu');
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
