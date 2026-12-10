import 'package:sketch_ui/sketch_ui.dart';

import '../kit.dart';
import '../shelf/data.dart';

/// Rows in a group, section heads, cards and figures.
Widget kitListsDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Lists and cards',
  sections: const [_Rows(), _Questions(), _Cards()],
);

class _Questions extends StatelessWidget {
  const _Questions();

  @override
  Widget build(BuildContext context) => const KitSection(
    title: 'An accordion',
    note: 'One open at a time; Up and Down move between the headings.',
    children: [
      SketchAccordion<String>(
        multiple: false,
        initiallyExpanded: {'lend'},
        children: [
          SketchDisclosure(
            value: 'lend',
            title: Text('How long can I keep a book?'),
            child: Text('Three weeks, and three more if no one is waiting.'),
          ),
          SketchDisclosure(
            value: 'late',
            title: Text('What if it comes back late?'),
            child: Text('Nothing: a note goes on the card.'),
          ),
        ],
      ),
    ],
  );
}

class _Rows extends StatefulWidget {
  const _Rows();

  @override
  State<_Rows> createState() => _RowsState();
}

class _RowsState extends State<_Rows> {
  bool _on = true;

  @override
  Widget build(BuildContext context) => SketchListGroup(
    header: Text('Rows'),
    footer: Text(
      'Light hand hairlines between rows: every line the pencil draws.',
    ),
    children: [
      SketchListTile(
        leading: const SketchIcon(SketchIcons.bookOpen),
        title: const Text('The Salt Orchard'),
        subtitle: const Text('Mira Okafor'),
        trailing: const SketchTag(
          label: Text('Reading'),
          tone: SketchTone.info,
        ),
        onTap: () {},
      ),
      SketchListTile(
        leading: const SketchIcon(SketchIcons.arrowUpDown),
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
        const SketchSectionHeader(Text('Cards')),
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
                value: Text(
                  '${shelfLog.yearFinished(shelfBooks.where((b) => b.status == ShelfStatus.finished).length)}',
                ),
                label: Text('Books this year'),
              ),
            ),
            const SizedBox(width: SketchSpacing.medium),
            Expanded(
              child: SketchStat(
                value: Text('${shelfLog.weekTotal}'),
                label: Text('Pages this week'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
