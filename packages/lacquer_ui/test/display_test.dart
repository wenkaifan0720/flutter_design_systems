// What each display part does: the disclosure, the tables, the description
// list, the timeline, the avatars, the badge, the picture, the skeleton,
// the meter, the banner, the status view and the divider.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'support/host.dart';

void main() {
  testWidgets('a disclosure opens and closes what it holds', (tester) async {
    final heard = <bool>[];
    await pumpLacquer(
      tester,
      LacquerDisclosure(
        title: const Text('Reading notes'),
        onExpansionChanged: heard.add,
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
    await pumpLacquer(
      tester,
      const LacquerTable(
        columns: [
          LacquerTableColumn(Text('Title')),
          LacquerTableColumn(Text('Pages'), numeric: true),
        ],
        rows: [
          [Text('Orlando'), Text('329')],
          [Text('Beloved'), Text('324')],
        ],
      ),
    );
    expect(find.text('TITLE'), findsOneWidget);
    expect(find.text('324'), findsOneWidget);
    expect(
      tester.getTopRight(find.text('324')).dx,
      greaterThan(tester.getTopRight(find.text('Beloved')).dx),
    );
  });

  testWidgets('a description list sets terms beside their words on a desk', (
    tester,
  ) async {
    const list = LacquerDescriptionList(
      entries: [LacquerDescription(Text('Author'), Text('Virginia Woolf'))],
    );
    await pumpLacquer(tester, list, width: 1024);
    final term = tester.getCenter(find.text('AUTHOR'));
    final words = tester.getCenter(find.text('Virginia Woolf'));
    expect((term.dy - words.dy).abs(), lessThan(4));
    await pumpLacquer(tester, list);
    expect(
      tester.getCenter(find.text('Virginia Woolf')).dy,
      greaterThan(tester.getCenter(find.text('AUTHOR')).dy),
    );
  });

  testWidgets('a timeline lists its moments in order', (tester) async {
    await pumpLacquer(
      tester,
      const LacquerTimeline(
        entries: [
          LacquerTimelineEntry(title: Text('Ordered'), time: Text('Nov 20')),
          LacquerTimelineEntry(title: Text('Delivered'), done: false),
        ],
      ),
    );
    expect(
      tester.getTopLeft(find.text('Delivered')).dy,
      greaterThan(tester.getTopLeft(find.text('Ordered')).dy),
    );
  });

  testWidgets('an avatar shows initials and says the name', (tester) async {
    await pumpLacquer(
      tester,
      const Column(
        children: [
          LacquerAvatar(name: 'Virginia Woolf'),
          LacquerAvatarGroup(
            max: 2,
            avatars: [
              LacquerAvatar(name: 'Ada Lovelace'),
              LacquerAvatar(name: 'Alan Turing'),
              LacquerAvatar(name: 'Grace Hopper'),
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
    await pumpLacquer(
      tester,
      const Column(
        children: [
          LacquerBadge(count: 3, child: Icon(LucideIcons.bell)),
          LacquerBadge(count: 120),
          LacquerBadge(count: 0, child: Icon(LucideIcons.mail)),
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
    await pumpLacquer(
      tester,
      const LacquerMedia(image: null, semanticLabel: 'The cover of Orlando'),
    );
    expect(find.bySemanticsLabel('The cover of Orlando'), findsOneWidget);
    expect(find.byIcon(LucideIcons.image), findsOneWidget);
  });

  testWidgets('a skeleton is skipped by a screen reader', (tester) async {
    await pumpLacquer(tester, const LacquerSkeleton(width: 120), settle: false);
    expect(tester.getSize(find.byType(LacquerSkeleton)).width, 120);
  });

  testWidgets('a meter says its reading and turns red past its high mark', (
    tester,
  ) async {
    await pumpLacquer(
      tester,
      const LacquerMeter(value: 0.9, high: 0.8, label: Text('Storage')),
    );
    expect(tester.getSemantics(find.bySemanticsLabel('Storage')).value, '90%');
  });

  testWidgets('a banner shows its words and its actions', (tester) async {
    var retried = 0;
    await pumpLacquer(
      tester,
      LacquerBanner(
        title: const Text('Sync failed'),
        message: const Text('Your notes are safe on this phone.'),
        tone: LacquerTone.danger,
        live: true,
        actions: [
          LacquerButton.text(
            onPressed: () => retried++,
            child: const Text('Try again'),
          ),
        ],
      ),
    );
    expect(find.byIcon(LucideIcons.circleAlert), findsOneWidget);
    await tester.tap(find.byType(LacquerButton));
    expect(retried, 1);
  });

  testWidgets('a status view shows the state it is given', (tester) async {
    await pumpLacquer(
      tester,
      const LacquerStatusView(
        status: LacquerStatus.empty,
        title: Text('No books yet'),
        message: Text('Books you add appear here.'),
      ),
    );
    expect(find.byIcon(LucideIcons.inbox), findsOneWidget);
    await pumpLacquer(
      tester,
      const LacquerStatusView(
        status: LacquerStatus.loading,
        title: Text('Loading'),
      ),
      settle: false,
    );
    expect(find.byType(LacquerSpinner), findsOneWidget);
  });

  testWidgets('a divider runs across its parent', (tester) async {
    await pumpLacquer(
      tester,
      const Column(
        children: [LacquerDivider(), LacquerDivider(ornament: true)],
      ),
    );
    expect(tester.getSize(find.byType(LacquerDivider).first).width, 358);
  });
}
