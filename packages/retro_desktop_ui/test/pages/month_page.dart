// A month at a glance: what falls on each day as marks you can count, this week lit, and the chosen day's list beside it. Its
// star is RetroDesktopMonthGrid in the active window. Copy it for bookings, shifts, a habit, anything on dates. A phone keeps the
// grid whole and sets the day's list under it. Days with more than the cell can hold say so in their marks, not in words.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:retro_desktop_ui/src/retro_desktop/parts/layout.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class MonthPage extends StatelessWidget {
  const MonthPage({super.key, this.onOpen});
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    return RetroDesktopScaffold(
      appBar: const RetroDesktopAppBar(title: Text('March 2026')),
      body: RetroDesktopDesktop(
        active: 'March 2026',
        tiles: [
          RetroDesktopWindowColumn(
            span: 8,
            windows: [
              RetroDesktopWindow(
                title: const Text('March 2026'),
                icon: const Icon(LucideIcons.calendarDays),
                status: const [Text('*14* dated · 9 open · 5 done')],
                padding: EdgeInsets.zero,
                child: RetroDesktopColumn(
                  children: [
                    RetroDesktopMonthHead(
                      const Text('March 2026'),
                      onPrevious: onOpen,
                      onToday: onOpen,
                      onNext: onOpen,
                    ),
                    RetroDesktopMonthGrid(
                      year: 2026,
                      month: 3,
                      today: 14,
                      onDay: (_) {},
                      days: const {
                        3: RetroDesktopDayMarks(completed: 2),
                        5: RetroDesktopDayMarks(completed: 1),
                        11: RetroDesktopDayMarks(remaining: 1, overdue: true),
                        12: RetroDesktopDayMarks(remaining: 1),
                        14: RetroDesktopDayMarks(remaining: 3, completed: 2),
                        16: RetroDesktopDayMarks(remaining: 1),
                        20: RetroDesktopDayMarks(
                          remaining: 1,
                          icon: Icon(LucideIcons.send),
                        ),
                        24: RetroDesktopDayMarks(remaining: 2),
                      },
                    ),
                    const RetroDesktopLegend([
                      (RetroDesktopLegendMark.solid, 'open'),
                      (RetroDesktopLegendMark.outline, 'done'),
                      (RetroDesktopLegendMark.tint, 'this week'),
                    ]),
                  ],
                ),
              ),
            ],
          ),
          RetroDesktopWindowColumn(
            span: 4,
            windows: [
              RetroDesktopWindow(
                title: const Text('Sat 14 March'),
                icon: const Icon(LucideIcons.calendarCheck),
                info: const Text('3 open'),
                infoEnd: const Text('2 done'),
                child: RetroDesktopWell(
                  child: RetroDesktopList(
                    share: true,
                    children: [
                      RetroDesktopTaskRow(
                        title: const Text('In the morning'),
                        time: const Text('09:00'),
                        subtitle: const Text('First folder'),
                        priority: 2,
                        onChanged: (_) {},
                        onPressed: onOpen,
                      ),
                      RetroDesktopTaskRow(
                        title: const Text('After lunch'),
                        bell: true,
                        time: const Text('14:00'),
                        subtitle: const Text('Second folder'),
                        priority: 1,
                        selected: true,
                        onChanged: (_) {},
                        onPressed: onOpen,
                      ),
                      RetroDesktopTaskRow(
                        title: const Text('Any time today'),
                        flexibleTime: 'any time',
                        subtitle: const Text('Third folder'),
                        priority: 3,
                        onChanged: (_) {},
                        onPressed: onOpen,
                      ),
                      RetroDesktopTaskRow(
                        title: const Text('Done before nine'),
                        subtitle: const Text('Done 08:40'),
                        priority: 2,
                        value: true,
                        onChanged: (_) {},
                        onPressed: onOpen,
                      ),
                      RetroDesktopTaskRow(
                        title: const Text('Done on the way'),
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
              const RetroDesktopWindow(
                title: Text('This month'),
                child: RetroDesktopDescriptionList([
                  RetroDesktopFact('Dated', '14'),
                  RetroDesktopFact('Open', '9'),
                  RetroDesktopFact('Done', '5'),
                  RetroDesktopFact('Busiest', 'Sat 14 March'),
                ], leaders: true),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
