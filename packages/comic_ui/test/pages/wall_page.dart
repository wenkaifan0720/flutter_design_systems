// A collection, and finding something in it. The star is `ComicMarkPanel` in a `ComicTier` that makes a strip on a phone: a wall of
// things, each a panel of a comic. A search and `ComicChip`s stand first, and `ComicPictureCard`s hold whatever has a picture. One
// tier leans (`slanted`), once on the page. Copy it for a gallery, a shelf or search results.
import 'package:comic_ui/comic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../example/lib/demo_art.dart';

class WallPage extends StatefulWidget {
  const WallPage({super.key});

  @override
  State<WallPage> createState() => _WallPageState();
}

class _WallPageState extends State<WallPage> {
  var _kind = 'All';

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return ComicScaffold(
      topBar: const ComicAppBar(),
      body: ComicSections(
        children: [
          ComicPanel(
            caption: const Text('Find something'),
            captionIcon: const Icon(LucideIcons.search),
            child: ComicColumn(
              gap: 10,
              children: [
                const ComicTextField(
                  hintText: 'Search the wall',
                  leading: Icon(LucideIcons.search, size: 18),
                ),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final kind in const ['All', 'Out', 'In', 'Away'])
                      ComicChip(
                        Text(kind),
                        selected: kind == _kind,
                        onPressed: () => setState(() => _kind = kind),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const ComicSectionHeader(Text('This month'), note: Text('3 things')),
          const ComicTier(
            spans: [4, 5, 3],
            phone: ComicTierLayout.strip,
            children: [
              ComicMarkPanel(
                date: 'Sun 8',
                leading: ComicMark(ComicMarks.mug),
                sfx: 'Munch!',
                title: 'A late breakfast',
                words: 'Two plates. Both for one.',
              ),
              ComicMarkPanel(
                date: 'Sat 7',
                leading: ComicMark(ComicMarks.dice),
                background: 2,
                sfx: 'Clack!',
                title: 'A game night',
                words: 'Nine hours, one champion.',
              ),
              ComicMarkPanel(
                date: 'Sun 1',
                leading: ComicMark(ComicMarks.pumpkin),
                background: 3,
                sfx: 'Scoop!',
                title: 'A bit of carving',
                words: 'Six tries at one face.',
              ),
            ],
          ),
          const ComicSectionHeader(Text('Last month'), note: Text('2 things')),
          const ComicTier(
            slanted: true,
            phone: ComicTierLayout.strip,
            children: [
              ComicMarkPanel(
                date: '21–23',
                leading: ComicMark(ComicMarks.tent, onNight: true),
                background: 4,
                sfx: 'Snap!',
                title: 'A night outdoors',
                words: 'Slept under the stars anyway.',
              ),
              ComicMarkPanel(
                date: 'Sat 25',
                leading: ComicMark(ComicMarks.guitar),
                background: 3,
                sfx: 'Boom boom',
                title: 'A loud evening',
                words: 'Front row, all of us.',
              ),
            ],
          ),
          const ComicSectionHeader(
            Text('With pictures'),
            note: Text('3 things'),
          ),
          ComicTier(
            phone: ComicTierLayout.strip,
            children: [
              ComicPictureCard(
                image: const AssetImage('wall-1'),
                title: const Text('The first one'),
                subtitle: const Text('Saved in June'),
                trailing: const ComicTag(Text('New')),
                onPressed: () {},
              ),
              ComicPictureCard(
                image: const AssetImage('wall-2'),
                title: const Text('The second one'),
                subtitle: const Text('Saved in May'),
                onPressed: () {},
              ),
              ComicPictureCard(
                image: const AssetImage('wall-3'),
                title: const Text('The third one'),
                subtitle: const Text('Saved in April'),
                onPressed: () {},
              ),
            ],
          ),
          Text('That\'s everything so far.', style: t.type.small),
        ],
      ),
    );
  }
}
