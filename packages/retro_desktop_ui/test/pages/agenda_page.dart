// A day to work through. Its star is the task list under RetroDesktopHeroHeader with a RetroDesktopDayTile, in an active window with
// everything else beside it. Copy it for a list of things to do today: errands, doses, a shift, a run sheet.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AgendaPage extends StatelessWidget {
  const AgendaPage({super.key, this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('Today')),
      body: RetroDesktopDesktop(
        active: 'Today',
        tiles: [
          RetroDesktopWindowColumn(
            span: 8,
            windows: [
              RetroDesktopWindow(
                title: const Text('Today'),
                icon: const Icon(LucideIcons.calendarCheck),
                status: const [Text('5 open'), Text('2 done')],
                padding: EdgeInsets.zero,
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
                    ),
                    RetroDesktopGrow(
                      child: RetroDesktopWell(
                        child: RetroDesktopList(
                          share: true,
                          children: [
                            RetroDesktopTaskRow(
                              title: const Text('Confirm the first thing'),
                              subtitle: const Text(
                                'Before 15:00, it needs a yes',
                              ),
                              time: const Text('15:00'),
                              bell: true,
                              priority: 1,
                              selected: true,
                              onChanged: (_) {},
                              onPressed: onOpen,
                            ),
                            RetroDesktopTaskRow(
                              title: const Text('Choose the second thing'),
                              subtitle: const Text('Two to pick from'),
                              time: const Text('19:00'),
                              priority: 2,
                              onChanged: (_) {},
                            ),
                            RetroDesktopTaskRow(
                              title: const Text('Settle the third thing'),
                              subtitle: const Text('Any time today'),
                              flexibleTime: 'any time',
                              priority: 3,
                              onChanged: (_) {},
                            ),
                            RetroDesktopTaskRow(
                              title: const Text('Done before breakfast'),
                              subtitle: const Text('Done 08:10'),
                              priority: 2,
                              value: true,
                              onChanged: (_) {},
                            ),
                            RetroDesktopTaskRow(
                              title: const Text('Also done this morning'),
                              subtitle: const Text('Done 09:05'),
                              priority: 3,
                              value: true,
                              onChanged: (_) {},
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 4,
            windows: [
              const RetroDesktopWindow(
                title: Text('This week'),
                icon: Icon(LucideIcons.calendarDays),
                child: RetroDesktopDescriptionList([
                  RetroDesktopFact('Open', '12'),
                  RetroDesktopFact('Done', '4'),
                  RetroDesktopFact('Next', 'Monday 09:00'),
                ], leaders: true),
              ),
              RetroDesktopWindow(
                title: const Text('Waiting on'),
                icon: const Icon(LucideIcons.hourglass),
                info: const Text('3 people'),
                child: RetroDesktopWell(
                  child: RetroDesktopList(
                    share: true,
                    children: [
                      RetroDesktopListTile(
                        title: const Text('A reply from the first person'),
                        subtitle: const Text('Asked on Monday'),
                        leading: const RetroDesktopMonogram('AB'),
                        onPressed: onOpen,
                      ),
                      RetroDesktopListTile(
                        title: const Text('A signature from the second'),
                        subtitle: const Text('Asked on Tuesday'),
                        leading: const RetroDesktopMonogram('CD'),
                        onPressed: onOpen,
                      ),
                      RetroDesktopListTile(
                        title: const Text('A date from the third'),
                        subtitle: const Text('Asked yesterday'),
                        leading: const RetroDesktopMonogram('EF'),
                        onPressed: onOpen,
                      ),
                    ],
                  ),
                ),
              ),
              const RetroDesktopWindowShade(
                title: Text('Someday, 9 things'),
                icon: Icon(LucideIcons.archive),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
