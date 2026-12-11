import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

import 'support.dart';

Widget _wide(Widget child, {int art = 160}) => Builder(
  builder: (context) =>
      SizedBox(width: PixelGrid.of(context).art(art), child: child),
);

void main() {
  group('PixelBanner', () {
    testWidgets('a live region; its close key dismisses', (tester) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await tester.pumpWidget(
        host(
          _wide(
            PixelBanner(
              tone: PixelTone.warning,
              title: const Text('Offline'),
              message: const Text('Changes are kept here.'),
              onDismiss: () => closed++,
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(PixelBanner)),
        isSemantics(isLiveRegion: true),
      );
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(closed, 2);
      handle.dispose();
    });

    testWidgets('actions sit beside the words, under them when narrow', (
      tester,
    ) async {
      Future<bool> beside(int art) async {
        await tester.pumpWidget(
          host(
            _wide(
              art: art,
              PixelBanner(
                message: const Text('Declined.'),
                actions: [
                  PixelButton(onPressed: () {}, child: const Text('Retry')),
                ],
              ),
            ),
          ),
        );
        return tester.getTopLeft(find.text('Retry')).dy <
            tester.getBottomLeft(find.text('Declined.')).dy;
      }

      expect(await beside(220), isTrue);
      expect(await beside(100), isFalse);
    });

    testWidgets('the glyph leads in the reading direction', (tester) async {
      for (final rtl in [false, true]) {
        await tester.pumpWidget(
          host(rtl: rtl, _wide(const PixelBanner(message: Text('Ready.')))),
        );
        expect(
          tester.getCenter(find.byType(PixelIcon)).dx <
              tester.getCenter(find.text('Ready.')).dx,
          !rtl,
        );
      }
    });
  });

  group('PixelSkeleton', () {
    testWidgets('says its label, or nothing', (tester) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PixelSkeleton(width: 40, semanticLabel: 'Loading tasks'),
              PixelSkeleton.circle(),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading tasks'), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('still under Reduce Motion', (tester) async {
      await tester.pumpWidget(
        host(reduce: true, const PixelSkeleton(width: 40)),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.hasRunningAnimations, isFalse);
    });
  });

  testWidgets('PixelStatusView: a heading, words and actions', (tester) async {
    final handle = tester.ensureSemantics();
    var retried = 0;
    await tester.pumpWidget(
      host(
        _wide(
          PixelStatusView(
            tone: PixelTone.danger,
            title: const Text('Could not load'),
            message: const Text('Try again.'),
            actions: [
              PixelButton(
                onPressed: () => retried++,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.text('Could not load')),
      isSemantics(isHeader: true),
    );
    await tester.tap(find.text('Retry'));
    expect(retried, 1);
    expect(
      tester.getCenter(find.text('Could not load')).dy,
      lessThan(tester.getCenter(find.text('Try again.')).dy),
    );
    handle.dispose();
  });

  group('PixelRangeSlider', () {
    Widget slider(
      PixelRangeValues values,
      ValueChanged<PixelRangeValues>? onChanged,
    ) => _wide(
      art: 110,
      PixelRangeSlider(
        values: values,
        max: 100,
        divisions: 10,
        startLabel: 'Lowest',
        endLabel: 'Highest',
        onChanged: onChanged,
      ),
    );

    testWidgets('the arrows step each thumb; they do not cross', (
      tester,
    ) async {
      var values = const PixelRangeValues(40, 50);
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) =>
                slider(values, (v) => setState(() => values = v)),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values, const PixelRangeValues(50, 50));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values.start, 50);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values, const PixelRangeValues(50, 60));
    });

    testWidgets('right to left, the right arrow lowers', (tester) async {
      var values = const PixelRangeValues(40, 60);
      await tester.pumpWidget(
        host(
          rtl: true,
          StatefulBuilder(
            builder: (context, setState) =>
                slider(values, (v) => setState(() => values = v)),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(values.start, 30);
    });

    testWidgets('two sliders to a screen reader; off without onChanged', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(slider(const PixelRangeValues(20, 80), (_) {})),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Lowest')),
        isSemantics(isSlider: true, hasIncreaseAction: true),
      );
      expect(find.bySemanticsLabel('Highest'), findsOneWidget);
      await tester.pumpWidget(
        host(slider(const PixelRangeValues(20, 80), null)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Lowest')),
        isSemantics(isSlider: true, hasIncreaseAction: false),
      );
      handle.dispose();
    });
  });

  group('PixelRating', () {
    testWidgets('a press sets it; the arrows step it', (tester) async {
      var value = 2.0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => PixelRating(
              value: value,
              semanticLabel: 'Your rating',
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PixelRating));
      await tester.tapAt(Offset(box.left + box.width * 0.7, box.center.dy));
      await tester.pump();
      expect(value, 4);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(value, 5);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(value, 3);
    });

    testWidgets('right to left, the first star is on the right', (
      tester,
    ) async {
      var value = 0.0;
      await tester.pumpWidget(
        host(
          rtl: true,
          StatefulBuilder(
            builder: (context, setState) => PixelRating(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(PixelRating));
      await tester.tapAt(Offset(box.right - box.width * 0.1, box.center.dy));
      await tester.pump();
      expect(value, 1);
    });

    testWidgets('read-only takes no press and says its value', (tester) async {
      final handle = tester.ensureSemantics();
      var changes = 0;
      await tester.pumpWidget(
        host(
          PixelRating(
            value: 3.7,
            readOnly: true,
            semanticLabel: 'Average rating',
            onChanged: (_) => changes++,
          ),
        ),
      );
      await tester.tap(find.byType(PixelRating));
      expect(changes, 0);
      expect(find.bySemanticsLabel('Average rating'), findsOneWidget);
      handle.dispose();
    });
  });

  group('PixelMeter', () {
    testWidgets('says its label and its share', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const PixelMeter(value: 0.6, semanticLabel: 'Volume')),
      );
      expect(
        tester.getSemantics(find.byType(PixelMeter)),
        isSemantics(label: 'Volume', value: '60%'),
      );
      handle.dispose();
    });

    test('its colour is how far the reading is from the best band', () {
      final c = PixelColors.day();
      PixelRamp at(double v) =>
          PixelMeter(value: v, low: 0.5, high: 0.8, optimum: 0.2).rampOf(c);
      expect(at(0.3), c.success);
      expect(at(0.65), c.warning);
      expect(at(0.9), c.danger);
      expect(const PixelMeter(value: 0.9).rampOf(c), c.fill);
    });
  });

  testWidgets('whole art pixels at every density and at 200%', (tester) async {
    for (final dpr in dprs) {
      for (final scale in [1.0, 2.0]) {
        setView(tester, dpr, const Size(900, 2400));
        await tester.pumpWidget(
          host(
            textScale: scale,
            reduce: true,
            alignment: Alignment.topLeft,
            SingleChildScrollView(
              child: _wide(
                art: 180,
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PixelBanner(
                      tone: PixelTone.danger,
                      title: const Text('Payment failed'),
                      message: const Text('The card was declined.'),
                      actions: [
                        PixelButton(
                          onPressed: () {},
                          child: const Text('Retry'),
                        ),
                      ],
                      onDismiss: () {},
                    ),
                    const PixelSkeleton(height: 12),
                    const Align(child: PixelSkeleton.circle()),
                    const PixelStatusView(
                      icon: PixelIcons.tasks,
                      title: Text('No tasks yet'),
                      message: Text('Add one to start your day.'),
                    ),
                    PixelRangeSlider(
                      values: const PixelRangeValues(0.2, 0.7),
                      onChanged: (_) {},
                    ),
                    Align(child: PixelRating(value: 2.5, onChanged: (_) {})),
                    const PixelMeter(value: 0.4, low: 0.2, high: 0.8),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$dpr x$scale');
        expectWholeArt(tester, find.byType(Column).first, dpr);
      }
    }
  });
}
