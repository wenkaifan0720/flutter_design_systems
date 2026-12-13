import 'package:polariscope_ui/polariscope_ui.dart';

/// The list and data parts, at rest and in their states.
class ListsSheet extends StatefulWidget {
  const ListsSheet({super.key});

  @override
  State<ListsSheet> createState() => _ListsSheetState();
}

typedef _Invoice = ({String id, String client, double amount, String status});

class _Node {
  const _Node(this.name, [this.children = const []]);
  final String name;
  final List<_Node> children;
}

const _projects = [
  _Node('Northwind', [
    _Node('Brand refresh', [_Node('Logo'), _Node('Type')]),
    _Node('Annual report'),
  ]),
  _Node('Contoso', [_Node('Onboarding')]),
  _Node('Internal'),
];

String _money(double v) {
  final whole = v.round().toString();
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (m) => ',',
  );
  return '£$grouped';
}

// Stand-ins for photos: a sky over a ground, in each slide's light.
const _slides = [
  ('North light', [Color(0xFF6E8FB5), Color(0xFF2B3A4E)]),
  ('Bench', [Color(0xFFB59A6E), Color(0xFF4E3B2B)]),
  ('Kiln', [Color(0xFFC0745A), Color(0xFF3E2220)]),
  ('Yard', [Color(0xFF7FA07A), Color(0xFF26372A)]),
];

class _Slide extends StatelessWidget {
  const _Slide({required this.title, required this.colors});

  final String title;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return Semantics(
      label: title,
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(t.shapes.plate - 8),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.bottomStart,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: ExcludeSemantics(
              child: Text(
                title,
                style: t.textTheme.label.copyWith(
                  color: const Color(0xFFFFFFFF),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ListsSheetState extends State<ListsSheet> {
  final ScrollController _scroll = ScrollController();
  late final PolariscopeDataTableController<_Invoice> _table =
      PolariscopeDataTableController(
        rows: const [
          (id: 'INV-0041', client: 'Northwind', amount: 1280, status: 'Paid'),
          (id: 'INV-0042', client: 'Contoso', amount: 760, status: 'Due'),
          (id: 'INV-0043', client: 'Fabrikam', amount: 2140, status: 'Late'),
          (id: 'INV-0044', client: 'Litware', amount: 395, status: 'Paid'),
          (id: 'INV-0045', client: 'Tailspin', amount: 980, status: 'Due'),
          (id: 'INV-0046', client: 'Adatum', amount: 1525, status: 'Paid'),
        ],
        rowKey: (r) => r.id,
        pageSize: 4,
        columns: [
          PolariscopeDataColumn(
            id: 'client',
            label: 'Client',
            sortKey: (r) => r.client,
          ),
          PolariscopeDataColumn(
            id: 'amount',
            label: 'Amount',
            numeric: true,
            sortKey: (r) => r.amount,
          ),
          const PolariscopeDataColumn(id: 'status', label: 'Status'),
        ],
      )..toggle((
        id: 'INV-0042',
        client: 'Contoso',
        amount: 760,
        status: 'Due',
      ));
  late final PolariscopeTreeController<_Node> _tree = PolariscopeTreeController(
    roots: _projects,
    childrenOf: (n) => n.children,
    expanded: [_projects.first, _projects.first.children.first],
  );
  final List<String> _steps = [
    'Draft the brief',
    'Gather references',
    'First review',
    'Send to client',
  ];
  double _split = 0.4;

  @override
  void dispose() {
    _scroll.dispose();
    _table.dispose();
    _tree.dispose();
    super.dispose();
  }

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final t = PolariscopeTheme.of(context);
    // Each section is a traversal group: Tab walks a section's parts top
    // to bottom before the next section, not across the sheet's columns.
    return FocusTraversalGroup(
      child: SizedBox(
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
            PolariscopeListGroup(
              children: [
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.clock),
                  title: const Text('Proof the studio map'),
                  subtitle: const Text('Open studio · 1 h 40 min'),
                  onTap: () {},
                ),
                PolariscopeListTile(
                  leading: const PolariscopeIcon(PolariscopeIcons.clock),
                  title: const Text('Edit the walking route'),
                  subtitle: const Text('Field guide · 50 min'),
                  onTap: () {},
                ),
              ],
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
          _group(context, 'Table', [
            PolariscopeCard(
              padding: const EdgeInsets.all(8),
              child: PolariscopeTable(
                semanticLabel: 'Hours this week',
                striped: true,
                columns: const [
                  PolariscopeTableColumn('Project', flex: 2),
                  PolariscopeTableColumn('Hours', numeric: true),
                  PolariscopeTableColumn('Billed', numeric: true),
                ],
                rows: const [
                  [Text('Brand refresh'), Text('12.5'), Text('£1,250')],
                  [Text('Annual report'), Text('8.0'), Text('£800')],
                  [Text('Onboarding'), Text('3.5'), Text('£350')],
                ],
              ),
            ),
          ]),
          SizedBox(
            width: 520,
            child: _group(context, 'Data table', [
              PolariscopeCard(
                padding: const EdgeInsets.all(8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PolariscopeDataTable<_Invoice>(
                      controller: _table,
                      flexOf: (c) => c.id == 'client' ? 2 : 1,
                      cellBuilder: (context, r, c) => switch (c.id) {
                        'client' => Text(r.client),
                        'amount' => Text(_money(r.amount)),
                        _ => Text(r.status),
                      },
                    ),
                    const SizedBox(height: 8),
                    ListenableBuilder(
                      listenable: _table,
                      builder: (context, _) => Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: PolariscopePagination(
                          page: _table.page,
                          count: _table.pageCount,
                          onChanged: _table.goToPage,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
          _group(context, 'Tree', [
            PolariscopeCard(
              padding: const EdgeInsets.all(6),
              child: PolariscopeTree<_Node>(
                controller: _tree,
                labelOf: (n) => n.name,
                semanticLabel: 'Projects',
              ),
            ),
          ]),
          _group(context, 'Reorder and swipe', [
            PolariscopeCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: PolariscopeReorderableList<String>(
                items: _steps,
                labelOf: (s) => s,
                onReorder: (from, to) => setState(() {
                  final s = _steps.removeAt(from);
                  _steps.insert(to, s);
                }),
              ),
            ),
            PolariscopeCard(
              padding: const EdgeInsets.all(4),
              child: PolariscopeSwipeActions(
                startActions: [
                  PolariscopeSwipeAction(
                    label: 'Pin',
                    leading: const PolariscopeIcon(PolariscopeIcons.star),
                    onPressed: () {},
                  ),
                ],
                endActions: [
                  PolariscopeSwipeAction(
                    label: 'Archive',
                    leading: const PolariscopeIcon(PolariscopeIcons.archive),
                    onPressed: () {},
                  ),
                  PolariscopeSwipeAction(
                    label: 'Delete',
                    leading: const PolariscopeIcon(PolariscopeIcons.trash),
                    isDestructiveAction: true,
                    onPressed: () {},
                  ),
                ],
                child: const PolariscopeListTile(
                  title: Text('Swipe me'),
                  subtitle: Text('Either way for its actions'),
                ),
              ),
            ),
          ]),
          _group(context, 'Carousel', [
            SizedBox(
              height: 280,
              child: PolariscopeCarousel(
                itemCount: _slides.length,
                semanticLabel: 'Studio photos',
                itemBuilder: (context, i) =>
                    _Slide(title: _slides[i].$1, colors: _slides[i].$2),
              ),
            ),
          ]),
          SizedBox(
            width: 520,
            child: _group(context, 'Split view', [
              SizedBox(
                height: 200,
                child: PolariscopeCard(
                  padding: const EdgeInsets.all(6),
                  child: PolariscopeSplitView(
                    fraction: _split,
                    onChanged: (f) => setState(() => _split = f),
                    minFirst: 160,
                    minSecond: 160,
                    semanticLabel: 'Resize panes',
                    first: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Folders', style: t.textTheme.label),
                    ),
                    second: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('Contents', style: t.textTheme.label),
                    ),
                  ),
                ),
              ),
            ]),
          ),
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
