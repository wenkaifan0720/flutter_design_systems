/// A book on Shelf: where it stands, how far it is, the reader's notes and
/// quotes, and the keys to read on or remove it.
library;

import 'package:ui_core/ui_core.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'messages.dart';
import 'shelf.dart';
import 'shelf_state.dart';

/// A book, as a pushed page (below 1024 wide).
class ShelfBookPage extends StatelessWidget {
  /// The page for book [bookId].
  const ShelfBookPage({super.key, required this.bookId});

  /// The book's id.
  final String bookId;

  @override
  Widget build(BuildContext context) {
    if (ShelfLibrary.of(context).find(bookId) == null) {
      return const SizedBox.shrink();
    }
    return ShelfPage(
      title: ShelfLocalizations.of(context).book,
      maxWidth: 720,
      children: [ShelfBookDetail(bookId: bookId)],
    );
  }
}

/// A book's page body.
class ShelfBookDetail extends StatefulWidget {
  /// The body for book [bookId].
  const ShelfBookDetail({super.key, required this.bookId});

  /// The book's id.
  final String bookId;

  @override
  State<ShelfBookDetail> createState() => _ShelfBookDetailState();
}

class _ShelfBookDetailState extends State<ShelfBookDetail> {
  String _tab = 'notes';

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final theme = SketchTheme.of(context);
    final t = theme.textTheme;
    final c = theme.colors;
    final l10n = ShelfLocalizations.of(context);
    final b = ShelfLibrary.of(context).find(widget.bookId);
    if (b == null) return const SizedBox.shrink();
    final started = b.started;
    final lines = _tab == 'notes' ? b.notes : b.quotes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: Text(b.title, style: t.headline)),
        Text(
          l10n.byAuthor(b.author),
          style: t.body.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: SketchSpacing.medium),
        Wrap(
          spacing: SketchSpacing.small,
          runSpacing: SketchSpacing.small,
          children: [
            SketchTag(label: Text(l10n.status(b.status)), tone: b.status.tone),
            SketchTag(label: Text(l10n.format(b.format))),
            // The day as a date field writes it: one format for a day.
            if (started != null)
              SketchTag(
                label: Text(
                  l10n.started(
                    RawWidgetsLocalizations.of(context)
                        .formatMediumDate(started),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: SketchSpacing.large),
        SketchProgressBar(
          value: b.progress,
          semanticLabel: l10n.bookRead(b.title),
        ),
        const SizedBox(height: SketchSpacing.small),
        Text(
          l10n.pageOfPercent(b.read, b.pages, (b.progress * 100).round()),
          style: t.figure.copyWith(color: c.textMuted),
        ),
        const SizedBox(height: SketchSpacing.large),
        SketchTabBar<String>(
          semanticLabel: l10n.notesAndQuotes,
          tabs: [
            SketchSegment(
              value: 'notes',
              label: l10n.notesCount(b.notes.length),
            ),
            SketchSegment(
              value: 'quotes',
              label: l10n.quotesCount(b.quotes.length),
            ),
          ],
          value: _tab,
          onChanged: (v) => setState(() => _tab = v),
        ),
        const SizedBox(height: SketchSpacing.regular),
        if (lines.isEmpty)
          Text(
            _tab == 'notes' ? l10n.noNotesYet : l10n.noQuotesYet,
            style: t.body.copyWith(color: c.textMuted),
          )
        else
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) const SizedBox(height: SketchSpacing.medium),
            Text(l10n.own(line), style: t.body),
          ],
        const SizedBox(height: SketchSpacing.huge),
        Wrap(
          spacing: SketchSpacing.small,
          runSpacing: SketchSpacing.small,
          children: [
            SketchButton.primary(
              onPressed: b.read >= b.pages
                  ? null
                  : () => frame.readOn(b.id, 20),
              child: Text(l10n.readOn(20)),
            ),
            SketchButton(
              onPressed: () => frame.lend(b.id),
              child: Text(l10n.lend),
            ),
            // The bin before its words: a loss never looks like Save.
            SketchButton(
              isDestructiveAction: true,
              onPressed: () => frame.askRemove(context, b.id),
              child: Text(l10n.remove),
            ),
          ],
        ),
      ],
    );
  }
}
