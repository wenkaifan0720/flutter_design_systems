import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// The list and data parts, at rest and in their states.
class ListsSheet extends StatefulWidget {
  const ListsSheet({super.key});

  @override
  State<ListsSheet> createState() => _ListsSheetState();
}

class _ListsSheetState extends State<ListsSheet> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final t = PolariscopeTheme.of(context);
    return SizedBox(
      width: 360,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: t.textTheme.caption.copyWith(
              letterSpacing: 1.2,
              color: t.colors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            c,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 40,
        runSpacing: 36,
        children: [
          _group(context, 'List group', [
            PolariscopeListGroup(
              header: 'Account',
              footer: 'Shown on every invoice.',
              children: [
                const PolariscopeListTile(
                  leading: PolariscopeIcon(PolariscopeIcons.user),
                  title: Text('Name'),
                  trailing: Text('Ada Lovelace'),
                ),
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.work),
                  title: const Text('Plan'),
                  subtitle: const Text('Renews on 1 January'),
                  trailing: const PolariscopeIcon(PolariscopeIcons.chevronEnd),
                  onTap: () {},
                ),
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.bell),
                  title: const Text('Reminders'),
                  trailing: const Text('Weekdays'),
                  onTap: () {},
                ),
              ],
            ),
            PolariscopeSectionHeader(
              'Recent',
              trailing: PolariscopeLink(
                onPressed: () {},
                child: const Text('See all'),
              ),
            ),
          ]),
          _group(context, 'Disclosure and accordion', [
            const PolariscopeDisclosure(
              title: Text('Billing details'),
              initiallyExpanded: true,
              child: Text(
                'Invoices go out on the first of the month, '
                'with the hours of every project.',
              ),
            ),
            const PolariscopeAccordion<String>(
              initiallyExpanded: {'b'},
              children: [
                PolariscopeDisclosure(
                  value: 'a',
                  leading: PolariscopeIcon(PolariscopeIcons.timer),
                  title: Text('Tracking'),
                  trailing: Text('3'),
                  child: Text('Start and stop the timer from any screen.'),
                ),
                PolariscopeDisclosure(
                  value: 'b',
                  leading: PolariscopeIcon(PolariscopeIcons.chart),
                  title: Text('Reports'),
                  child: Text('Weekly totals per client, as PDF or CSV.'),
                ),
                PolariscopeDisclosure(
                  value: 'c',
                  leading: PolariscopeIcon(PolariscopeIcons.archive),
                  title: Text('Archive'),
                  enabled: false,
                  child: Text('Closed projects.'),
                ),
              ],
            ),
          ]),
          _group(context, 'People and keys', [
            Row(
              children: [
                const PolariscopeAvatar(
                  initials: 'AL',
                  semanticLabel: 'Ada Lovelace',
                ),
                const SizedBox(width: 12),
                const PolariscopeAvatar(
                  initials: 'GH',
                  size: 32,
                  semanticLabel: 'Grace Hopper',
                ),
                const SizedBox(width: 24),
                PolariscopeAvatarGroup(
                  max: 3,
                  semanticLabel: '5 people',
                  children: const [
                    PolariscopeAvatar(initials: 'AL'),
                    PolariscopeAvatar(initials: 'GH'),
                    PolariscopeAvatar(initials: 'KJ'),
                    PolariscopeAvatar(initials: 'MH'),
                    PolariscopeAvatar(initials: 'RF'),
                  ],
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Search', style: t.textTheme.body),
                const PolariscopeKbd('Ctrl', semanticLabel: 'Control'),
                const PolariscopeKbd('K'),
              ],
            ),
            const PolariscopeDescriptionList(
              items: [
                PolariscopeDescription('Client', Text('Northwind')),
                PolariscopeDescription('Rate', Text('€95 an hour')),
                PolariscopeDescription('Billed', Text('Monthly, net 30')),
              ],
            ),
          ]),
          _group(context, 'Timeline and stat', [
            const PolariscopeTimeline(
              entries: [
                PolariscopeTimelineEntry(
                  title: 'Invoice sent',
                  subtitle: 'INV-0042 to Northwind',
                  time: '09:40',
                ),
                PolariscopeTimelineEntry(
                  title: 'Awaiting payment',
                  time: 'Now',
                  status: PolariscopeTimelineStatus.current,
                ),
                PolariscopeTimelineEntry(
                  title: 'Paid',
                  status: PolariscopeTimelineStatus.upcoming,
                ),
              ],
            ),
            const PolariscopeCard(
              child: PolariscopeStat(
                label: 'Billable this week',
                value: '31.5 h',
                change: '4.5 h',
                trend: PolariscopeStatTrend.up,
                comparison: 'vs last week',
                history: [22, 26, 24, 29, 27, 31.5],
                historySummary: 'Rising over six weeks',
              ),
            ),
          ]),
          _group(context, 'Chat and media', [
            PolariscopeChatBubble(
              side: PolariscopeChatSide.incoming,
              sender: 'Grace',
              text: 'Can you send the March hours?',
              position: PolariscopeChatRunPosition.first,
            ),
            PolariscopeChatBubble(
              side: PolariscopeChatSide.incoming,
              text: 'Just the billable ones.',
              position: PolariscopeChatRunPosition.last,
              time: DateTime(2026, 12, 13, 9, 41),
            ),
            PolariscopeChatBubble(
              side: PolariscopeChatSide.outgoing,
              text: 'Sending them now.',
              time: DateTime(2026, 12, 13, 9, 42),
              status: PolariscopeChatStatus.read,
            ),
            PolariscopeChatBubble(
              side: PolariscopeChatSide.outgoing,
              text: 'And the PDF.',
              status: PolariscopeChatStatus.failed,
              onRetry: () {},
            ),
            const PolariscopeMedia(
              aspectRatio: 16 / 9,
              caption: 'Studio, north light',
            ),
          ]),
          _group(context, 'Scroll area', [
            SizedBox(
              height: 200,
              child: PolariscopeCard(
                padding: const EdgeInsets.all(6),
                child: PolariscopeScrollArea(
                  controller: _scroll,
                  alwaysShown: true,
                  semanticLabel: 'Entries',
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    itemCount: 20,
                    itemBuilder: (context, i) => PolariscopeListTile(
                      title: Text('Entry ${i + 1}'),
                      trailing: Text('${(i * 17) % 60 + 10} min'),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}
