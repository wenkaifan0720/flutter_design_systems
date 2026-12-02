/// Folio's Notes: what was kept in the books, as passages or thoughts,
/// narrowed to a book by its chip.
library;

import 'package:lacquer_ui/lacquer_ui.dart';

import 'data.dart';
import 'folio.dart';

/// The Notes.
class FolioNotes extends StatefulWidget {
  /// The Notes.
  const FolioNotes({super.key});

  @override
  State<FolioNotes> createState() => _FolioNotesState();
}

class _FolioNotesState extends State<FolioNotes> {
  String _kind = 'all';
  final Set<String> _books = {};

  @override
  Widget build(BuildContext context) {
    final frame = FolioFrame.of(context);
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final w = FolioWords.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final kept = {for (final n in frame.notes) n.book};
    final shown = [
      for (final n in frame.notes)
        if ((_kind == 'all' || (_kind == 'passages') == n.quote) &&
            (_books.isEmpty || _books.contains(n.book)))
          n,
    ];
    // From a desktop's width the notes stand two by two.
    final panes = MediaQuery.sizeOf(context).width >= 1200;
    Widget card(FolioNote n) => LacquerCard(
      ornament: LacquerCardOrnament.quiet,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        // Side by side, a pair's footers share one line.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            n.text,
            style: n.quote
                ? theme.textTheme.heading.copyWith(height: 1.4)
                : theme.textTheme.body,
          ),
          const SizedBox(height: LacquerSpacing.medium),
          Row(
            children: [
              Expanded(
                child: Text(
                  w.noteFoot(frame.book(n.book).title, n.page),
                  style: theme.textTheme.secondary,
                ),
              ),
              if (n.quote)
                Text(
                  w.caps(w.passage),
                  semanticsLabel: w.passage,
                  style: theme.textTheme.label.copyWith(color: c.accent),
                ),
            ],
          ),
        ],
      ),
    );
    return FolioPage(
      title: w.notes,
      maxWidth: panes
          ? LacquerScreen.pageWidth
          : LacquerTheme.of(context).metrics.readingWidth,
      children: [
        LacquerSegmentedButton<String>(
          semanticLabel: w.kindOfNote,
          expand: narrow,
          segments: [
            LacquerSegment(value: 'all', label: Text(w.all)),
            LacquerSegment(value: 'passages', label: Text(w.passages)),
            LacquerSegment(value: 'thoughts', label: Text(w.thoughts)),
          ],
          value: _kind,
          onChanged: (v) => setState(() => _kind = v),
        ),
        const SizedBox(height: LacquerSpacing.regular),
        LacquerChipGroup(
          children: [
            for (final b in frame.books)
              if (kept.contains(b.id))
                LacquerChip(
                  label: Text(b.title),
                  selected: _books.contains(b.id),
                  onSelected: (on) => setState(
                    () => on ? _books.add(b.id) : _books.remove(b.id),
                  ),
                ),
          ],
        ),
        const SizedBox(height: LacquerSpacing.large),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LacquerSpacing.huge),
            child: Column(
              children: [
                const LacquerFan(width: 64),
                const SizedBox(height: LacquerSpacing.regular),
                Text(w.noNotes, style: theme.textTheme.heading),
                const SizedBox(height: LacquerSpacing.tight),
                Text(
                  w.notesGather,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.secondary,
                ),
              ],
            ),
          )
        else if (panes)
          for (var i = 0; i < shown.length; i += 2) ...[
            if (i > 0) const SizedBox(height: LacquerSpacing.regular),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: card(shown[i])),
                  const SizedBox(width: LacquerSpacing.regular),
                  Expanded(
                    child: i + 1 < shown.length
                        ? card(shown[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ]
        else
          for (final (i, n) in shown.indexed) ...[
            if (i > 0) const SizedBox(height: LacquerSpacing.medium),
            card(n),
          ],
      ],
    );
  }
}
