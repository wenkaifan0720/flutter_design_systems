/// Fluent 2's list section: a team's files under their head with the tabs
/// that pick which set shows, and the day's meetings on the ground with
/// See all at the head's end.
library;

import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import '../kit.dart';

/// Holds a live value for a specimen: [builder] draws the control with the
/// value and the setter it hands the control.
class _Live<T> extends StatefulWidget {
  const _Live(this.initial, this.builder);

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<_Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<_Live<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

Widget kitPatternListSectionDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'List section',
  sections: [
    kitSection('Files in sets', children: [kitSpecimenListSectionFiles()]),
    kitSection('Meetings', children: [kitSpecimenListSectionMeetings()]),
  ],
);

// --- Specimens --------------------------------------------------------------

Widget kitSpecimenListSectionFiles() => _Live<int>(
  0,
  (chosen, set) => Fluent2ListSection(
    title: Text('Files'),
    aside: Text('${_sets[_keys[chosen]]!.length}'),
    action: Fluent2SectionHeader.link('See all', onPressed: () {}),
    selector: Fluent2TabList(
      size: Fluent2TabSize.small,
      appearance: Fluent2TabAppearance.subtleCircular,
      semanticLabel: 'Which files',
      selectedIndex: chosen,
      onChanged: set,
      tabs: const [Text('Recent'), Text('Shared')],
    ),
    rows: [
      for (final (name, meta) in _sets[_keys[chosen]]!)
        Fluent2ListItem(
          icon: Fluent2Icon(Fluent2Icons.document),
          title: Text(name),
          subtitle: Text(meta),
          onTap: () {},
        ),
    ],
  ),
);

const _keys = ['recent', 'shared'];

const Map<String, List<(String, String)>> _sets = {
  'recent': [
    ('Q3 plan.docx', 'Kai Tanaka · 2h ago'),
    ('Brand guidelines.pdf', 'Mara Okafor · Yesterday'),
    ('Roadmap.pptx', 'Ines Duarte · Oct 20'),
  ],
  'shared': [
    ('Offsite budget.xlsx', 'Shared by Tomas Lindqvist'),
    ('Standup notes', 'Shared by Priya Raman'),
  ],
};

Widget kitSpecimenListSectionMeetings() => Fluent2ListSection(
  title: Text('Today'),
  aside: Text('3 meetings'),
  action: Fluent2SectionHeader.link('See all', onPressed: () {}),
  asCard: false,
  rows: [
    Fluent2ListItem(
      icon: Fluent2Icon(Fluent2Icons.video),
      title: Text('Standup'),
      subtitle: Text('09:30 · 15 min'),
      onTap: () {},
    ),
    Fluent2ListItem(
      icon: Fluent2Icon(Fluent2Icons.calendarLtr),
      title: Text('Roadmap review'),
      subtitle: Text('14:00 · Video call'),
      onTap: () {},
    ),
    Fluent2ListItem(
      icon: Fluent2Icon(Fluent2Icons.people),
      title: Text('Design crit'),
      subtitle: Text('16:00 · Room 2'),
      onTap: () {},
    ),
  ],
);
