/// Shelf's Overview: what is being read (the first panel, so the book in
/// hand is in the first view), the year in figures (on a phone one ruled
/// sheet), today's goal, a card and a key with corners of the app's own,
/// and the index of every part's page.
library;

import 'package:ui_core/ui_core.dart';
import 'package:sketch_ui/sketch_ui.dart';

import 'data.dart';
import 'messages.dart';
import 'shelf.dart';
import 'shelf_state.dart';

/// The Overview.
class ShelfOverview extends StatelessWidget {
  /// The Overview, with the gallery's [parts] at its foot.
  const ShelfOverview({super.key, this.parts = const []});

  /// The gallery's part pages.
  final List<ShelfPart> parts;

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final prefs = ShelfPrefs.of(context);
    final l10n = ShelfLocalizations.of(context);
    final books = ShelfLibrary.of(context).books;
    final theme = SketchTheme.of(context);
    final t = theme.textTheme;
    final reading = [
      for (final b in books)
        if (b.status == ShelfStatus.reading) b,
    ];
    final finished = books
        .where((b) => b.status == ShelfStatus.finished)
        .length;
    final paused = books.where((b) => b.status == ShelfStatus.paused).length;
    final wide = MediaQuery.sizeOf(context).width >= 600;
    // Every figure from the one log (and the books), as the reading log's.
    const log = shelfLog;
    final year = log.yearFinished(finished);
    final stats = [
      SketchStat(
        value: Text(l10n.number(year)),
        label: Text(l10n.booksThisYear),
        note: Text(l10n.againstLastYear(year - log.lastYearFinished)),
      ),
      SketchStat(
        value: Text(l10n.number(log.weekTotal)),
        label: Text(l10n.pagesThisWeek),
      ),
      SketchStat(
        value: Text(l10n.days(log.streakDays)),
        label: Text(l10n.readingStreak),
      ),
    ];
    return ShelfPage(
      title: l10n.overview,
      children: [
        Text(l10n.greeting, style: t.display),
        const SizedBox(height: SketchSpacing.tight),
        Text(
          l10n.dayAtAGlance(
            reading.length,
            paused,
            log.minutesLeft(prefs.goal),
          ),
          style: t.body.copyWith(color: theme.colors.textMuted),
        ),
        shelfGroupGap,
        SketchSectionHeader(
          Text(l10n.readingNow),
          trailing: SketchButton.text(
            small: true,
            onPressed: () => frame.go(ShelfPlace.books),
            child: Text(l10n.allBooks),
          ),
        ),
        for (final (i, b) in reading.indexed) ...[
          if (i > 0) const SizedBox(height: SketchSpacing.medium),
          SketchCard(
            semanticLabel: l10n.percentRead(
              b.title,
              (b.progress * 100).round(),
            ),
            featured: i == 0,
            onTap: () => frame.open(b.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(b.title, style: t.strong),
                          Text(b.author, style: t.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(width: SketchSpacing.medium),
                    SketchTag(
                      label: Text(l10n.format(b.format)),
                      tone: SketchTone.neutral,
                    ),
                  ],
                ),
                if (prefs.showProgress) ...[
                  const SizedBox(height: SketchSpacing.regular),
                  SketchProgressBar(
                    value: b.progress,
                    semanticLabel: l10n.bookRead(b.title),
                  ),
                  const SizedBox(height: SketchSpacing.small),
                  Text(
                    l10n.pageOf(b.read, b.pages),
                    style: t.figure.copyWith(
                      fontSize: 14,
                      color: theme.colors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        shelfGroupGap,
        SketchSectionHeader(
          Text(l10n.thisYear),
          trailing: SketchButton.text(
            small: true,
            onPressed: frame.log,
            child: Text(l10n.readingLog),
          ),
        ),
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, s) in stats.indexed) ...[
                  if (i > 0) const SizedBox(width: SketchSpacing.regular),
                  Expanded(child: s),
                ],
              ],
            ),
          )
        else
          _StatSheet(stats: stats),
        shelfGroupGap,
        SketchSectionHeader(Text(l10n.today)),
        SketchCard(
          child: Row(
            children: [
              SketchIcon(SketchIcons.timer, color: theme.colors.accent),
              const SizedBox(width: SketchSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.goalSoFar(log.todayMinutes, prefs.goal.round()),
                      style: t.figure,
                    ),
                    const SizedBox(height: SketchSpacing.small),
                    SketchProgressBar(
                      value: log.todayMinutes / prefs.goal,
                      semanticLabel: l10n.todaysGoal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        shelfGroupGap,
        SketchSectionHeader(Text(l10n.cornersOfItsOwn)),
        const _OwnCorners(),
        if (parts.isNotEmpty) ...[
          shelfGroupGap,
          SketchListGroup(
            header: Text(l10n.everyPart),
            footer: Text(l10n.everyPartNote),
            children: [
              for (final p in parts)
                SketchListTile(
                  title: Text(p.title),
                  onTap: () => frame.push(p.build(theme.colors.brightness)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

// A phone's figures: the three together on one ruled sheet, a pencil rule
// between them, each its name (and note) at the start and the figure at
// the end.
class _StatSheet extends StatelessWidget {
  const _StatSheet({required this.stats});

  final List<SketchStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return SketchCard(
      padding: const EdgeInsets.symmetric(
        horizontal: SketchSpacing.regular,
        vertical: SketchSpacing.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in stats.indexed) ...[
            if (i > 0) const SketchDivider(),
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: SketchSpacing.medium,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DefaultTextStyle.merge(
                            style: theme.textTheme.label.copyWith(
                              color: theme.colors.textMuted,
                            ),
                            child: s.label,
                          ),
                          if (s.note case final note?)
                            DefaultTextStyle.merge(
                              style: theme.textTheme.bodySmall,
                              child: note,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: SketchSpacing.medium),
                    DefaultTextStyle.merge(
                      style: theme.textTheme.figure.copyWith(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                      child: s.value,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// The two top corners rounder than the foot, alike on both sides: a shape
// symmetric about its upright middle, as Sketch's laws keep an app's own.
const _topRounded = RawStyle(
  corners: WidgetStatePropertyAll(
    RawCorners(
      topStart: RawCorner.large,
      topEnd: RawCorner.large,
      bottomStart: RawCorner.extraSmall,
      bottomEnd: RawCorner.extraSmall,
    ),
  ),
);

// An app's own corners on Sketch's published API: the corner scale opened
// inside Sketch's limits, and a card and a key with their own steps.
class _OwnCorners extends StatelessWidget {
  const _OwnCorners();

  @override
  Widget build(BuildContext context) {
    final frame = ShelfFrame.of(context);
    final l10n = ShelfLocalizations.of(context);
    final theme = SketchTheme.of(context);
    final t = theme.textTheme;
    return SketchTheme(
      key: const Key('overview-corners'),
      data: theme.copyWith(
        shapes: const RawShapeScheme(
          corners: RawCornerScale(
            extraSmall: 4,
            small: 6,
            medium: 8,
            large: 12,
            extraLarge: 16,
          ),
          stroke: 1.5,
          depth: 0,
        ),
      ),
      child: SketchCard(
        style: _topRounded,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.aShelfOfItsOwn, style: t.strong),
            const SizedBox(height: SketchSpacing.tight),
            Text(
              l10n.ownCornersNote,
              style: t.bodySmall.copyWith(color: theme.colors.textMuted),
            ),
            const SizedBox(height: SketchSpacing.regular),
            SketchButton.primary(
              style: _topRounded,
              onPressed: () => frame.go(ShelfPlace.books),
              child: Text(l10n.openTheShelf),
            ),
          ],
        ),
      ),
    );
  }
}
