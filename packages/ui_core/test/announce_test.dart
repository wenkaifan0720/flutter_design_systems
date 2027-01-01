// What ui_core tells a screen reader where the platform takes no announcement
// from an app, as Android: the words stand in a live region for a moment.
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/announce.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// The words of the live regions.
List<String> _live() => [
  for (final node
      in find.semantics
          .byPredicate(
            (node) => node.getSemanticsData().flagsCollection.isLiveRegion,
          )
          .evaluate())
    node.label,
];

void main() {
  late BuildContext here;
  var taps = 0;
  setUp(() => taps = 0);

  Widget page({bool announces = false, Widget? child}) => harness(
    child ??
        Builder(
          builder: (context) {
            here = context;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(child: Text('page')),
            );
          },
        ),
    wrap: (context, navigator) => MediaQuery(
      data: MediaQuery.of(context).copyWith(supportsAnnounce: announces),
      child: navigator!,
    ),
  );

  testWidgets('they stand in one for a second, unseen', (tester) async {
    await tester.pumpWidget(page());
    rawAnnounce(here, 'Milk, 2 of 3');
    await tester.pump();
    expect(_live(), ['Milk, 2 of 3']);
    // It takes no press from the page.
    await tester.tapAt(const Offset(1, 1));
    expect(taps, 1);
    await tester.pump(const Duration(milliseconds: 500));
    // The next words take the place of the last ones, for a second of theirs.
    rawAnnounce(here, 'Milk, 3 of 3');
    await tester.pump();
    expect(_live(), ['Milk, 3 of 3']);
    await tester.pump(const Duration(milliseconds: 900));
    expect(_live(), ['Milk, 3 of 3']);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    expect(_live(), isEmpty);
    expect(tester.takeAnnouncements(), isEmpty);
  });

  testWidgets('an app taken down meanwhile takes them along', (tester) async {
    await tester.pumpWidget(page());
    rawAnnounce(here, 'Saved');
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(page());
    rawAnnounce(here, 'Saved again');
    await tester.pump();
    expect(_live(), ['Saved again']);
  });

  testWidgets('so does one that is gone before they came', (tester) async {
    await tester.pumpWidget(page());
    final left = <Object>{};
    void follow(ObjectEvent event) {
      if (event.object is! OverlayEntry) return;
      if (event is ObjectCreated) left.add(event.object);
      if (event is ObjectDisposed) left.remove(event.object);
    }

    FlutterMemoryAllocations.instance.addListener(follow);
    addTearDown(() => FlutterMemoryAllocations.instance.removeListener(follow));
    rawAnnounce(here, 'Milk, 2 of 3');
    expect(left, hasLength(1));
    await tester.pumpWidget(const SizedBox());
    expect(left, isEmpty);
  });

  testWidgets('a part with a live region of its own says it there', (
    tester,
  ) async {
    await tester.pumpWidget(page());
    rawAnnounce(here, 'Not a name', ownRegion: true);
    await tester.pump();
    expect(_live(), isEmpty);
  });

  testWidgets('where the platform takes announcements, it gets one', (
    tester,
  ) async {
    await tester.pumpWidget(page(announces: true));
    rawAnnounce(here, 'Saved');
    await tester.pump();
    expect(_live(), isEmpty);
    expect(tester.takeAnnouncements().single.message, 'Saved');
  });

  testWidgets('a field\'s error is said once', (tester) async {
    Widget field(String? error) => page(
      child: RawInputDecorator(
        labelText: 'Name',
        errorText: error,
        builder: (context, parts) =>
            Column(children: [parts.label!, parts.control, ?parts.error]),
        child: const SizedBox(width: 100, height: 40),
      ),
    );
    await tester.pumpWidget(field(null));
    await tester.pumpWidget(field('Say who you are'));
    await tester.pump();
    expect(_live(), ['Say who you are']);
  });

  group('for TalkBack,', () {
    final android = TargetPlatformVariant.only(TargetPlatform.android);
    // The node the platform gets: none that is merged into the one round it.
    SemanticsNode nodeOf(String label) {
      var node = find.semantics.byLabel(label).evaluate().single;
      while (node.isMergedIntoParent) {
        node = node.parent!;
      }
      return node;
    }

    SemanticsData dataOf(String label) => nodeOf(label).getSemanticsData();
    void perform(String label, SemanticsAction action) =>
        semanticsOwner().performAction(nodeOf(label).id, action);

    testWidgets('a button that opens something can open and close it', (
      tester,
    ) async {
      var presses = 0;
      Widget button({bool? open, bool enabled = true}) => harness(
        Center(
          child: RawButton(
            onPressed: enabled ? () => presses++ : null,
            expanded: open,
            builder: (context, states, _) => const Text('More'),
          ),
        ),
      );
      await tester.pumpWidget(button(open: false));
      expect(dataOf('More').hasAction(SemanticsAction.expand), isTrue);
      expect(dataOf('More').hasAction(SemanticsAction.collapse), isFalse);
      perform('More', SemanticsAction.expand);
      expect(presses, 1);
      await tester.pumpWidget(button(open: true));
      expect(dataOf('More').hasAction(SemanticsAction.expand), isFalse);
      expect(dataOf('More').hasAction(SemanticsAction.collapse), isTrue);
      await tester.pumpWidget(button(open: true, enabled: false));
      expect(dataOf('More').hasAction(SemanticsAction.collapse), isFalse);
      await tester.pumpWidget(button());
      expect(dataOf('More').hasAction(SemanticsAction.expand), isFalse);
    });

    testWidgets('so does the header of a part that folds', (tester) async {
      await tester.pumpWidget(
        harness(
          RawDisclosure(
            headerBuilder: (context, details) => RawButton(
              onPressed: details.toggle,
              builder: (context, states, _) => const Text('Delivery'),
            ),
            bodyBuilder: (context, details) => const Text('Two days'),
          ),
        ),
      );
      perform('Delivery', SemanticsAction.expand);
      await tester.pumpAndSettle();
      expect(find.text('Two days'), findsOne);
      expect(dataOf('Delivery').hasAction(SemanticsAction.collapse), isTrue);
    });

    testWidgets('a heading that is given no level has one', (tester) async {
      Widget heading({int? level}) => harness(
        RawPressableHeading(
          level: level,
          child: RawButton(
            onPressed: () {},
            builder: (context, states, _) => const Text('Delivery'),
          ),
        ),
      );
      await tester.pumpWidget(heading());
      expect(dataOf('Delivery').headingLevel, 2);
      await tester.pumpWidget(heading(level: 3));
      expect(dataOf('Delivery').headingLevel, 3);
    }, variant: android);
  });
}
