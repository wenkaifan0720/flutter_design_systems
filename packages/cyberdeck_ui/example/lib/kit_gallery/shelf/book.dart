/// One book's page and reusable detail pane: where it stands, its progress,
/// its notes and locale-formatted details.
library;

import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'data.dart';
import 'shelf.dart';

/// A standalone book page pushed below the wide desk breakpoint (`< 1200`).
class BookPage extends StatelessWidget {
  /// The page of [book].
  const BookPage({super.key, required this.book});

  /// The book.
  final Book book;

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final l10n = ShelfLocalizations.of(context);
    return ShelfPage(
      title: l10n.bookTitle(book),
      onBack: () => Navigator.of(context).pop(),
      actions: [
        CyberdeckIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: l10n.deleteBookLabel,
          onPressed: () => frame.confirmDelete(context, book),
        ),
      ],
      children: [BookDetailContent(book: book)],
    );
  }
}

/// Reusable book detail view: used standalone inside [BookPage] below 1200 px
/// and inside the wide Books list-detail pane from 1200 px upward.
class BookDetailContent extends StatefulWidget {
  /// Detail content for [book].
  const BookDetailContent({
    super.key,
    required this.book,
    this.embedded = false,
  });

  /// The book to show.
  final Book book;

  /// Whether shown inside the side-by-side wide desk pane (adds a title and
  /// delete action header at the top of the pane and keeps delete in-pane).
  final bool embedded;

  @override
  State<BookDetailContent> createState() => _BookDetailContentState();
}

class _BookDetailContentState extends State<BookDetailContent> {
  int tab = 1;

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final frame = ShelfFrame.of(context);
    final l10n = ShelfLocalizations.of(context);
    final theme = context.cyberdeckTheme;
    final t = theme.textTheme;
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    Widget detail(String label, String value, {bool showRule = true}) =>
        Container(
          constraints: const BoxConstraints(
            minHeight: CyberdeckMetrics.rowHeight,
          ),
          decoration: showRule
              ? BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.rule)),
                )
              : null,
          padding: const EdgeInsets.symmetric(
            horizontal: CyberdeckSpacing.medium,
            vertical: CyberdeckSpacing.medium,
          ),
          child: largeText
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rtl ? label : label.toUpperCase(),
                      style: l10n.style(context, t.caption),
                    ),
                    const SizedBox(height: CyberdeckSpacing.tight),
                    Text(value, style: t.body),
                  ],
                )
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 120,
                      child: Text(
                        rtl ? label : label.toUpperCase(),
                        style: l10n.style(context, t.caption),
                      ),
                    ),
                    Expanded(child: Text(value, style: t.body)),
                  ],
                ),
        );

    final borrowed = l10n.bookBorrowedFrom(book);
    final note = l10n.bookNote(book);
    final specs = <(String, String)>[
      (l10n.specShelf, l10n.shelfName(book.shelf)),
      (l10n.specFormat, l10n.formatPages(l10n.bookFormat(book), book.pages)),
      if (book.started != null)
        (l10n.specStarted, l10n.formatDate(context, book.started!)),
      if (borrowed != null) (l10n.specBorrowedFrom, borrowed),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.embedded) ...[
          Container(
            padding: const EdgeInsets.only(bottom: CyberdeckSpacing.medium),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: c.rule,
                  width: CyberdeckMetrics.ruleWidth,
                ),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          rtl
                              ? l10n.bookTitle(book)
                              : l10n.bookTitle(book).toUpperCase(),
                          style: l10n.style(context, t.headline),
                        ),
                      ),
                      const SizedBox(height: CyberdeckSpacing.tight),
                      Text(
                        l10n.bookAuthor(book),
                        style: t.heading.copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: CyberdeckSpacing.small),
                      CyberdeckTag(
                        label: l10n.bookStatusTag(book),
                        tone: book.tone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: CyberdeckSpacing.small),
                CyberdeckIconButton(
                  icon: const Icon(LucideIcons.trash2),
                  semanticLabel: l10n.deleteBookLabel,
                  onPressed: () =>
                      frame.confirmDelete(context, book, popPage: false),
                ),
              ],
            ),
          ),
          const SizedBox(height: CyberdeckSpacing.regular),
        ] else ...[
          Text(
            l10n.bookAuthor(book),
            style: t.heading.copyWith(color: c.inkMuted),
          ),
          const SizedBox(height: CyberdeckSpacing.small),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CyberdeckTag(
              label: l10n.bookStatusTag(book),
              tone: book.tone,
            ),
          ),
          const SizedBox(height: CyberdeckSpacing.large),
        ],
        CyberdeckCard(
          hero: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Text(
                      l10n.pageOf(book.read, book.pages),
                      style: t.mono.copyWith(color: c.ink),
                    ),
                  ),
                  Text(
                    l10n.percent((book.progress * 100).round()),
                    style: t.figure,
                  ),
                ],
              ),
              const SizedBox(height: CyberdeckSpacing.medium),
              CyberdeckProgressBar(
                value: book.progress,
                semanticLabel: l10n.readProgressLabel,
              ),
              const SizedBox(height: CyberdeckSpacing.regular),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: CyberdeckButton.primary(
                  icon: const Icon(LucideIcons.bookOpenCheck),
                  onPressed: () => frame.updateProgress(context, book),
                  child: Text(l10n.updateProgress),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: CyberdeckSpacing.large),
        CyberdeckTabBar(
          tabs: l10n.bookDetailTabs,
          selectedIndex: tab,
          semanticLabel: l10n.aboutBook,
          onChanged: (i) => setState(() => tab = i),
        ),
        const SizedBox(height: CyberdeckSpacing.small),
        if (tab == 1) ...[
          CyberdeckDataFrame(
            children: [
              for (var i = 0; i < specs.length; i++)
                detail(
                  specs[i].$1,
                  specs[i].$2,
                  showRule: i < specs.length - 1,
                ),
            ],
          ),
          if (note != null) ...[
            const SizedBox(height: CyberdeckSpacing.regular),
            CyberdeckCard(child: Text(note, style: t.body)),
          ],
        ] else
          CyberdeckDataFrame(
            children: [
              for (var i = 1; i <= book.notes; i++)
                CyberdeckListTile(
                  title: Text(l10n.noteTitle(i)),
                  subtitle: Text(
                    l10n.pageNumber(
                      (book.pages * i / (book.notes + 1)).round(),
                    ),
                  ),
                  trailing: Icon(
                    rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                  ),
                  showRule: i < book.notes,
                  onTap: () {},
                ),
            ],
          ),
      ],
    );
  }
}
