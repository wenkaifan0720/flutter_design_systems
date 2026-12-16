import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';
import 'package:polariscope_ui/src/material/surface.dart';

/// Every filled piece, with room round it.
class FilledSheet extends StatefulWidget {
  const FilledSheet({super.key});
  @override
  State<FilledSheet> createState() => _FilledSheetState();
}

class _FilledSheetState extends State<FilledSheet> {
  int seg = 1, tab = 0, nav = 0;
  bool on = true, check = true;
  DateTime? day = DateTime(2026, 11, 18);
  final chips = {'Billable', 'Design'};

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Wrap(
        spacing: 36,
        runSpacing: 28,
        children: [
          SizedBox(
            width: 360,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56,
                  child: PolariscopeButton.primary(
                    onPressed: () {},
                    child: const Text('Start the timer'),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    PolariscopeButton.primary(
                      icon: const PolariscopeIcon(PolariscopeIcons.play),
                      onPressed: () {},
                      child: const Text('Start'),
                    ),
                    PolariscopeButton.primary(
                      onPressed: () {},
                      child: const Text('Save'),
                    ),
                    PolariscopeButton.primary(
                      isDestructiveAction: true,
                      onPressed: () {},
                      child: const Text('Delete project'),
                    ),
                    PolariscopeIconButton(
                      icon: const PolariscopeIcon(PolariscopeIcons.star),
                      semanticLabel: 'Starred',
                      selected: true,
                      onPressed: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                PolariscopeSegmented<int>(
                  options: const [
                    PolariscopeToggleOption(value: 0, label: 'Day'),
                    PolariscopeToggleOption(value: 1, label: 'Week'),
                    PolariscopeToggleOption(value: 2, label: 'Month'),
                  ],
                  expanded: true,
                  value: seg,
                  onChanged: (v) => setState(() => seg = v),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in const ['Billable', 'Design', 'Print'])
                      PolariscopeChip(
                        label: c,
                        selected: chips.contains(c),
                        onSelected: (v) =>
                            setState(() => v ? chips.add(c) : chips.remove(c)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    PolariscopeSwitch(
                      value: on,
                      semanticLabel: 'Reminders',
                      onChanged: (v) => setState(() => on = v),
                    ),
                    const SizedBox(width: 20),
                    PolariscopeCheckbox(
                      value: check,
                      semanticLabel: 'Billable',
                      onChanged: (v) => setState(() => check = v ?? false),
                    ),
                  ],
                ),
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
                  selectedIndex: nav,
                  onDestinationSelected: (v) => setState(() => nav = v),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 340,
            child: PolariscopeCalendar(
              firstDate: DateTime(2026, 1, 1),
              lastDate: DateTime(2027, 12, 31),
              currentDate: DateTime(2026, 11, 20),
              selectedDate: day,
              onDateChanged: (v) => setState(() => day = v),
            ),
          ),
        ],
      ),
    );
  }
}

/// One card's own settings: a rich one, the theme's, a calm one.
class CardsSheet extends StatelessWidget {
  const CardsSheet({super.key});
  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context).textTheme;
    Widget card(String title, String body, PolariscopeBands? bands) => SizedBox(
      width: 340,
      height: 220,
      child: PolariscopeCard(
        bands: bands,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: t.title),
            const SizedBox(height: 4),
            Text(body),
            const Spacer(),
            PolariscopeButton(onPressed: () {}, child: const Text('Open')),
          ],
        ),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          card(
            'Rich',
            'bands: PolariscopeBands.rich',
            PolariscopeBands.rich.copyWith(
              drift: PolariscopeTheme.of(context).effects.bands.drift,
            ),
          ),
          card('The theme’s', 'No bands of its own', null),
          card('Calm', 'bands: PolariscopeBands.calm', PolariscopeBands.calm),
          card('None', 'bands: PolariscopeBands.none', PolariscopeBands.none),
          for (var i = 0; i < 4; i++)
            card('Piece ${i + 1}', 'No two alike', null),
        ],
      ),
    );
  }
}

/// Every band with no words on it, for measuring.
class BlankSheet extends StatelessWidget {
  const BlankSheet({super.key});
  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          for (final row in [c.plate, c.raised, c.stage])
            Expanded(
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: PolariscopeSurface(
                          mould: Mould(ground: row, radius: 16, plate: true),
                          optics: opticsOf(context),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          for (final ink in [c.key, c.danger])
            Expanded(
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: PolariscopeSurface(
                          mould: Mould(
                            ground: c.stage,
                            radius: 16,
                            print: MouldPrint(
                              color: ink,
                              keepsHue: ink == c.danger,
                            ),
                          ),
                          optics: opticsOf(context),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// What a pointer can touch, each at a fixed place: for trying, and filming.
class TouchSheet extends StatefulWidget {
  const TouchSheet({super.key});
  @override
  State<TouchSheet> createState() => _TouchSheetState();
}

class _TouchSheetState extends State<TouchSheet> {
  DateTime? day = DateTime(2026, 11, 18);

  @override
  Widget build(BuildContext context) {
    final t = PolariscopeTheme.of(context).textTheme;
    Widget at(double x, double y, double w, double? h, Widget child) =>
        Positioned(left: x, top: y, width: w, height: h, child: child);
    return SingleChildScrollView(
      child: SizedBox(
        height: 760,
        child: Stack(
          children: [
            at(
              24,
              24,
              360,
              200,
              PolariscopeCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('A card', style: t.title),
                    const SizedBox(height: 4),
                    const Text('Move over it, press, drag, let go.'),
                  ],
                ),
              ),
            ),
            at(
              24,
              248,
              172,
              40,
              PolariscopeButton(onPressed: () {}, child: const Text('A key')),
            ),
            at(
              212,
              248,
              172,
              40,
              PolariscopeButton.primary(
                onPressed: () {},
                child: const Text('A filled key'),
              ),
            ),
            at(
              24,
              304,
              172,
              40,
              PolariscopeMenu(
                entries: [
                  for (final l in const [
                    'Rename',
                    'Duplicate',
                    'Move',
                    'Share',
                  ])
                    PolariscopeMenuEntry(label: l, onPressed: () {}),
                ],
                builder: (context, anchor) => PolariscopeButton(
                  onPressed: anchor.toggle,
                  child: const Text('A menu'),
                ),
              ),
            ),
            at(
              212,
              304,
              172,
              40,
              PolariscopeButton.primary(
                isDestructiveAction: true,
                onPressed: () {},
                child: const Text('Delete'),
              ),
            ),
            at(
              420,
              24,
              340,
              null,
              PolariscopeCalendar(
                firstDate: DateTime(2026),
                lastDate: DateTime(2027, 12, 31),
                currentDate: DateTime(2026, 11, 20),
                selectedDate: day,
                onDateChanged: (v) => setState(() => day = v),
              ),
            ),
            at(
              420,
              400,
              420,
              null,
              PolariscopeCard(
                child: PolariscopeBarChart(
                  semanticLabel: 'Hours',
                  categories: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                  series: [
                    PolariscopeChartSeries(
                      label: 'Hours',
                      points: [
                        for (final (i, v) in const [
                          3.0,
                          4.5,
                          2.0,
                          5.0,
                          3.5,
                        ].indexed)
                          PolariscopeChartPoint(i.toDouble(), v),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
