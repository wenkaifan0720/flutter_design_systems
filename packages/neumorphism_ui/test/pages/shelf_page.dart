// A shelf of things with pictures. Star: NeumorphicPictureCard in a NeumorphicGridOf: a picture in a pressed well, its words on the raised slab under it,
// latches to narrow it. A piece with no photograph is drawn by its glyph on a raised cap, not left a hole; one keeps its slot to show the missing
// state, the look's mark in the same well, dark at night. Copy it for a catalogue, a library, a set of places.
import 'package:neumorphism_ui/neumorphism_ui.dart';
// ignore: unnecessary_import
import 'package:neumorphism_ui/src/neumorphism/helpers/part_layout.dart';

// A slot, or the piece's glyph when it has no photograph.
const _items = <(String?, IconData?, String, String, String)>[
  (null, NeumorphicGlyphs.lamp, 'A first piece', 'A short line', '€48'),
  (
    null,
    NeumorphicGlyphs.armchair,
    'A second piece with a longer name',
    'A short line',
    '€62',
  ),
  (
    'third',
    null,
    'A third piece',
    'A longer line about where it is from',
    '€30',
  ),
  (null, NeumorphicGlyphs.clock3, 'A fourth piece', 'A short line', '€115'),
  (null, NeumorphicGlyphs.flower2, 'A fifth piece', 'A short line', '€27'),
  (null, NeumorphicGlyphs.bookOpen, 'A sixth piece', 'A short line', '€74'),
];
const _saved = [
  NeumorphicGlyphs.coffee,
  NeumorphicGlyphs.gem,
  NeumorphicGlyphs.watch,
];

class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    const head = NeumorphicPageHead(
      title: Text('The shelf'),
      subtitle: Text('24 pieces, 6 new'),
    );
    final narrow = NeumorphicLatchGroup(
      options: const [
        NeumorphicLatch(label: Text('All')),
        NeumorphicLatch(label: Text('New')),
        NeumorphicLatch(label: Text('Saved')),
      ],
      value: 'All',
      onChanged: (_) {},
    );
    return NeumorphicScaffold(
      rail: const [
        NeumorphicRailSet(
          label: Text('Kinds'),
          gap: 4,
          children: [
            NeumorphicRailLink(
              label: Text('All'),
              figure: Text('24'),
              selected: true,
            ),
            NeumorphicRailLink(label: Text('A first kind'), figure: Text('12')),
            NeumorphicRailLink(label: Text('A second kind'), figure: Text('8')),
            NeumorphicRailLink(label: Text('A third kind'), figure: Text('4')),
          ],
        ),
      ],
      actions: [
        NeumorphicRoundButton(
          const Icon(NeumorphicGlyphs.search),
          semanticLabel: 'Search',
          onPressed: () {},
        ),
      ],
      body: NeumorphicSections(
        children: [
          if (t.desk)
            NeumorphicRow(
              spans: const [7, 5],
              children: [
                head,
                Align(alignment: Alignment.bottomCenter, child: narrow),
              ],
            )
          else
            NeumorphicColumn(gap: 14, children: [head, narrow]),
          NeumorphicGridOf(
            columns: t.desk ? 3 : 2,
            gap: t.desk ? 28 : 14,
            runGap: t.desk ? 28 : 14,
            children: [
              for (final (slot, glyph, title, meta, figure) in _items)
                NeumorphicPictureCard(
                  slotId: slot,
                  glyph: Icon(glyph),
                  title: Text(title),
                  subtitle: Text(meta),
                  figure: Text(figure),
                  onPressed: () {},
                ),
            ],
          ),
          const NeumorphicSectionHeader(
            title: Text('Saved'),
            subtitle: Text('3'),
          ),
          NeumorphicList(
            children: [
              for (var i = 0; i < 3; i++)
                NeumorphicListTile(
                  isFirst: i == 0,
                  leading: NeumorphicMedia(
                    glyph: Icon(_saved[i]),
                    aspect: 1,
                    width: 56,
                    semanticLabel: 'A saved piece',
                  ),
                  title: Text('A saved piece ${i + 1}'),
                  note: const Text('Kept this week'),
                  trailing: const NeumorphicStatus(label: Text('€40')),
                  onPressed: () {},
                ),
            ],
          ),
        ],
      ),
    );
  }
}
