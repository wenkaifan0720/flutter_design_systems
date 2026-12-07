/// Cyberdeck's Overview: the pitch. The look in one sentence, its three
/// moves, the cut corner by corner, the six palettes, then every part's
/// page. From the wide desk breakpoint (1200), the moves and the corner
/// overrides stand side by side in two columns aligned to the page title, and
/// the palettes and the parts run the full width beneath them.
library;

import 'package:ui_core/ui_core.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'shelf.dart';

/// The Overview.
class OverviewPage extends StatelessWidget {
  /// The Overview.
  const OverviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.cyberdeckTheme;
    final t = theme.textTheme;
    final c = theme.colors;
    final frame = ShelfFrame.of(context);
    final prefs = ShelfPrefs.of(context);
    final l10n = ShelfLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final wide = MediaQuery.sizeOf(context).width >= CyberdeckMetrics.wideWidth;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;

    Widget move(String n, String title, String line, {bool last = false}) =>
        Padding(
          padding: EdgeInsets.only(bottom: last ? 0 : CyberdeckSpacing.regular),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                child: Text(n, style: t.mono.copyWith(color: c.lineText)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rtl ? title : title.toUpperCase(),
                      style: l10n.style(context, t.label),
                    ),
                    const SizedBox(height: CyberdeckSpacing.tight),
                    Text(line, style: t.secondary),
                  ],
                ),
              ),
            ],
          ),
        );

    const symmetricCap = RawCorners(
      topStart: RawCorner.extraLarge,
      topEnd: RawCorner.extraLarge,
      bottomStart: RawCorner.none,
      bottomEnd: RawCorner.none,
    );

    final heroActions = Wrap(
      spacing: CyberdeckSpacing.medium,
      runSpacing: CyberdeckSpacing.medium,
      children: [
        CyberdeckButton.primary(
          icon: const Icon(LucideIcons.library),
          onPressed: () => frame.go(ShelfPlace.books),
          child: Text(l10n.openShelf),
        ),
        CyberdeckButton(
          onPressed: () {
            final states = frame.parts.indexWhere(
              (p) => p.title == 'State sheet',
            );
            if (states >= 0) frame.openPart(frame.parts[states]);
          },
          child: Text(l10n.stateSheet),
        ),
      ],
    );

    final heroCopy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.heroHeadline, style: l10n.style(context, t.display)),
        ),
        const SizedBox(height: CyberdeckSpacing.small),
        Text(l10n.heroBody, style: t.body.copyWith(color: c.textMuted)),
      ],
    );

    final heroCard = CyberdeckCard(
      hero: true,
      child: wide && !largeText
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: heroCopy,
                  ),
                ),
                const SizedBox(width: CyberdeckSpacing.large),
                heroActions,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heroCopy,
                const SizedBox(height: CyberdeckSpacing.large),
                heroActions,
              ],
            ),
    );

    final threeMoves = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(1)),
        title: Text(l10n.sectionThreeMoves),
      ),
      CyberdeckCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            move(l10n.code(1), l10n.move1Title, l10n.move1Body),
            move(l10n.code(2), l10n.move2Title, l10n.move2Body),
            move(l10n.code(3), l10n.move3Title, l10n.move3Body, last: true),
          ],
        ),
      ),
    ];

    final cornerOverrides = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(2)),
        title: Text(l10n.sectionCornerOverrides),
      ),
      CyberdeckCard(
        style: const CyberdeckStyle(
          corners: WidgetStatePropertyAll(symmetricCap),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.cornerOverridesHeading,
              style: l10n.style(context, t.label),
            ),
            const SizedBox(height: CyberdeckSpacing.tight),
            Text(l10n.cornerOverridesBody, style: t.secondary),
            const SizedBox(height: CyberdeckSpacing.regular),
            Wrap(
              spacing: CyberdeckSpacing.medium,
              runSpacing: CyberdeckSpacing.medium,
              children: [
                CyberdeckButton.primary(
                  style: const CyberdeckStyle(
                    corners: WidgetStatePropertyAll(
                      RawCorners(
                        topStart: RawCorner.medium,
                        topEnd: RawCorner.medium,
                        bottomStart: RawCorner.none,
                        bottomEnd: RawCorner.none,
                      ),
                    ),
                  ),
                  onPressed: () => frame.go(ShelfPlace.settings),
                  child: Text(l10n.tuneEffects),
                ),
                CyberdeckButton(
                  style: const CyberdeckStyle(
                    corners: WidgetStatePropertyAll(
                      RawCorners(
                        topStart: RawCorner.large,
                        topEnd: RawCorner.large,
                        bottomStart: RawCorner.extraSmall,
                        bottomEnd: RawCorner.extraSmall,
                      ),
                    ),
                  ),
                  onPressed: () => frame.go(ShelfPlace.books),
                  child: Text(l10n.browseBooks),
                ),
              ],
            ),
          ],
        ),
      ),
    ];

    final sixPalettes = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(3)),
        title: Text(l10n.sectionSixPalettes),
      ),
      Wrap(
        spacing: CyberdeckSpacing.medium,
        runSpacing: CyberdeckSpacing.medium,
        children: [
          for (final p in shelfPalettes)
            CyberdeckChip(
              label: Text(l10n.paletteName(p.id, p.label)),
              selected: p.id == prefs.palette,
              icon: _Inks(
                p.swatchesFor(c.brightness),
                keyline: p.id == prefs.palette ? c.onFill : null,
              ),
              onSelected: (_) => prefs.update((s) => s.palette = p.id),
            ),
        ],
      ),
    ];

    final everyPart = <Widget>[
      if (frame.parts.isNotEmpty) ...[
        CyberdeckSectionHeader(
          index: Text(l10n.code(4)),
          title: Text(l10n.sectionEveryPart),
        ),
        CyberdeckDataFrame(
          children: [
            for (var i = 0; i < frame.parts.length; i++)
              CyberdeckListTile(
                title: Text(frame.parts[i].title),
                trailing: Icon(
                  rtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                ),
                showRule: i < frame.parts.length - 1,
                onTap: () => frame.openPart(frame.parts[i]),
              ),
          ],
        ),
      ],
    ];

    return ShelfPage(
      title: l10n.overviewTitle,
      maxWidth: wide ? 1160 : 760,
      readouts: [
        CyberdeckReadout(
          label: Text(l10n.readoutKit),
          value: Text(l10n.kitValue),
        ),
        CyberdeckReadout(
          label: Text(l10n.readoutVer),
          value: Text(l10n.digits('0.1.0')),
        ),
        CyberdeckReadout(
          label: Text(l10n.readoutPalettes),
          value: Text(l10n.code(shelfPalettes.length)),
        ),
      ],
      children: [
        heroCard,
        if (wide) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: threeMoves,
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.large),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: cornerOverrides,
                ),
              ),
            ],
          ),
          ...sixPalettes,
          ...everyPart,
        ] else ...[
          ...threeMoves,
          ...cornerOverrides,
          ...sixPalettes,
          ...everyPart,
        ],
      ],
    );
  }
}

// A palette's inks, three slim blocks with an optional keyline on selection.
class _Inks extends StatelessWidget {
  const _Inks(this.colors, {this.keyline});

  final List<Color> colors;
  final Color? keyline;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final color in colors)
          Container(
            width: 6,
            height: 14,
            decoration: BoxDecoration(
              color: color,
              border: keyline == null ? null : Border.all(color: keyline!),
            ),
          ),
      ],
    ),
  );
}
