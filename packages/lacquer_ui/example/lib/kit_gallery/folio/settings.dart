/// Folio's Settings: the effects (LacquerOrnament's presets and layers,
/// live), the appearance (day, night or the system's, the lacquer, the
/// words' size), reading, and the library itself.
library;

import 'dart:math' as math;

import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'folio.dart';

/// Settings.
class FolioSettings extends StatelessWidget {
  /// Settings.
  const FolioSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = FolioPrefs.of(context);
    final theme = context.lacquerTheme;
    final w = FolioWords.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    // From a desktop's width the settings stand in two columns.
    final panes = MediaQuery.sizeOf(context).width >= 1200;
    final readout = w.percent((prefs.textSize * 100).round());
    // A readout reads a value: tabular figures in Jost 500. In 400, where
    // the rasterizer doesn't darken stems (FreeType: Linux, Android, the
    // web), "50%" keeps a few pixels of whole ink, fainter than its 14:1
    // inks, and reads 4.5:1 or not by where it lands across a pixel.
    final figures = theme.textTheme.body.copyWith(
      fontWeight: FontWeight.w500,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // A readout's room, reserved for its widest figure at the text size in
    // effect before its slider takes the rest: it never wraps.
    Widget readoutOf(String words, String widest) => SizedBox(
      width: [
        48.0,
        folioWordsWidth(context, words, style: figures),
        folioWordsWidth(context, widest, style: figures),
      ].reduce(math.max),
      child: Text(
        words,
        textAlign: TextAlign.end,
        maxLines: 1,
        softWrap: false,
        style: figures,
      ),
    );
    // The effects: LacquerOrnament live, a preset or one layer at a time.
    final ornament = prefs.ornament;
    final preset =
        LacquerOrnament.presets.entries
            .where((e) => e.value == ornament)
            .map((e) => e.key)
            .firstOrNull ??
        'custom';
    void tune(LacquerOrnament Function(LacquerOrnament o) change) =>
        prefs.update((p) => p.ornament = change(p.ornament));
    final polish = w.percent((ornament.polish * 100).round());
    final effects = <Widget>[
      LacquerSectionHeader(Text(w.effects)),
      LacquerField(
        labelText: w.preset,
        helperText: preset == 'custom' ? w.presetCustom : w.presetHelp,
        mergeSemantics: false,
        child: LacquerSegmentedButton<String>(
          semanticLabel: w.preset,
          expand: narrow,
          segments: [
            LacquerSegment(value: 'full', label: Text(w.full)),
            LacquerSegment(value: 'quiet', label: Text(w.quiet)),
            LacquerSegment(value: 'plain', label: Text(w.plainPreset)),
          ],
          value: preset,
          onChanged: (v) =>
              prefs.update((p) => p.ornament = LacquerOrnament.presets[v]!),
        ),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerSelect<LacquerFrame>(
        labelText: w.frame,
        helperText: w.frameHelp,
        value: ornament.frame,
        items: [
          for (final f in LacquerFrame.all)
            LacquerSelectItem(
              value: f,
              label: Text(switch (f.name) {
                'ribbed' => w.ribbed,
                'chevron' => w.chevron,
                'pearl' => w.pearl,
                'meander' => w.meander,
                'rope' => w.rope,
                'stepped' => w.stepped,
                'scallop' => w.scallop,
                'beading' => w.beading,
                'dentil' => w.dentil,
                'sunburst' => w.sunburst,
                'diamondChain' => w.diamondChain,
                'cloudScroll' => w.cloudScroll,
                _ => w.plainFrame,
              }),
            ),
        ],
        onChanged: (v) => tune((o) => o.copyWith(frame: v)),
      ),
      if (ornament.frame == LacquerFrame.diamondChain ||
          ornament.frame == LacquerFrame.cloudScroll) ...[
        const SizedBox(height: LacquerSpacing.large),
        LacquerField(
          labelText: w.pitch,
          mergeSemantics: false,
          child: LacquerSegmentedButton<LacquerPitch>(
            semanticLabel: w.pitch,
            expand: narrow,
            segments: [
              LacquerSegment(
                value: LacquerPitch.open,
                label: Text(w.openPitch),
              ),
              LacquerSegment(
                value: LacquerPitch.dense,
                label: Text(w.densePitch),
              ),
            ],
            value: ornament.pitch,
            onChanged: (v) => tune((o) => o.copyWith(pitch: v)),
          ),
        ),
      ],
      const SizedBox(height: LacquerSpacing.large),
      LacquerSelect<LacquerMount>(
        labelText: w.mount,
        helperText: w.mountHelp,
        value: ornament.mount,
        items: [
          for (final m in LacquerMount.all)
            LacquerSelectItem(
              value: m,
              label: Text(switch (m) {
                LacquerMount.palmette => w.palmette,
                LacquerMount.mitredCap => w.mitredCap,
                _ => w.none,
              }),
            ),
        ],
        onChanged: (v) => tune((o) => o.copyWith(mount: v)),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerField(
        labelText: w.structure,
        mergeSemantics: false,
        child: LacquerSegmentedButton<LacquerStructure>(
          semanticLabel: w.structure,
          expand: narrow,
          segments: [
            LacquerSegment(
              value: LacquerStructure.standard,
              label: Text(w.unbroken),
            ),
            LacquerSegment(
              value: LacquerStructure.splitRail,
              label: Text(w.splitRail),
            ),
          ],
          value: ornament.structure,
          onChanged: (v) => tune((o) => o.copyWith(structure: v)),
        ),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerField(
        labelText: w.trim,
        helperText: w.trimHelp,
        mergeSemantics: false,
        child: LacquerSegmentedButton<LacquerTrim>(
          semanticLabel: w.trim,
          expand: narrow,
          segments: [
            LacquerSegment(
              value: LacquerTrim.restrained,
              label: Text(w.restrained),
            ),
            LacquerSegment(value: LacquerTrim.rich, label: Text(w.rich)),
            LacquerSegment(value: LacquerTrim.none, label: Text(w.none)),
          ],
          value: ornament.trim,
          onChanged: (v) => tune((o) => o.copyWith(trim: v)),
        ),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerField(
        labelText: w.pressPolish,
        helperText: w.pressPolishHelp,
        mergeSemantics: false,
        child: Row(
          children: [
            Expanded(
              child: LacquerSlider(
                value: ornament.polish,
                divisions: 4,
                semanticLabel: w.pressPolish,
                valueText: (v) => w.percent((v * 100).round()),
                onChanged: (v) => tune((o) => o.copyWith(polish: v)),
              ),
            ),
            const SizedBox(width: LacquerSpacing.medium),
            readoutOf(polish, w.percent(100)),
          ],
        ),
      ),
      const SizedBox(height: LacquerSpacing.regular),
      LacquerListGroup(
        children: [
          LacquerSwitchListTile(
            title: Text(w.sectionRules),
            subtitle: Text(w.sectionRulesHelp),
            value: ornament.rule != LacquerRule.none,
            onChanged: (v) => tune(
              (o) => o.copyWith(
                rule: v ? LacquerRule.speedLines : LacquerRule.none,
              ),
            ),
          ),
          LacquerSwitchListTile(
            title: Text(w.grain),
            subtitle: Text(w.grainHelp),
            value: ornament.grain != LacquerGrain.none,
            onChanged: (v) => tune(
              (o) => o.copyWith(
                grain: v ? LacquerGrain.ebonyGaluchat : LacquerGrain.none,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.small),
    ];
    final appearance = <Widget>[
      LacquerSectionHeader(Text(w.appearance)),
      LacquerField(
        labelText: w.light,
        mergeSemantics: false,
        child: LacquerSegmentedButton<FolioAppearance>(
          semanticLabel: w.light,
          expand: narrow,
          segments: [
            LacquerSegment(
              value: FolioAppearance.light,
              label: Text(w.day),
              icon: const Icon(LucideIcons.sun),
            ),
            LacquerSegment(
              value: FolioAppearance.dark,
              label: Text(w.night),
              icon: const Icon(LucideIcons.moon),
            ),
            LacquerSegment(
              value: FolioAppearance.system,
              label: Text(w.system),
              icon: const Icon(LucideIcons.monitor),
            ),
          ],
          value: prefs.appearance,
          onChanged: (v) => prefs.update((p) => p.appearance = v),
        ),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerSelect<String>(
        labelText: w.lacquer,
        helperText: w.lacquerHelp,
        value: prefs.palette,
        items: [
          for (final p in kitPalettes)
            LacquerSelectItem(
              value: p.id,
              label: Text(w.lacquerName(p.id, p.label)),
            ),
        ],
        onChanged: (v) => prefs.update((p) => p.palette = v),
      ),
      const SizedBox(height: LacquerSpacing.large),
      LacquerField(
        labelText: w.textSize,
        mergeSemantics: false,
        child: Row(
          children: [
            Expanded(
              child: LacquerSlider(
                value: prefs.textSize,
                min: 0.85,
                max: 1.3,
                divisions: 9,
                semanticLabel: w.textSize,
                valueText: (v) => w.percent((v * 100).round()),
                onChanged: (v) => prefs.update((p) => p.textSize = v),
              ),
            ),
            const SizedBox(width: LacquerSpacing.medium),
            readoutOf(readout, w.percent(130)),
          ],
        ),
      ),
    ];
    final reading = <Widget>[
      LacquerSectionHeader(Text(w.reading)),
      LacquerListGroup(
        children: [
          LacquerSwitchListTile(
            title: Text(w.eveningReminder),
            subtitle: Text(w.eveningReminderHelp),
            value: prefs.reminder,
            onChanged: (v) => prefs.update((p) => p.reminder = v),
          ),
          LacquerSwitchListTile(
            title: Text(w.progressOnShelves),
            subtitle: Text(w.progressOnShelvesHelp),
            value: prefs.progressOnRows,
            onChanged: (v) => prefs.update((p) => p.progressOnRows = v),
          ),
          LacquerCheckboxListTile(
            title: Text(w.audiobooks),
            value: prefs.audiobooks,
            onChanged: (v) => prefs.update((p) => p.audiobooks = v),
          ),
        ],
      ),
    ];
    final week = <Widget>[
      LacquerField(
        labelText: w.weekStarts,
        mergeSemantics: false,
        child: LacquerRadioGroup<String>(
          semanticLabel: w.weekStarts,
          options: const ['Monday', 'Saturday', 'Sunday'],
          groupValue: prefs.weekStart,
          labelOf: w.weekday,
          onChanged: (d) => prefs.update((p) => p.weekStart = d),
        ),
      ),
    ];
    final library = <Widget>[
      LacquerSectionHeader(Text(w.library)),
      LacquerListGroup(
        children: [
          LacquerListTile(
            title: Text(w.exportLibrary),
            value: Text('CSV'),
            onTap: () => showLacquerToast(
              context,
              w.exportReady('folio-library.csv'),
              title: w.exported,
            ),
          ),
          LacquerListTile(title: Text(w.version), value: Text('0.1.0')),
        ],
      ),
    ];
    final account = <Widget>[
      LacquerSectionHeader(Text(w.account)),
      LacquerListGroup(
        children: [
          LacquerListTile(
            leading: _ReaderMark(w.readerInitials),
            title: Text(w.reader),
            subtitle: Text('iris@folio.example'),
          ),
        ],
      ),
      const SizedBox(height: LacquerSpacing.regular),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: LacquerButton.text(
          isDestructiveAction: true,
          icon: const Icon(LucideIcons.logOut),
          onPressed: () {},
          child: Text(w.signOut),
        ),
      ),
    ];
    // Each column is its own traversal group, in its widgets' order: Tab
    // finishes the first column top to bottom before the second.
    Widget column(List<Widget> children) => FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
    return FolioPage(
      title: w.settings,
      maxWidth: panes
          ? LacquerScreen.pageWidth
          : LacquerTheme.of(context).metrics.readingWidth,
      children: [
        if (panes)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: column([
                  ...effects,
                  ...appearance,
                  const SizedBox(height: LacquerSpacing.small),
                  ...reading,
                ]),
              ),
              const SizedBox(width: LacquerSpacing.extraLarge),
              Expanded(
                child: column([
                  ...account,
                  const SizedBox(height: LacquerSpacing.large),
                  LacquerSectionHeader(Text(w.week)),
                  ...week,
                  const SizedBox(height: LacquerSpacing.small),
                  ...library,
                ]),
              ),
            ],
          )
        else ...[
          ...effects,
          ...appearance,
          const SizedBox(height: LacquerSpacing.small),
          ...reading,
          const SizedBox(height: LacquerSpacing.large),
          ...week,
          const SizedBox(height: LacquerSpacing.small),
          ...library,
          const SizedBox(height: LacquerSpacing.large),
          ...account,
        ],
      ],
    );
  }
}

// The reader's initials in a brass ring, where a book row has its cover.
class _ReaderMark extends StatelessWidget {
  const _ReaderMark(this.initials);

  final String initials;

  @override
  Widget build(BuildContext context) {
    final theme = context.lacquerTheme;
    final c = theme.colors;
    return ExcludeSemantics(
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.sunk,
          shape: BoxShape.circle,
          border: Border.all(color: c.metal, width: theme.stroke),
        ),
        alignment: Alignment.center,
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: theme.textTheme.label.copyWith(color: c.accent),
        ),
      ),
    );
  }
}
