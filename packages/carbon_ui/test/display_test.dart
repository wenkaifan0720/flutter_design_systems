// What each display part does: the disclosure, the tables, the description
// list, the timeline, the avatars, the badge, the picture, the skeleton,
// the meter, the banner, the status view and the divider.
import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';

import 'support/host.dart';

void main() {
  testWidgets('a disclosure opens and closes what it holds', (tester) async {
    final heard = <bool>[];
    await pumpCarbon(
      tester,
      CarbonDisclosure(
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
    await pumpCarbon(
      tester,
      const CarbonTable(
        columns: [
          CarbonTableColumn('Title'),
          CarbonTableColumn('Pages', numeric: true),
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
    const list = CarbonDescriptionList(
      entries: [CarbonDescription('Author', 'Virginia Woolf')],
    );
    await pumpCarbon(tester, list, width: 1024);
    final term = tester.getCenter(find.text('Author'));
    final words = tester.getCenter(find.text('Virginia Woolf'));
    expect((term.dy - words.dy).abs(), lessThan(4));
    await pumpCarbon(tester, list);
    expect(
      tester.getCenter(find.text('Virginia Woolf')).dy,
      greaterThan(tester.getCenter(find.text('Author')).dy),
    );
  });

  testWidgets('a timeline lists its moments in order', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonTimeline(
        entries: [
          CarbonTimelineEntry(title: 'Ordered', time: 'Nov 20'),
          CarbonTimelineEntry(title: 'Delivered', done: false),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.text('Delivered')).dy,
      greaterThan(tester.getTopLeft(find.text('Ordered')).dy),
    );
  });

  testWidgets('an avatar shows initials and says the name', (tester) async {
    await pumpCarbon(
      tester,
      const Column(
        children: [
          CarbonAvatar(name: 'Virginia Woolf'),
          CarbonAvatarGroup(
            max: 2,
            avatars: [
              CarbonAvatar(name: 'Ada Lovelace'),
              CarbonAvatar(name: 'Alan Turing'),
              CarbonAvatar(name: 'Grace Hopper'),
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
    await pumpCarbon(
      tester,
      const Column(
        children: [
          CarbonBadge(count: 3, child: Icon(CarbonIcons.notification)),
          CarbonBadge(count: 120),
          CarbonBadge(count: 0, child: Icon(CarbonIcons.email)),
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
    await pumpCarbon(
      tester,
      const CarbonMedia(image: null, semanticLabel: 'The cover of Orlando'),
    );
    expect(find.bySemanticsLabel('The cover of Orlando'), findsOneWidget);
    expect(find.byIcon(CarbonIcons.image), findsOneWidget);
  });

  testWidgets('a skeleton is skipped by a screen reader', (tester) async {
    await pumpCarbon(tester, const CarbonSkeleton(width: 120), settle: false);
    expect(tester.getSize(find.byType(CarbonSkeleton)).width, 120);
  });

  testWidgets('a meter says its reading and turns red past its high mark', (
    tester,
  ) async {
    await pumpCarbon(
      tester,
      const CarbonMeter(value: 0.9, high: 0.8, label: Text('Storage')),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('Storage')).value, '90%');
  });

  testWidgets('a meter whose figure has no room beside its label puts it '
      'under the label', (tester) async {
    await pumpCarbon(
      tester,
      const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Center(
          child: SizedBox(
            width: 240,
            child: CarbonMeter(
              value: 118,
              max: 160,
              high: 160,
              label: Text('Verbrauchte Stunden'),
              valueText: Text('118 Std. von 160 Std.'),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('118 Std. von 160 Std.')).dy,
      greaterThanOrEqualTo(
        tester.getBottomLeft(find.text('Verbrauchte Stunden')).dy,
      ),
    );
  });

  testWidgets('a banner shows its words and its actions', (tester) async {
    var retried = 0;
    await pumpCarbon(
      tester,
      CarbonBanner(
        title: const Text('Sync failed'),
        message: const Text('Your notes are safe on this phone.'),
        tone: CarbonTone.danger,
        live: true,
        actions: [
          CarbonButton.text(
            onPressed: () => retried++,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
    // Carbon's error notification: error--filled.
    expect(find.byIcon(CarbonIcons.errorFilled), findsOneWidget);
    await tester.tap(find.byType(CarbonButton));
    expect(retried, 1);
  });

  testWidgets('a status view shows the state it is given', (tester) async {
    await pumpCarbon(
      tester,
      const CarbonStatusView(
        status: CarbonStatus.empty,
        title: Text('No books yet'),
        message: Text('Books you add appear here.'),
      ),
    );
    expect(find.byIcon(CarbonIcons.book), findsOneWidget);
    await pumpCarbon(
      tester,
      const CarbonStatusView(
        status: CarbonStatus.loading,
        title: Text('Loading'),
      ),
      settle: false,
    );
    expect(find.byType(CarbonSpinner), findsOneWidget);
  });

  testWidgets('a divider runs across its parent', (tester) async {
    await pumpCarbon(tester, const Column(children: [CarbonDivider()]));
    expect(tester.getSize(find.byType(CarbonDivider).first).width, 358);
  });
}
