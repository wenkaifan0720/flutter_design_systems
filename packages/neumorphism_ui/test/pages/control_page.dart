// A thing you set. Star: NeumorphicDial, the fluted dial: a band with its keys on a phone, whole on a desktop, with latches for its mode, level rows
// for what it drives and a step line for what it did. Copy it for a page where one value is what you came to change.
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

class ControlPage extends StatelessWidget {
  const ControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    const head = NeumorphicPageHead(
      title: Text('The main unit'),
      subtitle: Text('Lower level, 6 items'),
      chips: [
        NeumorphicChip(
          label: Text('Busy since 19:45'),
          icon: Icon(NeumorphicGlyphs.users),
          live: true,
        ),
        NeumorphicChip(
          label: Text('1.1 units today'),
          icon: Icon(NeumorphicGlyphs.zap),
        ),
      ],
    );
    final dial = NeumorphicDial(
      compact: true,
      value: 72,
      min: 40,
      max: 90,
      now: 68,
      major: 10,
      step: 1.25,
      label: 'Rising to',
      labelIcon: const Icon(NeumorphicGlyphs.trendingUp),
      figure: '72',
      sub: 'Now 68',
      caption: '72 by about 20:25',
      captionDetail: 'Set at 19:45',
      onDecrease: () {},
      onIncrease: () {},
    );
    final mode = NeumorphicLatchGroup(
      options: const [
        NeumorphicLatch(label: Text('Run'), icon: Icon(NeumorphicGlyphs.play)),
        NeumorphicLatch(label: Text('Eco'), icon: Icon(NeumorphicGlyphs.leaf)),
        NeumorphicLatch(
          label: Text('Auto'),
          icon: Icon(NeumorphicGlyphs.calendarClock),
        ),
        NeumorphicLatch(label: Text('Off'), icon: Icon(NeumorphicGlyphs.power)),
      ],
      value: 'Run',
      onChanged: (_) {},
    );
    const stats = NeumorphicStats([
      NeumorphicStat(
        label: Text('Humidity'),
        value: Text('46'),
        unit: Text('%'),
      ),
      NeumorphicStat(label: Text('Air'), value: Text('720'), unit: Text('ppm')),
      NeumorphicStat(label: Text('At 22:30'), value: Text('40')),
    ]);
    final levels = NeumorphicCard(
      title: const Text('What it drives'),
      subtitle: const Text('2 of 3 on'),
      children: [
        NeumorphicList(
          children: [
            NeumorphicLevelRow(
              icon: const Icon(NeumorphicGlyphs.fan),
              title: const Text('First unit'),
              state: const Text('Off, was 80%'),
              value: false,
              isFirst: true,
              onChanged: (_) {},
            ),
            NeumorphicLevelRow(
              icon: const Icon(NeumorphicGlyphs.gauge),
              title: const Text('Second unit'),
              state: const Text('On, 30%'),
              value: true,
              level: .3,
              figure: const Text('30%'),
              onChanged: (_) {},
              onLevelChanged: (_) {},
            ),
            NeumorphicLevelRow(
              icon: const Icon(NeumorphicGlyphs.lightbulb),
              title: const Text('Third unit'),
              state: const Text('On, 15%'),
              value: true,
              level: .15,
              figure: const Text('15%'),
              onChanged: (_) {},
              onLevelChanged: (_) {},
            ),
          ],
        ),
      ],
    );
    const today = NeumorphicCard(
      title: Text('Today'),
      subtitle: Text('68 at 20:10'),
      children: [
        NeumorphicStepLine(
          readings: [
            (0, 50),
            (3, 48),
            (6, 49),
            (8, 62),
            (10, 52),
            (12, 46),
            (14, 44),
            (16, 58),
            (18, 64),
            (20, 68),
          ],
          steps: [
            (0, 45),
            (6.5, 62),
            (8.2, 45),
            (15.5, 62),
            (17, 66),
            (19.75, 72),
            (22.5, 45),
            (24, 45),
          ],
          now: 20.17,
          xMax: 24,
          yMin: 40,
          yMax: 80,
          yTicks: [50, 60, 70],
          xLabels: [(0, '00'), (6, '06'), (12, '12'), (18, '18'), (24, '24')],
          keys: [
            NeumorphicLegendItem('Reading'),
            NeumorphicLegendItem('Set', kind: NeumorphicLegendSwatch.line),
          ],
          note: 'From 22:30: 40',
        ),
      ],
    );
    final next = const NeumorphicCard(
      title: Text('What it does next'),
      subtitle: Text('Next at 22:30'),
      children: [
        NeumorphicWell(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: NeumorphicList(
            children: [
              NeumorphicStepRow(
                time: Text('19:45'),
                title: Text('Busy, now'),
                value: Text('72'),
                state: NeumorphicStepStatus.live,
                isFirst: true,
              ),
              NeumorphicStepRow(
                time: Text('22:30'),
                title: Text('Closed'),
                value: Text('40'),
                state: NeumorphicStepStatus.next,
              ),
              NeumorphicStepRow(
                time: Text('06:30'),
                title: Text('Open'),
                value: Text('65'),
                state: NeumorphicStepStatus.next,
              ),
            ],
          ),
        ),
      ],
    );
    return NeumorphicScaffold(
      topBar: t.desk
          ? null
          : NeumorphicAppBar(
              title: const Text('The main unit'),
              leading: NeumorphicAppBar.autoLeading(context),
            ),
      body: t.desk
          ? NeumorphicRow(
              spans: const [7, 5],
              children: [
                NeumorphicColumn(gap: 28, children: [head, dial, mode, stats]),
                NeumorphicColumn(
                  gap: 28,
                  children: [
                    levels,
                    today,
                    NeumorphicGrow(child: next),
                  ],
                ),
              ],
            )
          : NeumorphicSections(
              children: [
                NeumorphicColumn(gap: 18, children: [dial, mode]),
                levels,
                stats,
                today,
                next,
              ],
            ),
    );
  }
}
