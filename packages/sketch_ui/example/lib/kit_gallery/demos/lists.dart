import 'package:material_ui/material_ui.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import '../shelf/data.dart';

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
  Widget build(BuildContext context) => SketchListGroup(
    header: 'Rows',
    footer: 'Straight hairlines between rows: the hand draws frames, not the rules between data.',
    children: [
      SketchListTile(
        leading: const Icon(LucideIcons.bookOpen),
        title: const Text('The Salt Orchard'),
        subtitle: const Text('Mira Okafor'),
        trailing: const SketchTag(label: 'Reading', tone: SketchTone.info),
        onTap: () {},
      ),
      SketchListTile(
        leading: const Icon(LucideIcons.arrowUpDown),
        title: const Text('Sort books by'),
        value: 'Title',
        onTap: () {},
      ),
      SketchSwitchListTile(
        title: const Text('Evening reminder'),
        value: _on,
        onChanged: (v) => setState(() => _on = v),
      ),
      const SketchListTile(title: Text('Version'), value: '0.1.0'),
    ],
  );
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    final t = SketchTheme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SketchSectionHeader('Cards'),
        SketchCard(
          child: Text('A card: a box drawn round raised paper.', style: t.body),
        ),
        const SizedBox(height: SketchSpacing.medium),
        SketchCard(
          featured: true,
          onTap: () {},
          semanticLabel: 'Featured',
          child: Text(
            'Featured, and a key: drawn twice in a darker pencil.',
            style: t.body,
          ),
        ),
        const SizedBox(height: SketchSpacing.medium),
        // Shelf's own figures, from its one log, as its Overview shows them.
        Row(
          children: [
            Expanded(
              child: SketchStat(
                value:
                    '${shelfLog.yearFinished(shelfBooks.where((b) => b.status == ShelfStatus.finished).length)}',
                label: 'Books this year',
              ),
            ),
            const SizedBox(width: SketchSpacing.medium),
            Expanded(
              child: SketchStat(
                value: '${shelfLog.weekTotal}',
                label: 'Pages this week',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
