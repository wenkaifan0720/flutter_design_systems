/// Settings: night or day, language, palette, decorative effects, reading
/// goal and reminders. From the wide desk breakpoint (1200), the sections stand
/// in two rows of two readable columns aligned to the page title: Appearance
/// beside Effects, then Reading beside Shelf data, so their indices read in order.
library;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'shelf.dart';

/// Settings.
class SettingsPage extends StatelessWidget {
  /// Settings.
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = ShelfPrefs.of(context);
    final l10n = ShelfLocalizations.of(context);
    final theme = context.cyberdeckTheme;
    final t = theme.textTheme;
    final brightness = theme.colors.brightness;
    final wide = MediaQuery.sizeOf(context).width >= CyberdeckMetrics.wideWidth;
    final activePalette = shelfPalettes.firstWhere(
      (p) => p.id == prefs.palette,
      orElse: () => shelfPalettes.first,
    );

    final appearance = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(1)),
        title: Text(l10n.sectionAppearance),
      ),
      CyberdeckFieldLabel(Text(l10n.labelTheme)),
      CyberdeckSegmentedButton<Brightness?>(
        segments: [
          CyberdeckSegment(value: null, label: Text(l10n.themeSystem)),
          CyberdeckSegment(value: Brightness.light, label: Text(l10n.themeDay)),
          CyberdeckSegment(
            value: Brightness.dark,
            label: Text(l10n.themeNight),
          ),
        ],
        value: prefs.brightness,
        semanticLabel: l10n.labelTheme,
        onChanged: (v) => prefs.update((p) => p.brightness = v),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(Text(l10n.labelLanguage)),
      CyberdeckSegmentedButton<String>(
        segments: const [
          CyberdeckSegment(value: 'en', label: Text('English')),
          CyberdeckSegment(value: 'ar', label: Text('العربية')),
        ],
        value: prefs.locale.languageCode == 'ar' ? 'ar' : 'en',
        semanticLabel: l10n.labelLanguage,
        onChanged: (code) => prefs.setLocale(Locale(code)),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(Text(l10n.labelPalette)),
      CyberdeckDataFrame(
        trailingWidth: 48,
        header: CyberdeckListHeader(
          indexLabel: Text(l10n.colId),
          titleLabel: Text(l10n.labelPalette),
          trailingLabel: Text(l10n.colActive),
        ),
        children: [
          for (var i = 0; i < shelfPalettes.length; i++)
            Builder(
              builder: (context) {
                final p = shelfPalettes[i];
                final selected = p.id == prefs.palette;
                return CyberdeckListTile(
                  index: Text(l10n.code(i + 1)),
                  leading: _Swatches(
                    p.swatchesFor(brightness),
                    keyline: selected ? theme.colors.onFill : null,
                  ),
                  title: Text(l10n.paletteName(p.id, p.label)),
                  selected: selected,
                  trailing: selected ? const Icon(LucideIcons.check) : null,
                  showRule: i < shelfPalettes.length - 1,
                  onTap: () => prefs.update((s) => s.palette = p.id),
                );
              },
            ),
        ],
      ),
    ];

    final effects = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(2)),
        title: Text(l10n.sectionEffects),
      ),
      CyberdeckFieldLabel(Text(l10n.labelPreset)),
      CyberdeckSegmentedButton<CyberdeckEffects?>(
        segments: [
          CyberdeckSegment(
            value: CyberdeckEffects.full,
            label: Text(l10n.presetFull),
          ),
          CyberdeckSegment(
            value: CyberdeckEffects.quiet,
            label: Text(l10n.presetQuiet),
          ),
          CyberdeckSegment(
            value: CyberdeckEffects.plain,
            label: Text(l10n.presetPlain),
          ),
        ],
        value: prefs.effects == CyberdeckEffects.full
            ? CyberdeckEffects.full
            : prefs.effects == CyberdeckEffects.quiet
            ? CyberdeckEffects.quiet
            : prefs.effects == CyberdeckEffects.plain
            ? CyberdeckEffects.plain
            : null,
        semanticLabel: l10n.labelEffectsPreset,
        onChanged: (v) {
          if (v != null) prefs.update((p) => p.effects = v);
        },
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(Text(l10n.labelBackgroundGrid)),
      CyberdeckSegmentedButton<CyberdeckGrid>(
        segments: [
          CyberdeckSegment(value: CyberdeckGrid.on, label: Text(l10n.gridOn)),
          CyberdeckSegment(
            value: CyberdeckGrid.faint,
            label: Text(l10n.gridFaint),
          ),
          CyberdeckSegment(value: CyberdeckGrid.off, label: Text(l10n.gridOff)),
        ],
        value: prefs.effects.grid,
        semanticLabel: l10n.labelBackgroundGrid,
        onChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(grid: v)),
      ),
      const SizedBox(height: CyberdeckSpacing.small),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxFrameBrackets),
        subtitle: Text(l10n.fxFrameBracketsSub),
        value: prefs.effects.frameBrackets,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(frameBrackets: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxBusConnectors),
        subtitle: Text(l10n.fxBusConnectorsSub),
        value: prefs.effects.connectors,
        onChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(connectors: v)),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxHazardStripes),
        subtitle: Text(l10n.fxHazardStripesSub),
        value: prefs.effects.hazardStripes,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(hazardStripes: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxRulerTicks),
        subtitle: Text(l10n.fxRulerTicksSub),
        value: prefs.effects.rulerTicks,
        onChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(rulerTicks: v)),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxSectionIndices),
        subtitle: Text(l10n.fxSectionIndicesSub),
        value: prefs.effects.sectionIndices,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(sectionIndices: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.fxReadoutCasing),
        subtitle: Text(l10n.fxReadoutCasingSub),
        value: prefs.effects.readoutCasing,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(readoutCasing: v),
        ),
      ),
    ];

    final reading = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(3)),
        title: Text(l10n.sectionReading),
      ),
      Row(
        children: [
          Expanded(child: Text(l10n.labelYearlyGoal, style: t.bodyStrong)),
          Text(l10n.yearlyGoalBooks(prefs.goal.round()), style: t.mono),
        ],
      ),
      CyberdeckSlider(
        value: prefs.goal,
        min: 0,
        max: 60,
        divisions: 60,
        semanticLabel: l10n.labelYearlyGoal,
        valueText: (v) => l10n.yearlyGoalValueText(v.round()),
        onChanged: (v) => prefs.update((p) => p.goal = v),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.labelReminders),
        subtitle: Text(l10n.labelRemindersSub),
        value: prefs.reminders,
        onChanged: (v) => prefs.update((p) => p.reminders = v),
      ),
      CyberdeckSwitchListTile(
        title: Text(l10n.labelShowFinished),
        value: prefs.showFinished,
        onChanged: (v) => prefs.update((p) => p.showFinished = v),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(Text(l10n.labelDefaultShelf)),
      CyberdeckRadioGroup<String>(
        options: const ['fiction', 'essays', 'poetry'],
        groupValue: prefs.defaultShelf,
        labelOf: l10n.shelfName,
        direction: Axis.horizontal,
        semanticLabel: l10n.labelDefaultShelf,
        onChanged: (v) => prefs.update((p) => p.defaultShelf = v),
      ),
    ];

    final shelfData = <Widget>[
      CyberdeckSectionHeader(
        index: Text(l10n.code(4)),
        title: Text(l10n.sectionShelfData),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CyberdeckButton(
          isDestructiveAction: true,
          icon: const Icon(LucideIcons.trash2),
          onPressed: () {},
          child: Text(l10n.clearShelf),
        ),
      ),
    ];

    return ShelfPage(
      title: l10n.settingsTitle,
      maxWidth: wide ? 1160 : 760,
      readouts: [
        CyberdeckReadout(
          label: Text(l10n.readoutMode),
          value: Text(l10n.modeValue(brightness)),
        ),
        CyberdeckReadout(
          label: Text(l10n.readoutPalette),
          value: Text(
            l10n.isArabic
                ? l10n.paletteName(activePalette.id, activePalette.label)
                : prefs.palette.toUpperCase(),
          ),
        ),
        CyberdeckReadout(
          label: Text(l10n.readoutGoal),
          value: Text(l10n.digits(prefs.goal.round())),
        ),
      ],
      children: [
        if (wide) ...[
          _Pair(start: appearance, end: effects),
          _Pair(start: reading, end: shelfData),
        ] else ...[
          ...appearance,
          ...effects,
          ...reading,
          ...shelfData,
        ],
      ],
    );
  }
}

// Two sections side by side, each in a column of its own, tops aligned.
class _Pair extends StatelessWidget {
  const _Pair({required this.start, required this.end});

  final List<Widget> start;
  final List<Widget> end;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: start,
        ),
      ),
      const SizedBox(width: CyberdeckSpacing.large),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: end,
        ),
      ),
    ],
  );
}

// A palette's three inks side by side; inside a selected block each swatch
// carries a keyline in the block's ink so the matching fill swatch stays clear.
class _Swatches extends StatelessWidget {
  const _Swatches(this.colors, {this.keyline});

  final List<Color> colors;
  final Color? keyline;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final color in colors)
        Container(
          width: 12,
          height: 24,
          margin: const EdgeInsetsDirectional.only(end: 2),
          decoration: BoxDecoration(
            color: color,
            border: keyline == null
                ? null
                : Border.all(color: keyline!, width: 1.5),
          ),
        ),
    ],
  );
}
