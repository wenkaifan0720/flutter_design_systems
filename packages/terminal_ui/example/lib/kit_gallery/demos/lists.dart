/// Lists and panes: [TermPane], the frame with its title in the top line,
/// [TermListTile] rows with the chosen one in inverse video, and
/// [TermSectionHeader].
library;

import 'package:terminal_ui/terminal_ui.dart';

import '../kit.dart';
import '../kit_slipway.dart';

Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'lists & panes',
  sections: [
    kitSection(
      'a pane',
      children: [
        const TermPane(
          title: Text('atlas-api'),
          trailing: Text('production'),
          footer: Text('⏎ open'),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text('last deploy 6m ago, from fix/flaky-auth.'),
          ),
        ),
      ],
    ),
    kitSection('a list in a pane', children: [const _Runs()]),
    kitSection(
      'a pane that floats',
      children: [
        const TermPane(
          title: Text('note'),
          raised: true,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'a raised pane casts a shade a cell across, half a line down.',
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'a header',
      children: [
        const TermSectionHeader(
          title: Text('recent runs'),
          trailing: Text('7'),
        ),
      ],
    ),
  ],
);

class _Runs extends StatefulWidget {
  const _Runs();

  @override
  State<_Runs> createState() => _RunsState();
}

class _RunsState extends State<_Runs> {
  int _selected = 1481;

  @override
  Widget build(BuildContext context) => TermPane.list(
    title: Text('runs'),
    trailing: Text('4'),
    children: [
      for (final run in slipwayRuns.take(4))
        TermListTile(
          leading: StatusGlyph(run.status),
          title: Text('#${run.number} ${run.project}'),
          subtitle: Text('${run.commit} · ${run.branch}'),
          trailing: Text(run.duration),
          selected: run.number == _selected,
          onTap: () => setState(() => _selected = run.number),
        ),
      const TermListTile(
        leading: Text('–'),
        title: Text('#376 mobile-gateway'),
        subtitle: Text('archived'),
        enabled: false,
      ),
    ],
  );
}
