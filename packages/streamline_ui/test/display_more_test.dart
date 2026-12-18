// Tags, banners, meters, skeletons, avatars, description lists, page dots and
// ratings: what a screen reader hears, what keys and taps do, how they lay
// out with large text and right to left, and that nothing ticks at rest.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

import 'support.dart';

void main() {
  group('tag', () {
    testWidgets('its close key names it and takes it off; at 200% text a '
        'narrow tag cuts its words short', (tester) async {
      var gone = 0;
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 120,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamlineTag(
                label: 'Window seat by the aisle',
                tone: StreamlineTone.success,
                onDeleted: () => gone++,
              ),
            ),
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
      final close = find.bySemanticsLabel(
        RegExp('^Delete Window seat by the aisle'),
      );
      expect(close, findsOneWidget);
      await tester.tap(close);
      expect(gone, 1);
    });

    testWidgets('a tag with a close key is drawn as tall as one without; '
        "its key takes a finger's reach", (tester) async {
      await tester.pumpWidget(
        host(
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamlineTag(label: 'Sleeper', onDeleted: () {}),
              const StreamlineTag(label: 'Boarding'),
            ],
          ),
        ),
      );
      // The lozenge each tag draws.
      final faces = tester
          .widgetList<StreamlineTag>(find.byType(StreamlineTag))
          .map(
            (w) => tester
                .getSize(
                  find
                      .descendant(
                        of: find.byWidget(w),
                        matching: find.bySubtype<CustomPaint>(),
                      )
                      .first,
                )
                .height,
          )
          .toSet();
      expect(faces, {28});
      // The layout grows round the face to the key's reach, Streamline's
      // floor for a finger.
      expect(
        tester.getSize(find.byType(StreamlineTag).first).height,
        StreamlineTheme.tapTargets.touch.height,
      );
    });
  });

  group('banner', () {
    testWidgets('a danger banner is announced; its close key closes it', (
      tester,
    ) async {
      var closed = false;
      await tester.pumpWidget(
        host(
          StreamlineBanner(
            tone: StreamlineTone.danger,
            message: const Text('Your seat could not be held.'),
            onDismiss: () => closed = true,
          ),
        ),
      );
      final node = tester.getSemantics(
        find
            .ancestor(
              of: find.text('Your seat could not be held.'),
              matching: find.byType(Semantics),
            )
            .first,
      );
      expect(node.flagsCollection.isLiveRegion, isTrue);
      expect(
        find.byWidgetPredicate(
          (w) => w is StreamlineIcon && w.icon == StreamlineIcons.error,
        ),
        findsOneWidget,
      );
      await tester.tap(find.byType(StreamlineIconButton));
      expect(closed, isTrue);
    });

    testWidgets('at 200% text on a phone nothing overflows', (tester) async {
      tester.view
        ..physicalSize = const Size(390, 844)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          StreamlineBanner(
            tone: StreamlineTone.warning,
            title: const Text('Line closed at Fenwick'),
            message: const Text('Coaches run between Fenwick and Dorley.'),
            actions: [
              StreamlineButton(onPressed: () {}, child: const Text('Coaches')),
            ],
            onDismiss: () {},
          ),
          textScale: 2,
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('meter', () {
    testWidgets('it says its measure', (tester) async {
      await tester.pumpWidget(
        host(
          const StreamlineMeter(
            value: 0.42,
            semanticLabel: 'Seats taken',
            semanticValue: '42 of 100',
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(StreamlineMeter)),
        matchesSemantics(label: 'Seats taken', value: '42 of 100'),
      );
      expect(tester.getSize(find.byType(StreamlineMeter)).height, 16);
    });
  });

  group('skeleton', () {
    testWidgets('it says it is loading and schedules no frame', (tester) async {
      await tester.pumpWidget(
        host(
          const Column(
            children: [
              StreamlineSkeleton.circle(),
              StreamlineSkeleton(width: 140),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.bySemanticsLabel('Loading'), findsNWidgets(2));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('avatar', () {
    testWidgets('initials grow with text up to 1.6 times; a portrait keeps '
        'its size; a group counts the rest', (tester) async {
      await tester.pumpWidget(
        host(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StreamlineAvatar(initials: 'AL', semanticLabel: 'Ada Lund'),
              StreamlineAvatar(
                semanticLabel: 'Ben Kerr',
                child: ColoredBox(color: Color(0xFF4A6B8A)),
              ),
            ],
          ),
          textScale: 2,
        ),
      );
      expect(tester.getSize(find.bySemanticsLabel('Ada Lund')).width, 64);
      expect(tester.getSize(find.bySemanticsLabel('Ben Kerr')).width, 40);
      await tester.pumpWidget(
        host(
          const StreamlineAvatarGroup(
            max: 3,
            semanticLabel: 'Ada, Ben, Cleo and 2 more',
            children: [
              StreamlineAvatar(initials: 'AL'),
              StreamlineAvatar(initials: 'BK'),
              StreamlineAvatar(initials: 'CM'),
              StreamlineAvatar(initials: 'DN'),
              StreamlineAvatar(initials: 'EO'),
            ],
          ),
          textScale: 2,
        ),
      );
      expect(find.text('\u200E+2'), findsOneWidget);
      expect(find.text('DN'), findsNothing);
      // Four portholes of 40, each lying 8 over the next.
      expect(tester.getSize(find.byType(StreamlineAvatarGroup)).width, 136);
    });

    testWidgets('right to left, the first lies at the right, on top', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const StreamlineAvatarGroup(
            children: [
              StreamlineAvatar(initials: 'AL'),
              StreamlineAvatar(initials: 'BK'),
            ],
          ),
          rtl: true,
        ),
      );
      expect(
        tester.getCenter(find.text('AL')).dx,
        greaterThan(tester.getCenter(find.text('BK')).dx),
      );
    });
  });

  group('description list', () {
    testWidgets('side by side when wide; each detail under its term when '
        'narrow', (tester) async {
      Future<void> at(double width) => tester.pumpWidget(
        host(
          Center(
            child: SizedBox(
              width: width,
              child: const StreamlineDescriptionList(
                items: [
                  StreamlineDescription('Departs', Text('Fenwick, 08:40')),
                  StreamlineDescription('Arrives', Text('Dorley, 11:05')),
                ],
              ),
            ),
          ),
        ),
      );
      await at(500);
      expect(
        tester.getTopLeft(find.text('Fenwick, 08:40')).dx,
        greaterThan(tester.getTopRight(find.text('Departs')).dx),
      );
      await at(300);
      expect(
        tester.getTopLeft(find.text('Fenwick, 08:40')).dy,
        greaterThan(tester.getBottomLeft(find.text('Departs')).dy - 1),
      );
    });
  });

  group('page dots', () {
    testWidgets('each lamp names its page and takes you there; right to '
        'left, the first is at the right', (tester) async {
      int? went;
      await tester.pumpWidget(
        host(
          StreamlinePageDots(
            pageCount: 4,
            page: 1,
            onPageChanged: (i) => went = i,
          ),
          rtl: true,
        ),
      );
      final first = find.bySemanticsLabel('Slide 1 of 4');
      final last = find.bySemanticsLabel('Slide 4 of 4');
      expect(
        tester.getCenter(first).dx,
        greaterThan(tester.getCenter(last).dx),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Slide 2 of 4')),
        matchesSemantics(
          label: 'Slide 2 of 4',
          isSelected: true,
          hasSelectedState: true,
          isButton: true,
          hasTapAction: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(last);
      expect(went, 3);
    });
  });

  group('carousel', () {
    testWidgets('its keys and lamps turn it; the slide shows behind the '
        'window', (tester) async {
      final pages = <int>[];
      await tester.pumpWidget(
        host(
          SizedBox(
            width: 400,
            child: StreamlineCarousel(
              height: 160,
              semanticLabel: 'Carriages',
              itemCount: 3,
              onPageChanged: pages.add,
              itemBuilder: (context, i) => Center(child: Text('Car $i')),
            ),
          ),
        ),
      );
      expect(find.text('Car 0'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Next page'));
      await tester.pumpAndSettle();
      expect(pages.last, 1);
      await tester.tap(find.bySemanticsLabel('Slide 3 of 3'));
      await tester.pumpAndSettle();
      expect(pages.last, 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('rating', () {
    testWidgets('a tap sets it; arrow keys step it; read only takes no '
        'focus', (tester) async {
      var stars = 2.0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) => StreamlineRating(
              value: stars,
              semanticLabel: 'Your rating',
              autofocus: true,
              onChanged: (v) => setState(() => stars = v),
            ),
          ),
        ),
      );
      final box = tester.getRect(find.byType(StreamlineRating));
      // The fourth of five lamps.
      await tester.tapAt(Offset(box.left + box.width * 0.7, box.center.dy));
      await tester.pumpAndSettle();
      expect(stars, 4);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(stars, 5);

      await tester.pumpWidget(
        host(
          const StreamlineRating(
            value: 3,
            readOnly: true,
            onChanged: null,
            semanticLabel: 'Rated 3',
          ),
        ),
      );
      // Tab passes it by.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(
        FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StreamlineRating>(),
        isNull,
      );
    });
  });
}
