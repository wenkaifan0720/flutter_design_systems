// The M2 overlays, live: bottom, side and action sheets, a popover, a
// tooltip, a hover card, a context menu and a tour. open=sheet|side|actions|
// tour opens one on the first frame.
import 'package:pixel_art_ui/pixel_art_ui.dart';

/// The overlays sheet.
class OverlayPartsSheet extends StatefulWidget {
  /// The sheet, [open] showing on its first frame.
  const OverlayPartsSheet({super.key, this.open});

  /// What opens at once: sheet, side, actions or tour.
  final String? open;

  @override
  State<OverlayPartsSheet> createState() => _OverlayPartsSheetState();
}

class _OverlayPartsSheetState extends State<OverlayPartsSheet> {
  String _sortBy = 'Title';
  final _sort = GlobalKey();
  final _add = GlobalKey();
  final _book = GlobalKey();
  int? _tour;
  String _said = 'Nothing chosen yet';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (widget.open) {
        case 'sheet':
          _sheet();
        case 'side':
          _side();
        case 'actions':
          _actions();
        case 'tour':
          setState(() => _tour = 0);
      }
    });
  }

  void _say(String words) => setState(() => _said = words);

  void _sheet() => showPixelBottomSheet<void>(
    context: context,
    title: const Text('Share the shelf'),
    footer: [
      PixelButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Copy link'),
      ),
      PixelButton.primary(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Share'),
      ),
    ],
    builder: (context) => const Text(
      'Anyone with the link can read the shelf and its notes. '
      'They cannot change them.',
    ),
  );

  void _side() => showPixelSideSheet<void>(
    context: context,
    title: const Text('Filters'),
    footer: [
      PixelButton.primary(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Show 42 books'),
      ),
    ],
    builder: (context) => const Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Unread only'),
        PixelGapY(4),
        Text('Lent out'),
        PixelGapY(4),
        Text('Added this year'),
      ],
    ),
  );

  void _actions() => showPixelActionSheet(
    context: context,
    title: const Text('The Hobbit'),
    message: const Text('Lent to Ada since 2 December'),
    actions: [
      PixelSheetAction(
        const Text('Ask for it back'),
        icon: const PixelIcon(PixelIcons.mail),
        onPressed: () => _say('Asked Ada for it back'),
      ),
      PixelSheetAction(
        const Text('Move to another shelf'),
        icon: const PixelIcon(PixelIcons.folder),
        onPressed: () => _say('Moved'),
      ),
      PixelSheetAction(
        const Text('Remove from the shelf'),
        icon: const PixelIcon(PixelIcons.trash),
        isDestructiveAction: true,
        onPressed: () => _say('Removed'),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final words = theme.textTheme;
    Widget cell(String title, Widget child, {int width = 110}) => SizedBox(
      width: grid.art(width),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: words.caption.copyWith(color: c.textFaint)),
          const PixelGapY(3),
          child,
        ],
      ),
    );
    Widget row(String title, List<Widget> cells) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: words.title.copyWith(color: c.text)),
        const PixelGapY(4),
        Wrap(spacing: grid.art(10), runSpacing: grid.art(8), children: cells),
        const PixelGapY(10),
      ],
    );
    return PixelTour(
      step: _tour,
      onStepChanged: (step) => setState(() => _tour = step),
      steps: [
        PixelTourStep(
          target: _sort,
          title: const Text('Sort the shelf'),
          body: const Text('By title, by author or by the day you added it.'),
        ),
        PixelTourStep(
          target: _add,
          title: const Text('Add a book'),
          body: const Text('Scan its barcode or type its title.'),
        ),
        PixelTourStep(
          target: _book,
          title: const Text('Hold a book'),
          body: const Text('Right-click it, or hold it, for more.'),
          side: PixelPopoverSide.above,
        ),
      ],
      child: SingleChildScrollView(
        padding: EdgeInsets.all(grid.art(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row('Sheets', [
              cell(
                'Bottom sheet',
                PixelButton(onPressed: _sheet, child: const Text('Share')),
              ),
              cell(
                'Side sheet',
                PixelButton(onPressed: _side, child: const Text('Filters')),
              ),
              cell(
                'Action sheet',
                PixelButton(onPressed: _actions, child: const Text('Book')),
              ),
            ]),
            row('Anchored', [
              cell(
                'Popover',
                KeyedSubtree(
                  key: _sort,
                  child: PixelPopover(
                    semanticLabel: 'Sort',
                    builder: (context, anchor) => PixelButton(
                      onPressed: anchor.toggle,
                      icon: const PixelIcon(PixelIcons.sortAscending),
                      child: const Text('Sort'),
                    ),
                    content: (context, close) => Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Sort the shelf by'),
                        for (final (by, said) in const [
                          ('Title', 'Sorted by title'),
                          ('Author', 'Sorted by author'),
                          ('Day added', 'Sorted by the day added'),
                        ]) ...[
                          const PixelGapY(3),
                          PixelRadio<String>(
                            value: by,
                            groupValue: _sortBy,
                            label: Text(by),
                            onChanged: (value) {
                              setState(() => _sortBy = by);
                              _say(said);
                              close();
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              cell(
                'Tooltip',
                PixelTooltip(
                  message: 'Add a book',
                  child: PixelIconButton(
                    key: _add,
                    icon: const PixelIcon(PixelIcons.add),
                    semanticLabel: 'Add a book',
                    onPressed: () => _say('Adding a book'),
                  ),
                ),
              ),
              cell(
                'Hover card',
                PixelHoverCard(
                  card: (context) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Ada Quill',
                        style: words.title.copyWith(color: c.text),
                      ),
                      const PixelGapY(2),
                      const Text('Keeps the shelf. 214 books lent.'),
                    ],
                  ),
                  child: Text(
                    '@ada',
                    style: words.body.copyWith(color: c.linkText),
                  ),
                ),
              ),
              cell(
                'Context menu',
                PixelContextMenu(
                  key: _book,
                  semanticLabel: 'The Hobbit',
                  entries: [
                    PixelMenuEntry(
                      label: 'Open',
                      leading: const PixelIcon(PixelIcons.file),
                      onPressed: () => _say('Opened'),
                    ),
                    PixelMenuEntry(
                      label: 'Rename',
                      shortcut: 'F2',
                      onPressed: () => _say('Renaming'),
                    ),
                    PixelMenuEntry(
                      label: 'Lent out',
                      checked: true,
                      onPressed: () => _say('Lent out'),
                    ),
                    PixelMenuEntry(
                      label: 'Move to',
                      children: [
                        PixelMenuEntry(
                          label: 'Reading',
                          onPressed: () => _say('Moved to reading'),
                        ),
                        PixelMenuEntry(
                          label: 'Done',
                          onPressed: () => _say('Moved to done'),
                        ),
                      ],
                    ),
                    const PixelMenuEntry.divider(),
                    PixelMenuEntry(
                      label: 'Delete',
                      leading: const PixelIcon(PixelIcons.trash),
                      isDestructiveAction: true,
                      onPressed: () => _say('Deleted'),
                    ),
                  ],
                  child: SizedBox(
                    height: grid.art(30),
                    child: PixelPaint(
                      painter: (canvas) =>
                          canvas.well(colors: c, effects: theme.effects),
                      child: Center(
                        child: Text(
                          'The Hobbit',
                          style: words.body.copyWith(color: c.text),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ]),
            row('Tour', [
              cell(
                'Guided walk',
                PixelButton.primary(
                  onPressed: () => setState(() => _tour = 0),
                  child: const Text('Start the tour'),
                ),
              ),
            ]),
            Text(_said, style: words.caption.copyWith(color: c.textMuted)),
          ],
        ),
      ),
    );
  }
}
