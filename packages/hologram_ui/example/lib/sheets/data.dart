import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;

import 'kit.dart';
import 'rows.dart';

/// Row B's data: the table, data table, tree, timeline, reorderable list
/// and swipe actions (`?s=data`).
class DataSheet extends StatefulWidget {
  /// The sheet.
  const DataSheet({super.key});

  @override
  State<DataSheet> createState() => _DataSheetState();
}

typedef _Session = ({String subject, int day, int minutes});

class _Node {
  const _Node(this.en, this.ar, [this.children = const []]);

  final String en;
  final String ar;
  final List<_Node> children;
}

const _notes = [
  _Node('Courses', 'المقررات', [
    _Node('Biology', 'الأحياء', [
      _Node('Cells', 'الخلايا'),
      _Node('Genetics', 'الوراثة'),
    ]),
    _Node('Chemistry', 'الكيمياء', [_Node('Bonds', 'الروابط')]),
  ]),
  _Node('Reading list', 'قائمة القراءة'),
  _Node('Archive', 'الأرشيف', [_Node('Last term', 'الفصل الماضي')]),
];

class _DataSheetState extends State<DataSheet> {
  late final HologramDataTableController<_Session> _sessions;
  late final HologramTreeController<_Node> _tree;
  List<(String, String)> _order = const [
    ('Flashcards: cells', 'بطاقات: الخلايا'),
    ('Read chapter 4', 'قراءة الفصل ٤'),
    ('Practice test', 'اختبار تجريبي'),
    ('Review mistakes', 'مراجعة الأخطاء'),
  ];
  final _rows = [
    ('Lab report', 'تقرير المختبر'),
    ('Essay outline', 'مخطط المقال'),
  ];

  bool _made = false;

  // The models, made once the sheet's language is known: the columns' names
  // are in it.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_made) return;
    _made = true;
    String w(String en, String a) => say(context, en, a);
    const subjects = ['Biology', 'Chemistry', 'History', 'Maths'];
    _sessions = HologramDataTableController<_Session>(
      rows: [
        for (var i = 0; i < 9; i++)
          (
            subject: subjects[(i * 3) % 4],
            day: 1 + (i * 5) % 12,
            minutes: 25 + (i * 17) % 70,
          ),
      ],
      columns: [
        HologramDataColumn<_Session>(
          id: 'subject',
          label: w('Subject', 'المادة'),
          sortKey: (s) => s.subject,
        ),
        HologramDataColumn<_Session>(
          id: 'day',
          label: w('Day', 'اليوم'),
          sortKey: (s) => s.day,
        ),
        HologramDataColumn<_Session>(
          id: 'minutes',
          label: w('Minutes', 'الدقائق'),
          numeric: true,
          sortKey: (s) => s.minutes,
        ),
      ],
      pageSize: 5,
    );
    _tree = HologramTreeController<_Node>(
      roots: _notes,
      childrenOf: (n) => n.children,
      expanded: [_notes[0], _notes[0].children[0]],
    );
  }

  @override
  void dispose() {
    _sessions.dispose();
    _tree.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final t = theme.textTheme;
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String w(String en, String a) => say(context, en, a);
    // Numbers in the language's own digits.
    final words = RawWidgetsLocalizations.of(context);
    Widget card(String name, Widget child) => HologramCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: t.bodyStrong),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
    String subject(String en) => ar
        ? const {
            'Biology': 'الأحياء',
            'Chemistry': 'الكيمياء',
            'History': 'التاريخ',
            'Maths': 'الرياضيات',
          }[en]!
        : en;
    return SheetPage(
      children: [
        Text(w('Data', 'البيانات'), style: t.headline),
        const SizedBox(height: 20),
        SheetSection(w('Tables', 'الجداول'), wrap: false, [
          SheetRows(width: 520, [
            card(
              w('This week', 'هذا الأسبوع'),
              HologramTable(
                semanticLabel: w('This week', 'هذا الأسبوع'),
                striped: true,
                columns: [
                  HologramTableColumn(w('Task', 'المهمة'), flex: 3),
                  HologramTableColumn(w('Project', 'المشروع'), flex: 2),
                  HologramTableColumn(w('Hours', 'الساعات'), numeric: true),
                ],
                rows: [
                  for (final (task, project, hours) in [
                    (
                      w('Lab report', 'تقرير المختبر'),
                      w('Biology', 'الأحياء'),
                      words.formatDecimal(6.5, fractionDigits: 1),
                    ),
                    (
                      w('Essay outline', 'مخطط المقال'),
                      w('History', 'التاريخ'),
                      words.formatDecimal(3.0, fractionDigits: 1),
                    ),
                    (
                      w('Problem set 7', 'مسائل ٧'),
                      w('Maths', 'الرياضيات'),
                      words.formatDecimal(4.25, fractionDigits: 2),
                    ),
                    (
                      w('Flashcards', 'بطاقات'),
                      w('Chemistry', 'الكيمياء'),
                      words.formatDecimal(1.5, fractionDigits: 1),
                    ),
                  ])
                    [Text(task), Text(project), Text(hours)],
                ],
              ),
            ),
            card(
              w('Sessions', 'الجلسات'),
              HologramDataTable<_Session>(
                controller: _sessions,
                selectable: true,
                cellBuilder: (context, s, column) => Text(switch (column.id) {
                  'subject' => subject(s.subject),
                  'day' => w(
                    'Dec ${words.formatDecimal(s.day)}',
                    '${words.formatDecimal(s.day)} ديسمبر',
                  ),
                  _ => words.formatDecimal(s.minutes),
                }),
              ),
            ),
          ]),
        ]),
        SheetSection(w('Structure', 'البنية'), wrap: false, [
          SheetRows([
            card(
              w('Notes', 'الملاحظات'),
              HologramTreeView<_Node>(
                controller: _tree,
                semanticLabel: w('Notes', 'الملاحظات'),
                labelOf: (n) => ar ? n.ar : n.en,
              ),
            ),
            card(
              w('Exam prep', 'التحضير للامتحان'),
              HologramTimeline(
                entries: [
                  HologramTimelineEntry(
                    title: w('Syllabus read', 'قراءة المنهج'),
                    time: w('Mon', 'الاثنين'),
                  ),
                  HologramTimelineEntry(
                    title: w('Flashcards made', 'إعداد البطاقات'),
                    subtitle: w('212 cards', '٢١٢ بطاقة'),
                    time: w('Tue', 'الثلاثاء'),
                  ),
                  HologramTimelineEntry(
                    title: w('Practice test', 'اختبار تجريبي'),
                    subtitle: w('Score 78%', 'النتيجة ٧٨٪'),
                    time: w('Today', 'اليوم'),
                    status: HologramTimelineStatus.current,
                  ),
                  HologramTimelineEntry(
                    title: w('Review mistakes', 'مراجعة الأخطاء'),
                    status: HologramTimelineStatus.upcoming,
                  ),
                  HologramTimelineEntry(
                    title: w('Exam', 'الامتحان'),
                    time: w('Fri 9:00', 'الجمعة ٩:٠٠'),
                    status: HologramTimelineStatus.upcoming,
                  ),
                ],
              ),
            ),
          ]),
        ]),
        SheetSection(w('Lists', 'القوائم'), wrap: false, [
          SheetRows([
            card(
              w("Today's order", 'ترتيب اليوم'),
              HologramReorderableList<(String, String)>(
                shrinkWrap: true,
                items: _order,
                labelOf: (i) => ar ? i.$2 : i.$1,
                onReorder: (from, to) => setState(() {
                  final next = [..._order];
                  next.insert(to, next.removeAt(from));
                  _order = next;
                }),
              ),
            ),
            card(
              w('Swipe a row', 'اسحب صفاً'),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in _rows.indexed) ...[
                    if (i > 0) const SizedBox(height: 6),
                    HologramSwipeActions(
                      startActions: [
                        HologramSwipeAction(
                          label: w('Pin', 'تثبيت'),
                          onPressed: () {},
                        ),
                      ],
                      endActions: [
                        HologramSwipeAction(
                          label: w('Archive', 'أرشفة'),
                          onPressed: () {},
                        ),
                        HologramSwipeAction(
                          label: w('Delete', 'حذف'),
                          isDestructiveAction: true,
                          onPressed: () {},
                        ),
                      ],
                      child: HologramListRow(
                        title: Text(ar ? row.$2 : row.$1),
                        subtitle: Text(w('Due Friday', 'موعده الجمعة')),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ]),
        ]),
      ],
    );
  }
}
