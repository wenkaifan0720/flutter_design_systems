// The M1 study of the selected state: three marks side by side.
// ignore_for_file: implementation_imports
import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/selection.dart';

class SelectionSheet extends StatefulWidget {
  const SelectionSheet({super.key});

  @override
  State<SelectionSheet> createState() => _SelectionSheetState();
}

class _SelectionSheetState extends State<SelectionSheet> {
  final Map<SelectionMark, int> _seg = {
    for (final m in SelectionMark.values) m: 2,
  };
  final Map<SelectionMark, int> _tab = {
    for (final m in SelectionMark.values) m: 0,
  };
  final Map<SelectionMark, int> _nav = {
    for (final m in SelectionMark.values) m: 0,
  };
  final Map<SelectionMark, Set<String>> _chips = {
    for (final m in SelectionMark.values) m: {'Billable'},
  };

  static const _names = {
    SelectionMark.load: 'A · steady load',
    SelectionMark.print: 'B · printed face',
    SelectionMark.boss: 'C · thicker boss',
  };

  Widget _column(BuildContext context, SelectionMark m) {
    final t = PolariscopeTheme.of(context);
    return Column(
      key: ValueKey('mark-${m.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_names[m]!, style: t.textTheme.heading),
        const SizedBox(height: 14),
        PolariscopeSegmented<int>(
          mark: m,
          expanded: true,
          semanticLabel: 'Repeat',
          options: const [
            PolariscopeToggleOption(value: 0, label: 'Daily'),
            PolariscopeToggleOption(value: 1, label: 'Weekdays'),
            PolariscopeToggleOption(value: 2, label: 'Custom'),
          ],
          value: _seg[m],
          onChanged: (v) => setState(() => _seg[m] = v),
        ),
        const SizedBox(height: 16),
        PolariscopeTabBar(
          mark: m,
          tabs: const [
            PolariscopeTab(label: 'Today'),
            PolariscopeTab(label: 'Week'),
            PolariscopeTab(label: 'Reports'),
          ],
          selectedIndex: _tab[m]!,
          onChanged: (i) => setState(() => _tab[m] = i),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in const ['Billable', 'Design', 'Meetings'])
              PolariscopeChip(
                mark: m,
                label: c,
                selected: _chips[m]!.contains(c),
                onSelected: (on) => setState(
                  () => on ? _chips[m]!.add(c) : _chips[m]!.remove(c),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          child: PolariscopeNavigationBar(
            mark: m,
            selectedIndex: _nav[m]!,
            onDestinationSelected: (i) => setState(() => _nav[m] = i),
            destinations: const [
              PolariscopeDestination(
                icon: PolariscopeIcon(PolariscopeIcons.timer),
                label: 'Today',
              ),
              PolariscopeDestination(
                icon: PolariscopeIcon(PolariscopeIcons.chart),
                label: 'Reports',
              ),
              PolariscopeDestination(
                icon: PolariscopeIcon(PolariscopeIcons.work),
                label: 'Projects',
              ),
              PolariscopeDestination(
                icon: PolariscopeIcon(PolariscopeIcons.settings),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= 1000;
      final cols = [for (final m in SelectionMark.values) _column(context, m)];
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final c in cols) ...[
                  Expanded(child: c),
                  if (c != cols.last) const SizedBox(width: 28),
                ],
              ],
            )
          else
            for (final c in cols) ...[c, const SizedBox(height: 32)],
        ],
      );
    },
  );
}
