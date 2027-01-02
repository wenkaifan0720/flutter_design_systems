/// How a Frosted page is built: [FrostedCard] in its faces (the glass, the
/// spectrum rim, the ghost), headed by a [FrostedCardHeader] or, on the canvas,
/// by a [FrostedSectionHeader]; the rows ([FrostedListTile] with its [FrostedRowEnd], a
/// [FrostedTransactionRow] under its [FrostedDayHead]) in a [FrostedRowGroup] on a
/// timeline, across a [FrostedMonthDivider], or marking the row the page is
/// about; a record's facts ([FrostedDescriptionList] of [FrostedKeyValue], in lines
/// or three across on the desktop); a record's head ([FrostedRecordHero] for
/// an account, a category, a transaction centred, a move's review);
/// Spending's [FrostedInsight]; a sheet's [FrostedSuggestion]; what is new
/// ([FrostedNoteHero]) over the earlier [FrostedNote]s; the [FrostedNudge] warm
/// and at ease; the cold [FrostedBanner]; categories to browse
/// ([FrostedBrowseCard]); Home's accounts ([FrostedAccountCard]); and a bill's
/// [FrostedTicket], each at the look's own values.
library;

import 'package:frosted_ui/frosted_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';

Widget kitStructureDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Structure',
  sections: [
    kitSection(
      'The tile: the glass, the spectrum rim, the ghost',
      children: [
        kitSpecimenTile(),
        kitSpecimenTileRim(),
        kitSpecimenTileGhost(),
      ],
    ),
    kitSection(
      'A section head on the canvas (the desktop hides it)',
      children: [kitSpecimenSection()],
    ),
    kitSection("Home's accounts as rows", children: [kitSpecimenRows()]),
    kitSection(
      'Transactions under their day',
      children: [kitSpecimenTransactionRows()],
    ),
    kitSection(
      'The row the page is about, marked',
      children: [kitSpecimenRowsMarked()],
    ),
    kitSection('Bills on the timeline', children: [kitSpecimenTimeline()]),
    kitSection('Across a month', children: [kitSpecimenMonthDivider()]),
    kitSection('Days in a list', children: [kitSpecimenDayHeads()]),
    kitSection("A purchase's details", children: [kitSpecimenKeyValues()]),
    kitSection(
      "A goal's facts, three across on the desktop",
      children: [kitSpecimenKeyValuesGrid()],
    ),
    kitSection(
      'A suggestion, and one to take',
      children: [
        kitSpecimenSuggestion(),
        Builder(
          builder: (context) => FrostedSuggestion(
            icon: Icon(LucideIcons.sparkles),
            title: Text(r'Suggested $450'),
            // Groceries' own (orchid), beside dining out's $275 (one figure per
            // reason).
            subtitle: Text('Groceries, your September and October average'),
            hue: context.frostedTheme.hues.orchid,
            trailing: FrostedButton.glass(
              size: FrostedButtonSize.small,
              onPressed: _open,
              child: Text('Use'),
            ),
          ),
        ),
      ],
    ),
    kitSection('What is new', children: [kitSpecimenNoteHero()]),
    kitSection('Earlier notes', children: [kitSpecimenNotes()]),
    kitSection(
      'A nudge, and one at ease',
      children: [kitSpecimenNudge(), kitSpecimenNudgeOk()],
    ),
    kitSection('A standing notice', children: [kitSpecimenBanner()]),
    kitSection('On this page', children: [kitSpecimenContents()]),
  ],
);

void _open() {}

// --- Specimens --------------------------------------------------------------
// One builder per specimen in metadata.yaml. The stage (kitSpecimenStage)
// styles them; a builder never names a style.

/// Home's month so far on the plain glass: a head with its caption, the
/// figure against the budget and a line under it; the whole opens Spending.
Widget kitSpecimenTile() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedCard(
      onPressed: _open,
      semanticLabel: 'October so far',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FrostedCardHeader(
            Text('October so far'),
            trailing: Text('day 28 of 31', style: t.textTheme.labelMedium),
          ),
          const FrostedMoney(3214.09, size: FrostedMoneySize.regular),
          const SizedBox(height: FrostedSpacing.s8),
          Text(r'of $3,500 · $285.91 left', style: t.textTheme.bodyMedium),
        ],
      ),
    );
  },
);

/// The spectrum rim along the top of the glass: a goal's standing.
Widget kitSpecimenTileRim() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedCard.rim(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FrostedCardHeader(Text('Lisbon in May')),
          const FrostedMoney(2840, size: FrostedMoneySize.small, cents: false),
          const SizedBox(height: FrostedSpacing.s8),
          Text(
            r'71% of $4,000 · by May 1, 2027',
            style: t.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  },
);

/// The ghost of a goal not yet real: faint white in a hairline ring.
Widget kitSpecimenTileGhost() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedCard.ghost(
      child: Row(
        spacing: FrostedSpacing.s12,
        children: [
          const FrostedIconMark(Icon(LucideIcons.target), quiet: true),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: FrostedSpacing.s2,
              children: [
                Text(
                  'Your goal',
                  style: t.textTheme.titleMedium.c(t.colorScheme.textTertiary),
                ),
                Text('No date yet', style: t.textTheme.bodyMedium),
              ],
            ),
          ),
          FrostedMoney(
            0,
            size: FrostedMoneySize.small,
            color: t.colorScheme.textTertiary,
          ),
        ],
      ),
    );
  },
);

/// Home's Accounts head on the canvas, the count at its end.
Widget kitSpecimenSection() =>
    const FrostedSectionHeader(Text('Accounts'), aside: Text('5 accounts'));

/// Home's accounts in a list tile: each with its token, its kind, its
/// balance and a note under it; every row opens the account.
Widget kitSpecimenRows() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedListSection(
      rows: [
        FrostedListTile(
          leading: FrostedIconMark(Icon(LucideIcons.wallet), hue: t.hues.cyan),
          title: Text('Everyday'),
          meta: Text('Checking ·· 4821'),
          trailing: const FrostedRowEnd(
            amount: FrostedAmount(6248.30, signed: false),
          ),
          onPressed: _open,
        ),
        FrostedListTile(
          leading: FrostedIconMark(
            Icon(LucideIcons.piggyBank),
            hue: t.hues.seafoam,
          ),
          title: Text('Savings'),
          meta: Text('4.10% APY ·· 9015'),
          trailing: const FrostedRowEnd(
            amount: FrostedAmount(21500, signed: false),
            note: Text(r'+$73.42 interest'),
            noteTone: FrostedTone.success,
          ),
          onPressed: _open,
        ),
        FrostedListTile(
          leading: FrostedIconMark(Icon(LucideIcons.plane), hue: t.hues.sunset),
          title: Text('Lisbon fund'),
          meta: Text('Goal pot'),
          trailing: const FrostedRowEnd(
            amount: FrostedAmount(2840, signed: false),
            note: Text(r'71% of $4,000'),
          ),
          onPressed: _open,
        ),
        FrostedListTile(
          leading: FrostedIconMark(
            Icon(LucideIcons.chartLine),
            hue: t.hues.lagoon,
          ),
          title: Text('Investing'),
          meta: Text('Brokerage'),
          trailing: const FrostedRowEnd(
            amount: FrostedAmount(48920.70, signed: false),
            note: Text(r'+$391.37 today'),
            noteTone: FrostedTone.success,
          ),
          onPressed: _open,
        ),
      ],
    );
  },
);

/// Today's two purchases, both still pending, under the day's net; the
/// desktop adds the account each moved on.
Widget kitSpecimenTransactionRows() => Builder(
  builder: (context) {
    return FrostedListSection(rows: []);
  },
);

/// Three moves from Everyday, the one the page is about marked among them.
Widget kitSpecimenRowsMarked() => FrostedListSection(rows: []);

/// November's bills on their timeline: each dated, the rent soon, the
/// spine between the date blocks.
Widget kitSpecimenTimeline() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedCard(
      child: FrostedRowGroup(
        timeline: true,
        children: [
          FrostedListTile(
            leading: FrostedDateBlock(
              DateTime(2026, 11),
              soon: true,
              hue: t.hues.periwinkle,
            ),
            title: const Text('Rent'),
            meta: const Text('Everyday ·· 4821 · In 4 days'),
            trailing: const FrostedAmount(1150, signed: false),
            onPressed: _open,
          ),
          FrostedListTile(
            leading: FrostedDateBlock(DateTime(2026, 11, 3)),
            title: Text('Kite Mobile'),
            meta: Text('Harbor Card ·· 7730 · In 6 days'),
            trailing: const FrostedAmount(35, signed: false),
            onPressed: _open,
          ),
          FrostedListTile(
            leading: FrostedDateBlock(DateTime(2026, 11, 12)),
            title: Text('Harbor Card payment'),
            meta: Text('Everyday ·· 4821 · In 15 days'),
            trailing: const FrostedAmount(1326.44, signed: false),
            onPressed: _open,
          ),
        ],
      ),
    );
  },
);

/// Dining out's purchases running from October into September.
Widget kitSpecimenMonthDivider() => Builder(
  builder: (context) {
    return FrostedCard(
      child: FrostedRowGroup(
        children: [const FrostedMonthDivider(Text('September 2026'))],
      ),
    );
  },
);

/// Recent activity by day: each day's head with its net over its rows.
Widget kitSpecimenDayHeads() => Builder(
  builder: (context) {
    return FrostedListSection(
      rows: [
        // Each day's net is its rows' sum.
      ],
    );
  },
);

/// A pending purchase's details, its category opening the way to change it.
Widget kitSpecimenKeyValues() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedCard(
      child: FrostedDescriptionList(
        children: [
          const FrostedKeyValue(label: Text('Status'), value: Text('Pending')),
          const FrostedKeyValue(
            label: Text('Date'),
            value: Text('Wed, Oct 28, 2026'),
            subtitle: Text('8:12 AM'),
          ),
          const FrostedKeyValue(
            label: Text('Card'),
            value: Text('Harbor Card ·· 4821'),
          ),
          FrostedKeyValue(
            label: Text('Category'),
            value: Text('Dining out'),
            valueWidget: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: FrostedSpacing.s8,
              children: [
                FrostedSwatch(t.hues.coral),
                // The name wraps at large text rather than running past the
                // row's end.
                Flexible(
                  child: Text(
                    'Dining out',
                    style: t.textTheme.titleMedium.line(20.8),
                  ),
                ),
              ],
            ),
            onPressed: _open,
          ),
        ],
      ),
    );
  },
);

/// A goal's facts: six, in lines on a phone and three across on the
/// desktop, the account ones opening their accounts.
Widget kitSpecimenKeyValuesGrid() => FrostedCard(
  child: FrostedDescriptionList(
    grid: true,
    children: [
      const FrostedKeyValue(label: Text('Target'), value: Text(r'$1,800')),
      const FrostedKeyValue(label: Text('Date'), value: Text('Oct 1, 2027')),
      FrostedKeyValue(
        label: Text('Held in'),
        value: Text('Savings ·· 9015'),
        onPressed: _open,
      ),
      const FrostedKeyValue(
        label: Text('Auto-save'),
        value: Text(r'$100 on the 1st'),
      ),
      FrostedKeyValue(
        label: Text('From'),
        value: Text('Everyday'),
        onPressed: _open,
      ),
      const FrostedKeyValue(label: Text('Started'), value: Text('May 1, 2026')),
    ],
  ),
);

/// The budget sheet's suggestion: Suggested $275 and why, a statement.
Widget kitSpecimenSuggestion() => Builder(
  builder: (context) => FrostedSuggestion(
    icon: Icon(LucideIcons.sparkles),
    title: Text(r'Suggested $275'),
    subtitle: Text('Your September and October average'),
    hue: context.frostedTheme.hues.coral,
  ),
);

/// What is new on Notifications: the rent due, in its own rimmed tile
/// washed in the rent's hue; the whole opens the bills.
Widget kitSpecimenNoteHero() => Builder(
  builder: (context) => FrostedNoteHero(
    mark: FrostedIconMark(
      Icon(LucideIcons.receipt),
      hue: context.frostedTheme.hues.periwinkle,
      size: FrostedMarkSize.large,
    ),
    when: Text('New · Today · 9:00 AM'),
    title: Text('Rent is due in 4 days'),
    body: Text(r'$1,150.00 to Linden Court Apartments on Nov 1.'),
    action: Text('See your bills'),
    hue: context.frostedTheme.hues.periwinkle,
    onPressed: _open,
  ),
);

/// The earlier notifications in a list tile, a hairline between each.
Widget kitSpecimenNotes() => Builder(
  builder: (context) {
    final t = context.frostedTheme;
    return FrostedListSection(
      hairlines: true,
      rows: [
        FrostedNote(
          lead: FrostedIconMark(Icon(LucideIcons.target), hue: t.hues.sunset),
          title: Text('Lisbon in May is 71% saved'),
          body: Text(r'$1,160 to go by May 1.'),
          when: Text('Thu, Oct 22 · 10:00 AM'),
          onPressed: _open,
        ),
        FrostedNote(
          lead: FrostedIconMark(Icon(LucideIcons.chartPie), hue: t.hues.coral),
          title: Text('Dining out is over budget'),
          body: Text(r'You have spent $286.40 of $250.'),
          when: Text('Wed, Oct 21 · 12:31 PM'),
          unread: true,
          onPressed: _open,
        ),
      ],
    );
  },
);

/// Lisbon in May is behind: the warm nudge, with its act.
Widget kitSpecimenNudge() => FrostedNudge(
  Text(r'Add $110 to stay on track.'),
  action: FrostedButton(
    size: FrostedButtonSize.small,
    icon: Icon(LucideIcons.plus),
    onPressed: _open,
    child: Text(r'Add $110'),
  ),
);

/// The bike is on track: the nudge at ease in the green of money in.
Widget kitSpecimenNudgeOk() => const FrostedNudge(
  Text(r'On track for next October at $100 a month.'),
  ok: true,
);

/// The frozen card's notice in the cold ink.
Widget kitSpecimenBanner() => const FrostedBanner(
  icon: Icon(LucideIcons.snowflake),
  title: Text('Your card is frozen'),
  body: Text(
    'New purchases and cash withdrawals are declined. Autopay, refunds '
    'and payments still go through.',
  ),
);

const _guide = [
  (
    'Your card',
    'It works the moment you add it to your phone. The plastic one comes within a week.',
  ),
  (
    'Move money',
    'Between your own accounts it is there at once; to another bank it takes until the evening.',
  ),
  (
    'Goals',
    'Put something aside each time you are paid. You can take it back whenever you need it.',
  ),
  (
    'If a card is lost',
    'Freeze it in the app. Autopay goes on, and nobody can buy anything with it.',
  ),
];

/// The headings of a long page, and which of them is read.
Widget kitSpecimenContents() => Builder(
  builder: (context) {
    final t = context.frostedTheme.textTheme;
    return SizedBox(
      height: 300,
      child: FrostedContents(
        maxPageWidth: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final (title, text) in _guide) ...[
                RawContentsHeading(
                  label: title,
                  child: Text(title, style: t.titleMedium),
                ),
                Text(text, style: t.bodyMedium),
                const SizedBox(height: 40),
              ],
            ],
          ),
        ),
      ),
    );
  },
);
