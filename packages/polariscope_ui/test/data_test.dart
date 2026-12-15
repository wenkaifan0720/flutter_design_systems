import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

void main() {
  testWidgets('a section header is heard as a header', (tester) async {
    await tester.pumpWidget(host(const PolariscopeSectionHeader('This week')));
    expect(
      tester.getSemantics(find.text('THIS WEEK')),
      isSemantics(isHeader: true, label: 'This week'),
    );
  });

  testWidgets('a list group holds its rows, header and footer', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: PolariscopeListGroup(
            header: 'Account',
            footer: 'Shown on invoices.',
            children: [
              const PolariscopeListTile(title: Text('Name')),
              PolariscopeListTile(title: const Text('Plan'), onTap: () => n++),
            ],
          ),
        ),
      ),
    );
    expect(find.text('ACCOUNT'), findsOneWidget);
    expect(find.text('Shown on invoices.'), findsOneWidget);
    await tester.tap(find.text('Plan'));
    await tester.pumpAndSettle();
    expect(n, 1);
  });

  testWidgets('a disclosure opens by touch and by keys', (tester) async {
    final log = <bool>[];
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: PolariscopeDisclosure(
            title: const Text('Billing'),
            onExpansionChanged: log.add,
            child: const Text('Invoices go out monthly.'),
          ),
        ),
      ),
    );
    expect(find.text('Invoices go out monthly.'), findsNothing);
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    expect(find.text('Invoices go out monthly.'), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Billing')),
      isSemantics(isExpanded: true, isButton: true),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text('Invoices go out monthly.'), findsNothing);
    expect(log, [true, false]);
  });

  testWidgets('an accordion keeps one open', (tester) async {
    await tester.pumpWidget(
      host(
        const SizedBox(
          width: 360,
          child: PolariscopeAccordion<String>(
            initiallyExpanded: {'a'},
            children: [
              PolariscopeDisclosure(
                value: 'a',
                title: Text('Plans'),
                child: Text('Plan body'),
              ),
              PolariscopeDisclosure(
                value: 'b',
                title: Text('Billing'),
                child: Text('Billing body'),
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Plan body'), findsOneWidget);
    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    expect(find.text('Billing body'), findsOneWidget);
    expect(find.text('Plan body'), findsNothing);
  });

  testWidgets('avatars, a group past its max, and a key cap', (tester) async {
    await tester.pumpWidget(
      host(
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PolariscopeAvatar(initials: 'al', semanticLabel: 'Ada Lovelace'),
            PolariscopeAvatarGroup(
              max: 2,
              semanticLabel: '4 people',
              children: [
                PolariscopeAvatar(initials: 'A'),
                PolariscopeAvatar(initials: 'B'),
                PolariscopeAvatar(initials: 'C'),
                PolariscopeAvatar(initials: 'D'),
              ],
            ),
            PolariscopeKbd('Ctrl', semanticLabel: 'Control'),
          ],
        ),
      ),
    );
    expect(find.bySemanticsLabel('Ada Lovelace'), findsOneWidget);
    expect(find.bySemanticsLabel('4 people'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('C'), findsNothing);
    expect(find.bySemanticsLabel('Control'), findsOneWidget);
  });

  testWidgets('a description list stacks when narrow', (tester) async {
    Future<double> gap(double width) async {
      await tester.pumpWidget(
        host(
          SizedBox(
            width: width,
            child: const PolariscopeDescriptionList(
              items: [PolariscopeDescription('Client', Text('Northwind'))],
            ),
          ),
        ),
      );
      return tester.getTopLeft(find.text('Northwind')).dy -
          tester.getTopLeft(find.text('Client')).dy;
    }

    expect(await gap(320), greaterThan(10));
    expect((await gap(480)).abs(), lessThan(6));
  });

  testWidgets('a stat says its figure and trend once', (tester) async {
    await tester.pumpWidget(
      host(
        const PolariscopeStat(
          label: 'Billable',
          value: '31.5 h',
          change: '4.5 h',
          trend: PolariscopeStatTrend.up,
          history: [1, 3, 2, 4],
        ),
      ),
    );
    expect(find.text('31.5 h'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Billable')), findsOneWidget);
  });

  testWidgets('a failed message offers to send again', (tester) async {
    final handle = tester.ensureSemantics();
    var n = 0;
    await tester.pumpWidget(
      host(
        SizedBox(
          width: 360,
          child: PolariscopeChatBubble(
            side: PolariscopeChatSide.outgoing,
            text: 'And the PDF.',
            status: PolariscopeChatStatus.failed,
            onRetry: () => n++,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(n, 1);
    // One button a screen reader finds inside the message.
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
    await tester.pumpAndSettle();
    expect(n, 2);
    handle.dispose();
  });

  testWidgets('a scroll area scrolls by its keys once focused', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        SizedBox(
          height: 200,
          width: 300,
          child: PolariscopeScrollArea(
            controller: controller,
            alwaysShown: true,
            semanticLabel: 'Entries',
            child: ListView.builder(
              controller: controller,
              itemCount: 40,
              itemExtent: 40,
              itemBuilder: (context, i) => Text('Entry $i'),
            ),
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });

  for (final (name, scale, rtl, day) in [
    ('200% text', 2.0, false, false),
    ('right to left by day', 1.0, true, true),
  ]) {
    testWidgets('the data parts lay out at $name', (tester) async {
      tester.view.physicalSize = const Size(390, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PolariscopeListGroup(
                  header: 'Account',
                  children: [
                    PolariscopeListTile(
                      title: Text('Name'),
                      trailing: Text('Ada'),
                    ),
                  ],
                ),
                const PolariscopeAccordion<int>(
                  initiallyExpanded: {0},
                  children: [
                    PolariscopeDisclosure(
                      value: 0,
                      title: Text('Tracking the hours'),
                      trailing: Text('3'),
                      child: Text('Start and stop from any screen.'),
                    ),
                  ],
                ),
                const PolariscopeAvatarGroup(
                  children: [
                    PolariscopeAvatar(initials: 'AL'),
                    PolariscopeAvatar(initials: 'GH'),
                  ],
                ),
                const PolariscopeDescriptionList(
                  items: [PolariscopeDescription('Rate', Text('€95 an hour'))],
                ),
                const PolariscopeTimeline(
                  entries: [
                    PolariscopeTimelineEntry(title: 'Sent', time: '09:40'),
                    PolariscopeTimelineEntry(
                      title: 'Awaiting payment',
                      status: PolariscopeTimelineStatus.current,
                    ),
                  ],
                ),
                const PolariscopeStat(
                  label: 'Billable',
                  value: '31.5 h',
                  change: '4.5 h',
                  trend: PolariscopeStatTrend.up,
                  comparison: 'vs last week',
                ),
                PolariscopeChatBubble(
                  side: PolariscopeChatSide.incoming,
                  sender: 'Grace',
                  text: 'Can you send the March hours?',
                  time: DateTime(2026, 12, 13, 9, 41),
                ),
                const PolariscopeMedia(aspectRatio: 16 / 9, caption: 'Studio'),
              ],
            ),
          ),
          textScale: scale,
          rtl: rtl,
          day: day,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
