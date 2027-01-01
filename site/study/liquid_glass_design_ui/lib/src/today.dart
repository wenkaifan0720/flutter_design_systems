part of '../stint_liquid_glass_design.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya first, each question on a card she answers or sends away; then her day, and who is at work.
  Widget today() {
    // Beside the sidebar her face is in its head.
    final faced = frameOf(context) != _Frame.side;
    return _Page(
      title: w.today,
      timed: true,
      spot: commandSpot,
      // The day in one quiet line under the title.
      lead: w.dayHeading(studyToday),
      acts: [
        _New(beginnings),
        if (faced)
          GlassAvatar(
            size: 44,
            initials: initialsOf(w.avatarName(c.personName('maya'))),
            color: _hues['maya']!.at(context),
            semanticLabel: '${w.settings}, ${c.personName('maya')}',
            onPressed: () => go(Place.settings),
          ),
      ],
      body: WhenReady(
        this,
        builder: (context) => _timed(context, spot: timerSpot, _Columns(
          first: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NeedsYou(spot: needsSpot),
              if (putOff > 0)
                GlassListSection(
                  margin: EdgeInsets.zero,
                  children: [
                    GlassListRow(
                      leading: Icon(CupertinoIcons.clock, color: _Ink.secondary.at(context)),
                      title: Text(w.putOff(putOff)),
                      trailing: StintRowKey(child: _Button(w.bringBack, bringBack, small: true)),
                    ),
                  ],
                ),
            ],
          ),
          second: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [KeyedSubtree(key: planSpot, child: const _Plan()), const AtWorkNow()],
          ),
        )),
      ),
    );
  }
}

/// A page under the timer, where that has no place at the window's foot.
Widget _timed(BuildContext context, Widget page, {Key? spot}) => context.workspace.beside
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [_TimerCard(key: spot), page],
      )
    : page;

/// New: its menu comes out of the key's own glass.
class _New extends StatelessWidget implements _OnBar {
  const _New(this.beginnings);

  final List<({StudioSign sign, String short, String name, Future<void> Function() act})> beginnings;

  @override
  GlassBarItem item(BuildContext context) => GlassBarItem.menu(
    icon: const Icon(CupertinoIcons.plus),
    semanticLabel: context.words.startNew,
    menu: [for (final one in beginnings) GlassMenuItem(label: one.short, icon: ExcludeSemantics(child: Icon(_signs[one.sign])), onPressed: one.act)],
  );

  @override
  Widget build(BuildContext context) => GlassButtonGroup(items: [item(context)]);
}

/// The day's plan in Maya's order: a press checks a task off, its grabber moves it.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks, muted = _Ink.secondary.at(context);
    final header = _Head(w.todaysPlan, end: tasks.isEmpty ? null : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)));
    if (tasks.isEmpty) {
      return GlassListSection(margin: EdgeInsets.zero, header: header, children: [GlassListRow(title: Text(w.noTasksToday))]);
    }
    return GlassReorderableSection<Task>(
      margin: EdgeInsets.zero,
      header: header,
      items: tasks,
      keyOf: (task) => task.id,
      labelOf: (task) => w.text(task.title),
      grabberLabel: w.dragToMove,
      onReorder: c.movePlan,
      itemBuilder: (context, task, grabber) {
        void check() => c.changeTasks([task.id], done: !task.done);
        return MergeSemantics(
          child: Semantics(
            checked: task.done,
            child: GlassListRow(
              key: ValueKey('plan-${task.id}'),
              leading: ExcludeSemantics(
                child: GlassCheckCircle(value: task.done, style: GlassCheckCircleStyle.completion, onChanged: (_) => check()),
              ),
              title: Text(w.text(task.title), style: task.done ? TextStyle(color: muted) : null),
              subtitle: Text(c.projectName(task.project)),
              onTap: check,
              // A touch on the grabber alone is not one on the row.
              trailing: GestureDetector(excludeFromSemantics: true, onTap: () {}, child: grabber),
            ),
          ),
        );
      },
    );
  }
}
