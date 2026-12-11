import 'package:carbon_ui/carbon_ui.dart';

import '../kit.dart';

/// Rows in a group, section heads, cards and figures.
Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Lists and cards',
  sections: const [_Rows(), _Cards()],
);

class _Rows extends StatefulWidget {
  const _Rows();

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  bool _on = true;

  @override
  Widget build(BuildContext context) => CarbonListGroup(
    header: Text('Rows'),
    footer: Text('Hairlines between rows; a row is 56 high at least.'),
    children: [
      CarbonListTile(
        leading: const CarbonIcon(CarbonIcons.book),
        title: const Text('The Salt Orchard'),
        subtitle: const Text('Mira Okafor'),
        trailing: const CarbonTag(
          label: Text('Reading'),
          tone: CarbonTone.info,
        ),
        onTap: () {},
      ),
      CarbonListTile(
        leading: const CarbonIcon(CarbonIcons.arrowsVertical),
        title: const Text('Sort books by'),
        value: 'Title',
        onTap: () {},
      ),
      CarbonSwitchListTile(
        title: const Text('Evening reminder'),
        value: _on,
        onChanged: (v) => setState(() => _on = v),
      ),
      const CarbonListTile(title: Text('Version'), value: '0.1.0'),
    ],
  );
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    final t = CarbonTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CarbonSectionHeader(Text('Cards')),
        CarbonCard(
          child: Text(
            "A tile: Carbon's layer-01, no border, no shadow.",
            style: t.body01,
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing04),
        CarbonCard(
          featured: true,
          onTap: () {},
          semanticLabel: 'Featured',
          child: Text(
            'Featured, and a key: a 2 px rule in the ink along its top.',
            style: t.body01,
          ),
        ),
        const SizedBox(height: CarbonSpacing.spacing04),
        // Shelf's own figures, as its Overview shows them.
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: CarbonStat(
                value: Text('14'),
                label: Text('Books this year'),
              ),
            ),
            const SizedBox(width: CarbonSpacing.spacing04),
            Expanded(
              child: CarbonStat(
                value: Text('158'),
                label: Text('Pages this week'),
                change: '12%',
                trend: RawStatTrend.up,
                comparison: 'vs last week',
              ),
            ),
          ],
        ),
        const SizedBox(height: CarbonSpacing.spacing07),
        const CarbonSectionHeader(Text('Messages')),
        CarbonMessageBubble(
          side: RawChatSide.incoming,
          text: 'Have you started the new Le Guin?',
          sender: 'Ana',
          time: DateTime(2026, 12, 10, 17, 58),
        ),
        CarbonMessageBubble(
          side: RawChatSide.outgoing,
          text: 'Two chapters in.',
          position: RawChatRunPosition.first,
          time: DateTime(2026, 12, 10, 18, 2),
          status: RawChatStatus.read,
        ),
        CarbonMessageBubble(
          side: RawChatSide.outgoing,
          text: 'Lending it to you after.',
          position: RawChatRunPosition.last,
          time: DateTime(2026, 12, 10, 18, 3),
          status: RawChatStatus.failed,
          onRetry: () {},
        ),
      ],
    );
  }
}
