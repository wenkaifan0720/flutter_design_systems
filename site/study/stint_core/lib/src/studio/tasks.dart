import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../stint_core.dart';
import '../closes_with_escape.dart';
import '../kept_place.dart';
import '../page_turn.dart';
import 'came_back.dart';
import 'faces.dart';
import 'filters.dart';
import 'kit.dart';
import 'places.dart';
import 'rooms.dart';
import 'stages.dart';
import 'studio.dart';
import 'task.dart';

/// Tasks: every task by its stage or by when it is due, and the one that is
/// open. The board takes the whole width, and a task opens over it.
class TasksPlace extends StatelessWidget {
  const TasksPlace({super.key, required this.host});

  final StudioHost host;

  @override
  Widget build(BuildContext context) => WhatIsOpen(
    changes: host.crew,
    opened: () => host.openTask,
    builder: (context, open) => LayoutBuilder(
      builder: (context, panes) {
        final wide = PaneNotices.sideBySideAt(panes.maxWidth);
        final board = host.c.arrangement == Arrangement.board;
        final phone = context.isPhone, sideBySide = wide && !board && !phone;
        final from = host.cameFrom;
        return OpensOver(
          place: this,
          opened: sideBySide ? null : open,
          elsewhere: sideBySide && open != null,
          leadsBack: from == null
              ? null
              : () =>
                    host.c.place == Place.projects &&
                    host.c.openedProject == from,
          close: host.leaveTask,
          route: host.kit.route,
          listRoute: host.kit.listRoute,
          list: (_) => _Panes(
            host: host,
            open: open,
            width: panes.maxWidth,
            sideBySide: sideBySide,
            list: phone
                ? _StagesPage(host)
                : board
                ? _BoardPage(host, wide: wide)
                : _ListPage(host, wide: wide),
          ),
          page: (_, id) => StintPane.detail(
            child: TaskPage(key: ValueKey(id), host: host, id: id),
          ),
        );
      },
    ),
  );
}

/// The tasks and the open one. Side by side, the list has the whole width until
/// a task is opened, and then makes room for it.
class _Panes extends StatefulWidget {
  const _Panes({
    required this.host,
    required this.open,
    required this.width,
    required this.sideBySide,
    required this.list,
  });

  final StudioHost host;

  /// The ID of the open task, or null.
  final String? open;
  final double width;
  final bool sideBySide;
  final Widget list;

  @override
  State<_Panes> createState() => _PanesState();
}

class _PanesState extends State<_Panes> with SingleTickerProviderStateMixin {
  static const _listWidth = 478.0;

  /// Whether a task stands beside the list, and how much of its room is made.
  late bool _beside = _isBeside;
  late final _room = AnimationController(
    vsync: this,
    value: _beside ? 1 : 0,
    duration: const Duration(milliseconds: 280),
  );

  /// The task beside the list: the open one, and then the one just closed until
  /// the list has covered it.
  late String? _shown = widget.open;

  bool get _isBeside => widget.sideBySide && widget.open != null;

  @override
  void didUpdateWidget(_Panes old) {
    super.didUpdateWidget(old);
    _shown = widget.open ?? _shown;
    if (_beside == _isBeside) return;
    _beside = _isBeside;
    final room = _beside ? 1.0 : 0.0;
    // The list makes room as a task opens or closes beside it. The board that
    // takes its place, or a window that grew, finds the page as it is.
    if (old.sideBySide != widget.sideBySide || rawReduceMotionOf(context)) {
      _room.value = room;
    } else {
      _room.animateTo(room, curve: Curves.easeOutCubic);
    }
  }

  @override
  void dispose() {
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final host = widget.host, width = widget.width;
    final sideBySide = widget.sideBySide;
    // What a window wider than the pages leaves beside them.
    final beside = WideWindow.beside(context);
    return AnimatedBuilder(
      animation: _room,
      builder: (context, _) => RawListDetail<String>(
        selectedItem: sideBySide && (_beside || _room.value > 0)
            ? _shown
            : null,
        onSelectedItemChanged: (id) {
          if (id == null) host.leaveTask();
        },
        listWidth: lerpDouble(width, _listWidth, _room.value)!,
        sideBySide: sideBySide,
        listBuilder: (_) => StintPane.list(
          side: sideBySide ? beside * (1 - _room.value) : null,
          child: widget.list,
        ),
        detailRouteBuilder: host.kit.route,
        detailBuilder: (_, id) {
          return StintPane.detail(
            // It stands where it stays, and the list uncovers it, or covers it
            // as it closes.
            child: ClipRect(
              child: OverflowBox(
                alignment: AlignmentDirectional.topEnd,
                minWidth: width - _listWidth,
                maxWidth: width - _listWidth,
                child: _Closed(
                  closed: !_beside,
                  child: ClosesWithEscape(
                    close: () async {
                      if (!_beside) return;
                      if (await host.mayLeave() && mounted) host.leaveTask();
                    },
                    child: host.kit.besideMarked(
                      context,
                      marked: host.c.selecting ? 0 : host.c.selected.length,
                      task: OpenedPage(
                        child: TaskPage(key: ValueKey(id), host: host, id: id),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        emptyDetailBuilder: (_) => const SizedBox.shrink(),
      ),
    );
  }
}

/// A task that is only seen once it is [closed]: nothing in it takes the
/// pointer, the keyboard or a screen reader.
class _Closed extends StatelessWidget {
  const _Closed({required this.closed, required this.child});

  final bool closed;
  final Widget child;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    ignoring: closed,
    child: ExcludeFocus(
      excluding: closed,
      child: ExcludeSemantics(excluding: closed, child: child),
    ),
  );
}

List<Widget> _newTask(BuildContext context, StudioHost host) => [
  if (context.isPhone) ...[
    if (!context.kit.newBesideBar)
      context.kit.signButton(
        context,
        StudioSign.add,
        host.w.newTask,
        host.create,
      ),
  ] else
    context.kit.button(
      context,
      host.w.newTask,
      host.create,
      sign: context.kit.sign(StudioSign.add),
    ),
];

/// What stands over the tasks in both views: the views at the start, and what
/// narrows them down. Where not all has room on one line, the search has its own.
class _Controls extends StatelessWidget {
  const _Controls(this.host, {required this.wide, required this.board});

  final StudioHost host;
  final bool wide, board;

  /// The board has no room beside it: an open task closes first.
  Future<void> _show(Arrangement arrangement) async {
    final c = host.c;
    if (c.draft != null) {
      if (!await host.mayLeave() || !host.mounted) return;
      c.openTask(null);
    }
    if (c.selecting) c.toggleSelection();
    c.arrange(arrangement);
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = host.c, w = host.w;
    final field = kit.search(
      context,
      label: w.search,
      hint: w.findATask,
      clear: w.clear,
      controller: host.search,
      onChanged: (v) => c.filter((f) => f.search = v),
    );
    final Widget controls;
    if (context.isPhone) {
      controls = Row(
        spacing: kit.along(10),
        children: [
          Expanded(child: field),
          FiltersKey(host, wide: false, board: true),
        ],
      );
    } else {
      final views = KeyedSubtree(
        key: host.taskViews,
        child: kit.choice<Arrangement>(
          context,
          label: w.view,
          value: c.arrangement,
          options: [
            for (final a in Arrangement.values) (a, w.arrangementName(a)),
          ],
          onChanged: (a) => _show(a!),
        ),
      );
      final filters = FiltersKey(host, wide: wide, board: board);
      // On one line, the search as wide as there is room for, so that nothing
      // moves when a task opens beside the list.
      final line = Row(
        spacing: kit.along(10),
        children: [
          views,
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: field,
              ),
            ),
          ),
          filters,
        ],
      );
      controls = (wide || context.isLow) && !largeText(context)
          ? line
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: kit.down(12),
              children: [
                // As wide as its names, as the views of every other page.
                Row(children: [views]),
                Row(
                  spacing: kit.along(10),
                  children: [
                    Expanded(child: field),
                    filters,
                  ],
                ),
              ],
            );
    }
    // One place in the tree with and without the chips, so the first filter
    // leaves the open panel open.
    final all = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.down(12),
      children: [
        controls,
        // The filters that are on, each a chip that turns it off.
        if (c.filters.chosen > 0)
          RawChipGroup(
            spacing: kit.along(8),
            runSpacing: kit.down(8),
            children: [
              for (final a in c.chosenFilters)
                kit.chip(
                  context,
                  a.label,
                  remove: (w.remove(a.label), a.clear),
                ),
            ],
          ),
      ],
    );
    return kit.controls(context, all);
  }
}

/// A phone shows one stage at a time.
class _StagesPage extends StatelessWidget {
  const _StagesPage(this.host);

  final StudioHost host;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = host.c;
    return kit.page(
      context,
      title: host.w.tasks,
      acts: _newTask(context, host),
      whole: true,
      scroll: false,
      body: WhenReady(
        host,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.apart(12),
          children: [
            _Controls(host, wide: false, board: true),
            if (c.selecting) _Picked(host, c.selected),
            const Expanded(child: Stages()),
          ],
        ),
      ),
    );
  }
}

/// Every task by its stage; a card moves to the next with the pointer, a finger
/// or the keyboard.
class _BoardPage extends StatelessWidget {
  const _BoardPage(this.host, {required this.wide});

  final StudioHost host;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = host.crew, w = host.w;
    return kit.page(
      context,
      title: w.tasks,
      acts: [?host.searchAct, ..._newTask(context, host)],
      whole: true,
      scroll: false,
      body: WhenReady(
        host,
        builder: (context) => _OverBoard(
          gap: kit.apart(16),
          controls: _Controls(host, wide: wide, board: true),
          board: Padding(
            padding: EdgeInsets.only(
              bottom: math.max(
                MediaQuery.paddingOf(context).bottom,
                kit.apart(wide ? 24 : 8),
              ),
            ),
            child: KeptList(
              #board,
              child: kit.boardWithMenus(
                context,
                label: w.tasks,
                onOpen: host.open,
                columns: [
                  for (final stage in Stage.values)
                    RawBoardColumn(
                      id: stage,
                      label: w.taskStage(stage),
                      items: crew.inStage(stage),
                    ),
                ],
                // Only an agent's question puts a task under Needs you.
                canMove: (move) =>
                    move.to.column != Stage.needsYou ||
                    crew.stageOf(move.item) == Stage.needsYou,
                onMove: (move) {
                  final stage = move.to.column as Stage;
                  crew.move(
                    move.item,
                    stage,
                    move.to.index,
                    shown: crew.inStage(stage),
                  );
                },
                choices: (task) => taskChoices(host, task),
                card: TaskCard.new,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The [board] under its [controls], as high as the page leaves it. In a low
/// window it is as high as the page, and the controls scroll away over it.
class _OverBoard extends StatelessWidget {
  const _OverBoard({
    required this.gap,
    required this.controls,
    required this.board,
  });

  final double gap;
  final Widget controls, board;

  @override
  Widget build(BuildContext context) => context.isLow
      ? LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            primary: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                controls,
                SizedBox(height: box.maxHeight, child: board),
              ],
            ),
          ),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            controls,
            Expanded(child: board),
          ],
        );
}

/// The task on the board in [board] whose card is [at] this point of the window, or
/// null. The look frames its cards itself: its frame is up to 20 round what
/// [TaskCard] draws.
Task? taskAt(BuildContext board, Offset at) {
  Task? found;
  var nearest = 20.0;
  void look(Element element) {
    if (element.widget case TaskCard(:final task, still: false)) {
      final box = element.renderObject! as RenderBox;
      final place = box.localToGlobal(Offset.zero) & box.size;
      final away = math.max(
        math.max(place.left - at.dx, at.dx - place.right),
        math.max(place.top - at.dy, at.dy - place.bottom),
      );
      if (away <= nearest) (found, nearest) = (task, away);
      return;
    }
    element.visitChildElements(look);
  }

  board.visitChildElements(look);
  return found;
}

/// The open tasks by when they are due.
class _ListPage extends StatefulWidget {
  const _ListPage(this.host, {required this.wide});

  final StudioHost host;
  final bool wide;

  @override
  State<_ListPage> createState() => _ListPageState();
}

class _ListPageState extends State<_ListPage> {
  /// Each task's row in a list is the same one, with its focus, as others come
  /// and go before it, whatever a look puts round its rows. A task that moves
  /// to another list has a new one there: a look may still show it go here.
  final _rows = <(Due?, String), GlobalKey>{};

  @override
  Widget build(BuildContext context) {
    final host = widget.host, wide = widget.wide;
    final kit = context.kit, c = host.c, w = host.w;
    final rows = c.visible;
    final narrowed = c.filters.narrows && c.data.tasks.isNotEmpty;
    // Sorted another way, or done, they are one list.
    final byDue =
        c.filters.sort == TaskSort.due && c.filters.status == TaskStatus.open;
    final done = c.filters.status == TaskStatus.done;
    Widget told(Widget list) => done ? kit.settled(list) : list;
    final groups = <Due?, List<Task>>{};
    for (final task in rows) {
      (groups[byDue ? Due.of(task) : null] ??= []).add(task);
    }
    // Where a task opens beside the list, the arrow keys may open the next.
    Widget choosing(Widget lists) {
      final shown = {
        for (final tasks in groups.values)
          for (final task in tasks) task.id: task,
      };
      final open = c.draft?.task.id;
      return kit.pickingList(
        context,
        ids: [...shown.keys],
        picked: c.selected,
        picking: c.selecting,
        onPicking: (_) => c.toggleSelection(),
        onPicked: c.pickOnly,
        onMarked: c.mark,
        open: shown.containsKey(open) ? open : null,
        onOpen: wide ? (id) => host.open(shown[id]!) : null,
        nameOf: (id) => w.text(shown[id]!.title),
        child: lists,
      );
    }

    return kit.page(
      context,
      title: w.tasks,
      acts: [?host.searchAct, ..._newTask(context, host)],
      body: WhenReady(
        host,
        builder: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: kit.apart(16),
          children: [
            _Controls(host, wide: wide, board: false),
            if (c.selecting) _Picked(host, c.selected),
            if (rows.isEmpty)
              kit.empty(
                context,
                title: narrowed ? w.noMatches : w.noTasks,
                body: narrowed ? w.searchHelp : w.allClear,
                // Clearing filters can't help an empty workspace.
                act: narrowed ? w.reset : null,
                onAct: narrowed ? host.resetFilters : null,
              )
            else
              choosing(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: kit.apart(16),
                  children: [
                    for (final MapEntry(key: due, value: tasks)
                        in groups.entries)
                      KeyedSubtree(
                        key: ValueKey(due),
                        child: told(
                          kit.list(
                            context,
                            title: due?.name(w),
                            aside: due == null ? null : w.number(tasks.length),
                            rows: [
                              for (final task in tasks)
                                // A kit may give what it puts round a row the
                                // row's own key: the one to keep stands inside.
                                KeyedSubtree(
                                  key: ValueKey(task.id),
                                  child: TaskRow(
                                    key: _rows[(due, task.id)] ??= GlobalKey(),
                                    host,
                                    task,
                                  ),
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
      ),
    );
  }
}

/// When a task is due, as the lists part them.
enum Due {
  overdue,
  today,
  thisWeek,
  nextWeek,
  later;

  static Due of(Task task) {
    final days = task.due.difference(studyToday).inDays;
    final monday = addDays(mondayOf(studyToday), 7);
    return days < 0
        ? overdue
        : days == 0
        ? today
        : task.due.isBefore(monday)
        ? thisWeek
        : task.due.isBefore(addDays(monday, 7))
        ? nextWeek
        : later;
  }

  String name(StintWords w) => switch (this) {
    overdue => w.overdue,
    today => w.today,
    thisWeek => w.thisWeek,
    nextWeek => w.dueNextWeek,
    later => w.later,
  };
}

/// A task in a list: what it is, where it belongs, what goes on or when it is
/// due, and who does it.
class TaskRow extends StatelessWidget {
  const TaskRow(
    this.host,
    this.task, {
    super.key,
    this.onHold,
    this.hasMenu = true,
  });

  final StudioHost host;
  final Task task;
  final VoidCallback? onHold;

  /// Whether a right click opens its menu, too. Not where what is round it has
  /// one ([StudioKit.held]).
  final bool hasMenu;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = host.c, w = host.w;
    final picked = c.selected.contains(task.id);
    final row = SaysHowFar(
      task.id,
      // The row's own context: a kit may ask it what the row is of.
      builder: (_) => kit.listedRow(
        context,
        task.id,
        kit.row(
          context,
          key: ValueKey('row-${task.id}'),
          title: w.text(task.title),
          titleLines: 8,
          // Large type wraps the line rather than lose its date.
          factLines: 5,
          facts: [
            c.projectName(task.project),
            if (host.crew.doingOf(task.id) case final doing?)
              doing
            // Under "Today" its date is said.
            else if (task.due != studyToday || c.filters.sort != TaskSort.due)
              w.shortDate(task.due).replaceAll(' ', '\u00a0'),
          ].join(w.dot),
          leading: c.selecting && !kit.rowsShowPicked
              ? kit.sign(picked ? StudioSign.picked : StudioSign.notPicked)
              : kit.projectMark(context, task.project, small: true),
          selected: c.selected.isEmpty ? c.draft?.task.id == task.id : picked,
          onPressed: () =>
              c.selecting ? c.toggleSelection(task.id) : host.open(task),
          onHold: onHold,
          act: c.selecting
              ? null
              : context.isPhone
              ? GiveTo(task)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: kit.along(2),
                  children: [
                    GiveTo(task),
                    kit.rowMenu(
                      context,
                      '${w.actions}${w.dot}${task.id}',
                      open: (anchor) => openTaskMenu(
                        host,
                        anchor,
                        task,
                        '${w.actions}${w.dot}${task.id}',
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
    return CameBack(
      task.id,
      child: hasMenu
          ? kit.heldInList(
              context,
              label: rowMenuName(host, task),
              choices: taskChoices(host, task),
              child: row,
            )
          : row,
    );
  }
}

/// How many rows are picked, the commands on them, and the way out.
class _Picked extends StatelessWidget {
  const _Picked(this.host, this.ids);

  final StudioHost host;
  final Set<String> ids;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, w = host.w;
    return kit.card(
      context,
      StudioCard.picked,
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: kit.along(12),
        runSpacing: kit.down(8),
        children: [
          Semantics(
            liveRegion: true,
            child: KitText(
              w.selected(ids.length),
              style: kit.text(context).heading,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: kit.along(4),
            children: [
              for (final act in _actsOn(host, ids))
                kit.signButton(
                  context,
                  act.sign,
                  act.name,
                  ids.isEmpty ? null : act.run,
                  small: true,
                ),
              kit.signButton(
                context,
                StudioSign.close,
                w.stopSelecting,
                host.c.toggleSelection,
                small: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What can be done to these tasks, in a row's menu and over the picked rows
/// alike.
List<({String name, StudioSign sign, VoidCallback run})> _actsOn(
  StudioHost host,
  Set<String> selection,
) {
  final c = host.c, w = host.w, kit = host.kit, ids = Set.of(selection);
  final done =
      ids.isNotEmpty &&
      c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
  Future<void> act(VoidCallback perform) async {
    if (ids.contains(c.draft?.task.id) && !await host.mayLeave()) return;
    if (host.mounted) perform();
  }

  return [
    (
      name: done ? w.reopen : w.complete,
      sign: StudioSign.complete,
      run: () => act(() => c.changeTasks(ids, done: !done)),
    ),
    (
      name: w.move,
      sign: StudioSign.move,
      run: () => act(() async {
        final project = await kit.sheet<String>(
          host.context,
          title: w.move,
          builder: (sheet) => [
            for (final p in c.projects)
              kit.row(
                sheet,
                title: w.text(p.name),
                leading: kit.projectMark(sheet, p.id, small: true),
                onPressed: () => Navigator.pop(sheet, p.id),
              ),
          ],
        );
        if (host.mounted && project != null) {
          c.changeTasks(ids, project: project);
        }
      }),
    ),
    (
      name: w.delete,
      sign: StudioSign.delete,
      run: () => act(() {
        final removed = c.deleteTasks(ids);
        host.sayGone(
          host.context,
          w.deleted(removed.length),
          rows: removed.map((task) => task.id),
          undo: () => c.undoDelete(removed),
        );
      }),
    ),
  ];
}

/// Opens the menu of [task]'s row, at [anchor].
Future<void> openTaskMenu(
  StudioHost host,
  BuildContext anchor,
  Task task,
  String name,
) => host.kit.offer(anchor, label: name, choices: taskChoices(host, task));

/// The menu of [task]'s row, and what each choice does. A phone has no board
/// beside it: its menu moves the task from stage to stage.
List<StudioChoice<VoidCallback>> taskChoices(StudioHost host, Task task) {
  final c = host.c, w = host.w, kit = host.kit, ids = {task.id};
  if (c.selecting || c.selected.isNotEmpty) return _choicesAmong(host, task);
  final phone = host.context.isPhone, own = host.crew.stageOf(task);
  final stages = [
    if (phone)
      for (final stage in Stage.values)
        if (stage != own && stage != Stage.needsYou) stage,
  ];
  return [
    for (final stage in stages)
      StudioChoice(
        () => host.moveTo(task, stage),
        w.moveToStage(stage),
        leading: kit.state(workOf(stage), size: 16),
      ),
    for (final act in _actsOn(host, ids).skip(phone ? 1 : 0))
      StudioChoice(
        act.run,
        act.name,
        leading: kit.sign(act.sign),
        danger: act.sign == StudioSign.delete,
      ),
    StudioChoice(
      () {
        c.toggleSelection();
        c.toggleSelection(task.id);
      },
      w.selectSeveral,
      leading: kit.sign(StudioSign.selectSeveral),
    ),
  ];
}

/// What the menu of [task]'s row is called: as the task, or how many are picked
/// with it.
String rowMenuName(StudioHost host, Task task) =>
    switch (_chosenWith(host.c, task)) {
      1 => host.w.text(task.title),
      final count => host.w.selected(count),
    };

/// How many tasks the menu of [task]'s row is about while several are chosen:
/// all that are, on one of them, and [task] alone on another.
int _chosenWith(StintController c, Task task) =>
    c.selected.contains(task.id) ? c.selected.length : 1;

/// The menu of [task]'s row while rows are picked. One that is about several
/// says how many, each choice by itself where a menu has no heading; what it
/// does to [task] alone leaves the others picked.
List<StudioChoice<VoidCallback>> _choicesAmong(StudioHost host, Task task) {
  final c = host.c, kit = host.kit, count = _chosenWith(c, task);
  return [
    for (final (i, act) in _actsOn(
      host,
      count > 1 ? c.selected : {task.id},
    ).indexed)
      StudioChoice(
        act.run,
        count > 1 && !kit.menusHaveHeadings
            ? host.w.toSeveral(act.name, count)
            : act.name,
        leading: kit.sign(act.sign),
        danger: act.sign == StudioSign.delete,
        group: i == 0 && count > 1 ? host.w.selected(count) : null,
      ),
  ];
}

/// A task on the board: what it is, where it belongs, what goes on, when it is
/// due and who does it.
class TaskCard extends StatelessWidget {
  const TaskCard(this.task, {super.key, this.still = false});

  final Task task;

  /// Whether it is only a picture of the card, on its way under a finger.
  final bool still;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, text = kit.text(context);
    final crew = context.crew, c = crew.c, w = c.words;
    final stage = crew.stageOf(task);
    final late = !task.done && task.due.isBefore(studyToday);
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KitText(w.text(task.title), style: text.row),
        SizedBox(height: kit.down(2)),
        Facts([c.projectName(task.project)]),
        if (crew.doingOf(task.id) case final doing?)
          Padding(
            padding: EdgeInsets.only(top: kit.down(8)),
            child: Row(
              spacing: kit.along(8),
              children: [
                kit.state(
                  stage == Stage.needsYou
                      ? RawWorkState.needsYou
                      : RawWorkState.working,
                  size: 16,
                ),
                Expanded(
                  child: SaysHowFar(
                    task.id,
                    builder: (context) => KitText(
                      crew.doingOf(task.id) ?? doing,
                      style: text.quiet.copyWith(color: text.faint),
                    ),
                  ),
                ),
              ],
            ),
          ),
        SizedBox(height: kit.down(10)),
        Row(
          children: [
            Expanded(
              child: KitText(
                task.due == studyToday && !task.done
                    ? w.today
                    : w.shortDate(task.due),
                style: late ? text.late(text.small) : text.small,
              ),
            ),
            still
                ? kit.face(context, task.assignee, size: 28)
                : kit.toEdge(context, kit.faceInset, GiveTo(task)),
          ],
        ),
      ],
    );
    return still ? card : CameBack(task.id, inCard: true, child: card);
  }
}
