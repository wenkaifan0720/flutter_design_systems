import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// Every core part, at rest and in its states.
class PartsSheet extends StatefulWidget {
  const PartsSheet({super.key});

  @override
  State<PartsSheet> createState() => _PartsSheetState();
}

class _PartsSheetState extends State<PartsSheet> {
  bool _a = true;
  bool? _b;
  bool _c = false;
  String _plan = 'Week';
  bool _s1 = true;
  bool _s2 = false;
  double _v1 = 0.42;
  double _v2 = 6;
  String? _project = 'Open studio';
  int _seg = 1;
  int _tab = 0;
  int _nav = 0;
  final Set<String> _chips = {'Billable'};

  Widget _group(BuildContext context, String title, List<Widget> children) {
    final t = PolariscopeTheme.of(context);
    return SizedBox(
      width: 340,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title.toUpperCase(),
            style: t.textTheme.caption.copyWith(
              letterSpacing: 1.2,
              color: t.colors.inkSoft,
            ),
          ),
          const SizedBox(height: 12),
          for (final (i, c) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            c,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Wrap(
        spacing: 40,
        runSpacing: 36,
        children: [
          _group(context, 'Buttons', [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PolariscopeButton.primary(
                  icon: const PolariscopeIcon(PolariscopeIcons.play),
                  onPressed: () {},
                  child: const Text('Start'),
                ),
                PolariscopeButton(
                  onPressed: () {},
                  child: const Text('Switch task'),
                ),
                PolariscopeButton.text(
                  onPressed: () {},
                  child: const Text('Later'),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PolariscopeButton.primary(
                  isDestructiveAction: true,
                  onPressed: () {},
                  child: const Text('Delete'),
                ),
                const PolariscopeButton(
                  onPressed: null,
                  child: Text('Disabled'),
                ),
                PolariscopeButton(
                  small: true,
                  onPressed: () {},
                  child: const Text('Small'),
                ),
              ],
            ),
            Wrap(
              spacing: 10,
              children: [
                PolariscopeIconButton(
                  icon: const PolariscopeIcon(PolariscopeIcons.edit),
                  semanticLabel: 'Edit',
                  onPressed: () {},
                ),
                PolariscopeIconButton(
                  icon: const PolariscopeIcon(PolariscopeIcons.star),
                  semanticLabel: 'Starred',
                  selected: true,
                  onPressed: () {},
                ),
                PolariscopeIconButton(
                  icon: const PolariscopeIcon(PolariscopeIcons.more),
                  semanticLabel: 'More',
                  flat: true,
                  onPressed: () {},
                ),
                const PolariscopeIconButton(
                  icon: PolariscopeIcon(PolariscopeIcons.trash),
                  semanticLabel: 'Delete',
                  onPressed: null,
                ),
              ],
            ),
          ]),
          _group(context, 'Text fields', [
            const PolariscopeTextField(
              label: 'Title',
              hintText: 'What are you working on?',
            ),
            PolariscopeTextField(
              label: 'Project',
              controller: TextEditingController(text: 'Open studio'),
              helperText: 'Shown on the invoice.',
            ),
            PolariscopeTextField(
              label: 'Hours',
              controller: TextEditingController(text: '26'),
              errorText: 'At most 24 a day',
            ),
            const PolariscopeTextField(
              label: 'Client',
              hintText: 'Northwind',
              enabled: false,
            ),
          ]),
          _group(context, 'Choices', [
            PolariscopeCheckbox(
              value: _a,
              onChanged: (v) => setState(() => _a = v ?? false),
              label: const Text('Billable'),
            ),
            PolariscopeCheckbox(
              value: _b,
              tristate: true,
              onChanged: (v) => setState(() => _b = v),
              label: const Text('Some tasks done'),
            ),
            PolariscopeCheckbox(
              value: _c,
              isError: true,
              onChanged: (v) => setState(() => _c = v ?? false),
              label: const Text('I agree to the terms'),
            ),
            const PolariscopeCheckbox(
              value: true,
              onChanged: null,
              label: Text('Locked'),
            ),
            for (final p in const ['Day', 'Week', 'Month'])
              PolariscopeRadio<String>(
                value: p,
                groupValue: _plan,
                onChanged: (v) => setState(() => _plan = v),
                label: Text(p),
              ),
            PolariscopeSwitch(
              value: _s1,
              onChanged: (v) => setState(() => _s1 = v),
              label: const Text('Reminders'),
            ),
            PolariscopeSwitch(
              value: _s2,
              onChanged: (v) => setState(() => _s2 = v),
              label: const Text('Round to 15 minutes'),
            ),
            const PolariscopeSwitch(
              value: true,
              onChanged: null,
              label: Text('Synced'),
            ),
          ]),
          _group(context, 'Sliders and select', [
            PolariscopeSlider(
              value: _v1,
              semanticLabel: 'Volume',
              onChanged: (v) => setState(() => _v1 = v),
            ),
            PolariscopeSlider(
              value: _v2,
              min: 0,
              max: 10,
              divisions: 10,
              semanticLabel: 'Focus',
              onChanged: (v) => setState(() => _v2 = v),
            ),
            const PolariscopeSlider(
              value: 0.3,
              onChanged: null,
              semanticLabel: 'Off',
            ),
            PolariscopeSelect<String>(
              label: 'Project',
              value: _project,
              onChanged: (v) => setState(() => _project = v),
              items: const [
                PolariscopeSelectItem(
                  value: 'Open studio',
                  label: 'Open studio',
                ),
                PolariscopeSelectItem(
                  value: 'Field guide',
                  label: 'Field guide',
                ),
                PolariscopeSelectItem(value: 'Atlas', label: 'Atlas'),
                PolariscopeSelectItem(
                  value: 'Archive',
                  label: 'Archive',
                  enabled: false,
                ),
              ],
            ),
            PolariscopeMenuSurface(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    PolariscopeMenuItem(
                      label: 'Duplicate',
                      states: {},
                      icon: PolariscopeIcon(PolariscopeIcons.copy),
                    ),
                    PolariscopeMenuItem(
                      label: 'Archive',
                      states: {WidgetState.hovered},
                      icon: PolariscopeIcon(PolariscopeIcons.archive),
                    ),
                    PolariscopeMenuItem(
                      label: 'Delete',
                      states: {WidgetState.disabled},
                      icon: PolariscopeIcon(PolariscopeIcons.trash),
                    ),
                  ],
                ),
              ),
            ),
          ]),
          _group(context, 'Navigation', [
            PolariscopeSegmented<int>(
              expanded: true,
              semanticLabel: 'Repeat',
              options: const [
                PolariscopeToggleOption(value: 0, label: 'Daily'),
                PolariscopeToggleOption(value: 1, label: 'Weekdays'),
                PolariscopeToggleOption(value: 2, label: 'Custom'),
              ],
              value: _seg,
              onChanged: (v) => setState(() => _seg = v),
            ),
            PolariscopeTabBar(
              tabs: const [
                PolariscopeTab(label: 'Today'),
                PolariscopeTab(label: 'Week'),
                PolariscopeTab(label: 'Reports'),
              ],
              selectedIndex: _tab,
              onChanged: (i) => setState(() => _tab = i),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in const ['Billable', 'Design', 'Writing'])
                  PolariscopeChip(
                    label: c,
                    selected: _chips.contains(c),
                    onSelected: (on) =>
                        setState(() => on ? _chips.add(c) : _chips.remove(c)),
                  ),
                PolariscopeChip(label: 'Maya', onDeleted: () {}),
              ],
            ),
            PolariscopeNavigationBar(
              destinations: const [
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.sun),
                  label: 'Today',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.list),
                  label: 'Tasks',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.clock),
                  label: 'Time',
                ),
                PolariscopeDestination(
                  icon: PolariscopeIcon(PolariscopeIcons.settings),
                  label: 'Settings',
                ),
              ],
              selectedIndex: _nav,
              onDestinationSelected: (i) => setState(() => _nav = i),
            ),
          ]),
          _group(context, 'Card and list', [
            PolariscopeCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Running timer', style: t.textTheme.caption),
                  const SizedBox(height: 4),
                  Text('Proof the studio map', style: t.textTheme.heading),
                  const SizedBox(height: 2),
                  Text('Open studio · Since 08:18', style: t.textTheme.small),
                ],
              ),
            ),
            PolariscopeCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  PolariscopeListTile(
                    leading: const PolariscopeIcon(PolariscopeIcons.work),
                    title: const Text('Open studio'),
                    subtitle: const Text('12 tasks · 6h 20m'),
                    trailing: const PolariscopeIcon(
                      PolariscopeIcons.chevronEnd,
                    ),
                    onTap: () {},
                  ),
                  const PolariscopeDivider(indent: 50, endIndent: 16),
                  PolariscopeListTile(
                    leading: const PolariscopeIcon(PolariscopeIcons.book),
                    title: const Text('Field guide'),
                    subtitle: const Text('8 tasks · 3h 05m'),
                    trailing: const PolariscopeIcon(
                      PolariscopeIcons.chevronEnd,
                    ),
                    selected: true,
                    onTap: () {},
                  ),
                  const PolariscopeDivider(indent: 50, endIndent: 16),
                  const PolariscopeListTile(
                    leading: PolariscopeIcon(PolariscopeIcons.archive),
                    title: Text('Atlas'),
                    trailing: Text('Archived'),
                  ),
                ],
              ),
            ),
          ]),
          _group(context, 'Overlays and progress', [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                PolariscopeButton(
                  onPressed: () => showPolariscopeDialog<void>(
                    context: context,
                    builder: (context) => _discard(context),
                  ),
                  child: const Text('Open dialog'),
                ),
                PolariscopeButton(
                  onPressed: () => showPolariscopeToast(
                    context,
                    const Text('1h 42m on Proof the studio map.'),
                    title: const Text('Timer stopped'),
                    actionLabel: const Text('Undo'),
                    onAction: () {},
                  ),
                  child: const Text('Show toast'),
                ),
              ],
            ),
            _discard(context),
            const PolariscopeProgressBar(value: 0.62, semanticLabel: 'Upload'),
            const PolariscopeProgressBar(semanticLabel: 'Syncing'),
          ]),
        ],
      ),
    );
  }

  Widget _discard(BuildContext context) => PolariscopeDialog(
    title: const Text('Discard changes?'),
    content: const Text('Your edits to this task will be lost.'),
    actions: [
      PolariscopeButton(
        onPressed: () => Navigator.maybePop(context),
        child: const Text('Keep editing'),
      ),
      PolariscopeButton.primary(
        isDestructiveAction: true,
        onPressed: () => Navigator.maybePop(context),
        child: const Text('Discard'),
      ),
    ],
  );
}
