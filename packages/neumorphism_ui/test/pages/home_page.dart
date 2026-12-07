// The look's home. Star: NeumorphicRelief, whole on a phone and a desktop: a set of grouped things as one casting, what's on lit, one
// flagged. Copy it for the one page of an app that shows everything at a glance. Use the relief once in an app. Other pages take a
// compact hero.
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    const head = NeumorphicPageHead(
      overline: Text('Wednesday, 20:10'),
      title: Text('Good evening'),
      chips: [
        NeumorphicChip(
          label: Text('All well'),
          icon: Icon(NeumorphicGlyphs.circleCheck),
          live: true,
        ),
        NeumorphicChip(
          label: Text('4 of 9 on'),
          icon: Icon(NeumorphicGlyphs.layers),
        ),
      ],
    );
    const relief = NeumorphicRelief(
      title: '12',
      subtitle: 'North Street',
      count: '*4 of 9* on',
      courses: [
        NeumorphicCourse('Upper', [
          NeumorphicBay(figure: '18', name: 'Studio', note: 'Free'),
          NeumorphicBay(figure: '12', name: 'Store', note: 'Closed'),
          NeumorphicBay(figure: '7', name: 'Office', note: 'Free'),
        ]),
        NeumorphicCourse('Middle', [
          NeumorphicBay(figure: '24', name: 'Workshop', note: 'Free'),
          NeumorphicBay(
            figure: '31',
            name: 'Meeting room',
            note: 'On, 80%',
            windowLight: .8,
            flag: Icon(NeumorphicGlyphs.bell),
          ),
          NeumorphicBay(figure: '9', name: 'Kitchen', note: 'Closed'),
        ]),
        NeumorphicCourse('Lower', [
          NeumorphicBay(
            figure: '15',
            name: 'Hall',
            note: 'On, 40%',
            windowLight: .4,
          ),
          NeumorphicBay(
            figure: '42',
            name: 'Main room',
            note: 'On, 40%',
            windowLight: .4,
          ),
          NeumorphicBay(
            figure: '6',
            name: 'Front desk',
            note: 'On, 20%',
            windowLight: .2,
          ),
        ]),
      ],
      notes: [
        NeumorphicReliefNote('Outside 7°', icon: Icon(NeumorphicGlyphs.trees)),
        NeumorphicReliefNote(
          'Two doors open',
          icon: Icon(NeumorphicGlyphs.doorOpen),
        ),
        NeumorphicReliefNote('9 areas, 23 items'),
      ],
    );
    final nudge = NeumorphicNudge(
      title: const Text('The meeting room has been on since 16:10.'),
      note: const Text('Nobody is booked in.'),
      icon: const Icon(NeumorphicGlyphs.bell),
      action: NeumorphicButton.filled(
        icon: const Icon(NeumorphicGlyphs.power),
        onPressed: () {},
        child: const Text('Turn off'),
      ),
    );
    const modes = NeumorphicWallSet(
      title: Text('Modes'),
      subtitle: Text('Next at 22:30'),
      child: NeumorphicPushGroup(
        items: [
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.sunrise),
            label: 'Open',
            note: 'Ran 06:45',
          ),
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.logOut),
            label: 'Away',
            note: 'Off 16:05',
          ),
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.users),
            label: 'Busy',
            note: 'Since 19:45',
            selected: true,
          ),
          NeumorphicPush(
            icon: Icon(NeumorphicGlyphs.moonStar),
            label: 'Closed',
            note: 'At 22:30',
          ),
        ],
      ),
    );
    const levels = NeumorphicWallSet(
      title: Text('Levels'),
      subtitle: Text('Three in use'),
      child: NeumorphicGridOf(
        columns: 3,
        gap: 8,
        children: [
          NeumorphicGauge(
            value: 72,
            now: 68,
            figure: '68',
            name: 'Main',
            note: 'Rising to 72',
            noteIcon: Icon(NeumorphicGlyphs.trendingUp),
            live: true,
          ),
          NeumorphicGauge(
            value: 40,
            now: 44,
            figure: '44',
            name: 'Second',
            note: 'Steady',
          ),
          NeumorphicGauge(
            value: 25,
            now: 26,
            figure: '26',
            name: 'Third',
            note: 'Steady',
          ),
        ],
      ),
    );
    return NeumorphicScaffold(
      rail: const [
        NeumorphicRailSet(
          label: Text('Who is in'),
          children: [
            NeumorphicWhoRow(
              initials: 'AB',
              name: Text('A person'),
              note: Text('In since 17:40'),
              led: true,
            ),
            NeumorphicWhoRow(
              initials: 'CD',
              name: Text('Another person'),
              note: Text('In since 18:52'),
              led: true,
            ),
          ],
        ),
      ],
      actions: const [NeumorphicMonogram('AB', size: 32, led: true)],
      body: t.desk
          ? NeumorphicRow(
              spans: const [7, 5],
              children: [
                relief,
                NeumorphicColumn(
                  gap: 48,
                  children: [head, nudge, modes, levels],
                ),
              ],
            )
          : NeumorphicSections(
              children: [
                const NeumorphicColumn(gap: 18, children: [head, relief]),
                nudge,
                modes,
                levels,
              ],
            ),
    );
  }
}
