import 'package:flutter/widgets.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

/// One phone screen of parts at fixed places, for the first-touch gate:
/// each run is a cold load and its first action the part's first touch.
class GateSheet extends StatefulWidget {
  const GateSheet({super.key});

  @override
  State<GateSheet> createState() => _GateSheetState();
}

class _GateSheetState extends State<GateSheet> {
  bool _on = false;
  bool _check = false;
  double _v = 0.3;
  int _seg = 0;
  int _tab = 0;
  int _nav = 0;
  String? _pick;
  final Set<String> _chips = {};

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PolariscopeButton.primary(
                      onPressed: () {},
                      child: const Text('Start'),
                    ),
                    const SizedBox(width: 10),
                    PolariscopeButton(
                      onPressed: () => showPolariscopeDialog<void>(
                        context: context,
                        builder: (context) => PolariscopeDialog(
                          title: const Text('Stop the timer?'),
                          content: const Text('1h 42m will be logged.'),
                          actions: [
                            PolariscopeButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Keep going'),
                            ),
                            PolariscopeButton.primary(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Stop'),
                            ),
                          ],
                        ),
                      ),
                      child: const Text('Dialog'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    PolariscopeSwitch(
                      value: _on,
                      onChanged: (v) => setState(() => _on = v),
                      semanticLabel: 'Reminders',
                    ),
                    const SizedBox(width: 16),
                    PolariscopeCheckbox(
                      value: _check,
                      onChanged: (v) => setState(() => _check = v ?? false),
                      label: const Text('Billable'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                PolariscopeSlider(
                  value: _v,
                  semanticLabel: 'Volume',
                  onChanged: (v) => setState(() => _v = v),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 14),
                PolariscopeTabBar(
                  tabs: const [
                    PolariscopeTab(label: 'Today'),
                    PolariscopeTab(label: 'Week'),
                    PolariscopeTab(label: 'Reports'),
                  ],
                  selectedIndex: _tab,
                  onChanged: (i) => setState(() => _tab = i),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in const ['Billable', 'Design', 'Writing'])
                      PolariscopeChip(
                        label: c,
                        selected: _chips.contains(c),
                        onSelected: (on) => setState(
                          () => on ? _chips.add(c) : _chips.remove(c),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                PolariscopeSelect<String>(
                  value: _pick,
                  hintText: 'Project',
                  onChanged: (v) => setState(() => _pick = v),
                  items: const [
                    PolariscopeSelectItem(value: 'a', label: 'Open studio'),
                    PolariscopeSelectItem(value: 'b', label: 'Field guide'),
                    PolariscopeSelectItem(value: 'c', label: 'Atlas'),
                  ],
                ),
                const SizedBox(height: 14),
                const PolariscopeTextField(hintText: 'Title'),
                const SizedBox(height: 14),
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
                  ],
                  selectedIndex: _nav,
                  onDestinationSelected: (i) => setState(() => _nav = i),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
