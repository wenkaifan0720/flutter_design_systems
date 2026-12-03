/// Shelf's Overview: what is being read (the first panel, so the book in
/// hand is in the first view), the year in figures (on a phone one tile), today's goal, a card and a key with corners of the app's own,
/// and the index of every part's page.
library;

import 'package:carbon_ui/carbon_ui.dart';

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
    final theme = CarbonTheme.of(context);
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
      CarbonStat(
        value: Text(l10n.number(year)),
        label: Text(l10n.booksThisYear),
        note: Text(l10n.againstLastYear(year - log.lastYearFinished)),
      ),
      CarbonStat(
        value: Text(l10n.number(log.weekTotal)),
        label: Text(l10n.pagesThisWeek),
      ),
      CarbonStat(
        value: Text(l10n.days(log.streakDays)),
        label: Text(l10n.readingStreak),
      ),
    ];
    return ShelfPage(
      title: l10n.overview,
      children: [
        Text(l10n.greeting, style: t.heading05),
        const SizedBox(height: CarbonSpacing.spacing02),
        Text(
          l10n.dayAtAGlance(
            reading.length,
            paused,
            log.minutesLeft(prefs.goal),
          ),
          style: t.body01.copyWith(color: theme.colors.textSecondary),
        ),
        shelfGroupGap,
        CarbonSectionHeader(
          Text(l10n.readingNow),
          trailing: CarbonButton.text(
            small: true,
            onPressed: () => frame.go(ShelfPlace.books),
            child: Text(l10n.allBooks),
          ),
        ),
        for (final (i, b) in reading.indexed) ...[
          if (i > 0) const SizedBox(height: CarbonSpacing.spacing04),
          CarbonCard(
            semanticLabel: l10n.percentRead(
              b.title,
              (b.progress * 100).round(),
            ),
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
                          Text(b.title, style: t.headingCompact01),
                          Text(b.author, style: t.label01),
                        ],
                      ),
                    ),
                    const SizedBox(width: CarbonSpacing.spacing04),
                    CarbonTag(
                      label: Text(l10n.format(b.format)),
                      tone: CarbonTone.neutral,
                    ),
                  ],
                ),
                if (prefs.showProgress) ...[
                  const SizedBox(height: CarbonSpacing.spacing05),
                  CarbonProgressBar(
                    value: b.progress,
                    semanticLabel: l10n.bookRead(b.title),
                  ),
                  const SizedBox(height: CarbonSpacing.spacing03),
                  Text(
                    l10n.pageOf(b.read, b.pages),
                    style: t.heading04.copyWith(
                      fontSize: 14,
                      color: theme.colors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
        shelfGroupGap,
        CarbonSectionHeader(
          Text(l10n.thisYear),
          trailing: CarbonButton.text(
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
                  if (i > 0) const SizedBox(width: CarbonSpacing.spacing05),
                  Expanded(child: s),
                ],
              ],
            ),
          )
        else
          _StatSheet(stats: stats),
        shelfGroupGap,
        CarbonSectionHeader(Text(l10n.today)),
        CarbonCard(
          child: Row(
            children: [
              CarbonIcon(CarbonIcons.timer, color: theme.colors.interactive),
              const SizedBox(width: CarbonSpacing.spacing04),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.goalSoFar(log.todayMinutes, prefs.goal.round()),
                      style: t.heading04,
                    ),
                    const SizedBox(height: CarbonSpacing.spacing03),
                    CarbonProgressBar(
                      value: log.todayMinutes / prefs.goal,
                      semanticLabel: l10n.todaysGoal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (parts.isNotEmpty) ...[
          shelfGroupGap,
          CarbonListGroup(
            header: Text(l10n.everyPart),
            footer: Text(l10n.everyPartNote),
            children: [
              for (final p in parts)
                CarbonListTile(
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

// A phone's figures: the three together on one plane, a hairline
// between them, each its name (and note) at the start and the figure at
// the end.
class _StatSheet extends StatelessWidget {
  const _StatSheet({required this.stats});

  final List<CarbonStat> stats;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return CarbonCard(
      padding: const EdgeInsets.symmetric(
        horizontal: CarbonSpacing.spacing05,
        vertical: CarbonSpacing.spacing03,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, s) in stats.indexed) ...[
            if (i > 0) const CarbonDivider(),
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: CarbonSpacing.spacing04,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DefaultTextStyle.merge(
                            style: theme.textTheme.bodyCompact01.copyWith(
                              color: theme.colors.textSecondary,
                            ),
                            child: s.label,
                          ),
                          if (s.note case final note?)
                            DefaultTextStyle.merge(
                              style: theme.textTheme.helperText01,
                              child: note,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: CarbonSpacing.spacing04),
                    DefaultTextStyle.merge(
                      style: theme.textTheme.bodyCompact01.tabular.copyWith(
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
