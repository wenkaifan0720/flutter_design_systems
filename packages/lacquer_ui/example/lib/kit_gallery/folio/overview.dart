/// Lacquer's Overview: the pitch on the showpiece card, the three moves
/// that make the look, the same lacquer in a plain face, and the index of
/// every part's page.
library;

import 'package:ui_core/ui_core.dart';
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'folio.dart';

/// The Overview.
class FolioOverview extends StatelessWidget {
  /// The Overview, ending in [parts]' index.
  const FolioOverview({super.key, this.parts = const []});

  /// The gallery's part pages.
  final List<FolioPart> parts;

  @override
  Widget build(BuildContext context) {
    final frame = FolioFrame.of(context);
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final w = FolioWords.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final moves = [
      for (var i = 0; i < 3; i++)
        _Move(
          number: w.moveNumbers[i],
          title: w.moveTitles[i],
          body: w.moveBodies[i],
        ),
    ];
    return FolioPage(
      title: w.about,
      children: [
        LacquerCard(
          hero: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                w.caps(w.luxury),
                semanticsLabel: w.luxury,
                style: theme.textTheme.label.copyWith(color: c.accent),
              ),
              const SizedBox(height: LacquerSpacing.medium),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  w.pitchTitle,
                  style: theme.textTheme.display.copyWith(
                    fontSize: width < 600 ? 30 : 38,
                    height: 1.15,
                  ),
                ),
              ),
              const SizedBox(height: LacquerSpacing.medium),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Text(
                  w.pitchBody,
                  style: theme.textTheme.body.copyWith(color: c.textMuted),
                ),
              ),
              const SizedBox(height: LacquerSpacing.large),
              Wrap(
                spacing: LacquerSpacing.small,
                runSpacing: LacquerSpacing.small,
                children: [
                  LacquerButton.primary(
                    onPressed: () => frame.go(FolioPlace.library),
                    child: Text(w.openLibrary),
                  ),
                  LacquerButton(
                    onPressed: () => frame.go(FolioPlace.settings),
                    child: Text(w.lacquersTitle),
                  ),
                ],
              ),
            ],
          ),
        ),
        folioGroupGap,
        LacquerSectionHeader(Text(w.threeMoves)),
        if (width >= 768)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, m) in moves.indexed) ...[
                  if (i > 0) const SizedBox(width: LacquerSpacing.regular),
                  Expanded(child: m),
                ],
              ],
            ),
          )
        else
          for (final (i, m) in moves.indexed) ...[
            if (i > 0) const SizedBox(height: LacquerSpacing.regular),
            m,
          ],
        folioGroupGap,
        LacquerSectionHeader(Text(w.cornersOpened)),
        const _Corners(),
        folioGroupGap,
        LacquerSectionHeader(Text(w.inPlainFace)),
        const _PlainTile(),
        if (parts.isNotEmpty) ...[
          folioGroupGap,
          LacquerSectionHeader(Text(w.everyPart)),
          LacquerListGroup(
            children: [
              for (final p in parts)
                LacquerListTile(
                  title: Text(p.title),
                  trailing: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? LucideIcons.chevronLeft
                        : LucideIcons.chevronRight,
                  ),
                  onTap: () => frame.push(p.build(c.brightness)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Move extends StatelessWidget {
  const _Move({required this.number, required this.title, required this.body});

  final String number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    // Three alike side by side: quiet, the least of their frame.
    return LacquerCard(
      ornament: LacquerCardOrnament.quiet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            number,
            style: theme.textTheme.title.copyWith(color: theme.colors.accent),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Text(title, style: theme.textTheme.heading),
          const SizedBox(height: LacquerSpacing.small),
          Text(body, style: theme.textTheme.secondary),
        ],
      ),
    );
  }
}

// The same lacquer with its words in the platform's plain face: the card,
// its steps and its frame, the switch and the speed lines still say
// Lacquer.
class _PlainTile extends StatefulWidget {
  const _PlainTile();

  @override
  State<_PlainTile> createState() => _PlainTileState();
}

class _PlainTileState extends State<_PlainTile> {
  bool _on = true;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final c = theme.colors;
    final w = FolioWords.of(context);
    TextStyle plain(double size, Color color, [FontWeight? weight]) =>
        TextStyle(
          inherit: false,
          fontSize: size,
          height: 1.4,
          color: color,
          fontWeight: weight,
          textBaseline: TextBaseline.alphabetic,
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: LacquerCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(w.tonightsChapter, style: plain(20, c.text, FontWeight.w600)),
            const SizedBox(height: LacquerSpacing.tight),
            Text(w.chapterSeven, style: plain(14, c.textMuted)),
            const SizedBox(height: LacquerSpacing.regular),
            const LacquerSpeedLines(),
            const SizedBox(height: LacquerSpacing.regular),
            Row(
              children: [
                Expanded(child: Text(w.remindAtNine, style: plain(15, c.text))),
                LacquerSwitch(
                  value: _on,
                  semanticLabel: w.remindAtNine,
                  onChanged: (v) => setState(() => _on = v),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// The corners Lacquer opens to an app: one step on all four, from square to
// the medium step. Here a card cut at the small step instead of the medium,
// and a button rounded at the medium step instead of square.
class _Corners extends StatelessWidget {
  const _Corners();

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final w = FolioWords.of(context);
    return LacquerCard(
      style: const LacquerStyle(
        corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.small)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            w.caps(w.oneStep),
            semanticsLabel: w.oneStep,
            style: theme.textTheme.label.copyWith(color: theme.colors.accent),
          ),
          const SizedBox(height: LacquerSpacing.small),
          Text(
            w.cornersBody,
            style: theme.textTheme.body.copyWith(color: theme.colors.textMuted),
          ),
          const SizedBox(height: LacquerSpacing.regular),
          LacquerButton(
            style: const LacquerStyle(
              corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.medium)),
            ),
            onPressed: () {},
            child: Text(w.rounded),
          ),
        ],
      ),
    );
  }
}
