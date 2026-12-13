// Banners, skeletons, status views and spinners.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  group('HologramBanner', () {
    testWidgets('a live region; its close key dismisses it', (tester) async {
      final handle = tester.ensureSemantics();
      var closed = 0;
      await pumpHost(
        tester,
        SizedBox(
          width: 600,
          child: HologramBanner(
            tone: HologramTone.warning,
            title: const Text('Offline'),
            message: const Text('Changes are kept here.'),
            onDismiss: () => closed++,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.text('Offline')),
        isSemantics(isLiveRegion: true),
      );
      final plane = tester.widget<HologramSurface>(
        find.byType(HologramSurface).first,
      );
      expect(plane.tone, HologramTone.warning);
      await tester.tap(find.bySemanticsLabel('Close'));
      expect(closed, 1);
      handle.dispose();
    });

    testWidgets('narrow, its actions go under the words', (tester) async {
      for (final (width, under) in [(700.0, false), (300.0, true)]) {
        await pumpHost(
          tester,
          SizedBox(
            width: width,
            child: HologramBanner(
              message: const Text('A new version is ready.'),
              actions: [
                HologramButton(onPressed: () {}, child: const Text('Update')),
              ],
            ),
          ),
        );
        final words = tester.getRect(find.text('A new version is ready.'));
        final key = tester.getRect(find.text('Update'));
        expect(key.top > words.bottom - 1, under);
      }
    });
  });

  group('HologramSkeleton', () {
    testWidgets('one says it loads; the rest say nothing', (tester) async {
      final handle = tester.ensureSemantics();
      // It scans on and on: pumped, not settled.
      await tester.pumpWidget(
        host(
          const SizedBox(
            width: 300,
            child: Column(
              children: [
                HologramSkeleton.circle(semanticLabel: 'Loading tasks'),
                HologramSkeleton.text(),
                HologramSkeleton(height: 60),
              ],
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Loading tasks'), findsOneWidget);
      expect(tester.getSize(find.byType(HologramSkeleton).at(2)).height, 60);
      expect(
        tester.getSize(find.byType(HologramSkeleton).first),
        const Size(40, 40),
      );
      handle.dispose();
    });

    testWidgets('still under Reduce Motion; no frames scheduled', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          reduce: true,
          const SizedBox(width: 200, child: HologramSkeleton()),
        ),
      );
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  testWidgets('HologramStatusView: the title is a heading; actions press', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var added = 0;
    await pumpHost(
      tester,
      HologramStatusView(
        tone: HologramTone.danger,
        title: const Text('Could not sync'),
        message: const Text('Check your connection.'),
        actions: [
          HologramButton(onPressed: () => added++, child: const Text('Retry')),
        ],
      ),
    );
    expect(
      tester.getSemantics(find.text('Could not sync')),
      isSemantics(label: 'Could not sync', isHeader: true),
    );
    await tester.tap(find.text('Retry'));
    expect(added, 1);
    handle.dispose();
  });

  group('HologramSpinner', () {
    testWidgets('a progress bar to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const HologramSpinner(semanticLabel: 'Saving')),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Saving'), findsOneWidget);
      await tester.pumpWidget(
        host(const HologramSpinner(value: 0.4, semanticLabel: 'Upload')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Upload')),
        isSemantics(value: '40'),
      );
      handle.dispose();
    });

    testWidgets('still under Reduce Motion, and with a value', (tester) async {
      await tester.pumpWidget(host(reduce: true, const HologramSpinner()));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      await tester.pumpWidget(host(const HologramSpinner(value: 0.5)));
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('grows with the text', (tester) async {
      await tester.pumpWidget(host(const HologramSpinner(), textScale: 2));
      expect(tester.getSize(find.byType(HologramSpinner)).width, 40);
    });
  });
}
