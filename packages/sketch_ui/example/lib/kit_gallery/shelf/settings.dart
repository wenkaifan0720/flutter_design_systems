/// Shelf's Settings: how the notebook looks, and how it keeps you reading.
library;

import 'dart:math' as math;

import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'messages.dart';
import 'shelf.dart';

/// Settings.
class ShelfSettings extends StatelessWidget {
  /// Settings.
  const ShelfSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = ShelfPrefs.of(context);
    final frame = ShelfFrame.of(context);
    final theme = SketchTheme.of(context);
    final l10n = ShelfLocalizations.of(context);
    const gap = SizedBox(height: SketchSpacing.large);
    final look = SketchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SketchField(
            labelText: l10n.theme,
            child: SketchSegmentedButton<ShelfAppearance>(
              semanticLabel: l10n.theme,
              segments: [
                SketchSegment(
                  value: ShelfAppearance.light,
                  label: l10n.day,
                  icon: LucideIcons.sun,
                ),
                SketchSegment(
                  value: ShelfAppearance.dark,
                  label: l10n.night,
                  icon: LucideIcons.moon,
                ),
                SketchSegment(
                  value: ShelfAppearance.system,
                  label: l10n.system,
                ),
              ],
              selected: {prefs.appearance},
              onSelectionChanged: (s) =>
                  prefs.update((p) => p.appearance = s.first),
            ),
          ),
          gap,
          // The six inks, one choice of six to a screen reader, each by its
          // name with its swatches after it.
          SketchField(
            labelText: l10n.ink,
            child: SketchRadioGroup<RawNamedPalette>(
              semanticLabel: l10n.ink,
              options: SketchThemeData.palettes,
              groupValue: SketchThemeData.palettes.firstWhere(
                (p) => p.id == prefs.palette,
                orElse: () => SketchThemeData.palettes.first,
              ),
              labelOf: (p) => l10n.palette(p.id, p.label),
              secondaryOf: (p) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final color
                      in (theme.colors.brightness == Brightness.dark
                              ? p.darkSwatches
                              : p.swatches)
                          .take(3))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: SketchSpacing.tight,
                      ),
                      child: _Swatch(color: color, edge: theme.colors.pencil),
                    ),
                ],
              ),
              onChanged: (p) => prefs.update((s) => s.palette = p.id),
            ),
          ),
          gap,
          SketchField(
            labelText: l10n.density,
            child: SketchSegmentedButton<int>(
              semanticLabel: l10n.density,
              segments: [
                SketchSegment(value: 0, label: l10n.standard),
                SketchSegment(value: -1, label: l10n.comfortable),
                SketchSegment(value: -2, label: l10n.compact),
              ],
              selected: {(prefs.density?.vertical ?? 0).round()},
              onSelectionChanged: (s) => prefs.update(
                (p) => p.density = switch (s.first) {
                  -1 => SketchDensity.comfortable,
                  -2 => SketchDensity.compact,
                  _ => SketchDensity.standard,
                },
              ),
            ),
          ),
          gap,
          // Each language under its own name; Arabic reads right to left.
          SketchField(
            labelText: l10n.language,
            child: SketchSegmentedButton<String>(
              semanticLabel: l10n.language,
              segments: const [
                SketchSegment(value: 'en', label: 'English'),
                SketchSegment(value: 'ar', label: 'العربية'),
              ],
              selected: {prefs.locale.languageCode},
              onSelectionChanged: (s) => prefs.setLocale(Locale(s.first)),
            ),
          ),
          gap,
          SketchField(
            labelText: l10n.direction,
            child: SketchSegmentedButton<TextDirection>(
              semanticLabel: l10n.direction,
              segments: [
                SketchSegment(
                  value: TextDirection.ltr,
                  label: l10n.leftToRight,
                ),
                SketchSegment(
                  value: TextDirection.rtl,
                  label: l10n.rightToLeft,
                ),
              ],
              selected: {prefs.direction},
              onSelectionChanged: (s) =>
                  prefs.update((p) => p.direction = s.first),
            ),
          ),
        ],
      ),
    );
    // The look's effects: a preset, then each layer alone (SketchEffects).
    final fx = prefs.effects;
    void tune(SketchEffects next) => prefs.update((p) => p.effects = next);
    String share(double v) => l10n.percent((v * 100).round());
    final effects = SketchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SketchField(
            labelText: l10n.preset,
            child: SketchSegmentedButton<String>(
              semanticLabel: l10n.effectsPreset,
              segments: [
                for (final name in const ['full', 'quiet', 'plain'])
                  SketchSegment(value: name, label: l10n.presetName(name)),
              ],
              selected: {?fx.presetName},
              emptySelectionAllowed: true,
              onSelectionChanged: (s) {
                if (s.isNotEmpty) tune(SketchEffects.presets[s.first]!);
              },
            ),
          ),
          gap,
          Row(
            children: [
              Expanded(child: Text(l10n.wobble, style: theme.textTheme.label)),
              Text(share(fx.line), style: theme.textTheme.figure),
            ],
          ),
          SketchSlider(
            semanticLabel: l10n.wobble,
            value: fx.line,
            min: SketchEffects.leastWobble,
            max: 1,
            valueText: share,
            onChanged: (v) => tune(fx.copyWith(wobble: v)),
          ),
          gap,
          Row(
            children: [
              Expanded(
                child: Text(l10n.pastTheCorners, style: theme.textTheme.label),
              ),
              Text(share(fx.past), style: theme.textTheme.figure),
            ],
          ),
          SketchSlider(
            semanticLabel: l10n.pastTheCorners,
            value: fx.past,
            valueText: share,
            onChanged: (v) => tune(fx.copyWith(overshoot: v)),
          ),
          gap,
          SketchField(
            labelText: l10n.secondPass,
            child: SketchSegmentedButton<SketchSecondPass>(
              semanticLabel: l10n.secondPass,
              segments: [
                SketchSegment(value: SketchSecondPass.apart, label: l10n.apart),
                SketchSegment(value: SketchSecondPass.close, label: l10n.close),
                SketchSegment(value: SketchSecondPass.off, label: l10n.off),
              ],
              selected: {fx.secondPass},
              onSelectionChanged: (s) => tune(fx.copyWith(secondPass: s.first)),
            ),
          ),
          gap,
          SketchField(
            labelText: l10n.hatching,
            child: SketchSegmentedButton<SketchHatch>(
              semanticLabel: l10n.hatching,
              segments: [
                SketchSegment(value: SketchHatch.dense, label: l10n.dense),
                SketchSegment(value: SketchHatch.sparse, label: l10n.sparse),
                SketchSegment(value: SketchHatch.flat, label: l10n.flat),
              ],
              selected: {fx.hatch},
              onSelectionChanged: (s) => tune(fx.copyWith(hatch: s.first)),
            ),
          ),
        ],
      ),
    );
    final motion = SketchListGroup(
      header: l10n.motion,
      children: [
        SketchSwitchListTile(
          leading: const Icon(LucideIcons.penLine),
          title: Text(l10n.focusDrawsOn),
          value: fx.drawOn,
          onChanged: (v) => tune(fx.copyWith(drawOn: v)),
        ),
        SketchSwitchListTile(
          leading: const Icon(LucideIcons.moveUp),
          title: Text(l10n.pagesTravel),
          value: fx.pageTravel,
          onChanged: (v) => tune(fx.copyWith(pageTravel: v)),
        ),
        SketchSwitchListTile(
          leading: const Icon(LucideIcons.rotateCcw),
          title: Text(l10n.dialogsTiltIn),
          value: fx.tilt,
          onChanged: (v) => tune(fx.copyWith(tilt: v)),
        ),
      ],
    );
    final reading = SketchListGroup(
      header: l10n.reading,
      children: [
        SketchSwitchListTile(
          leading: const Icon(LucideIcons.bell),
          title: Text(l10n.eveningReminder),
          subtitle: Text(l10n.eveningReminderNote),
          value: prefs.reminder,
          onChanged: (v) => prefs.update((p) => p.reminder = v),
        ),
        SketchSwitchListTile(
          leading: const Icon(LucideIcons.chartNoAxesColumn),
          title: Text(l10n.showProgress),
          value: prefs.showProgress,
          onChanged: (v) => prefs.update((p) => p.showProgress = v),
        ),
        SketchListTile(
          leading: const Icon(LucideIcons.arrowUpDown),
          title: Text(l10n.sortBooksBy),
          value: l10n.sortName(prefs.sort),
          onTap: () => frame.askSort(context),
        ),
      ],
    );
    final goal = SketchCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l10n.dailyGoal, style: theme.textTheme.label),
              ),
              Text(
                l10n.minutes(prefs.goal.round()),
                style: theme.textTheme.figure,
              ),
            ],
          ),
          SketchSlider(
            semanticLabel: l10n.dailyGoal,
            value: prefs.goal,
            min: 5,
            max: 90,
            divisions: 17,
            valueText: (v) => l10n.minutes(v.round()),
            onChanged: (v) => prefs.update((p) => p.goal = v),
          ),
        ],
      ),
    );
    final about = SketchListGroup(
      header: l10n.about,
      children: [
        SketchListTile(
          leading: const Icon(LucideIcons.info),
          title: Text(l10n.version),
          value: '0.1.0',
        ),
        SketchListTile(
          leading: const Icon(LucideIcons.trash2),
          title: Text(l10n.clearHistory),
          onTap: () => showSketchToast(context, l10n.historyCleared),
        ),
      ],
    );
    final appearance = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [SketchSectionHeader(l10n.appearance), look],
    );
    final tuning = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SketchSectionHeader(l10n.effects),
        effects,
        const SizedBox(height: SketchSpacing.large),
        motion,
      ],
    );
    final below = [
      reading,
      shelfGroupGap,
      SketchSectionHeader(l10n.goal),
      goal,
      shelfGroupGap,
      about,
    ];
    return ShelfPage(
      title: l10n.settings,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final room = constraints.maxWidth;
            // One column at its readable width on the page title's edge.
            Widget column(List<Widget> children) => Align(
              alignment: AlignmentDirectional.topStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _columnWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            );
            if (room < 2 * _sideLeast + _sideGap) {
              return column([
                appearance,
                shelfGroupGap,
                tuning,
                shelfGroupGap,
                ...below,
              ]);
            }
            // On a desk with room for two: Appearance and Effects side by
            // side, each a group of its own to Tab, and one column below.
            final side = math.min(_sideMost, (room - _sideGap) / 2);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: side,
                      child: FocusTraversalGroup(child: appearance),
                    ),
                    const SizedBox(width: _sideGap),
                    SizedBox(
                      width: side,
                      child: FocusTraversalGroup(child: tuning),
                    ),
                  ],
                ),
                shelfGroupGap,
                column(below),
              ],
            );
          },
        ),
      ],
    );
  }
}

// The widest one column of settings stands.
const double _columnWidth = 720;

// Two columns side by side: each at least this wide, at most that, this far
// apart. From a desk window of 1232 (a 256 side column and 32 margins).
const double _sideLeast = 440;
const double _sideMost = 504;
const double _sideGap = SketchSpacing.huge;

// One of a palette's swatches as a small circle drawn in pencil.
class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.edge});

  final Color color;
  final Color edge;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 16,
    child: SketchFrame(
      seed: color.toARGB32(),
      ink: SketchInk(round: true, fill: color, edge: edge, stroke: 1.2),
    ),
  );
}
