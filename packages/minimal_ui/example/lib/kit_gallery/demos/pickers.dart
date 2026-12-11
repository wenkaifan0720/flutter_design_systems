/// Minimal's pickers: picker rows opening the anchored menu or a
/// selection sheet, date and time rows whose mono pills open a calendar or
/// the time columns in place (or a confirming sheet), the calendar and the
/// time columns inline, and the menu itself — actions with glyphs and mono
/// shortcuts, checked choices, a destructive group, a long-press context
/// menu.
library;

import 'package:flutter/services.dart';
import 'package:minimal_ui/minimal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../kit.dart';
import 'values.dart';

/// The comparison page's Friday.
final DateTime _today = DateTime(2026, 8, 28);

const List<MinimalSelectOption<String>> _repeats = [
  MinimalSelectOption('daily', 'Every day', icon: Icon(LucideIcons.repeat)),
  MinimalSelectOption(
    'weekdays',
    'Weekdays',
    icon: Icon(LucideIcons.briefcase),
  ),
  MinimalSelectOption('evening', 'Every evening', icon: Icon(LucideIcons.moon)),
  MinimalSelectOption(
    'weekly',
    'Once a week',
    icon: Icon(LucideIcons.calendar),
  ),
  MinimalSelectOption(
    'custom',
    'Custom…',
    icon: Icon(LucideIcons.slidersHorizontal),
    enabled: false,
  ),
];

const List<MinimalSelectOption<String>> _parts = [
  MinimalSelectOption(
    'morning',
    'Morning',
    subtitle: Text('Before 12:00 · Meditate, Morning run'),
    icon: Icon(LucideIcons.sunrise),
  ),
  MinimalSelectOption(
    'afternoon',
    'Afternoon',
    subtitle: Text('12:00–18:00 · Drink water'),
    icon: Icon(LucideIcons.sun),
  ),
  MinimalSelectOption(
    'evening',
    'Evening',
    subtitle: Text('After 18:00 · Journal, Read 20 pages'),
    icon: Icon(LucideIcons.moon),
  ),
  MinimalSelectOption(
    'anytime',
    'Any time',
    subtitle: Text('Shows until it is done'),
    icon: Icon(LucideIcons.infinity),
  ),
];

Widget kitPickersDemo(Brightness brightness) => kitScreen(
  brightness: brightness,
  title: 'Pickers & menu',
  sections: [
    kitSection(
      'Picker rows',
      children: [
        const _Schedule(),
        kitNote(
          'Repeats opens the anchored menu; Time of day a sheet whose '
          'options carry their explanations. A disabled option shows but '
          'cannot be chosen.',
        ),
      ],
    ),
    kitSection(
      'States',
      children: [
        MinimalFormSection(
          children: [
            MinimalSelect(
              labelText: 'Area',
              icon: Icon(LucideIcons.folder),
              value: null,
              options: _parts,
              hintText: 'None',
              onChanged: (_) {},
            ),
            const MinimalSelect(
              labelText: 'Owner',
              icon: Icon(LucideIcons.user),
              value: 'you',
              options: [MinimalSelectOption('you', 'You')],
            ),
          ],
        ),
      ],
    ),
    kitSection(
      'Dates and times',
      children: [
        const _Dates(),
        kitNote(
          'Each pill opens its own picker in place; Ends asks for Done in a '
          'sheet. Paused until has nothing to set while the habit runs, so '
          'it is disabled: the row dims as a whole.',
        ),
      ],
    ),
    kitSection(
      'Calendar',
      children: [
        _Inline(
          start: DateTime(2026, 8, 21),
          builder: (value, onChanged) => kitMonth(
            MinimalDatePicker(
              labelText: 'Started',
              value: value,
              mode: MinimalDatePickerMode.date,
              presentation: MinimalDatePickerPresentation.inline,
              currentDate: _today,
              firstDate: DateTime(2026, 8, 3),
              onChanged: onChanged,
            ),
          ),
        ),
        kitNote(
          'Weekdays and day numbers in mono, the choice on the accent, today '
          '(28 Aug) underlined; days before 3 Aug are out of range.',
        ),
      ],
    ),
    kitSection(
      'Time',
      children: [
        _Inline(
          start: DateTime(2026, 8, 28, 21, 30),
          builder: (value, onChanged) => MinimalDatePicker(
            labelText: 'Reminder',
            value: value,
            mode: MinimalDatePickerMode.time,
            presentation: MinimalDatePickerPresentation.wheel,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
    kitSection(
      'Date and time, inline',
      children: [
        _Inline(
          start: DateTime(2026, 9, 2, 7),
          builder: (value, onChanged) => kitMonth(
            MinimalDatePicker(
              labelText: 'Next check-in',
              value: value,
              presentation: MinimalDatePickerPresentation.inline,
              currentDate: _today,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    ),
    kitSection(
      'Time · 12-hour clock, for an app that asks for it',
      children: [
        _Inline(
          start: DateTime(2026, 8, 28, 7),
          builder: (value, onChanged) => MinimalDatePicker(
            labelText: 'Wake-up',
            value: value,
            mode: MinimalDatePickerMode.time,
            presentation: MinimalDatePickerPresentation.wheel,
            use24HourFormat: false,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
    kitSection('Selection list', children: [const _PartList()]),
    kitSection('Ruler', children: const [KitRulerDemo()]),
    kitSection('Dial', children: const [KitDialDemo()]),
    kitSection('Day and time', children: const [KitDateTimeDemo()]),
    kitSection(
      'Menu',
      children: [
        const _Menus(),
        kitNote(
          'Tap a trigger, or long-press the row for its actions (Shift+F10 '
          'from the keyboard). The arrow keys walk the items; Escape '
          'closes.',
        ),
      ],
    ),
  ],
);

/// A live schedule: menu and sheet picker rows, and a disabled one.
class _Schedule extends StatefulWidget {
  const _Schedule();

  @override
  State<_Schedule> createState() => _ScheduleState();
}

class _ScheduleState extends State<_Schedule> {
  String _repeat = 'evening';
  String _part = 'evening';

  @override
  Widget build(BuildContext context) => MinimalFormSection(
    children: [
      MinimalSelect(
        labelText: 'Repeats',
        icon: Icon(LucideIcons.repeat),
        value: _repeat,
        options: _repeats,
        onChanged: (v) => setState(() => _repeat = v),
      ),
      MinimalSelect(
        labelText: 'Time of day',
        icon: Icon(LucideIcons.clock),
        value: _part,
        options: _parts,
        presentation: MinimalSelectPresentation.sheet,
        onChanged: (v) => setState(() => _part = v),
      ),
    ],
  );
}

/// Live date rows: a day, a clock time, both (confirmed in a sheet), and
/// a disabled one.
class _Dates extends StatefulWidget {
  const _Dates();

  @override
  State<_Dates> createState() => _DatesState();
}

class _DatesState extends State<_Dates> {
  DateTime _starts = DateTime(2026, 6, 2);
  DateTime _reminder = DateTime(2026, 8, 28, 21, 30);
  DateTime _ends = DateTime(2026, 12, 31, 23, 0);

  @override
  Widget build(BuildContext context) => MinimalFormSection(
    children: [
      MinimalDatePicker(
        labelText: 'Starts',
        icon: Icon(LucideIcons.calendar),
        value: _starts,
        mode: MinimalDatePickerMode.date,
        currentDate: _today,
        onChanged: (v) => setState(() => _starts = v),
      ),
      MinimalDatePicker(
        labelText: 'Reminder',
        icon: Icon(LucideIcons.bell),
        value: _reminder,
        mode: MinimalDatePickerMode.time,
        onChanged: (v) => setState(() => _reminder = v),
      ),
      MinimalDatePicker(
        labelText: 'Ends',
        icon: Icon(LucideIcons.flag),
        value: _ends,
        currentDate: _today,
        confirmSelection: true,
        onChanged: (v) => setState(() => _ends = v),
      ),
      MinimalDatePicker(
        labelText: 'Paused until',
        icon: Icon(LucideIcons.pause),
        value: DateTime(2026, 9, 14, 7, 0),
      ),
    ],
  );
}

/// Holds one date value for an inline picker.
class _Inline extends StatefulWidget {
  const _Inline({required this.start, required this.builder});

  final DateTime start;
  final Widget Function(DateTime value, ValueChanged<DateTime> onChanged)
  builder;

  @override
  State<_Inline> createState() => _InlineState();
}

class _InlineState extends State<_Inline> {
  late DateTime _value = widget.start;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (v) => setState(() => _value = v));
}

/// The sheet's list on the page, as a preference page would hold it.
class _PartList extends StatefulWidget {
  const _PartList();

  @override
  State<_PartList> createState() => _PartListState();
}

class _PartListState extends State<_PartList> {
  String _part = 'morning';

  @override
  // Edge to edge on a phone, its words on the gutter, as the Selection
  // page's lists run; on the column's keylines in a wider window.
  Widget build(BuildContext context) => KitBleed(
    child: Builder(
      builder: (context) => MinimalSelectionGroup<String>(
        value: _part,
        onChanged: (v) => setState(() => _part = v),
        padding: KitBleed.inset(context),
        children: _partRows(),
      ),
    ),
  );
}

/// Menu triggers: an overflow square of actions, a sort pill of checked
/// choices, and a row with a long-press context menu.
class _Menus extends StatefulWidget {
  const _Menus();

  @override
  State<_Menus> createState() => _MenusState();
}

class _MenusState extends State<_Menus> {
  String _sort = 'Streak';

  /// A chosen action says what it did, as the app would.
  void _did(String action) => showMinimalSnackBar(context, switch (action) {
    'Open' => 'Morning run opens its page',
    'Mark done' => 'Morning run marked done',
    'Edit' => 'Editing Morning run',
    'Duplicate' => 'Morning run duplicated',
    'Archive' => 'Morning run archived',
    _ => 'Morning run deleted',
  });

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final actions = [
      MinimalMenuItem(
        'Mark done',
        icon: Icon(LucideIcons.circleCheck),
        shortcut: const SingleActivator(LogicalKeyboardKey.keyD),
        onPressed: () => _did('Mark done'),
      ),
      MinimalMenuItem(
        'Edit',
        icon: Icon(LucideIcons.pencil),
        shortcut: const SingleActivator(LogicalKeyboardKey.keyE),
        onPressed: () => _did('Edit'),
      ),
      MinimalMenuItem(
        'Duplicate',
        icon: Icon(LucideIcons.copy),
        shortcut: const SingleActivator(LogicalKeyboardKey.keyD, alt: true),
        onPressed: () => _did('Duplicate'),
      ),
      const MinimalMenuItem('Move to…', icon: Icon(LucideIcons.folderInput)),
      MinimalMenuItem(
        'Archive',
        icon: Icon(LucideIcons.archive),
        startsGroup: true,
        onPressed: () => _did('Archive'),
      ),
      MinimalMenuItem(
        'Delete',
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        shortcut: const SingleActivator(LogicalKeyboardKey.delete),
        onPressed: () => _did('Delete'),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        kitRow([
          MinimalMenu.button(
            Icon(LucideIcons.ellipsis),
            semanticLabel: 'Habit actions',
            items: actions,
          ),
          MinimalMenu.button(
            Icon(LucideIcons.arrowDownUp),
            text: Text('Sort: $_sort'),
            semanticLabel: 'Sort habits',
            items: [
              for (final sort in const ['Streak', 'Name', 'Time of day'])
                MinimalMenuItem(
                  sort,
                  selected: sort == _sort,
                  onPressed: () => setState(() => _sort = sort),
                ),
            ],
          ),
        ]),
        const SizedBox.square(dimension: MinimalSpacing.s12),
        // The dimmed trigger is a state, so it stands on its own line with
        // its words rather than as a third look in the row above.
        Row(
          children: [
            const MinimalMenu.button(
              Icon(LucideIcons.ellipsisVertical),
              semanticLabel: 'No actions',
              items: [],
            ),
            const SizedBox.square(dimension: MinimalSpacing.s12),
            Expanded(
              child: kitNote('With nothing to offer, the trigger dims.'),
            ),
          ],
        ),
        const SizedBox.square(dimension: MinimalSpacing.s12),
        // A lone row stands between two rules, as a list of one: edge to
        // edge on a phone, as every list on the page.
        KitBleed(
          child: Builder(
            builder: (context) => Container(
              decoration: BoxDecoration(
                border: Border(top: t.rule, bottom: t.rule),
              ),
              child: MinimalListSection(
                gutter: false,
                children: [
                  MinimalMenu(
                    semanticLabel: 'Morning run actions',
                    trigger: MinimalMenuTrigger.longPress,
                    items: actions,
                    child: MinimalListTile(
                      leading: const MinimalStatusIcon(MinimalTaskStatus.done),
                      title: Text('Morning run'),
                      meta: Text('12d'),
                      // A done row steps back, as it does in every list.
                      muted: true,
                      padding: KitBleed.inset(context),
                      onTap: () => _did('Open'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// --- specimens ---------------------------------------------------------------
//
// One configuration each. The stage (kitSpecimenStage) styles and places them;
// a builder never names a style. The menu's open card has no public face, so
// MinimalMenu is seen live only.

/// The current choice over its up-down chevron: it opens the anchored menu.
Widget kitSpecimenPickerRowMenu() => _Body(
  child: MinimalFormSection(
    children: [
      MinimalSelect(
        labelText: 'Repeats',
        icon: Icon(LucideIcons.repeat),
        value: 'evening',
        options: _repeats,
        onChanged: (_) {},
      ),
    ],
  ),
);

/// A longer set that opens in a sheet, with its forward chevron.
Widget kitSpecimenPickerRowSheet() => _Body(
  child: MinimalFormSection(
    children: [
      MinimalSelect(
        labelText: 'Time of day',
        icon: Icon(LucideIcons.clock),
        value: 'morning',
        options: _parts,
        presentation: MinimalSelectPresentation.sheet,
        onChanged: (_) {},
      ),
    ],
  ),
);

/// [_parts] as choice rows.
List<MinimalChoiceRow<String>> _partRows() => [
  for (final part in _parts)
    MinimalChoiceRow(
      value: part.value,
      title: Text(part.label),
      subtitle: part.subtitle,
      enabled: part.enabled,
      leading: switch (part.icon) {
        Icon(:final icon?) => MinimalIcon(icon),
        final other => other,
      },
    ),
];

/// The compact row: the date and the time as mono pills.
Widget kitSpecimenDatePickerCompact() => _Body(
  child: MinimalFormSection(
    children: [
      MinimalDatePicker(
        labelText: 'Starts',
        icon: Icon(LucideIcons.calendar),
        value: DateTime(2026, 9, 1, 7, 0),
        currentDate: _today,
        onChanged: (_) {},
      ),
    ],
  ),
);

/// The month calendar in place, the choice on the accent, today underlined.
Widget kitSpecimenDatePickerInline() => MinimalDatePicker(
  labelText: 'Started',
  value: DateTime(2026, 8, 21),
  mode: MinimalDatePickerMode.date,
  presentation: MinimalDatePickerPresentation.inline,
  currentDate: _today,
  firstDate: DateTime(2026, 8, 3),
  onChanged: (_) {},
);

/// The hour and minute columns alone.
Widget kitSpecimenDatePickerWheel() => MinimalDatePicker(
  labelText: 'Reminder',
  value: DateTime(2026, 8, 28, 21, 30),
  mode: MinimalDatePickerMode.time,
  presentation: MinimalDatePickerPresentation.wheel,
  onChanged: (_) {},
);

/// Lays a specimen out as a scrolling page body does: its own height,
/// however tall the stage.
class _Body extends StatelessWidget {
  const _Body({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      UnconstrainedBox(constrainedAxis: Axis.horizontal, child: child);
}
