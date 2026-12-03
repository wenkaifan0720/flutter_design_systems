/// Shelf's Books: every book, filtered by where it stands; from 1024 wide
/// the list and the open book side by side, each pane its own Tab run.
library;

import 'package:carbon_ui/carbon_ui.dart';

import 'book.dart';
import 'data.dart';
import 'messages.dart';
import 'shelf.dart';
import 'shelf_state.dart';

/// The Books.
class ShelfBooks extends StatelessWidget {
  /// The Books.
  const ShelfBooks({super.key});

  /// Below this many dp per unit of text scale, a row's status tag goes
  /// under the title and author, so the title keeps its room.
  static const double tagBesideWidth = 300;

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final library = ShelfLibrary.of(context);
    final prefs = ShelfPrefs.of(context);
    final theme = CarbonTheme.of(context);
    final l10n = ShelfLocalizations.of(context);
    final shown = library.shown(prefs.sort);
    final split = frame.split;
    final open = split ? library.openAmong(shown) : null;
    final filters = Wrap(
      spacing: CarbonSpacing.spacing03,
      runSpacing: CarbonSpacing.spacing03,
      children: [
        CarbonChip(
          label: Text(l10n.all),
          selected: library.filter == null,
          onSelected: (_) => library.showFilter(null, prefs.sort),
        ),
        for (final s in [
          ShelfStatus.reading,
          ShelfStatus.toRead,
          ShelfStatus.finished,
        ])
          CarbonChip(
            label: Text(l10n.status(s)),
            selected: library.filter == s,
            onSelected: (on) => library.showFilter(on ? s : null, prefs.sort),
          ),
      ],
    );
    final list = shown.isEmpty
        ? CarbonCard(
            child: Text(
              l10n.noBooksYet,
              style: theme.textTheme.body01.copyWith(
                color: theme.colors.textSecondary,
              ),
            ),
          )
        : LayoutBuilder(
            builder: (context, box) {
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              final under = box.maxWidth < tagBesideWidth * scale;
              return CarbonListGroup(
                children: [
                  for (final b in shown)
                    CarbonListTile(
                      leading: CarbonIcon(switch (b.format) {
                        'Ebook' => CarbonIcons.tablet,
                        'Audio' => CarbonIcons.headphones,
                        _ => CarbonIcons.book,
                      }),
                      title: Text(b.title),
                      subtitle: under
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.author),
                                const SizedBox(height: CarbonSpacing.spacing02),
                                CarbonTag(
                                  label: Text(l10n.status(b.status)),
                                  tone: b.status.tone,
                                ),
                              ],
                            )
                          : Text(b.author),
                      trailing: under
                          ? null
                          : CarbonTag(
                              label: Text(l10n.status(b.status)),
                              tone: b.status.tone,
                            ),
                      selected: open?.id == b.id,
                      showChevron: !split,
                      onTap: () => frame.open(b.id),
                    ),
                ],
              );
            },
          );
    final listColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        filters,
        const SizedBox(height: CarbonSpacing.spacing06),
        Text(
          l10n.listCount(shown.length, prefs.sort),
          style: theme.textTheme.helperText01,
        ),
        const SizedBox(height: CarbonSpacing.spacing03),
        list,
      ],
    );
    return ShelfPage(
      title: l10n.books,
      maxWidth: split ? 1200 : CarbonScreen.pageWidth,
      actions: [
        CarbonIconButton(
          icon: const CarbonIcon(CarbonIcons.arrowsVertical),
          semanticLabel: l10n.sortBooks,
          onPressed: () => frame.askSort(context),
        ),
        if (!frame.wide)
          CarbonIconButton(
            icon: const CarbonIcon(CarbonIcons.add),
            semanticLabel: l10n.addBook,
            onPressed: frame.add,
          ),
      ],
      children: [
        if (split)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Each pane is a Tab run of its own: the list to its end, then
              // the open book.
              SizedBox(
                width: 440,
                child: FocusTraversalGroup(child: listColumn),
              ),
              const SizedBox(width: CarbonSpacing.spacing07),
              Expanded(
                child: FocusTraversalGroup(
                  child: CarbonCard(
                    padding: const EdgeInsets.all(CarbonSpacing.spacing06),
                    child: open == null
                        ? Text(
                            l10n.noBookOpen,
                            style: theme.textTheme.body01.copyWith(
                              color: theme.colors.textSecondary,
                            ),
                          )
                        : ShelfBookDetail(
                            key: ValueKey(open.id),
                            bookId: open.id,
                          ),
                  ),
                ),
              ),
            ],
          )
        else
          listColumn,
      ],
    );
  }
}
