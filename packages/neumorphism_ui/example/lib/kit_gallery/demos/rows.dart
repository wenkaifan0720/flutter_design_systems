/// The rows a list is built from, and the figures that say where things stand.
library;

import 'package:neumorphism_ui/neumorphism_ui.dart';

import '../kit.dart';

Widget kitRowsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Rows, lists and figures',
  sections: [
    kitSection('A row with an action', children: [kitSpecimenActionRow()]),
    kitSection('A label and its value', children: [kitSpecimenKvRow()]),
    kitSection('Timed steps', children: [kitSpecimenStepRow()]),
    kitSection('Who', children: [kitSpecimenWhoRow()]),
    kitSection('A thing to do', children: [kitSpecimenTodoRow()]),
    kitSection('A thing with a level', children: [kitSpecimenLevelRow()]),
    kitSection('Small figures', children: [kitSpecimenStats()]),
    kitSection('A big figure', children: [kitSpecimenFigure()]),
    kitSection('A dashboard figure', children: [kitSpecimenStatTile()]),
    kitSection('Messages', children: [kitSpecimenMessages()]),
    kitSection('A nudge', children: [kitSpecimenNudge()]),
    kitSection('A line of a form', children: [kitSpecimenFormGroup()]),
    kitSection('Nothing here yet', children: [kitSpecimenEmpty()]),
  ],
);

Widget kitSpecimenActionRow() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  mainAxisSize: MainAxisSize.min,
  children: [
    NeumorphicListTile(
      isFirst: true,
      title: Text('A title'),
      note: Text('A small line'),
      leading: const NeumorphicIconWell(
        Icon(NeumorphicGlyphs.lock),
        live: true,
      ),
      trailing: const NeumorphicStatus(label: Text('Held')),
      // The open one, as a list beside its detail shows it.
      selected: true,
      onPressed: () {},
    ),
    NeumorphicListTile(
      title: Text('Another title'),
      note: Text('With a button at its end'),
      action: NeumorphicButton(onPressed: () {}, child: Text('Open')),
    ),
    NeumorphicListTile(
      title: Text('A third'),
      note: Text('With a switch'),
      trailing: NeumorphicSwitch(
        semanticLabel: 'A third',
        value: true,
        onChanged: (_) {},
      ),
    ),
  ],
);

Widget kitSpecimenKvRow() => const NeumorphicList(
  children: [
    NeumorphicKvRow(
      label: Text('A label'),
      value: Text('A value'),
      isFirst: true,
    ),
    NeumorphicKvRow(
      label: Text('A live one'),
      value: Text('Active'),
      live: true,
    ),
    NeumorphicTotalRow(label: Text('Total'), value: Text('1,204')),
  ],
);

Widget kitSpecimenStepRow() => const NeumorphicWell(
  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  child: NeumorphicList(
    children: [
      NeumorphicStepRow(
        time: Text('06:30'),
        title: Text('A step that has gone'),
        value: Text('20.5'),
        isFirst: true,
      ),
      NeumorphicStepRow(
        time: Text('19:45'),
        title: Text('A step, now'),
        value: Text('21.5'),
        state: NeumorphicStepStatus.live,
      ),
      NeumorphicStepRow(
        time: Text('22:30'),
        title: Text('A step to come'),
        value: Text('17.0'),
        state: NeumorphicStepStatus.next,
      ),
    ],
  ),
);

Widget kitSpecimenWhoRow() => const NeumorphicList(
  children: [
    NeumorphicWhoRow(
      initials: 'AB',
      name: Text('A person'),
      note: Text('Here since 17:40'),
      led: true,
      isFirst: true,
    ),
    NeumorphicWhoRow(
      initials: 'CD',
      name: Text('Another person'),
      note: Text('Joined in June'),
    ),
  ],
);

Widget kitSpecimenTodoRow() => NeumorphicList(
  children: [
    NeumorphicTodoRow(
      title: Text('A thing to do'),
      note: Text('Due today'),
      live: true,
      isFirst: true,
      onChanged: (_) {},
    ),
    NeumorphicTodoRow(
      title: Text('A thing done'),
      note: Text('Done 11:52'),
      value: true,
      onChanged: (_) {},
    ),
  ],
);

Widget kitSpecimenLevelRow() => NeumorphicList(
  children: [
    NeumorphicLevelRow(
      icon: const Icon(NeumorphicGlyphs.fan),
      title: Text('A thing'),
      state: Text('Off, was 80%'),
      value: false,
      isFirst: true,
      onChanged: (_) {},
    ),
    NeumorphicLevelRow(
      icon: const Icon(NeumorphicGlyphs.lamp),
      title: Text('Another'),
      state: Text('On, 30%'),
      value: true,
      level: .3,
      figure: Text('30%'),
      onChanged: (_) {},
      onLevelChanged: (_) {},
    ),
  ],
);

Widget kitSpecimenStats() => const NeumorphicStats([
  NeumorphicStat(
    label: Text('Using now'),
    value: Text('1.8'),
    unit: Text('a day'),
  ),
  NeumorphicStat(label: Text('Returned'), value: Text('3.0')),
  NeumorphicStat(label: Text('Cost'), value: Text('4.22')),
]);

Widget kitSpecimenFigure() => const NeumorphicFigure(
  value: Text('17.8'),
  unit: Text('units used'),
  delta: Text('9% below yesterday'),
  icon: Icon(NeumorphicGlyphs.trendingDown),
);

Widget kitSpecimenNudge() => NeumorphicNudge(
  title: Text('This has been on since 16:10.'),
  note: Text('Nobody is using it.'),
  icon: const Icon(NeumorphicGlyphs.lamp),
  action: NeumorphicButton.filled(
    icon: const Icon(NeumorphicGlyphs.power),
    onPressed: () {},
    child: Text('Turn off'),
  ),
);

Widget kitSpecimenFormGroup() => const NeumorphicFormGroup(
  labelText: 'A name',
  helperText: 'A short help line.',
  child: NeumorphicTextField(hintText: 'A name'),
);

Widget kitSpecimenEmpty() => const NeumorphicEmptyState(
  title: Text('Nothing here yet'),
  body: Text('It will show up here when the first one comes in.'),
);

/// A dashboard figure: its change against last month, and its week.
Widget kitSpecimenStatTile() => const NeumorphicStatTile(
  label: 'Revenue',
  value: r'$12,400',
  delta: '12%',
  detail: 'vs last month',
  history: [3, 5, 4, 6, 5, 8],
  historySummary: 'rising over the week',
);

/// A short conversation: a run from Ana, then yours, read.
Widget kitSpecimenMessages() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    NeumorphicMessageBubble(
      text: 'Are we still on for six?',
      sender: 'Ana',
      position: RawChatRunPosition.first,
      time: DateTime(2026, 12, 10, 17, 2),
    ),
    NeumorphicMessageBubble(
      text: 'I can bring the maps',
      sender: 'Ana',
      position: RawChatRunPosition.last,
      time: DateTime(2026, 12, 10, 17, 3),
    ),
    NeumorphicMessageBubble(
      text: 'Yes, see you there',
      outgoing: true,
      status: RawChatStatus.read,
      time: DateTime(2026, 12, 10, 17, 5),
    ),
  ],
);
