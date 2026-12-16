// Badges, status views, the spinner, pull to refresh and keyboard keys: what
// a screen reader hears, where a badge sits, what reads on what, and that
// nothing ticks at rest.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/src/parts/status.dart' show toneColors;
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + 0.05 : y + 0.05) / (x > y ? y + 0.05 : x + 0.05);
}

void main() {
  group('badge', () {
    testWidgets('a count reads its words; it sits at the top end corner', (
      tester,
    ) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(
            const StreamlineBadge(
              label: '3',
              semanticLabel: '3 unread',
              child: SizedBox.square(dimension: 24),
            ),
            rtl: rtl,
          ),
        );
        expect(find.bySemanticsLabel('3 unread'), findsOneWidget);
        final marked = tester.getRect(find.byType(SizedBox).last);
        final mark = tester.getRect(find.bySubtype<CustomPaint>().last);
        expect(mark.top, lessThan(marked.top));
        if (rtl) {
          expect(mark.left, lessThan(marked.left));
        } else {
          expect(mark.right, greaterThan(marked.right));
        }
      }
    });

    testWidgets('with no words it is a lamp, named for a screen reader', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StreamlineBadge(
            semanticLabel: 'New',
            child: SizedBox.square(dimension: 24),
          ),
        ),
      );
      expect(find.bySemanticsLabel('New'), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });

    for (final night in [false, true]) {
      test(
        'every tone prints at 4.5:1 on its glass and inks at 4.5:1 on '
        'the dial, the page and the enamel, ${night ? 'by night' : 'by day'}',
        () {
          final c = night
              ? const StreamlineColors.night()
              : const StreamlineColors.day();
          for (final tone in StreamlineTone.values) {
            final t = toneColors(c, tone);
            expect(
              _contrast(t.onGlass, t.glass),
              greaterThanOrEqualTo(4.5),
              reason: '$tone print',
            );
            for (final ground in [c.dial, c.page, c.enamel]) {
              expect(
                _contrast(t.ink, ground),
                greaterThanOrEqualTo(4.5),
                reason: '$tone ink on $ground',
              );
            }
          }
        },
      );
    }

    testWidgets('at 200 % text the count grows without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const StreamlineBadge(label: '128'), textScale: 2),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StreamlineBadge)).height,
        greaterThan(22),
      );
    });
  });

  group('status view', () {
    testWidgets('the title is a heading; a tone brings its own icon', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const StreamlineStatusView(
            tone: StreamlineTone.danger,
            title: Text('Could not load'),
            message: Text('Try again.'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Could not load')),
        matchesSemantics(label: 'Could not load', isHeader: true),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is StreamlineIcon && w.icon == StreamlineIcons.error,
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('no tone and no icon: words alone', (tester) async {
      await tester.pumpWidget(
        host(const StreamlineStatusView(title: Text('Nothing here'))),
      );
      expect(find.byType(StreamlineIcon), findsNothing);
    });
  });

  group('spinner', () {
    testWidgets('it chases while shown; with Reduce Motion nothing ticks', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const StreamlineSpinner(semanticLabel: 'Loading')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.pumpWidget(host(const StreamlineSpinner(), reduce: true));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('pull to refresh', () {
    testWidgets('a pull past the trigger refreshes, the lamps chase until it '
        'completes', (tester) async {
      var refreshed = 0;
      final done = Completer<void>();
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 320,
            height: 400,
            child: StreamlineRefreshIndicator(
              onRefresh: () {
                refreshed++;
                return done.future;
              },
              child: ListView(
                children: [
                  for (var i = 0; i < 20; i++)
                    SizedBox(height: 48, child: Text('Row $i')),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.fling(find.text('Row 0'), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(refreshed, 1);
      expect(find.byType(StreamlineSpinner), findsOneWidget);
      done.complete();
      await tester.pumpAndSettle();
      expect(find.byType(StreamlineSpinner), findsNothing);
    });
  });

  group('stat', () {
    testWidgets('it reads as one figure; a fall that is good news is in the '
        'good ink, with its arrow', (tester) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 220,
            child: StreamlineStat(
              label: 'Minutes late',
              value: '42 min',
              change: '12 min',
              trend: StreamlineStatTrend.down,
              increaseIsPositive: false,
              comparison: 'vs last week',
              history: [60, 58, 51, 42],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate(
          (w) => w is StreamlineIcon && w.icon == StreamlineIcons.arrowDown,
        ),
        findsOneWidget,
      );
      final c = const StreamlineColors.day();
      final change = tester.widget<Text>(find.textContaining('12 min'));
      expect(change.style?.color, toneColors(c, StreamlineTone.success).ink);
    });

    testWidgets('a figure too wide for a narrow tile steps down to fit', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 110,
            child: StreamlineStat(label: 'Seats', value: '1,234,567,890'),
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StreamlineReadout)).width,
        lessThanOrEqualTo(110),
      );
    });
  });

  group('keyboard key', () {
    testWidgets('it shows its legend as written and says its name', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(const StreamlineKbd('Ctrl', semanticLabel: 'Control')),
      );
      expect(find.text('Ctrl'), findsOneWidget);
      expect(find.bySemanticsLabel('Control'), findsOneWidget);
      expect(tester.getSize(find.byType(StreamlineKbd)).height, 28);
    });

    testWidgets('a command key is drawn, in line with a letter\'s', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineKbd('\u2318', semanticLabel: 'Command'),
              StreamlineKbd('K'),
            ],
          ),
        ),
      );
      expect(find.text('\u2318'), findsNothing);
      expect(find.bySemanticsLabel('Command'), findsOneWidget);
      final caps = find.byType(StreamlineKbd);
      expect(tester.getSize(caps.first).height, 28);
      expect(
        tester.getCenter(find.byType(StreamlineIcon)).dy,
        moreOrLessEquals(tester.getCenter(find.text('K')).dy, epsilon: 0.5),
      );
    });
  });
}
