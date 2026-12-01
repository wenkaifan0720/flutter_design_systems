/// One screen that carries Comic's signature, for trying a preset on: a panel grid in the screen, a balloon and a
/// caption, a progress bar and a chart, tabs and chips, a list with a chosen row and the primary button. At a desk's
/// width it stands in three columns.
library;

import 'package:comic_ui/comic_ui.dart';

/// A page to try a preset on.
class PresetPage extends StatelessWidget {
  /// Creates a [PresetPage].
  const PresetPage({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => _page(context, box.maxWidth >= 1000),
  );

  Widget _page(BuildContext context, bool wide) {
    final tint = ComicTheme.of(context).colors.dotTint;
    final tall = wide ? 260.0 : 132.0, low = wide ? 220.0 : 118.0;
    final story = ComicColumn(
      gap: 16,
      children: [
        ComicEqualRow(
          flex: const [3, 2],
          gap: 12,
          children: [
            ComicPanel(
              caption: const Text('Meanwhile, at the docks'),
              child: SizedBox(
                height: tall,
                child: ComicBenDay(color: tint),
              ),
            ),
            ComicPanel(
              ground: ComicPanelFill.lamp,
              child: SizedBox(
                height: tall,
                child: const Center(child: ComicPop('3')),
              ),
            ),
          ],
        ),
        ComicEqualRow(
          flex: const [2, 3],
          gap: 12,
          children: [
            ComicPanel(
              ground: ComicPanelFill.inset,
              padding: EdgeInsets.zero,
              child: SizedBox(
                height: low,
                child: ComicBenDay(color: tint, pitch: 6, radius: 1.6),
              ),
            ),
            ComicPanel(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: low),
                child: const Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ComicBalloon(Text('Back in five, with the map.')),
                ),
              ),
            ),
          ],
        ),
        const ComicCaption(Text('Chapter two: the long way home.')),
      ],
    );
    final reading = ComicColumn(
      gap: 16,
      children: [
        ComicTabBar(tabs: const ['Issues', 'Saved', 'Read'], onTap: (_) {}),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (words, on) in const [
              ('Action', true),
              ('Mystery', false),
              ('Romance', false),
            ])
              ComicChip.filter(Text(words), selected: on, onSelected: (_) {}),
          ],
        ),
        ComicListSection(
          children: [
            for (final (title, about, on) in const [
              ('Issue 12', 'The long way home', true),
              ('Issue 11', 'Harbour lights', false),
              ('Issue 10', 'A quiet start', false),
            ])
              ComicListTile(
                title: Text(title),
                subtitle: Text(about),
                selected: on,
                isFirst: title == 'Issue 12',
                onPressed: () {},
              ),
          ],
        ),
      ],
    );
    final numbers = ComicColumn(
      gap: 20,
      children: [
        const ComicBar(value: 4, of: 6, label: 'Pages inked', figure: '4 of 6'),
        const ComicBar(
          value: 2,
          of: 6,
          label: 'Pages lettered',
          figure: '2 of 6',
        ),
        const ComicSparkline(
          semanticLabel: 'Readers this week',
          values: [3, 5, 4, 8, 6, 9, 7, 11],
          width: 260,
          height: 72,
        ),
        ComicButton.filled(
          onPressed: () {},
          child: const Text('Read issue 12'),
        ),
        if (wide)
          const SizedBox(
            width: 170,
            height: 150,
            child: ComicBurst(number: '12'),
          ),
      ],
    );
    return ComicScaffold(
      topBar: const ComicAppBar(title: Text('Harbour Comics')),
      maxWidth: wide ? 1280 : ComicScaffold.readableWidth,
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 32,
              children: [
                Expanded(flex: 5, child: story),
                Expanded(flex: 4, child: reading),
                Expanded(flex: 3, child: numbers),
              ],
            )
          : ComicColumn(gap: 28, children: [story, reading, numbers]),
    );
  }
}
