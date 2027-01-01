import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show rawReduceMotionOf;

import '../../stint_core.dart';
import '../kept_place.dart';
import 'kit.dart';
import 'studio.dart';
import 'tasks.dart';
import 'under_views.dart';

/// Tasks on a phone: one stage at a time across the whole width, its tasks by
/// when they are due. A swipe or a tab turns to the next stage. A task held
/// lifts off, and the tabs become the places to drop it; let go where it was, it
/// opens its menu.
class Stages extends StatefulWidget {
  const Stages({super.key});

  @override
  State<Stages> createState() => _StagesState();
}

class _StagesState extends State<Stages> {
  late final host = context.host;
  late final pages = PageController(
    initialPage: host.stage.index,
    keepPage: false,
  );

  /// The task in the air, the stage it is over, and how far it has gone.
  Task? lifted;
  Stage? over;
  double gone = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  void _turnTo(int page) {
    if (rawReduceMotionOf(context)) {
      pages.jumpToPage(page);
    } else {
      pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _drop(Task task, Stage stage) {
    HapticFeedback.lightImpact();
    host.moveTo(task, stage);
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, w = crew.c.words;
    return UnderViews(
      // The same height with a task in the air, so nothing moves under the
      // finger.
      views: Stack(
        alignment: Alignment.center,
        children: [
          Visibility.maintain(
            visible: lifted == null,
            child: kit.views(
              context,
              StudioViews(
                label: w.stage,
                names: [for (final s in Stage.values) w.taskStage(s)],
                counts: [
                  for (final s in Stage.values)
                    w.number(crew.inStage(s).length),
                ],
                open: host.stage.index,
                onChanged: _turnTo,
              ),
              wide: true,
            ),
          ),
          if (lifted case final task?)
            Positioned.fill(child: _places(context, task)),
        ],
      ),
      child: PageView(
        controller: pages,
        // A mouse turns the pages too.
        scrollBehavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        onPageChanged: (i) => setState(() => host.stage = Stage.values[i]),
        children: [
          for (final stage in Stage.values)
            KeptList(
              stage,
              child: StandsAtItsEnd(child: _StagePage(stage, rowOf: _liftable)),
            ),
        ],
      ),
    );
  }

  /// The four stages as places to let go of [task]. The one it is in takes
  /// nothing, nor does Needs you: only an agent's question puts a task there.
  Widget _places(BuildContext context, Task task) {
    final kit = context.kit, own = context.crew.stageOf(task);
    bool shut(Stage stage) => stage == own || stage == Stage.needsYou;
    return Row(
      spacing: kit.along(6),
      children: [
        for (final stage in Stage.values)
          Expanded(
            child: DragTarget<Task>(
              onWillAcceptWithDetails: (_) {
                if (shut(stage)) return false;
                HapticFeedback.selectionClick();
                setState(() => over = stage);
                return true;
              },
              onLeave: (_) => setState(() => over = null),
              onAcceptWithDetails: (d) => _drop(d.data, stage),
              builder: (context, _, _) => kit.dropPlace(
                context,
                context.words.taskStage(stage),
                over: over == stage,
                shut: shut(stage),
              ),
            ),
          ),
      ],
    );
  }

  Widget _liftable(Task task) {
    return Builder(
      builder: (anchor) {
        final picking = host.c.selecting;
        final name = host.w.text(task.title);
        void lift() => setState(() {
          lifted = task;
          gone = 0;
        });
        void letGo() => setState(() => lifted = over = null);
        final held = host.kit.held<Task>(
          anchor,
          data: task,
          label: rowMenuName(host, task),
          still: picking,
          choices: taskChoices(host, task),
          onLifted: lift,
          onLetGo: letGo,
          child: TaskRow(host, task, hasMenu: false),
        );
        if (held != null) return held;
        if (picking) return TaskRow(host, task);
        void menu() => openTaskMenu(host, anchor, task, name);
        final row = TaskRow(host, task, onHold: menu);
        return LongPressDraggable<Task>(
          data: task,
          delay: const Duration(milliseconds: 380),
          hapticFeedbackOnStart: true,
          // It hangs under the finger: the stages over it stay in sight.
          dragAnchorStrategy: (_, _, _) => const Offset(130, -14),
          onDragStarted: lift,
          onDragUpdate: (d) => gone += d.delta.distance,
          onDragEnd: (d) {
            letGo();
            if (!d.wasAccepted && gone < 12) menu();
          },
          feedback: SizedBox(
            width: 260,
            child: Builder(
              builder: (context) =>
                  host.kit.lifted(context, TaskCard(task, still: true)),
            ),
          ),
          childWhenDragging: Opacity(opacity: .3, child: row),
          child: row,
        );
      },
    );
  }
}

/// One stage's tasks, the ones due first at the top.
class _StagePage extends StatefulWidget {
  const _StagePage(this.stage, {required this.rowOf});

  final Stage stage;
  final Widget Function(Task task) rowOf;

  @override
  State<_StagePage> createState() => _StagePageState();
}

class _StagePageState extends State<_StagePage> {
  /// What is done goes back a long way: the latest come first.
  static const _latest = 12;

  // Where it was left. In a [NestedScrollView] Flutter doesn't put it back there,
  // as the head over it isn't laid out yet.
  double? _left;

  @override
  void initState() {
    super.initState();
    _left = PageStorage.maybeOf(context)?.readState(context) as double?;
  }

  void _goBack(BuildContext context) {
    final left = _left, list = Scrollable.of(context).position;
    _left = null;
    if (left == null || list.pixels == left) return;
    list.correctBy(left - list.pixels);
    PageStorage.maybeOf(context)?.writeState(context, left);
  }

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, host = context.host;
    final crew = context.crew, c = crew.c, w = c.words;
    final tasks = crew.inStage(widget.stage);
    final done = widget.stage == Stage.done;
    final all = !done || host.allDone;
    final shown = all ? tasks : tasks.take(_latest).toList();
    final groups = <Due?, List<Task>>{
      if (done)
        null: shown
      else
        for (final due in Due.values)
          due: [
            for (final task in shown)
              if (Due.of(task) == due) task,
          ],
    }..removeWhere((_, tasks) => tasks.isEmpty);
    final narrowed = c.filters.narrows;
    Widget told(Widget list) => done ? kit.settled(list) : list;
    // Not a [ListView]: where the list got shorter meanwhile, this one stands at its
    // end from the first frame.
    final list = SingleChildScrollView(
      padding: kit
          .margins(context)
          .copyWith(
            top: kit.apart(16),
            bottom: kit.down(24) + MediaQuery.paddingOf(context).bottom,
          ),
      child: LayoutBuilder(
        builder: (context, _) {
          _goBack(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (tasks.isEmpty)
                kit.empty(
                  context,
                  title: narrowed ? w.noMatches : w.nothingHere,
                  body: narrowed
                      ? w.searchHelp
                      : switch (widget.stage) {
                          Stage.needsYou => w.noAgentWaits,
                          _ => w.holdToMove,
                        },
                  act: narrowed ? w.reset : null,
                  onAct: narrowed ? host.resetFilters : null,
                ),
              for (final (i, MapEntry(key: due, value: tasks))
                  in groups.entries.indexed)
                Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : kit.apart(14)),
                  child: told(
                    kit.list(
                      context,
                      title: due?.name(w),
                      aside: due == null ? null : w.number(tasks.length),
                      rows: [for (final task in tasks) widget.rowOf(task)],
                    ),
                  ),
                ),
              if (shown.length < tasks.length)
                Padding(
                  padding: EdgeInsets.only(top: kit.between(14)),
                  child: Center(
                    child: kit.button(
                      context,
                      w.showAll(tasks.length),
                      () => setState(() => host.allDone = true),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    final order = [
      for (final tasks in groups.values)
        for (final task in tasks) task,
    ];
    return kit.pickingList(
      context,
      ids: [for (final task in order) task.id],
      picked: c.selected,
      picking: c.selecting,
      onPicking: (_) => c.toggleSelection(),
      onPicked: c.pickOnly,
      onMarked: c.mark,
      nameOf: (id) => w.text(order.firstWhere((task) => task.id == id).title),
      child: list,
    );
  }
}
