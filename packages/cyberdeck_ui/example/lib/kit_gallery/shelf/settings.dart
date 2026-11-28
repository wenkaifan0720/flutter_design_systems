/// Settings: night or day, language, palette, decorative effects, reading
/// goal and reminders. From the wide desk breakpoint (1200), the sections stand
/// in two rows of two readable columns aligned to the page title: Appearance
/// beside Effects, then Reading beside Shelf data, so their indices read in order.
library;

import 'package:material_ui/material_ui.dart';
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
    final activePalette = CyberdeckThemeData.palettes.firstWhere(
      (p) => p.id == prefs.palette,
      orElse: () => CyberdeckThemeData.palettes.first,
    );

    final appearance = <Widget>[
      CyberdeckSectionHeader(
        index: l10n.code(1),
        title: l10n.sectionAppearance,
      ),
      CyberdeckFieldLabel(l10n.labelTheme),
      CyberdeckSegmentedButton<Brightness?>(
        segments: [
          CyberdeckSegment(value: null, label: l10n.themeSystem),
          CyberdeckSegment(value: Brightness.light, label: l10n.themeDay),
          CyberdeckSegment(value: Brightness.dark, label: l10n.themeNight),
        ],
        selected: prefs.brightness,
        semanticLabel: l10n.labelTheme,
        onSelectionChanged: (v) => prefs.update((p) => p.brightness = v),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(l10n.labelLanguage),
      CyberdeckSegmentedButton<String>(
        segments: const [
          CyberdeckSegment(value: 'en', label: 'English'),
          CyberdeckSegment(value: 'ar', label: 'العربية'),
        ],
        selected: prefs.locale.languageCode == 'ar' ? 'ar' : 'en',
        semanticLabel: l10n.labelLanguage,
        onSelectionChanged: (code) => prefs.setLocale(Locale(code)),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(l10n.labelPalette),
      CyberdeckDataFrame(
        trailingWidth: 48,
        header: CyberdeckListHeader(
          indexLabel: l10n.colId,
          titleLabel: l10n.labelPalette,
          trailingLabel: l10n.colActive,
        ),
        children: [
          for (var i = 0; i < CyberdeckThemeData.palettes.length; i++)
            Builder(
              builder: (context) {
                final p = CyberdeckThemeData.palettes[i];
                final selected = p.id == prefs.palette;
                return CyberdeckListTile(
                  index: l10n.code(i + 1),
                  leading: _Swatches(
                    p.swatchesFor(brightness),
                    keyline: selected ? theme.colors.onFill : null,
                  ),
                  title: Text(l10n.paletteName(p.id, p.label)),
                  selected: selected,
                  trailing: selected ? const Icon(LucideIcons.check) : null,
                  showRule: i < CyberdeckThemeData.palettes.length - 1,
                  onTap: () => prefs.update((s) => s.palette = p.id),
                );
              },
            ),
        ],
      ),
    ];

    final effects = <Widget>[
      CyberdeckSectionHeader(index: l10n.code(2), title: l10n.sectionEffects),
      CyberdeckFieldLabel(l10n.labelPreset),
      CyberdeckSegmentedButton<CyberdeckEffects?>(
        segments: [
          CyberdeckSegment(
            value: CyberdeckEffects.full,
            label: l10n.presetFull,
          ),
          CyberdeckSegment(
            value: CyberdeckEffects.quiet,
            label: l10n.presetQuiet,
          ),
          CyberdeckSegment(
            value: CyberdeckEffects.plain,
            label: l10n.presetPlain,
          ),
        ],
        selected: prefs.effects == CyberdeckEffects.full
            ? CyberdeckEffects.full
            : prefs.effects == CyberdeckEffects.quiet
            ? CyberdeckEffects.quiet
            : prefs.effects == CyberdeckEffects.plain
            ? CyberdeckEffects.plain
            : null,
        semanticLabel: l10n.labelEffectsPreset,
        onSelectionChanged: (v) {
          if (v != null) prefs.update((p) => p.effects = v);
        },
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(l10n.labelBackgroundGrid),
      CyberdeckSegmentedButton<CyberdeckGrid>(
        segments: [
          CyberdeckSegment(value: CyberdeckGrid.on, label: l10n.gridOn),
          CyberdeckSegment(value: CyberdeckGrid.faint, label: l10n.gridFaint),
          CyberdeckSegment(value: CyberdeckGrid.off, label: l10n.gridOff),
        ],
        selected: prefs.effects.grid,
        semanticLabel: l10n.labelBackgroundGrid,
        onSelectionChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(grid: v)),
      ),
      const SizedBox(height: CyberdeckSpacing.small),
      CyberdeckSwitchListTile(
        title: l10n.fxFrameBrackets,
        subtitle: l10n.fxFrameBracketsSub,
        value: prefs.effects.frameBrackets,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(frameBrackets: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: l10n.fxBusConnectors,
        subtitle: l10n.fxBusConnectorsSub,
        value: prefs.effects.connectors,
        onChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(connectors: v)),
      ),
      CyberdeckSwitchListTile(
        title: l10n.fxHazardStripes,
        subtitle: l10n.fxHazardStripesSub,
        value: prefs.effects.hazardStripes,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(hazardStripes: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: l10n.fxRulerTicks,
        subtitle: l10n.fxRulerTicksSub,
        value: prefs.effects.rulerTicks,
        onChanged: (v) =>
            prefs.update((p) => p.effects = p.effects.copyWith(rulerTicks: v)),
      ),
      CyberdeckSwitchListTile(
        title: l10n.fxSectionIndices,
        subtitle: l10n.fxSectionIndicesSub,
        value: prefs.effects.sectionIndices,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(sectionIndices: v),
        ),
      ),
      CyberdeckSwitchListTile(
        title: l10n.fxReadoutCasing,
        subtitle: l10n.fxReadoutCasingSub,
        value: prefs.effects.readoutCasing,
        onChanged: (v) => prefs.update(
          (p) => p.effects = p.effects.copyWith(readoutCasing: v),
        ),
      ),
    ];

    final reading = <Widget>[
      CyberdeckSectionHeader(index: l10n.code(3), title: l10n.sectionReading),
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
        title: l10n.labelReminders,
        subtitle: l10n.labelRemindersSub,
        value: prefs.reminders,
        onChanged: (v) => prefs.update((p) => p.reminders = v),
      ),
      CyberdeckSwitchListTile(
        title: l10n.labelShowFinished,
        value: prefs.showFinished,
        onChanged: (v) => prefs.update((p) => p.showFinished = v),
      ),
      const SizedBox(height: CyberdeckSpacing.regular),
      CyberdeckFieldLabel(l10n.labelDefaultShelf),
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
      CyberdeckSectionHeader(index: l10n.code(4), title: l10n.sectionShelfData),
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
          label: l10n.readoutMode,
          value: l10n.modeValue(brightness),
        ),
        CyberdeckReadout(
          label: l10n.readoutPalette,
          value: l10n.isArabic
              ? l10n.paletteName(activePalette.id, activePalette.label)
              : prefs.palette.toUpperCase(),
        ),
        CyberdeckReadout(
          label: l10n.readoutGoal,
          value: l10n.digits(prefs.goal.round()),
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
