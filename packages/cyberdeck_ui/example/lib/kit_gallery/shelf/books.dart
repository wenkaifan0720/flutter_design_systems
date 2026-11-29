/// Shelf's books: the year's goal, tabs by where a book stands, a row a book;
/// from the wide desk breakpoint (1200) onward, list and detail stand side by
/// side with the active row selected.
library;

import 'package:material_ui/material_ui.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'book.dart';
import 'data.dart';
import 'shelf.dart';

/// The books.
class BooksPage extends StatefulWidget {
  /// The books.
  const BooksPage({super.key});

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  int tab = 0;
  bool _searching = false;
  bool _emptySceneOverride = false;
  bool _showOfflineBanner = false;
  final TextEditingController _query = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_emptySceneOverride && ShelfFrame.of(context).booksShowsEmpty) {
      _emptySceneOverride = true;
      _showOfflineBanner = true;
      _searching = true;
      _query.text = 'Solaris';
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searching = !_searching;
      if (!_searching) _query.clear();
    });
    if (_searching) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  bool _shows(Book b) => switch (tab) {
    1 => const {
      BookStatus.reading,
      BookStatus.due,
      BookStatus.overdue,
    }.contains(b.status),
    2 => b.status == BookStatus.finished,
    3 => b.status == BookStatus.toRead,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final prefs = ShelfPrefs.of(context);
    final l10n = ShelfLocalizations.of(context);
    final theme = context.cyberdeckTheme;
    final t = theme.textTheme;
    final wide = MediaQuery.sizeOf(context).width >= CyberdeckMetrics.wideWidth;
    final q = _query.text.trim().toLowerCase();
    final shown = [
      for (final b in frame.books)
        if (_shows(b) &&
            (prefs.showFinished || b.status != BookStatus.finished) &&
            (q.isEmpty ||
                b.title.toLowerCase().contains(q) ||
                b.author.toLowerCase().contains(q) ||
                l10n.bookTitle(b).toLowerCase().contains(q) ||
                l10n.bookAuthor(b).toLowerCase().contains(q)))
          b,
    ];
    if (frame.sortOrder == 'author') {
      shown.sort((a, b) => l10n.bookAuthor(a).compareTo(l10n.bookAuthor(b)));
    } else if (frame.sortOrder == 'progress') {
      shown.sort((a, b) => b.read.compareTo(a.read));
    } else {
      shown.sort((a, b) => l10n.bookTitle(a).compareTo(l10n.bookTitle(b)));
    }
    final done = frame.books.where((b) => b.status == BookStatus.finished);
    final goal = prefs.goal.round();
    final read = 16 + done.length;
    final Book? activeBook = shown.isEmpty
        ? null
        : shown.where((b) => b.id == frame.selectedBookId).firstOrNull ??
              shown.first;

    final listColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_showOfflineBanner) ...[
          CyberdeckBanner(
            title: l10n.syncPausedTitle,
            message: l10n.syncPausedBody,
            tone: CyberdeckTagTone.warning,
            onDismiss: () => setState(() => _showOfflineBanner = false),
          ),
          const SizedBox(height: CyberdeckSpacing.regular),
        ],
        if (_searching) ...[
          CyberdeckTextField(
            controller: _query,
            focusNode: _searchFocus,
            hintText: l10n.searchHint,
            semanticLabel: l10n.searchBooks,
            leading: const Icon(LucideIcons.search, size: 18),
            trailing: _query.text.isEmpty
                ? null
                : CyberdeckIconButton(
                    icon: const Icon(LucideIcons.x),
                    semanticLabel: l10n.clearSearch,
                    onPressed: () => setState(() => _query.clear()),
                  ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: CyberdeckSpacing.regular),
        ],
        CyberdeckCard(
          hero: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.readingGoalCaption,
                style: l10n.style(context, t.caption),
              ),
              const SizedBox(height: CyberdeckSpacing.small),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: l10n.digits(read), style: t.figure),
                    TextSpan(
                      text: l10n.ofGoalBooks(goal),
                      style: l10n
                          .style(context, t.label)
                          .copyWith(color: theme.colors.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CyberdeckSpacing.medium),
              CyberdeckProgressBar(
                value: goal == 0 ? 0 : read / goal,
                semanticLabel: l10n.readingGoalLabel,
              ),
            ],
          ),
        ),
        const SizedBox(height: CyberdeckSpacing.large),
        CyberdeckTabBar(
          tabs: l10n.bookTabs,
          selectedIndex: tab,
          semanticLabel: l10n.booksByStatus,
          onChanged: (i) => setState(() => tab = i),
        ),
        const SizedBox(height: CyberdeckSpacing.small),
        if (shown.isNotEmpty)
          CyberdeckDataFrame(
            // The widest tag (READING 62%, 100 px) on the 4 px grid.
            trailingWidth: 104,
            header: CyberdeckListHeader(
              indexLabel: l10n.colNo,
              titleLabel: l10n.colTitle,
              trailingLabel: l10n.colStatus,
            ),
            children: [
              for (var i = 0; i < shown.length; i++)
                CyberdeckListTile(
                  index: l10n.code(i + 1),
                  title: Text(l10n.bookTitle(shown[i])),
                  subtitle: Text(l10n.bookAuthor(shown[i])),
                  selected: wide && activeBook?.id == shown[i].id,
                  trailing: CyberdeckTag(
                    label: l10n.bookStatusTag(shown[i]),
                    tone: shown[i].tone,
                  ),
                  showRule: i < shown.length - 1,
                  onTap: () => frame.open(shown[i]),
                ),
            ],
          )
        else
          CyberdeckEmptyState(
            title: q.isEmpty ? l10n.emptyShelfTitle : l10n.noMatchTitle,
            message: q.isEmpty
                ? l10n.emptyShelfBody
                : l10n.noMatchBody(_query.text.trim()),
            action: q.isNotEmpty
                ? CyberdeckButton(
                    onPressed: () => setState(() {
                      _query.clear();
                      _searching = false;
                    }),
                    child: Text(l10n.clearFilter),
                  )
                : null,
          ),
      ],
    );

    return ShelfPage(
      title: l10n.appTitle,
      maxWidth: wide ? 1160 : 760,
      readouts: [
        CyberdeckReadout(label: l10n.readoutIndex, value: 'SH-0042'),
        CyberdeckReadout(
          label: l10n.readoutCatalog,
          value: l10n.code(frame.books.length),
        ),
        CyberdeckReadout(
          label: l10n.readoutGoal,
          value: l10n.digits('$read/$goal'),
        ),
      ],
      actions: [
        CyberdeckIconButton(
          icon: const Icon(LucideIcons.arrowUpDown),
          semanticLabel: l10n.sortBooks,
          onPressed: () => frame.openSortSheet(context),
        ),
        CyberdeckIconButton(
          icon: Icon(_searching ? LucideIcons.x : LucideIcons.search),
          isSelected: _searching,
          semanticLabel: _searching ? l10n.closeSearch : l10n.searchBooks,
          onPressed: _toggleSearch,
        ),
      ],
      children: [
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 11, child: listColumn),
              const SizedBox(width: CyberdeckSpacing.large),
              Expanded(
                flex: 12,
                child: activeBook != null
                    ? BookDetailContent(
                        key: ValueKey(activeBook.id),
                        book: activeBook,
                        embedded: true,
                      )
                    : CyberdeckEmptyState(
                        title: l10n.noBookSelectedTitle,
                        message: l10n.noBookSelectedBody,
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
