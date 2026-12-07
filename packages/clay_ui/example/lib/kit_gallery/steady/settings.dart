/// Steady's Settings: appearance, reminders, the week, the account. Neutral
/// clay only, no pastel and no picture: the look has to hold up on its
/// material alone.
library;

import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'data.dart';
import 'steady.dart';

/// Settings.
class SteadySettings extends StatelessWidget {
  /// The settings page.
  const SteadySettings({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = SteadyPrefs.of(context);
    final theme = context.clayTheme;
    final c = theme.colors;
    final desk =
        MediaQuery.sizeOf(context).width >= ClayMetrics.sidebarBreakpoint;
    final habits = steadyHabits().where((h) => !h.paused).toList();
    // On a desk the card spans both columns; two figures fill its middle.
    Widget figure(String value, String label) => Padding(
      padding: const EdgeInsetsDirectional.only(end: ClaySpacing.extraLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: theme.textTheme.title.copyWith(color: c.text)),
          Text(label, style: theme.textTheme.secondary),
        ],
      ),
    );
    // The face, the name and the address on a line, the key to edit at its
    // end; where the address would break there (large text on a phone), the
    // face and the key share a line above the name and the address.
    final profile = ClayCard(
      child: KitBeside(
        lead: const SteadyAvatar(size: 52),
        endGap: 0,
        words: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              steadyOwner.name,
              style: theme.textTheme.title.copyWith(color: c.text),
            ),
            Text(steadyOwner.email, style: theme.textTheme.secondary),
          ],
        ),
        end: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (desk) ...[
              figure('${habits.length}', 'Habits'),
              figure(
                '${habits.map((h) => h.streak).reduce((a, b) => a > b ? a : b)} days',
                'Longest streak',
              ),
            ],
            ClayIconButton(
              onPressed: () {},
              icon: const Icon(LucideIcons.pencil),
              tooltip: 'Edit profile',
            ),
          ],
        ),
      ),
    );
    final you = <Widget>[
      ClayGroup(
        header: Text('Appearance'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ClaySpacing.roomy,
              ClaySpacing.regular,
              ClaySpacing.roomy,
              ClaySpacing.regular,
            ),
            child: ClaySegmentedButton<SteadyAppearance>(
              segments: const [
                ClaySegment(
                  value: SteadyAppearance.light,
                  label: Text('Light'),
                  icon: Icon(LucideIcons.sun),
                ),
                ClaySegment(
                  value: SteadyAppearance.dark,
                  label: Text('Dark'),
                  icon: Icon(LucideIcons.moon),
                ),
                ClaySegment(
                  value: SteadyAppearance.system,
                  label: Text('Auto'),
                ),
              ],
              selected: prefs.appearance,
              expanded: true,
              onChanged: (v) => prefs.update((p) => p.appearance = v),
              semanticLabel: 'Appearance',
            ),
          ),
          ClayListTile(
            title: Text('Compact rows'),
            subtitle: Text('More on screen at once'),
            trailing: ClaySwitch(
              value: prefs.density == ClayDensity.compact,
              onChanged: (on) => prefs.update(
                (p) =>
                    p.density = on ? ClayDensity.compact : ClayDensity.standard,
              ),
              semanticLabel: 'Compact rows',
            ),
          ),
          ClayListTile(
            title: Text('Right to left'),
            trailing: ClaySwitch(
              value: prefs.direction == TextDirection.rtl,
              onChanged: (on) => prefs.update(
                (p) => p.direction = on ? TextDirection.rtl : TextDirection.ltr,
              ),
              semanticLabel: 'Right to left',
            ),
          ),
        ],
      ),
      steadyGroupGap,
      ClayGroup(
        header: Text('Units'),
        children: [
          ClayListTile(
            title: Text('Water'),
            trailing: ClaySegmentedButton<String>(
              segments: const [
                ClaySegment(value: 'glasses', label: Text('Glasses')),
                ClaySegment(value: 'ml', label: Text('ml')),
                ClaySegment(value: 'oz', label: Text('oz')),
              ],
              selected: prefs.water,
              expanded: false,
              onChanged: (v) => prefs.update((p) => p.water = v),
              semanticLabel: 'Water',
            ),
          ),
          ClayListTile(
            title: Text('Distance'),
            trailing: ClaySegmentedButton<String>(
              segments: const [
                ClaySegment(value: 'km', label: Text('km')),
                ClaySegment(value: 'mi', label: Text('mi')),
              ],
              selected: prefs.distance,
              expanded: false,
              onChanged: (v) => prefs.update((p) => p.distance = v),
              semanticLabel: 'Distance',
            ),
          ),
          ClayListTile(
            title: Text('Week starts on'),
            trailing: ClaySegmentedButton<String>(
              segments: const [
                ClaySegment(value: 'mon', label: Text('Mon')),
                ClaySegment(value: 'sat', label: Text('Sat')),
                ClaySegment(value: 'sun', label: Text('Sun')),
              ],
              selected: prefs.weekStart,
              expanded: false,
              onChanged: (v) => prefs.update((p) => p.weekStart = v),
              semanticLabel: 'Week starts on',
            ),
          ),
        ],
      ),
    ];
    final rest = <Widget>[
      ClayGroup(
        header: Text('Reminders'),
        footer: Text('Each habit can also remind you at its own time.'),
        children: [
          ClayListTile(
            title: Text('Morning check-in'),
            subtitle: Text('At 8:00'),
            trailing: ClaySwitch(
              value: prefs.checkIn,
              onChanged: (v) => prefs.update((p) => p.checkIn = v),
              semanticLabel: 'Morning check-in',
            ),
          ),
          ClayListTile(
            title: Text('Streak at risk'),
            subtitle: Text('At 20:00 if a habit is open'),
            trailing: ClaySwitch(
              value: prefs.streakAtRisk,
              onChanged: (v) => prefs.update((p) => p.streakAtRisk = v),
              semanticLabel: 'Streak at risk',
            ),
          ),
          ClayListTile(
            title: Text('Weekly summary'),
            trailing: ClaySwitch(
              value: prefs.weekly,
              onChanged: (v) => prefs.update((p) => p.weekly = v),
              semanticLabel: 'Weekly summary',
            ),
          ),
          ClayListTile(
            title: Text('Sounds'),
            trailing: ClaySwitch(
              value: prefs.sounds,
              onChanged: (v) => prefs.update((p) => p.sounds = v),
              semanticLabel: 'Sounds',
            ),
          ),
        ],
      ),
      steadyGroupGap,
      ClayGroup(
        header: Text('Data'),
        children: [
          ClayListTile(title: Text('Export history'), onTap: () {}),
          ClayListTile(
            title: Text('Archived habits'),
            trailingText: '2',
            onTap: () {},
          ),
          const ClayListTile(title: Text('Version'), trailingText: '2.4.0'),
        ],
      ),
    ];
    final signOut = ClayGroup(
      children: [
        ClayListTile(
          title: Text('Sign out'),
          leading: const Icon(LucideIcons.logOut),
          isDestructiveAction: true,
          showChevron: false,
          onTap: () {},
        ),
      ],
    );
    return SteadyPage(
      title: 'Settings',
      large: true,
      maxWidth: desk ? 960 : ClayMetrics.readingWidth,
      children: [
        profile,
        steadyGroupGap,
        if (desk)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Each column is its own Tab group, so Tab runs down one
              // before the next rather than across the two by rows.
              Expanded(
                // Sign out ends the shorter column, so the two end level.
                child: FocusTraversalGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [...you, steadyGroupGap, signOut],
                  ),
                ),
              ),
              const SizedBox(width: ClaySpacing.large),
              Expanded(
                child: FocusTraversalGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rest,
                  ),
                ),
              ),
            ],
          )
        else ...[
          ...you,
          steadyGroupGap,
          ...rest,
          steadyGroupGap,
          signOut,
        ],
      ],
    );
  }
}
