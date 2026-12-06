/// Shelf's Settings: how the notebook looks, and how it keeps you reading.
library;

import 'dart:math' as math;

import 'package:ui_core/ui_core.dart' show RawNamedPalette;
import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';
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
    final theme = CarbonTheme.of(context);
    final l10n = ShelfLocalizations.of(context);
    const gap = SizedBox(height: CarbonSpacing.spacing06);
    final look = CarbonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CarbonField(
            labelText: l10n.theme,
            child: CarbonSegmentedButton<ShelfAppearance>(
              semanticLabel: l10n.theme,
              segments: [
                CarbonSegment(
                  value: ShelfAppearance.light,
                  label: l10n.day,
                  icon: CarbonIcon(CarbonIcons.light),
                ),
                CarbonSegment(
                  value: ShelfAppearance.dark,
                  label: l10n.night,
                  icon: CarbonIcon(CarbonIcons.asleep),
                ),
                CarbonSegment(
                  value: ShelfAppearance.system,
                  label: l10n.system,
                ),
              ],
              selected: {prefs.appearance},
              onSelectionChanged: (s) =>
                  prefs.update((p) => p.appearance = s.first),
            ),
          ),
          // The inks on offer, one choice to a screen reader, each by its
          // name with its swatches after it.
          if (kitPalettes.length > 1) ...[
            gap,
            CarbonField(
              labelText: l10n.ink,
              child: CarbonRadioGroup<RawNamedPalette>(
                semanticLabel: l10n.ink,
                options: kitPalettes,
                groupValue: kitPalettes.firstWhere(
                  (p) => p.id == prefs.palette,
                  orElse: () => kitPalettes.first,
                ),
                labelOf: (p) => l10n.palette(p.id, p.label),
                secondaryOf: (p) => CarbonPaletteSwatch(palette: p),
                onChanged: (p) => prefs.update((s) => s.palette = p.id),
              ),
            ),
          ],
          gap,
          CarbonField(
            labelText: l10n.density,
            child: CarbonSegmentedButton<int>(
              semanticLabel: l10n.density,
              segments: [
                CarbonSegment(value: 0, label: l10n.standard),
                CarbonSegment(value: -1, label: l10n.comfortable),
                CarbonSegment(value: -2, label: l10n.compact),
              ],
              selected: {(prefs.density?.vertical ?? 0).round()},
              onSelectionChanged: (s) => prefs.update(
                (p) => p.density = switch (s.first) {
                  -1 => CarbonDensity.comfortable,
                  -2 => CarbonDensity.compact,
                  _ => CarbonDensity.standard,
                },
              ),
            ),
          ),
          gap,
          // Each language under its own name; Arabic reads right to left.
          CarbonField(
            labelText: l10n.language,
            child: CarbonSegmentedButton<String>(
              semanticLabel: l10n.language,
              segments: const [
                CarbonSegment(value: 'en', label: 'English'),
                CarbonSegment(value: 'ar', label: 'العربية'),
              ],
              selected: {prefs.locale.languageCode},
              onSelectionChanged: (s) => prefs.setLocale(Locale(s.first)),
            ),
          ),
          gap,
          CarbonField(
            labelText: l10n.direction,
            child: CarbonSegmentedButton<TextDirection>(
              semanticLabel: l10n.direction,
              segments: [
                CarbonSegment(
                  value: TextDirection.ltr,
                  label: l10n.leftToRight,
                ),
                CarbonSegment(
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
    final motion = CarbonListGroup(
      header: Text(l10n.motion),
      children: [
        CarbonSwitchListTile(
          leading: const CarbonIcon(CarbonIcons.pause),
          title: Text(l10n.reduceMotion),
          subtitle: Text(l10n.reduceMotionNote),
          value: prefs.stillMotion,
          onChanged: (v) => prefs.update((p) => p.stillMotion = v),
        ),
      ],
    );
    final reading = CarbonListGroup(
      header: Text(l10n.reading),
      children: [
        CarbonSwitchListTile(
          leading: const CarbonIcon(CarbonIcons.notification),
          title: Text(l10n.eveningReminder),
          subtitle: Text(l10n.eveningReminderNote),
          value: prefs.reminder,
          onChanged: (v) => prefs.update((p) => p.reminder = v),
        ),
        CarbonSwitchListTile(
          leading: const CarbonIcon(CarbonIcons.chartColumn),
          title: Text(l10n.showProgress),
          value: prefs.showProgress,
          onChanged: (v) => prefs.update((p) => p.showProgress = v),
        ),
        CarbonListTile(
          leading: const CarbonIcon(CarbonIcons.arrowsVertical),
          title: Text(l10n.sortBooksBy),
          value: l10n.sortName(prefs.sort),
          onTap: () => frame.askSort(context),
        ),
      ],
    );
    final goal = CarbonCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyGoal,
                  style: theme.textTheme.bodyCompact01,
                ),
              ),
              Text(
                l10n.minutes(prefs.goal.round()),
                style: theme.textTheme.bodyCompact01.tabular,
              ),
            ],
          ),
          CarbonSlider(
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
    final about = CarbonListGroup(
      header: Text(l10n.about),
      children: [
        CarbonListTile(
          leading: const CarbonIcon(CarbonIcons.information),
          title: Text(l10n.version),
          value: '0.1.0',
        ),
        CarbonListTile(
          leading: const CarbonIcon(CarbonIcons.trashCan),
          title: Text(l10n.clearHistory),
          onTap: () => showCarbonToast(context, l10n.historyCleared),
        ),
      ],
    );
    final appearance = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [CarbonSectionHeader(Text(l10n.appearance)), look],
    );
    final tuning = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [motion],
    );
    final below = [
      reading,
      shelfGroupGap,
      CarbonSectionHeader(Text(l10n.goal)),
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
const double _sideGap = CarbonSpacing.spacing07;
