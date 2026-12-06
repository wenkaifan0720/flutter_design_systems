// The star is `ComicListTile` under a compact `ComicSplash`: what's waiting on someone, then a day in `ComicTimedRow`s. Copy it
// for a day, an inbox of asks, a list of things to confirm.
import 'package:comic_ui/comic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../example/lib/demo_art.dart';

class AgendaPage extends StatelessWidget {
  const AgendaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ComicScaffold(
      topBar: const ComicAppBar(),
      body: ComicSections(
        children: [
          ComicTier(
            spans: const [8, 4],
            phone: ComicTierLayout.stack,
            children: [
              const ComicPanelStack(
                children: [
                  ComicSplash(
                    compact: true,
                    layout: ComicSplashLayout.titleHigh,
                    title: 'Five things\ntoday',
                    caption: 'Wednesday the 11th',
                    captionIcon: Icon(LucideIcons.sun),
                    burst: ComicCoverBurst('2', over: 'Only', under: 'to do!'),
                    figure: Center(child: ComicMark(ComicMarks.mug, size: 150)),
                    heroSize: 72,
                  ),
                ],
              ),
              ComicPanel(
                caption: const Text('Waiting on you'),
                captionIcon: const Icon(LucideIcons.bell),
                captionTone: ComicSpeaker.currentUser,
                child: ComicList(
                  children: [
                    ComicListTile(
                      isFirst: true,
                      title: const Text('Say yes to the first thing'),
                      subtitle: const Text('Before 15:00, it needs a yes'),
                      action: ComicButton(
                        size: ComicButtonSize.small,
                        onPressed: () {},
                        child: const Text('Confirm'),
                      ),
                    ),
                    ComicListTile(
                      title: const Text('Sign the long form'),
                      subtitle: const Text('Two minutes'),
                      leading: const ComicPerson(initials: 'AC'),
                      action: ComicButton(
                        size: ComicButtonSize.small,
                        onPressed: () {},
                        child: const Text('Sign'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const ComicSectionHeader(
            Text('The rest of today'),
            note: Text('3 more'),
          ),
          const ComicTier(
            phone: ComicTierLayout.stack,
            children: [
              ComicChapterPanel(
                caption: 'This morning',
                title: 'Getting going',
                art: ComicArtBand(
                  leading: ComicMark(ComicMarks.mug),
                  markSize: 90,
                ),
                children: [
                  ComicTimedRow(
                    Text('09:30'),
                    title: Text('The early thing'),
                    subtitle: Text('Room 2'),
                    isFirst: true,
                    inset: 14,
                  ),
                  ComicTimedRow(
                    Text('11:00'),
                    title: Text('A call'),
                    subtitle: Text('Twenty minutes'),
                    inset: 14,
                  ),
                ],
              ),
              ComicChapterPanel(
                caption: 'This afternoon',
                title: 'The main event',
                art: ComicArtBand(
                  background: 2,
                  leading: ComicMark(ComicMarks.clapper),
                  markSize: 90,
                ),
                children: [
                  ComicTimedRow(
                    Text('14:00'),
                    title: Text('The one that matters'),
                    subtitle: Text('Main room'),
                    isFirst: true,
                    selected: true,
                    inset: 14,
                  ),
                  ComicTimedRow(
                    Text('16:30'),
                    title: Text('Wrap up'),
                    inset: 14,
                  ),
                ],
              ),
              ComicChapterPanel(
                caption: 'Tonight',
                title: 'And home',
                art: ComicArtBand(
                  background: 4,
                  leading: ComicMark(ComicMarks.moon, onNight: true),
                  markSize: 90,
                ),
                children: [
                  ComicTimedRow(
                    Text('19:00'),
                    title: Text('Supper, with someone'),
                    isFirst: true,
                    inset: 14,
                  ),
                  ComicTimedRow(
                    Text('21:30'),
                    title: Text('Nothing at all'),
                    subtitle: Text('On purpose'),
                    inset: 14,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
