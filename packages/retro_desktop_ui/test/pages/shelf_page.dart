// A shelf of things to look at: filters in the toolbar, then pictures with a figure on each, two across on a phone and three on
// a desktop, with the folders beside them. Its star is RetroDesktopPictureCard, which takes the media slot; a picture still missing
// at night stays dark with the look's mark. Copy it for a catalogue, a menu, listings, search results.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../example/lib/demo_art.dart';

class ShelfPage extends StatelessWidget {
  const ShelfPage({super.key, this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('All things')),
      body: RetroDesktopDesktop(
        active: 'All things',
        tiles: [
          RetroDesktopWindowColumn(
            span: 3,
            windows: [
              RetroDesktopWindow(
                title: const Text('Kinds'),
                icon: const Icon(LucideIcons.folder),
                info: const Text('6 kinds'),
                child: RetroDesktopFolderGrid(
                  items: [
                    RetroDesktopFolder(
                      'First kind',
                      icon: const Icon(LucideIcons.star),
                      subtitle: '6 things',
                      selected: true,
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: true,
                        icon: Icon(LucideIcons.star),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Second kind',
                      icon: const Icon(LucideIcons.bookOpen),
                      subtitle: '4 things',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.bookOpen),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Third kind',
                      icon: const Icon(LucideIcons.house),
                      subtitle: '2 things',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.house),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Fourth kind',
                      icon: const Icon(LucideIcons.mail),
                      subtitle: '5 things',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.mail),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Fifth kind',
                      icon: const Icon(LucideIcons.pencil),
                      subtitle: '3 things',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.pencil),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Sixth kind',
                      icon: const Icon(LucideIcons.hammer),
                      subtitle: '1 thing',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.hammer),
                      ),
                    ),
                  ],
                ),
              ),
              const RetroDesktopWindow(
                title: Text('This shelf'),
                child: RetroDesktopDescriptionList([
                  RetroDesktopFact('Things', '21'),
                  RetroDesktopFact('Kept', '4'),
                  RetroDesktopFact('Added', 'Monday'),
                ], leaders: true),
              ),
              RetroDesktopWindow(
                title: const Text('Looked at'),
                icon: const Icon(LucideIcons.history),
                child: RetroDesktopWell(
                  child: RetroDesktopList(
                    share: true,
                    children: [
                      RetroDesktopListTile(
                        title: const Text('The fourth thing'),
                        subtitle: const Text('Today'),
                        onPressed: onOpen,
                      ),
                      RetroDesktopListTile(
                        title: const Text('The second thing'),
                        subtitle: const Text('Yesterday'),
                        onPressed: onOpen,
                      ),
                      RetroDesktopListTile(
                        title: const Text('The first thing'),
                        subtitle: const Text('Monday'),
                        onPressed: onOpen,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 9,
            windows: [
              RetroDesktopWindow(
                title: const Text('All things'),
                icon: const Icon(LucideIcons.layoutGrid),
                info: const Text('6 of 12'),
                status: const [Text('Sorted by name')],
                toolbar: RetroDesktopToolbar(
                  children: [
                    RetroDesktopChip(
                      const Text('All'),
                      onPressed: onOpen,
                      selected: true,
                    ),
                    RetroDesktopChip(const Text('New'), onPressed: onOpen),
                    RetroDesktopChip(const Text('Kept'), onPressed: onOpen),
                  ],
                ),
                child: RetroDesktopGridOf(
                  columns: t.desk ? 3 : 2,
                  gap: 12,
                  runGap: 12,
                  children: [
                    RetroDesktopPictureCard(
                      art: const RetroDesktopObjectArt(
                        RetroDesktopObject.folder,
                      ),
                      title: const Text('The first thing'),
                      subtitle: const Text('First kind'),
                      figure: const Text('12'),
                      onPressed: onOpen,
                    ),
                    RetroDesktopPictureCard(
                      art: const RetroDesktopObjectArt(RetroDesktopObject.text),
                      title: const Text('The second thing'),
                      subtitle: const Text('First kind'),
                      figure: const Text('40'),
                      onPressed: onOpen,
                    ),
                    RetroDesktopPictureCard(
                      art: const RetroDesktopObjectArt(RetroDesktopObject.disk),
                      title: const Text('The third thing'),
                      subtitle: const Text('Second kind'),
                      figure: const Text('8'),
                      onPressed: onOpen,
                    ),
                    RetroDesktopPictureCard(
                      art: const RetroDesktopObjectArt(
                        RetroDesktopObject.table,
                      ),
                      title: const Text('The fourth thing'),
                      subtitle: const Text('Second kind'),
                      figure: const Text('26'),
                      onPressed: onOpen,
                    ),
                    RetroDesktopPictureCard(
                      art: const RetroDesktopObjectArt(
                        RetroDesktopObject.floppy,
                      ),
                      title: const Text('The fifth thing'),
                      subtitle: const Text('Third kind'),
                      figure: const Text('3'),
                      onPressed: onOpen,
                    ),
                    RetroDesktopPictureCard(
                      slotId: 'shelf-f',
                      title: const Text('The sixth thing'),
                      subtitle: const Text('Third kind'),
                      figure: const Text('17'),
                      onPressed: onOpen,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
