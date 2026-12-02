// A person or an account. Star: three NeumorphicGauges set straight in the wall, under a monogram and a name. Copy it for an account, a member, a settings
// home: who this is, how they stand, what they've set. No card around the head: it stands on the wall.
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final head = NeumorphicBeside(
      object: const NeumorphicMonogram('AB', size: 72, led: true),
      gap: 18,
      child: const NeumorphicPageHead(
        title: Text('A person'),
        subtitle: Text('Member since 2019'),
      ),
    );
    const gauges = NeumorphicWallSet(
      title: Text('How it stands'),
      subtitle: Text('This month'),
      child: NeumorphicGridOf(
        columns: 3,
        gap: 8,
        children: [
          NeumorphicGauge(
            value: 72,
            figure: '72',
            name: 'Done',
            note: 'Of 100',
            live: true,
          ),
          NeumorphicGauge(
            value: 45,
            figure: '45',
            name: 'Booked',
            note: 'Of 100',
          ),
          NeumorphicGauge(
            value: 18,
            figure: '18',
            name: 'Missed',
            note: 'Of 100',
          ),
        ],
      ),
    );
    final about = const NeumorphicCard(
      title: Text('About'),
      children: [
        NeumorphicList(
          children: [
            NeumorphicKvRow(
              label: Text('Name'),
              value: Text('A person'),
              isFirst: true,
            ),
            NeumorphicKvRow(
              label: Text('Where'),
              value: Text('A town, a country'),
            ),
            NeumorphicKvRow(
              label: Text('Status'),
              value: Text('Active'),
              live: true,
            ),
            NeumorphicKvRow(
              label: Text('Plan'),
              value: Text('The middle plan'),
            ),
          ],
        ),
      ],
    );
    final settings = NeumorphicCard(
      title: const Text('Settings'),
      children: [
        NeumorphicList(
          children: [
            NeumorphicListTile(
              title: const Text('Messages'),
              note: const Text('A note when something changes'),
              isFirst: true,
              trailing: NeumorphicSwitch(value: true, onChanged: (_) {}),
            ),
            NeumorphicListTile(
              title: const Text('A weekly summary'),
              note: const Text('On Mondays'),
              trailing: NeumorphicSwitch(value: false, onChanged: (_) {}),
            ),
            NeumorphicListTile(
              title: const Text('Share with the team'),
              trailing: NeumorphicSwitch(value: true, onChanged: (_) {}),
            ),
          ],
        ),
      ],
    );
    final others = NeumorphicCard(
      title: const Text('Also on this account'),
      subtitle: const Text('2'),
      children: [
        const NeumorphicList(
          children: [
            NeumorphicWhoRow(
              initials: 'CD',
              name: Text('Another person'),
              note: Text('Joined in March'),
              led: true,
            ),
            NeumorphicWhoRow(
              initials: 'EF',
              name: Text('A third person'),
              note: Text('Joined in June'),
            ),
          ],
        ),
        NeumorphicButton(
          icon: const Icon(NeumorphicGlyphs.userPlus),
          onPressed: () {},
          child: const Text('Add someone'),
        ),
      ],
    );
    return NeumorphicScaffold(
      actions: [
        NeumorphicRoundButton(
          const Icon(NeumorphicGlyphs.settings),
          semanticLabel: 'Settings',
          onPressed: () {},
        ),
      ],
      body: t.desk
          ? NeumorphicSections(
              children: [
                head,
                NeumorphicRow(
                  spans: const [7, 5],
                  children: [
                    NeumorphicColumn(
                      gap: 28,
                      children: [
                        gauges,
                        NeumorphicGrow(child: settings),
                      ],
                    ),
                    NeumorphicColumn(
                      gap: 28,
                      children: [
                        about,
                        NeumorphicGrow(child: others),
                      ],
                    ),
                  ],
                ),
              ],
            )
          : NeumorphicSections(
              children: [head, gauges, about, settings, others],
            ),
    );
  }
}
