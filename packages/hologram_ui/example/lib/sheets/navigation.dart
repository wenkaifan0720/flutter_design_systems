import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'kit.dart';

/// The shell and the ways about an app: bars, rails, trail, pages, steps,
/// menus and the command palette (`?s=navigation`).
class NavigationSheet extends StatefulWidget {
  /// The sheet.
  const NavigationSheet({super.key});

  @override
  State<NavigationSheet> createState() => _NavigationSheetState();
}

class _NavigationSheetState extends State<NavigationSheet> {
  int _place = 0;
  int _page = 4;
  int _step = 1;
  int _dot = 1;
  String _ran = '';

  List<HologramDestination> _places(BuildContext context) => [
    HologramDestination(
      icon: const Icon(LucideIcons.sun),
      label: say(context, 'Today', 'اليوم'),
    ),
    HologramDestination(
      icon: const Icon(LucideIcons.listChecks),
      label: say(context, 'Tasks', 'المهام'),
    ),
    HologramDestination(
      icon: const Icon(LucideIcons.chartColumn),
      label: say(context, 'Reports', 'التقارير'),
    ),
    HologramDestination(
      icon: const Icon(LucideIcons.settings),
      label: say(context, 'Settings', 'الإعدادات'),
    ),
  ];

  List<HologramCommand> _commands(BuildContext context) => [
    HologramCommand(
      label: say(context, 'New task', 'مهمة جديدة'),
      group: say(context, 'Tasks', 'المهام'),
      shortcut: ltr('⌘ N'),
      icon: const Icon(LucideIcons.plus),
      onPressed: () => setState(() => _ran = 'new'),
    ),
    HologramCommand(
      label: say(context, 'Start a timer', 'ابدأ مؤقتًا'),
      group: say(context, 'Tasks', 'المهام'),
      shortcut: ltr('⌘ T'),
      icon: const Icon(LucideIcons.timer),
      onPressed: () => setState(() => _ran = 'timer'),
    ),
    HologramCommand(
      label: say(context, 'Open settings', 'افتح الإعدادات'),
      group: say(context, 'App', 'التطبيق'),
      keywords: const ['preferences'],
      icon: const Icon(LucideIcons.settings),
      onPressed: () => setState(() => _ran = 'settings'),
    ),
    HologramCommand(
      label: say(context, 'Export the week', 'صدّر الأسبوع'),
      group: say(context, 'App', 'التطبيق'),
      icon: const Icon(LucideIcons.download),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = HologramTheme.of(context).colors;
    final places = _places(context);
    final wide = MediaQuery.sizeOf(context).width;
    return SheetPage(
      children: [
        SheetSection(say(context, 'App bar', 'شريط التطبيق'), wrap: false, [
          HologramAppBar(
            leading: HologramIconButton(
              icon: const Icon(LucideIcons.menu),
              semanticLabel: say(context, 'Menu', 'القائمة'),
              onPressed: () {},
            ),
            title: Text(say(context, 'Tuesday, 12 May', 'الثلاثاء ١٢ مايو')),
            actions: [
              HologramIconButton(
                icon: const Icon(LucideIcons.search),
                semanticLabel: say(context, 'Search', 'بحث'),
                onPressed: () {},
              ),
              HologramIconButton(
                icon: const Icon(LucideIcons.ellipsis),
                semanticLabel: say(context, 'More', 'المزيد'),
                onPressed: () {},
              ),
            ],
          ),
        ]),
        SheetSection(
          say(context, 'Navigation bar', 'شريط التنقل'),
          wrap: false,
          [
            Center(
              child: SizedBox(
                width: 420,
                child: HologramNavigationBar(
                  destinations: places,
                  selectedIndex: _place,
                  onDestinationSelected: (i) => setState(() => _place = i),
                ),
              ),
            ),
          ],
        ),
        SheetSection(say(context, 'Rail and sidebar', 'الشريط الجانبي'), [
          SizedBox(
            height: 380,
            child: HologramNavigationRail(
              destinations: places,
              selectedIndex: _place,
              onDestinationSelected: (i) => setState(() => _place = i),
              action: HologramIconButton(
                icon: const Icon(LucideIcons.plus),
                semanticLabel: say(context, 'New task', 'مهمة جديدة'),
                onPressed: () {},
              ),
            ),
          ),
          SizedBox(
            height: 380,
            child: HologramNavigationRail(
              extended: true,
              header: Text(say(context, 'Stint', 'ستنت')),
              destinations: places,
              selectedIndex: _place,
              onDestinationSelected: (i) => setState(() => _place = i),
              action: HologramButton.primary(
                onPressed: () {},
                child: Text(say(context, 'New task', 'مهمة جديدة')),
              ),
              footer: Text(
                say(context, '31 h 20 m this week', '٣١ س ٢٠ د هذا الأسبوع'),
                style: HologramTheme.of(context).textTheme.caption
                    .copyWith(color: c.inkMuted),
              ),
            ),
          ),
        ]),
        SheetSection(say(context, 'Breadcrumb', 'مسار التنقل'), [
          HologramBreadcrumb(
            crumbs: [
              HologramCrumb(
                label: say(context, 'Projects', 'المشاريع'),
                onPressed: () {},
              ),
              HologramCrumb(
                label: say(context, 'Field study', 'دراسة ميدانية'),
                onPressed: () {},
              ),
              HologramCrumb(label: say(context, 'Week 19', 'الأسبوع ١٩')),
            ],
          ),
        ]),
        SheetSection(say(context, 'Pagination', 'ترقيم الصفحات'), [
          SizedBox(
            width: wide < 560 ? wide - 48 : 460,
            child: HologramPagination(
              page: _page,
              pageCount: 12,
              onPageChanged: (p) => setState(() => _page = p),
            ),
          ),
        ]),
        SheetSection(say(context, 'Steps', 'الخطوات'), wrap: false, [
          SheetColumn(width: 460, [
            HologramStepProgress(
              steps: [
                say(context, 'Project', 'المشروع'),
                say(context, 'Rates', 'الأسعار'),
                say(context, 'Team', 'الفريق'),
                say(context, 'Review', 'المراجعة'),
              ],
              currentStep: _step,
            ),
            Row(
              children: [
                HologramButton(
                  onPressed: _step == 0 ? null : () => setState(() => _step--),
                  child: Text(say(context, 'Back', 'رجوع')),
                ),
                const SizedBox(width: 10),
                HologramButton.primary(
                  onPressed: _step == 4 ? null : () => setState(() => _step++),
                  child: Text(say(context, 'Next', 'التالي')),
                ),
              ],
            ),
          ]),
        ]),
        SheetSection(say(context, 'Page dots', 'نقاط الصفحات'), [
          HologramPageDots(
            pageCount: 5,
            page: _dot,
            onPageChanged: (p) => setState(() => _dot = p),
          ),
          HologramPageDots(pageCount: 3, page: 2),
        ], cross: WrapCrossAlignment.center),
        SheetSection(say(context, 'Link', 'رابط'), [
          HologramLink(
            Text(say(context, 'Open the timesheet', 'افتح سجل الوقت')),
            onPressed: () {},
          ),
          HologramLink(
            Text(say(context, 'Archived', 'مؤرشف')),
            onPressed: null,
          ),
        ]),
        SheetSection(say(context, 'Menu bar', 'شريط القوائم'), wrap: false, [
          HologramMenuBar(
            menus: [
              HologramMenuBarMenu(
                label: say(context, 'File', 'ملف'),
                items: [
                  HologramMenuBarItem(
                    label: say(context, 'New task', 'مهمة جديدة'),
                    shortcut: ltr('⌘ N'),
                    leading: const Icon(LucideIcons.plus),
                    onPressed: () {},
                  ),
                  HologramMenuBarItem(
                    label: say(context, 'Export…', 'تصدير…'),
                    leading: const Icon(LucideIcons.download),
                    onPressed: () {},
                  ),
                  const HologramMenuBarItem.divider(),
                  HologramMenuBarItem(
                    label: say(context, 'Delete project', 'احذف المشروع'),
                    leading: const Icon(LucideIcons.trash2),
                    isDestructiveAction: true,
                    onPressed: () {},
                  ),
                ],
              ),
              HologramMenuBarMenu(
                label: say(context, 'Edit', 'تحرير'),
                items: [
                  HologramMenuBarItem(
                    label: say(context, 'Undo', 'تراجع'),
                    shortcut: ltr('⌘ Z'),
                    onPressed: () {},
                  ),
                  HologramMenuBarItem(
                    label: say(context, 'Redo', 'إعادة'),
                    shortcut: ltr('⇧ ⌘ Z'),
                  ),
                ],
              ),
              HologramMenuBarMenu(
                label: say(context, 'View', 'عرض'),
                items: [
                  HologramMenuBarItem(
                    label: say(context, 'Show the week', 'اعرض الأسبوع'),
                    checked: true,
                    onPressed: () {},
                  ),
                  HologramMenuBarItem(
                    label: say(context, 'Show the weekend', 'اعرض العطلة'),
                    checked: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ]),
        SheetSection(
          say(context, 'Command palette', 'لوحة الأوامر'),
          wrap: false,
          [
            SheetColumn(width: 460, [
              HologramCommandPalette(
                commands: _commands(context),
                onSelected: (c) => c.onPressed?.call(),
              ),
              Row(
                children: [
                  Builder(
                    builder: (context) => HologramButton(
                      onPressed: () => showHologramCommandPalette(
                        context,
                        commands: _commands(context),
                      ),
                      child: Text(
                        say(context, 'Open over the page', 'افتح فوق الصفحة'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  if (_ran.isNotEmpty)
                    Text(
                      say(context, 'Ran: $_ran', 'نُفّذ: $_ran'),
                      style: HologramTheme.of(context).textTheme.caption
                          .copyWith(color: c.inkMuted),
                    ),
                ],
              ),
            ]),
          ],
        ),
      ],
    );
  }
}
