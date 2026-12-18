// The container parts: disclosure and accordion, tables, tree, lists that
// reorder and swipe, pull to refresh, the scroll area, split view,
// carousel, timeline, avatar group, badge, media and description list.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core/ui_core.dart' show RawRefreshIndicatorMode;

import '../held.dart';
import 'sheet_kit.dart';

void _none() {}

typedef _Task = ({String name, String owner, int hours});

const _tasks = <_Task>[
  (name: 'Studio map', owner: 'Maya', hours: 3),
  (name: 'Field guide', owner: 'Jo', hours: 12),
  (name: 'Print run', owner: 'Ana', hours: 5),
  (name: 'Errands', owner: 'Maya', hours: 1),
];

const _folders = <String, List<String>>{
  'Studio': ['Maps', 'Guides'],
  'Maps': ['North', 'South'],
  'Print': ['Proofs'],
};

/// The containers sheet.
class ContainersSheet extends StatefulWidget {
  /// The sheet.
  const ContainersSheet({super.key});

  @override
  State<ContainersSheet> createState() => _ContainersSheetState();
}

class _ContainersSheetState extends State<ContainersSheet> {
  late final PixelDataTableController<_Task> _table =
      PixelDataTableController<_Task>(
          rows: _tasks,
          columns: [
            PixelDataColumn<_Task>(
              id: 'name',
              label: 'Task',
              sortKey: (t) => t.name,
            ),
            const PixelDataColumn<_Task>(id: 'owner', label: 'Owner'),
            PixelDataColumn<_Task>(
              id: 'hours',
              label: 'Hours',
              numeric: true,
              sortKey: (t) => t.hours,
            ),
          ],
        )
        ..sort('hours')
        ..toggle(_tasks[1]);
  late final PixelTreeController<String> _tree = PixelTreeController<String>(
    roots: const ['Studio', 'Print'],
    childrenOf: (node) => _folders[node] ?? const [],
    expanded: const ['Studio'],
  )..select('Guides');
  final ScrollController _scroll = ScrollController();
  final PixelSwipeActionsController _swipe = PixelSwipeActionsController();
  var _steps = ['Sketch', 'Ink', 'Colour', 'Print'];

  @override
  void dispose() {
    _table.dispose();
    _tree.dispose();
    _scroll.dispose();
    _swipe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final grid = PixelGrid.of(context);
    Widget slide(int i) => PixelPaint(
      painter: (canvas) {
        final ramp = [
          theme.colors.info,
          theme.colors.success,
          theme.colors.warning,
        ][i];
        canvas.rect(0, 0, canvas.width, canvas.height, ramp.face);
      },
      child: Center(
        child: PixelText(
          'Slide ${i + 1}',
          style: theme.textTheme.title.copyWith(
            color: theme.colors.info.onFace,
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetTitle(
          'Containers',
          sub: 'Rows light as list rows do; bodies unroll in three steps.',
        ),
        SheetSection(
          'Section header and list group',
          children: [
            Spec(
              'A heading',
              width: 110,
              const PixelSectionHeader(Text('Today')),
            ),
            Spec(
              'With a key',
              width: 110,
              const PixelSectionHeader(
                Text('This week'),
                trailing: PixelLink(Text('Show all'), onPressed: _none),
              ),
            ),
            Spec(
              'A group of rows',
              width: 130,
              const PixelListGroup(
                header: Text('Delivery'),
                footer: Text('Post takes three days.'),
                children: [
                  PixelListTile(
                    title: Text('Email'),
                    leading: PixelIcon(PixelIcons.mail),
                    selected: true,
                    onTap: _none,
                  ),
                  PixelListTile(
                    title: Text('Post'),
                    leading: PixelIcon(PixelIcons.file),
                    onTap: _none,
                  ),
                  PixelListTile(
                    title: Text('Courier'),
                    leading: PixelIcon(PixelIcons.zap),
                    enabled: false,
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Disclosure and accordion',
          children: [
            const Spec(
              'Closed',
              width: 100,
              PixelDisclosure(
                title: Text('Shipping'),
                child: PixelText('Two to four days.'),
              ),
            ),
            const Spec(
              'Open',
              width: 100,
              PixelDisclosure(
                title: Text('Returns'),
                trailing: PixelText('2'),
                initiallyExpanded: true,
                child: PixelText('Within thirty days, in the box it came in.'),
              ),
            ),
            const Spec(
              'Disabled',
              width: 100,
              PixelDisclosure(
                title: Text('Archive'),
                enabled: false,
                child: PixelText('Nothing here.'),
              ),
            ),
            const Spec(
              'Accordion, one open at a time',
              width: 140,
              PixelAccordion<String>(
                multiple: false,
                initiallyExpanded: {'pay'},
                children: [
                  PixelDisclosure(
                    value: 'ship',
                    title: Text('Shipping'),
                    child: PixelText('Two to four days.'),
                  ),
                  PixelDisclosure(
                    value: 'pay',
                    leading: PixelIcon(PixelIcons.lock),
                    title: Text('Payment'),
                    child: PixelText('Card or invoice. Nothing is kept.'),
                  ),
                  PixelDisclosure(
                    value: 'back',
                    title: Text('Returns'),
                    child: PixelText('Within thirty days.'),
                  ),
                ],
              ),
            ),
          ],
        ),
        SheetSection(
          'Table and data table',
          children: [
            Spec(
              'Table, striped',
              width: 150,
              PixelTable(
                striped: true,
                semanticLabel: 'Hours by task',
                columns: const [
                  PixelTableColumn('Task', flex: 2),
                  PixelTableColumn('Owner'),
                  PixelTableColumn('Hours', numeric: true),
                ],
                rows: [
                  for (final t in _tasks)
                    [Text(t.name), Text(t.owner), Text('${t.hours}')],
                ],
              ),
            ),
            Spec(
              'Data table: sorted by hours, one row selected',
              width: 200,
              PixelDataTable<_Task>(
                controller: _table,
                flexOf: (column) => column.id == 'name' ? 2 : 1,
                cellBuilder: (context, t, column) => Text(switch (column.id) {
                  'name' => t.name,
                  'owner' => t.owner,
                  _ => '${t.hours}',
                }),
              ),
            ),
          ],
        ),
        SheetSection(
          'Tree, reorderable list, swipe actions',
          children: [
            Spec(
              'Tree',
              width: 100,
              PixelTree<String>(
                controller: _tree,
                labelOf: (node) => node,
                semanticLabel: 'Folders',
                iconOf: (node, {required expanded}) => PixelIcon(
                  _folders.containsKey(node)
                      ? PixelIcons.folder
                      : PixelIcons.file,
                ),
              ),
            ),
            Spec(
              'Drag a handle to reorder',
              width: 100,
              PixelReorderableList<String>(
                items: _steps,
                labelOf: (step) => step,
                onReorder: (from, to) => setState(() {
                  final next = [..._steps];
                  next.insert(to, next.removeAt(from));
                  _steps = next;
                }),
              ),
            ),
            Spec(
              'Swiped open',
              width: 200,
              PixelSwipeActions(
                controller: _swipe,
                endActions: [
                  PixelSwipeAction(
                    label: 'Delete',
                    leading: const PixelIcon(PixelIcons.trash),
                    isDestructiveAction: true,
                    onPressed: _none,
                  ),
                  PixelSwipeAction(
                    label: 'Flag',
                    leading: const PixelIcon(PixelIcons.flag),
                    onPressed: _none,
                  ),
                ],
                child: _SwipedOpen(
                  controller: _swipe,
                  child: PixelPaint(
                    painter: (canvas) => canvas.rect(
                      0,
                      0,
                      canvas.width,
                      canvas.height,
                      theme.colors.background,
                    ),
                    child: const PixelListTile(
                      title: Text('Draft: field guide'),
                      subtitle: Text('Edited an hour ago'),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SheetSection(
          'Refresh, scroll area, split view',
          children: [
            for (final (label, mode, progress) in const [
              ('Pulled half', RawRefreshIndicatorMode.drag, 0.5),
              ('Armed', RawRefreshIndicatorMode.armed, 1.0),
            ])
              Spec(label, PixelRefreshPips(mode: mode, progress: progress)),
            Spec(
              'Scroll area',
              width: 90,
              SizedBox(
                height: grid.art(50),
                child: PixelScrollArea(
                  controller: _scroll,
                  semanticLabel: 'Terms',
                  child: SingleChildScrollView(
                    controller: _scroll,
                    padding: EdgeInsetsDirectional.only(end: grid.art(8)),
                    child: PixelText(
                      'A long page of terms. ' * 12,
                      style: theme.textTheme.body.copyWith(
                        color: theme.colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Spec(
              'Split view',
              width: 130,
              SizedBox(
                height: grid.art(50),
                child: PixelCard(
                  padding: 3,
                  child: PixelSplitView(
                    initialFraction: 0.4,
                    semanticLabel: 'Resize the folders pane',
                    first: Center(
                      child: PixelText(
                        'Folders',
                        style: theme.textTheme.caption.copyWith(
                          color: theme.colors.textMuted,
                        ),
                      ),
                    ),
                    second: Center(
                      child: PixelText(
                        'Notes',
                        style: theme.textTheme.caption.copyWith(
                          color: theme.colors.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        SheetSection(
          'Carousel and media',
          children: [
            Spec(
              'Carousel',
              width: 120,
              PixelCarousel(
                itemCount: 3,
                initialPage: 1,
                semanticLabel: 'Highlights',
                itemBuilder: (context, i) => slide(i),
              ),
            ),
            const Spec(
              'Media, no picture yet',
              width: 90,
              PixelMedia(
                aspectRatio: 4 / 3,
                caption: Text('The studio, May'),
                semanticLabel: 'No picture',
              ),
            ),
            Spec(
              'Media',
              width: 90,
              PixelMedia(
                aspectRatio: 4 / 3,
                semanticLabel: 'A slide',
                child: slide(0),
              ),
            ),
          ],
        ),
        const SheetSection(
          'Timeline, avatar group, badge, description list',
          children: [
            Spec(
              'Timeline',
              width: 110,
              PixelTimeline(
                entries: [
                  PixelTimelineEntry(
                    title: 'Sketch',
                    subtitle: 'Pencil on grid paper',
                    time: '09:00',
                  ),
                  PixelTimelineEntry(title: 'Ink', time: '11:30'),
                  PixelTimelineEntry(
                    title: 'Colour',
                    subtitle: 'Sixteen colours',
                    status: PixelTimelineStatus.current,
                  ),
                  PixelTimelineEntry(
                    title: 'Print',
                    status: PixelTimelineStatus.upcoming,
                  ),
                ],
              ),
            ),
            Spec(
              'Avatar group',
              PixelAvatarGroup(
                max: 3,
                semanticLabel: 'Five people',
                children: [
                  PixelAvatar(initials: 'MR'),
                  PixelAvatar(initials: 'JO', tone: 1),
                  PixelAvatar(initials: 'AN', tone: 2),
                  PixelAvatar(initials: 'KT', tone: 3),
                  PixelAvatar(initials: 'LW', tone: 4),
                ],
              ),
            ),
            Spec(
              'Badges',
              // A narrow column at large text takes them on more lines.
              Wrap(
                runSpacing: 6,
                children: [
                  PixelBadge(label: 'New', tone: PixelBadgeTone.fill),
                  PixelGapX(3),
                  PixelBadge(label: 'Beta', tone: PixelBadgeTone.neutral),
                  PixelGapX(3),
                  PixelBadge(
                    label: 'Done',
                    tone: PixelBadgeTone.success,
                    icon: PixelIcons.check,
                  ),
                  PixelGapX(3),
                  PixelBadge(label: 'Late', tone: PixelBadgeTone.warning),
                  PixelGapX(3),
                  PixelBadge(label: '12'),
                  PixelGapX(3),
                  PixelBadge(label: 'Info', tone: PixelBadgeTone.info),
                ],
              ),
            ),
            Spec(
              'Pinned: a count, a dot',
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PixelGapX(2),
                  Column(children: [PixelGapY(18)]),
                  PixelBadge(
                    label: '3',
                    semanticLabel: '3 unread',
                    child: PixelIcon(PixelIcons.bell),
                  ),
                  PixelGapX(12),
                  PixelBadge(
                    semanticLabel: 'New mail',
                    child: PixelIcon(PixelIcons.mail),
                  ),
                  PixelGapX(4),
                ],
              ),
            ),
            Spec(
              'Description list',
              width: 130,
              PixelDescriptionList(
                items: [
                  PixelDescription('Status', Text('Open')),
                  PixelDescription('Owner', Text('Maya Ruiz')),
                  PixelDescription(
                    'Notes',
                    Text('Print on the heavy stock, two sides.'),
                  ),
                ],
              ),
            ),
            Spec(
              'Stacked',
              width: 70,
              PixelDescriptionList(
                stacked: true,
                items: [
                  PixelDescription('Status', Text('Open')),
                  PixelDescription('Owner', Text('Maya Ruiz')),
                ],
              ),
            ),
          ],
        ),
        const Held(states: {}, builder: _nothing),
      ],
    );
  }
}

Widget _nothing(BuildContext context, WidgetStatesController states) =>
    const SizedBox.shrink();

// Opens its swipe actions once laid out, for the sheet.
class _SwipedOpen extends StatefulWidget {
  const _SwipedOpen({required this.controller, required this.child});
  final PixelSwipeActionsController controller;
  final Widget child;

  @override
  State<_SwipedOpen> createState() => _SwipedOpenState();
}

class _SwipedOpenState extends State<_SwipedOpen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.openEndActions();
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
