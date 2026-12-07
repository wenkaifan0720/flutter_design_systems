/// Folio's Library: the book being read on the showpiece card, the
/// shelves under it; a book's own page; the form that adds one; the
/// shelves a book moves between.
library;

import 'package:ui_core/ui_core.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'data.dart';
import 'folio.dart';
import 'progress.dart';

/// The Library: the book being read, then the shelves.
class FolioLibrary extends StatelessWidget {
  /// The Library.
  const FolioLibrary({super.key});

  @override
  Widget build(BuildContext context) {
    final frame = FolioFrame.of(context);
    final prefs = FolioPrefs.of(context);
    final w = FolioWords.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final now = frame.books
        .where((b) => b.shelf == FolioShelf.reading)
        .firstOrNull;
    final finished = frame.books
        .where((b) => b.shelf == FolioShelf.finished)
        .length;
    final hero = now == null ? null : _NowReading(book: now);
    final year = _ThisYear(finished: finished + 15);
    return FolioPage(
      title: w.library,
      actions: [
        LacquerIconButton(
          icon: const Icon(LucideIcons.chartColumn),
          semanticLabel: w.yourReading,
          onPressed: () => frame.push(const FolioProgressPage()),
        ),
        LacquerIconButton(
          icon: const Icon(LucideIcons.plus),
          semanticLabel: w.addBook,
          onPressed: frame.add,
        ),
      ],
      children: [
        // From 1024 the year stands beside the book being read, as tall as
        // its own words and in the quieter frame: the showpiece stays one.
        if (width >= 1024 && hero != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: hero),
              const SizedBox(width: LacquerSpacing.large),
              Expanded(flex: 2, child: year),
            ],
          )
        else ...[
          ?hero,
        ],
        const SizedBox(height: LacquerSpacing.large),
        LacquerTabBar<FolioShelf>(
          semanticLabel: w.shelves,
          tabs: [
            for (final s in FolioShelf.values)
              LacquerSegment(value: s, label: Text(w.shelf(s))),
          ],
          value: frame.shelf,
          onChanged: frame.showShelf,
        ),
        const SizedBox(height: LacquerSpacing.small),
        LacquerListGroup(
          children: [
            for (final b in frame.shelved)
              LacquerListTile(
                title: Text(b.title),
                subtitle: Text(b.author),
                leading: LacquerMonogram(Text(w.monogramOf(b.title)), size: 44),
                selected: b.id == now?.id,
                below: Wrap(
                  spacing: LacquerSpacing.small,
                  runSpacing: LacquerSpacing.tight,
                  children: [
                    LacquerTag(Text(b.genre)),
                    if (b.club)
                      LacquerTag(Text(w.bookClub), tone: LacquerTone.info),
                    if (prefs.progressOnRows && b.shelf == FolioShelf.reading)
                      LacquerTag(
                        Text(w.percent((b.progress * 100).round())),
                        tone: LacquerTone.success,
                      ),
                  ],
                ),
                trailing: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? LucideIcons.chevronLeft
                      : LucideIcons.chevronRight,
                ),
                onTap: () => frame.open(b.id),
              ),
          ],
        ),
        if (width < 1024) ...[
          const SizedBox(height: LacquerSpacing.extraLarge),
          year,
        ],
      ],
    );
  }
}

class _NowReading extends StatelessWidget {
  const _NowReading({required this.book});

  final FolioBook book;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final frame = FolioFrame.of(context);
    final w = FolioWords.of(context);
    return LacquerCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            w.caps(w.nowReading),
            semanticsLabel: w.nowReading,
            style: theme.textTheme.label.copyWith(color: c.accent),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Text(book.title, style: theme.textTheme.display),
          const SizedBox(height: LacquerSpacing.tight),
          Text(book.author, style: theme.textTheme.secondary),
          const SizedBox(height: LacquerSpacing.large),
          Row(
            children: [
              Expanded(
                child: LacquerProgressBar(
                  value: book.progress,
                  semanticLabel: w.pageOf(book.page, book.pages),
                ),
              ),
              const SizedBox(width: LacquerSpacing.medium),
              Text(
                w.percent((book.progress * 100).round()),
                style: theme.textTheme.body.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: LacquerSpacing.small),
          Text(
            w.pageOf(book.page, book.pages),
            style: theme.textTheme.secondary,
          ),
          const SizedBox(height: LacquerSpacing.large),
          Wrap(
            spacing: LacquerSpacing.small,
            runSpacing: LacquerSpacing.small,
            children: [
              LacquerButton.primary(
                onPressed: () => frame.readOn(book.id),
                child: Text(w.updateProgress),
              ),
              LacquerButton.text(
                onPressed: () => frame.open(book.id),
                child: Text(w.open),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThisYear extends StatelessWidget {
  const _ThisYear({required this.finished});

  final int finished;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final w = FolioWords.of(context);
    const goal = 24;
    return LacquerCard(
      ornament: LacquerCardOrnament.quiet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            w.caps(w.thisYear),
            semanticsLabel: w.thisYear,
            style: theme.textTheme.label.copyWith(
              color: theme.colors.textMuted,
            ),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(w.n(finished), style: theme.textTheme.figure),
              const SizedBox(width: LacquerSpacing.small),
              Flexible(
                child: Text(w.ofBooks(goal), style: theme.textTheme.secondary),
              ),
            ],
          ),
          const SizedBox(height: LacquerSpacing.regular),
          LacquerProgressBar(
            value: finished / goal,
            semanticLabel: w.booksThisYear(finished, goal),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Text(w.toGo(goal - finished), style: theme.textTheme.secondary),
        ],
      ),
    );
  }
}

/// A book's page: its progress on a card, its details and its notes.
class FolioBookPage extends StatelessWidget {
  /// Book [bookId]'s page.
  const FolioBookPage({super.key, required this.bookId});

  /// The book's id.
  final String bookId;

  @override
  Widget build(BuildContext context) {
    final frame = FolioFrame.of(context);
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final w = FolioWords.of(context);
    final book = frame.books.where((b) => b.id == bookId).firstOrNull;
    if (book == null) return const SizedBox.shrink();
    final notes = [
      for (final n in frame.notes)
        if (n.book == book.id) n,
    ];
    // From a desktop's width the notes stand beside the progress and the
    // details, a pane of their own.
    final panes = MediaQuery.sizeOf(context).width >= 1200;
    final progress = LacquerCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            w.caps(w.progress),
            semanticsLabel: w.progress,
            style: theme.textTheme.label.copyWith(color: c.textMuted),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(w.n(book.page), style: theme.textTheme.figure),
              const SizedBox(width: LacquerSpacing.small),
              Flexible(
                child: Text(
                  w.ofPages(book.pages),
                  style: theme.textTheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: LacquerSpacing.regular),
          LacquerProgressBar(
            value: book.progress,
            semanticLabel: w.pageOf(book.page, book.pages),
          ),
          const SizedBox(height: LacquerSpacing.large),
          Wrap(
            spacing: LacquerSpacing.small,
            runSpacing: LacquerSpacing.small,
            children: [
              LacquerButton.primary(
                onPressed: book.page < book.pages
                    ? () => frame.readOn(book.id)
                    : null,
                child: Text(w.updateProgress),
              ),
              LacquerButton(
                icon: const Icon(LucideIcons.pencilLine),
                onPressed: () => frame.go(FolioPlace.notes),
                child: Text(w.notes),
              ),
            ],
          ),
        ],
      ),
    );
    final details = [
      LacquerSectionHeader(Text(w.details)),
      LacquerListGroup(
        children: [
          LacquerListTile(
            title: Text(w.shelfWord),
            value: Text(w.shelf(book.shelf)),
          ),
          LacquerListTile(
            title: Text(w.started),
            value: Text(book.started ?? w.notYet),
          ),
          LacquerListTile(
            title: Text(w.pagesWord),
            value: Text(w.n(book.pages)),
          ),
          LacquerListTile(title: Text(w.kind), value: Text(book.genre)),
        ],
      ),
    ];
    final noted = [
      if (notes.isNotEmpty) ...[
        LacquerSectionHeader(Text(w.notes)),
        LacquerListGroup(
          children: [
            for (final n in notes)
              LacquerListTile(
                title: Text(n.text),
                subtitle: Text(w.page(n.page)),
              ),
          ],
        ),
      ],
    ];
    return FolioPage(
      title: book.title,
      maxWidth: panes
          ? LacquerScreen.pageWidth
          : LacquerTheme.of(context).metrics.readingWidth,
      actions: [
        LacquerIconButton(
          icon: const Icon(LucideIcons.bookCopy),
          semanticLabel: w.moveToShelf,
          onPressed: () => frame.askMove(context, book.id),
        ),
        LacquerIconButton(
          icon: const Icon(LucideIcons.trash2),
          semanticLabel: w.removeBook,
          onPressed: () => frame.askRemove(context, book.id),
        ),
      ],
      children: [
        Text(book.author, style: theme.textTheme.heading),
        const SizedBox(height: LacquerSpacing.large),
        if (panes)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Each pane its own traversal group: Tab finishes the
              // progress and details before the notes.
              Expanded(
                flex: 3,
                child: FocusTraversalGroup(
                  policy: WidgetOrderTraversalPolicy(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      progress,
                      const SizedBox(height: LacquerSpacing.small),
                      ...details,
                    ],
                  ),
                ),
              ),
              const SizedBox(width: LacquerSpacing.extraLarge),
              Expanded(
                flex: 2,
                child: FocusTraversalGroup(
                  policy: WidgetOrderTraversalPolicy(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: noted,
                  ),
                ),
              ),
            ],
          )
        else ...[
          progress,
          const SizedBox(height: LacquerSpacing.small),
          ...details,
          ...noted,
        ],
      ],
    );
  }
}

/// The form that adds a book: its title, author and shelf, its pages and
/// when it was begun; with [showErrors] it opens as if saved empty.
class FolioAddBookPage extends StatefulWidget {
  /// The form.
  const FolioAddBookPage({super.key, this.showErrors = false});

  /// Whether it opens showing what is missing.
  final bool showErrors;

  @override
  State<FolioAddBookPage> createState() => _FolioAddBookPageState();
}

class _FolioAddBookPageState extends State<FolioAddBookPage> {
  final _title = TextEditingController();
  final _author = TextEditingController();
  final _pages = TextEditingController();
  final _started = TextEditingController();
  FolioShelf? _shelf;
  bool _club = false;
  late bool _tried = widget.showErrors;

  @override
  void dispose() {
    _title.dispose();
    _author.dispose();
    _pages.dispose();
    _started.dispose();
    super.dispose();
  }

  String? get _titleError => _tried && _title.text.trim().isEmpty
      ? FolioWords.of(context).titleMissing
      : null;

  // A page count in either set of digits (Arabic's ٣٠٠ is 300).
  String? get _pagesError {
    if (!_tried) return null;
    final text = _pages.text.trim();
    if (text.isEmpty) return null;
    final n = FolioWords.parseInt(text);
    return n == null || n <= 0 ? FolioWords.of(context).pagesWhole : null;
  }

  void _save() {
    setState(() => _tried = true);
    if (_titleError != null || _pagesError != null) return;
    final frame = FolioFrame.of(context);
    final w = FolioWords.of(context);
    frame.keep(
      FolioBook(
        id: 'new-${DateTime.now().microsecondsSinceEpoch}',
        title: _title.text.trim(),
        author: _author.text.trim().isEmpty
            ? w.unknownAuthor
            : _author.text.trim(),
        shelf: _shelf ?? FolioShelf.wishlist,
        pages: FolioWords.parseInt(_pages.text) ?? 0,
        started: _started.text.trim().isEmpty ? null : _started.text.trim(),
        genre: w.fiction,
        club: _club,
      ),
    );
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final w = FolioWords.of(context);
    final cancel = LacquerButton(
      onPressed: () => Navigator.of(context).maybePop(),
      child: Text(w.cancel),
    );
    final save = LacquerButton.primary(
      onPressed: _save,
      child: Text(w.saveBook),
    );
    return FolioPage(
      title: w.addBook,
      maxWidth: 560,
      // Side by side while their words fit (sharing a phone's row); stacked,
      // the main one on top, when they need the width (large text).
      footer: RawActionBar(
        spacing: LacquerSpacing.small,
        overflowSpacing: LacquerSpacing.small,
        expanded: narrow,
        children: [cancel, save],
      ),
      children: [
        LacquerTextField(
          labelText: w.title,
          controller: _title,
          errorText: _titleError,
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: LacquerSpacing.large),
        LacquerTextField(
          labelText: w.author,
          controller: _author,
          hintText: w.asOnCover,
          textCapitalization: TextCapitalization.words,
        ),
        const SizedBox(height: LacquerSpacing.large),
        LacquerSelect<FolioShelf>(
          labelText: w.shelfWord,
          hintText: w.chooseShelf,
          value: _shelf,
          items: [
            for (final s in FolioShelf.values)
              LacquerSelectItem(value: s, label: Text(w.shelf(s))),
          ],
          onChanged: (s) => setState(() => _shelf = s),
        ),
        const SizedBox(height: LacquerSpacing.large),
        // Pages and Started side by side while the date's words fit its
        // half; stacked, each the whole width, when they need it.
        LayoutBuilder(
          builder: (context, box) {
            final pages = LacquerTextField(
              labelText: w.pagesWord,
              controller: _pages,
              keyboardType: TextInputType.number,
              errorText: _pagesError,
              onChanged: (_) => setState(() {}),
            );
            final started = LacquerTextField(
              labelText: w.started,
              controller: _started,
              hintText: w.startedHint,
              trailing: const Icon(LucideIcons.calendar),
            );
            const gap = LacquerSpacing.regular;
            // The field's rim, its padding and its glyph round the words.
            final fits =
                folioWordsWidth(context, w.startedHint) + 64 <=
                (box.maxWidth - gap) / 2;
            if (!fits) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  pages,
                  const SizedBox(height: LacquerSpacing.large),
                  started,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: pages),
                const SizedBox(width: gap),
                Expanded(child: started),
              ],
            );
          },
        ),
        const SizedBox(height: LacquerSpacing.regular),
        // On the form's edge, as the fields' labels are.
        LacquerSwitchListTile(
          title: Text(w.clubPick),
          subtitle: Text(w.clubShelfToo),
          contentPadding: EdgeInsets.zero,
          value: _club,
          onChanged: (v) => setState(() => _club = v),
        ),
      ],
    );
  }
}

/// The shelves a book can move to, its own one chosen.
class FolioShelfChoice extends StatelessWidget {
  /// The shelves, [initial] chosen.
  const FolioShelfChoice({
    super.key,
    required this.initial,
    required this.onChosen,
  });

  /// The book's shelf.
  final FolioShelf initial;

  /// Called with the shelf chosen.
  final ValueChanged<FolioShelf> onChosen;

  @override
  Widget build(BuildContext context) {
    final w = FolioWords.of(context);
    return LacquerRadioGroup<FolioShelf>(
      semanticLabel: w.shelfWord,
      options: FolioShelf.values,
      groupValue: initial,
      labelOf: w.shelf,
      onChanged: onChosen,
    );
  }
}
