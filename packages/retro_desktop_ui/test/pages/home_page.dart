// The look's home, and the only page that keeps its star whole on a phone: a day tile, what's left of the day and its tasks,
// in the one active window, with the month, the recent list and the folders tiled beside it. Its star is RetroDesktopHeroHeader on a
// RetroDesktopDayTile, in folder tabs. Copy it for the one screen a person opens to see where everything stands.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

// The demo art is the example's; a test or page that draws it reads it from there.
// ignore: avoid_relative_lib_imports
import '../../example/lib/demo_art.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return RetroDesktopScaffold(
      initials: 'YN',
      utility: const [
        RetroDesktopUtility(
          'Saved 09:18',
          icon: Icon(LucideIcons.cloudCheck),
          highlighted: true,
        ),
        RetroDesktopUtility('Wed 09:20'),
      ],
      appBar: const RetroDesktopAppBar(title: Text('Today')),
      body: RetroDesktopDesktop(
        active: 'Today',
        whole: true,
        marks: const RetroDesktopDeskMarks(
          marks: [
            (RetroDesktopDeskMark.disk, 'Your files'),
            (RetroDesktopDeskMark.floppy, 'Backups'),
            (RetroDesktopDeskMark.bin, 'Bin'),
          ],
        ),
        strip: const RetroDesktopDeskStrip(
          items: [
            RetroDesktopStripItem(
              'Saved 09:18',
              icon: Icon(LucideIcons.cloudCheck),
              highlighted: true,
            ),
            RetroDesktopStripItem('Laptop', icon: Icon(LucideIcons.laptop)),
            RetroDesktopStripItem('Phone', icon: Icon(LucideIcons.smartphone)),
          ],
        ),
        tiles: [
          RetroDesktopWindowColumn(
            span: 3,
            windows: [
              RetroDesktopWindow(
                title: const Text('Folders'),
                icon: const Icon(LucideIcons.folder),
                info: const Text('6 items'),
                infoEnd: const Text('18 open'),
                child: RetroDesktopFolderGrid(
                  items: [
                    RetroDesktopFolder(
                      'First folder',
                      icon: const Icon(LucideIcons.star),
                      subtitle: '12 items',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.star),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Second folder',
                      icon: const Icon(LucideIcons.hammer),
                      subtitle: '9 items',
                      selected: true,
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: true,
                        icon: Icon(LucideIcons.hammer),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Third folder',
                      icon: const Icon(LucideIcons.mail),
                      subtitle: '7 items',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.mail),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Fourth folder',
                      icon: const Icon(LucideIcons.bookOpen),
                      subtitle: '5 items',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.bookOpen),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Fifth folder',
                      icon: const Icon(LucideIcons.house),
                      subtitle: '4 items',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.house),
                      ),
                    ),
                    RetroDesktopFolder(
                      'Sixth folder',
                      icon: const Icon(LucideIcons.pencil),
                      subtitle: '3 items',
                      onPressed: onOpen,
                      art: const RetroDesktopFolderArt(
                        selected: false,
                        icon: Icon(LucideIcons.pencil),
                      ),
                    ),
                  ],
                ),
              ),
              RetroDesktopWindow(
                title: const Text('Storage'),
                child: RetroDesktopSections(
                  children: [
                    const RetroDesktopSectionHeader(
                      Text('Your files'),
                      subtitle: Text('All changes saved'),
                      leading: RetroDesktopDeskArt(
                        RetroDesktopDeskMark.disk,
                        size: 40,
                      ),
                    ),
                    const RetroDesktopGaugeBlock(
                      value: '1.4 GB',
                      of: 'of 5 GB',
                      share: .28,
                      endLabel: Text('28%'),
                      footStart: Text('Used'),
                      footEnd: Text('3.6 GB free'),
                    ),
                    if (t.desk) const RetroDesktopDivider.etched(),
                    if (t.desk)
                      const RetroDesktopTreeBars(
                        rows: [
                          RetroDesktopTreeRow('Pictures', '820 MB', share: .6),
                          RetroDesktopTreeRow('Papers', '410 MB', share: .3),
                          RetroDesktopTreeRow('Other', '140 MB', share: .1),
                        ],
                        totalName: Text('Total'),
                        total: '1,370 MB',
                      ),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 5,
            windows: [
              RetroDesktopWindow(
                title: const Text('Today'),
                icon: const Icon(LucideIcons.calendarCheck),
                status: const [Text('5 open'), Text('2 done this week')],
                padding: EdgeInsets.zero,
                toolbar: RetroDesktopToolbar(
                  children: [
                    const Expanded(
                      child: RetroDesktopTextField(
                        hintText: 'Search everything',
                        leading: Icon(LucideIcons.search),
                        trailing: RetroDesktopKbd('Ctrl K'),
                      ),
                    ),
                    RetroDesktopButton(
                      const Text('New'),
                      isDefaultAction: true,
                      icon: const Icon(LucideIcons.plus),
                      iconOnPhone: true,
                      onPressed: onOpen,
                    ),
                  ],
                ),
                child: RetroDesktopColumn(
                  children: [
                    const RetroDesktopHeroHeader(
                      object: RetroDesktopDayTile(
                        month: Text('MAR'),
                        year: '2026',
                        day: '14',
                        weekday: Text('Saturday'),
                      ),
                      eyebrow: Text('Good morning'),
                      title: Text('3 left today'),
                      progress: .4,
                      progressLabel: '2 of 5 done',
                      flag: '1 overdue',
                      flagNote: 'since Thursday',
                      stats: [
                        ('Open', '18', null),
                        ('This week', '4', null),
                        ('Next up', '14:00', null),
                      ],
                    ),
                    RetroDesktopGrow(
                      child: RetroDesktopTabBar(
                        tabs: const [
                          Text('Today'),
                          Text('Soon'),
                          Text('Later'),
                        ],
                        onChanged: (_) {},
                        selectedIndex: 0,
                        counts: const ['3', '4', '5'],
                        child: RetroDesktopWell(
                          child: RetroDesktopList(
                            share: true,
                            children: [
                              RetroDesktopTaskRow(
                                title: const Text('The first thing to do'),
                                overdue: '1 day late',
                                subtitle: const Text('First folder'),
                                priority: 1,
                                onChanged: (_) {},
                                onPressed: onOpen,
                              ),
                              RetroDesktopTaskRow(
                                title: const Text('The next thing to do'),
                                bell: true,
                                time: const Text('14:00'),
                                subtitle: const Text('Second folder'),
                                priority: 1,
                                selected: true,
                                onChanged: (_) {},
                                onPressed: onOpen,
                              ),
                              RetroDesktopTaskRow(
                                title: const Text('Something for the evening'),
                                time: const Text('19:00'),
                                subtitle: const Text('Third folder'),
                                priority: 2,
                                onChanged: (_) {},
                                onPressed: onOpen,
                              ),
                              RetroDesktopTaskRow(
                                title: const Text('Any time before bed'),
                                flexibleTime: 'any time',
                                subtitle: const Text('Fourth folder'),
                                priority: 3,
                                onChanged: (_) {},
                                onPressed: onOpen,
                              ),
                              RetroDesktopTaskRow(
                                title: const Text('Done this morning'),
                                subtitle: const Text('Done 09:05'),
                                priority: 3,
                                value: true,
                                onChanged: (_) {},
                                onPressed: onOpen,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              RetroDesktopWindowShade(
                title: const Text('Inbox · 4 new'),
                icon: const Icon(LucideIcons.inbox),
                onPressed: onOpen,
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 4,
            windows: [
              RetroDesktopWindow(
                title: const Text('Calendar'),
                icon: const Icon(LucideIcons.calendarDays),
                status: const [Text('*14* dated · 9 open')],
                padding: EdgeInsets.zero,
                child: RetroDesktopColumn(
                  children: [
                    RetroDesktopMonthHead(
                      const Text('March 2026'),
                      onPrevious: () {},
                      onToday: () {},
                      onNext: () {},
                    ),
                    const RetroDesktopMonthGrid(
                      year: 2026,
                      month: 3,
                      today: 14,
                      days: {
                        3: RetroDesktopDayMarks(completed: 2),
                        11: RetroDesktopDayMarks(remaining: 1, overdue: true),
                        14: RetroDesktopDayMarks(remaining: 3, completed: 2),
                        16: RetroDesktopDayMarks(remaining: 1),
                        24: RetroDesktopDayMarks(remaining: 2),
                      },
                    ),
                  ],
                ),
              ),
              RetroDesktopWindow(
                title: const Text('Recent'),
                icon: const Icon(LucideIcons.fileText),
                info: const Text('4 of 40'),
                infoEnd: const Text('1 pinned'),
                child: RetroDesktopListTable(
                  total: 40,
                  columns: const [
                    RetroDesktopListTableColumn('Name'),
                    RetroDesktopListTableColumn(
                      'Edited',
                      width: 100,
                      sorted: true,
                    ),
                  ],
                  rows: [
                    RetroDesktopListTableRow(
                      title: 'A pinned item',
                      subtitle: 'First folder',
                      icon: const Icon(LucideIcons.pin),
                      selected: true,
                      cells: const [('Pinned', null)],
                      onPressed: onOpen,
                    ),
                    RetroDesktopListTableRow(
                      title: 'The one from this morning',
                      subtitle: 'Second folder',
                      cells: const [('09:14', 'today')],
                      onPressed: onOpen,
                    ),
                    RetroDesktopListTableRow(
                      title: 'Something from yesterday',
                      subtitle: 'Third folder',
                      cells: const [('18:05', 'yesterday')],
                      onPressed: onOpen,
                    ),
                    RetroDesktopListTableRow(
                      title: 'One from earlier this week',
                      subtitle: 'First folder',
                      cells: const [('16:30', 'Thursday')],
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
