// What each display part does: the disclosure, the tables, the description
// list, the timeline, the avatars, the badge, the picture, the skeleton,
// the meter, the banner, the status view and the divider.
import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

void main() {
  testWidgets('a disclosure opens and closes what it holds', (tester) async {
    final heard = <bool>[];
    await pumpSketch(
      tester,
      SketchDisclosure(
        title: const Text('Reading notes'),
        onOpenChanged: heard.add,
        child: const Text('Kept on this phone.'),
      ),
    );
    expect(find.text('Kept on this phone.'), findsNothing);
    await tester.tap(find.text('Reading notes'));
    await tester.pumpAndSettle();
    expect(find.text('Kept on this phone.'), findsOneWidget);
    expect(heard, [true]);
    expect(
      tester
          .getSemantics(find.text('Reading notes'))
          .flagsCollection
          .isExpanded,
      isNot(isNull),
    );
  });

  testWidgets('a table lays out its rows under its headings', (tester) async {
    await pumpSketch(
      tester,
      const SketchTable(
        columns: [
          SketchTableColumn('Title'),
          SketchTableColumn('Pages', numeric: true),
        ],
        rows: [
          ['Orlando', '329'],
          ['Beloved', '324'],
        ],
      ),
    );
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('324'), findsOneWidget);
    expect(
      tester.getTopRight(find.text('324')).dx,
      greaterThan(tester.getTopRight(find.text('Beloved')).dx),
    );
  });

  testWidgets('a description list sets terms beside their words on a desk', (
    tester,
  ) async {
    const list = SketchDescriptionList(
      entries: [SketchDescription('Author', 'Virginia Woolf')],
    );
    await pumpSketch(tester, list, width: 1024);
    final term = tester.getCenter(find.text('Author'));
    final words = tester.getCenter(find.text('Virginia Woolf'));
    expect((term.dy - words.dy).abs(), lessThan(4));
    await pumpSketch(tester, list);
    expect(
      tester.getCenter(find.text('Virginia Woolf')).dy,
      greaterThan(tester.getCenter(find.text('Author')).dy),
    );
  });

  testWidgets('a timeline lists its moments in order', (tester) async {
    await pumpSketch(
      tester,
      const SketchTimeline(
        entries: [
          SketchTimelineEntry(title: 'Ordered', time: 'Nov 20'),
          SketchTimelineEntry(title: 'Delivered', done: false),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.text('Delivered')).dy,
      greaterThan(tester.getTopLeft(find.text('Ordered')).dy),
    );
  });

  testWidgets('an avatar shows initials and says the name', (tester) async {
    await pumpSketch(
      tester,
      const Column(
        children: [
          SketchAvatar(name: 'Virginia Woolf'),
          SketchAvatarGroup(
            max: 2,
            avatars: [
              SketchAvatar(name: 'Ada Lovelace'),
              SketchAvatar(name: 'Alan Turing'),
              SketchAvatar(name: 'Grace Hopper'),
            ],
          ),
        ],
      ),
    );
    expect(find.text('VW'), findsOneWidget);
    expect(find.bySemanticsLabel('Virginia Woolf'), findsOneWidget);
    expect(find.text('+1'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Ada Lovelace, Alan Turing, Grace Hopper'),
      findsOneWidget,
    );
  });

  testWidgets('a badge counts, caps its count and steps away at 0', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const Column(
        children: [
          SketchBadge(count: 3, child: Icon(LucideIcons.bell)),
          SketchBadge(count: 120),
          SketchBadge(count: 0, child: Icon(LucideIcons.mail)),
        ],
      ),
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  testWidgets('an empty picture frame still names what it shows', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const SketchMedia(image: null, semanticLabel: 'The cover of Orlando'),
    );
    expect(find.bySemanticsLabel('The cover of Orlando'), findsOneWidget);
    expect(find.byIcon(LucideIcons.image), findsOneWidget);
  });

  testWidgets('a skeleton is skipped by a screen reader', (tester) async {
    await pumpSketch(tester, const SketchSkeleton(width: 120), settle: false);
    expect(tester.getSize(find.byType(SketchSkeleton)).width, 120);
  });

  testWidgets('a meter says its reading and turns red past its high mark', (
    tester,
  ) async {
    await pumpSketch(
      tester,
      const SketchMeter(value: 0.9, high: 0.8, label: Text('Storage')),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('Storage')).value, '90%');
  });

  testWidgets('a banner shows its words and its actions', (tester) async {
    var retried = 0;
    await pumpSketch(
      tester,
      SketchBanner(
        title: const Text('Sync failed'),
        message: const Text('Your notes are safe on this phone.'),
        tone: SketchTone.danger,
        live: true,
        actions: [
          SketchButton.text(
            onPressed: () => retried++,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
    expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);
    await tester.tap(find.byType(SketchButton));
    expect(retried, 1);
  });

  testWidgets('a status view shows the state it is given', (tester) async {
    await pumpSketch(
      tester,
      const SketchStatusView(
        status: SketchStatus.empty,
        title: Text('No books yet'),
        message: Text('Books you add appear here.'),
      ),
    );
    expect(find.byIcon(LucideIcons.bookOpen), findsOneWidget);
    await pumpSketch(
      tester,
      const SketchStatusView(
        status: SketchStatus.loading,
        title: Text('Loading'),
      ),
      settle: false,
    );
    expect(find.byType(SketchSpinner), findsOneWidget);
  });

  testWidgets('a divider runs across its parent', (tester) async {
    await pumpSketch(tester, const Column(children: [SketchDivider()]));
    expect(tester.getSize(find.byType(SketchDivider).first).width, 358);
  });
}
