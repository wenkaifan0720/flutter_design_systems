part of '../stint_liquid_glass_design.dart';

extension _Today on _Desk {
  Widget today() {
    final scroll = scrolls[Place.today]!;
    return page(
      scroll: scroll,
      title: w.place(Place.today),
      // On a wide window the two keys share one glass, as an iPad's toolbar puts them (Search and Help in one capsule),
      // their symbols drawn as large and heavy as an iPad's.
      trailing: _tabsFor(context) == _Tabs.bar
          ? [KeyedSubtree(key: tourTargets[3], child: barButton(w.commands, CupertinoIcons.search, commands)), barButton(w.takeTour, CupertinoIcons.question, c.startTour)]
          : [
              KeyedSubtree(
                key: tourTargets[3],
                child: GlassButtonGroup(
                  items: [
                    GlassBarItem(icon: const _SearchGlyph(), semanticLabel: w.commands, onPressed: commands),
                    GlassBarItem(icon: const _HelpGlyph(), semanticLabel: w.takeTour, onPressed: c.startTour),
                  ],
                ),
              ),
            ],
      body: (room) => data(
        () => _Scroll(
          controller: scroll,
          padding: room,
          children: [
            _greeting(),
            const SizedBox(height: 14),
            KeyedSubtree(key: tourTargets[0], child: _timer()),
            const SizedBox(height: 12),
            KeyedSubtree(key: tourTargets[2], child: _week()),
            _cardRoom,
            KeyedSubtree(key: tourTargets[1], child: _plan()),
            ..._agenda(),
            _feed(),
          ],
        ),
      ),
    );
  }

  Widget _greeting() {
    final muted = _Ink.secondary.at(context);
    return Padding(
      padding: _sides(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: muted),
          ),
          Semantics(
            header: true,
            child: Text(w.greeting, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.25)),
          ),
        ],
      ),
    );
  }

  // What the timer's second key offers, here and in the sidebar's More alike: the open tasks it can go to, Switch task while one runs and
  // Start a timer while none does; nothing to pick when no other task is open.
  ({bool running, List<Task> choices, VoidCallback? pick}) _timerChoice() {
    final timer = c.data.timer, running = c.currentTask('maya') != null && timer != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    return (running: running, choices: choices, pick: choices.isEmpty ? null : () => _chooseTimer(running, choices));
  }

  Future<void> _chooseTimer(bool running, List<Task> tasks) async {
    final id = await choose<String>(
      running ? w.switchTask : w.startTimer,
      {for (final task in tasks) task.id: w.text(task.title)},
      subtitles: {for (final task in tasks) task.id: c.projectName(task.project)},
      searchable: true,
    );
    if (mounted && id != null) c.track(id);
  }

  // The timer on a plain card: what runs and for how long, a bar of that against its estimate, and its keys.
  Widget _timer() {
    final muted = _Ink.secondary.at(context);
    final timer = c.data.timer, task = c.currentTask('maya');
    final running = task != null && timer != null;
    final latest = c.data.activity.firstOrNull;
    final receipt = !running && latest != null && latest.person == 'maya' && latest.kind == ActivityKind.logged ? latest : null;
    final (:choices, :pick, running: _) = _timerChoice();
    final large = largeText(context), wide = _tabsFor(context) != _Tabs.bar;
    // On a wide window at the large control size, as the iPad's (50 high).
    final size = wide ? GlassButtonSize.large : GlassButtonSize.medium;
    final stop = mainKey(GlassButton(
      key: const ValueKey('today-action-first'),
      size: size,
      tint: _Ink.red.at(context),
      icon: const Icon(CupertinoIcons.stop_fill),
      onPressed: c.stopTimer,
      child: Text(w.stopTimer),
    ));
    final change = mainKey(GlassButton(
      key: const ValueKey('today-action-last'),
      size: size,
      tint: running ? null : _Ink.accent(context),
      icon: running ? null : const Icon(CupertinoIcons.play_fill),
      onPressed: pick,
      child: Text(running ? w.switchTask : w.startTimer),
    ));
    // On a wide window the keys hug their words at the card's leading inset, 12 apart (Stop 116 wide, Switch task 127.5).
    final keys = wide
        ? Wrap(spacing: 12, runSpacing: 10, children: [if (running) stop, change])
        : !running
        ? SizedBox(width: double.infinity, child: change)
        : large
        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [stop, change])
        : _KeyPair(spacing: 10, children: [stop, change]);
    Widget readout(DateTime now) {
      final value = w.elapsed(timer == null ? Duration.zero : now.difference(timer.start));
      final saved = receipt == null ? null : w.duration(receipt.minutes);
      final spent = c.estimateAt(now);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Semantics(
            identifier: 'stint-elapsed',
            label: saved ?? w.elapsedLabel(value),
            excludeSemantics: true,
            child: FittedBox(
              alignment: AlignmentDirectional.centerStart,
              fit: BoxFit.scaleDown,
              child: Text(
                saved ?? value,
                key: const ValueKey('today-timer-digits'),
                textDirection: saved == null ? TextDirection.ltr : null,
                style: const TextStyle(fontSize: 46, height: 1.1, fontWeight: FontWeight.w300, letterSpacing: -1, fontFeatures: [FontFeature.tabularFigures()]),
              ),
            ),
          ),
          if (spent != null)
            GlassProgressBar(
              value: spent.estimate == 0 ? 1 : math.min(spent.spent / spent.estimate, 1),
              label: Text(w.againstEstimate, style: TextStyle(fontSize: 13, color: muted)),
              valueLabel: Text(w.spentOfEstimate(spent.spent, spent.estimate)),
            ),
        ],
      );
    }

    return _Card(
      key: const ValueKey('today-timer-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            spacing: 6,
            children: [
              Icon(CupertinoIcons.stopwatch_fill, key: const ValueKey('today-timer-lamp'), size: 18, applyTextScaling: true, color: running ? _Ink.orange.at(context) : muted),
              Expanded(
                child: Text(
                  running ? w.runningTimer : w.stoppedTimer,
                  key: const ValueKey('today-timer-label'),
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: muted),
                ),
              ),
            ],
          ),
          Text(
            running
                ? w.text(task.title)
                : receipt == null
                ? w.chooseTask
                : w.text(receipt.subject),
            key: const ValueKey('today-timer-title'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
          if (running)
            Text('${c.projectName(task.project)}${w.dot}${w.since(timer.start)}', style: TextStyle(fontSize: 15, color: muted))
          else if (receipt != null)
            Semantics(
              liveRegion: true,
              child: Text(w.eventAction(receipt, c.personName(receipt.person)), style: TextStyle(fontSize: 15, color: muted)),
            )
          else if (choices.isEmpty)
            Text(w.noTimerTasks, style: TextStyle(fontSize: 15, color: muted)),
          const SizedBox(height: 4),
          if (timer == null)
            readout(c.repository.now())
          else
            StreamBuilder<DateTime>(stream: c.ticks(const Duration(seconds: 1)), initialData: c.repository.now(), builder: (context, snapshot) => readout(snapshot.data!)),
          const SizedBox(height: 10),
          if (!running && choices.isEmpty) Semantics(button: true, enabled: false, label: w.startTimer, excludeSemantics: true, child: keys) else keys,
        ],
      ),
    );
  }

  // The week so far, two figures side by side, each opening its page; the hours carry the week's days as a line.
  Widget _week() {
    final week = mondayOf(studyToday);
    final daily = c.dailyMinutes(week);
    final open = GlassStat(key: const ValueKey('today-stat-tasks'), label: w.openTasks, value: w.number(c.openTasks.length), shadow: false, onPressed: () => go(Place.tasks));
    final hours = GlassStat(
      key: const ValueKey('today-stat-hours'),
      label: w.hoursThisWeek,
      value: w.duration(c.totalMinutes(week)),
      // The days so far: the week's line stops at today rather than falling to the days still to come.
      history: [for (final m in daily.take(studyToday.difference(week).inDays + 1)) m / 60],
      historySummary: c.hoursSpoken,
      shadow: false,
      onPressed: () => go(Place.time),
    );
    return Padding(
      padding: _sides(context),
      child: largeText(context) ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 12, children: [open, hours]) : _Even(children: [open, hours]),
    );
  }

  // The day's plan: a done task's words go grey, as Reminders' do; the rows are put in order by their grabbers.
  Widget _plan() {
    final tasks = c.todayTasks;
    final muted = _Ink.secondary.at(context);
    final header = Text(w.todaysPlan);
    final footer = tasks.isEmpty ? null : Text(w.progress(tasks.where((t) => t.done).length, tasks.length));
    if (tasks.isEmpty) {
      return GlassListSection(
        key: const ValueKey('today-plan'),
        header: header,
        children: [GlassListRow(title: Text(w.noTasksToday))],
      );
    }
    return GlassReorderableSection<Task>(
      key: const ValueKey('today-plan'),
      header: header,
      footer: footer,
      items: tasks,
      keyOf: (task) => task.id,
      labelOf: (task) => w.text(task.title),
      grabberLabel: w.dragToMove,
      onReorder: c.movePlan,
      itemBuilder: (context, task, grabber) => _led(
        task.id,
        GlassListRow(
          key: ValueKey('plan-${task.id}'),
          leading: KeyedSubtree(
            key: ValueKey('today-plan-lead-${task.id}'),
            child: GlassCheckCircle(
              value: task.done,
              style: GlassCheckCircleStyle.completion,
              semanticLabel: w.text(task.title),
              onChanged: (done) => c.changeTasks([task.id], done: done),
            ),
          ),
          title: Text(w.text(task.title), style: task.done ? TextStyle(color: muted) : null),
          subtitle: Text(c.projectName(task.project)),
          onTap: _opens(task),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (c.data.timer?.taskId == task.id)
                Icon(
                  CupertinoIcons.stopwatch_fill,
                  key: const ValueKey('today-plan-running'),
                  size: 18,
                  applyTextScaling: true,
                  color: _Ink.orange.at(context),
                  semanticLabel: w.runningTimer,
                ),
              // A touch on the grabber alone is not one on the row.
              GestureDetector(excludeFromSemantics: true, onTap: () {}, child: grabber),
            ],
          ),
        ),
      ),
    );
  }

  /// Opens the [task] a row is about; a row about none leads nowhere.
  VoidCallback? _opens(Task? task) => task == null ? null : () => open(task);

  /// The task a line names: an entry or an event holds its title alone.
  Task? _named(TeamText title, [String? project]) => c.data.tasks.where((t) => t.title == title && (project == null || t.project == project)).firstOrNull;

  List<Widget> _agenda() {
    final muted = _Ink.secondary.at(context);
    final blocks = c.todayBlocks, later = c.laterThisWeek;
    return [
      GlassListSection(
        header: Text(w.timeBlocks),
        children: [
          if (blocks.isEmpty) GlassListRow(title: Text(w.noBlocks)),
          for (final (i, entry) in blocks.indexed)
            GlassListRow(
              leading: Icon(CupertinoIcons.clock, key: ValueKey('today-blocks-lead-$i'), color: muted),
              title: Text(w.timeRange(entry)),
              subtitle: Text('${w.text(entry.note)}${w.dot}${c.projectName(entry.project)}'),
              onTap: _opens(_named(entry.note, entry.project)),
            ),
        ],
      ),
      GlassListSection(
        header: Text(w.laterThisWeek),
        children: [
          if (later.isEmpty) GlassListRow(title: Text(w.allClear)),
          for (final task in later)
            _led(
              task.id,
              GlassListRow(
                leading: Icon(CupertinoIcons.calendar, key: ValueKey('today-later-lead-${task.id}'), color: muted),
                title: Text(w.text(task.title)),
                subtitle: Text('${w.weekday(task.due)}${w.dot}${c.projectName(task.project)}'),
                accessory: GlassRowAccessory.chevron,
                onTap: () => open(task),
              ),
            ),
        ],
      ),
      GlassListSection(
        header: Text(w.teamActivity),
        children: [
          for (final person in team)
            GlassListRow(
              leading: GlassAvatar(key: ValueKey('today-team-lead-${person.id}'), size: 36, initials: w.text(person.name).split(' ').map((s) => s.characters.first).join()),
              title: Text(w.text(person.name)),
              subtitle: Text(switch (c.currentTask(person.id)) {
                final task? => w.text(task.title),
                null => w.notTracking,
              }),
              onTap: _opens(c.currentTask(person.id)),
            ),
        ],
      ),
    ];
  }

  // What the studio did, down a timeline in the order it happened, the latest last.
  Widget _feed() => StreamBuilder<DateTime>(
    key: const ValueKey('today-feed'),
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (context, snapshot) {
      final events = c.data.activity.reversed.toList();
      return _Section(
        header: w.recentActivity,
        child: events.isEmpty
            ? Text(w.noActivity)
            : GlassTimeline(
                index: events.length - 1,
                entries: [
                  for (final event in events)
                    GlassTimelineEntry(
                      title: Text(w.eventAction(event, c.personName(event.person))),
                      subtitle: Text(w.text(event.subject)),
                      time: Text(w.timeAgo(event.at, snapshot.data!).replaceAll(' ', '\u{a0}')),
                      onTap: _opens(_named(event.subject)),
                    ),
                ],
              ),
      );
    },
  );
}

/// Two keys sharing a row equally while the words of each keep one line in its half; else one over the other, [spacing] apart and the first on
/// top, as at the larger text sizes.
class _KeyPair extends MultiChildRenderObjectWidget {
  const _KeyPair({required this.spacing, required super.children});

  final double spacing;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderKeyPair(spacing, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderKeyPair renderObject) => renderObject
    ..spacing = spacing
    ..direction = Directionality.of(context);
}

class _KeyPairData extends ContainerBoxParentData<RenderBox> {}

class _RenderKeyPair extends RenderBox with ContainerRenderObjectMixin<RenderBox, _KeyPairData>, RenderBoxContainerDefaultsMixin<RenderBox, _KeyPairData> {
  _RenderKeyPair(this._spacing, this._direction);

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _KeyPairData) child.parentData = _KeyPairData();
  }

  List<RenderBox> get _keys => [for (var key = firstChild; key != null; key = childAfter(key)) key];

  double _half(double width) => (width - _spacing * (childCount - 1)) / childCount;

  // Whether a key's words need more than its half of [width] to keep one line.
  bool _stacked(double width) => _keys.any((key) => key.getMaxIntrinsicWidth(double.infinity) > _half(width));

  double _height(double width, double Function(RenderBox key, double width) of) {
    if (childCount == 0) return 0;
    if (_stacked(width)) return _keys.fold(0.0, (sum, key) => sum + of(key, width)) + _spacing * (childCount - 1);
    return _keys.fold(0.0, (most, key) => math.max(most, of(key, _half(width))));
  }

  @override
  double computeMinIntrinsicWidth(double height) => _keys.fold(0.0, (most, key) => math.max(most, key.getMinIntrinsicWidth(height)));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _keys.fold(0.0, (most, key) => math.max(most, key.getMaxIntrinsicWidth(height))) * childCount + _spacing * math.max(childCount - 1, 0);

  @override
  double computeMinIntrinsicHeight(double width) => _height(width, (key, width) => key.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _height(width, (key, width) => key.getMaxIntrinsicHeight(width));

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final width = constraints.maxWidth, keys = _keys;
    if (keys.isEmpty) return constraints.smallest;
    Size place(RenderBox key, BoxConstraints box) => dry ? key.getDryLayout(box) : (key..layout(box, parentUsesSize: true)).size;
    if (_stacked(width)) {
      var y = 0.0;
      for (final key in keys) {
        final size = place(key, BoxConstraints.tightFor(width: width));
        if (!dry) (key.parentData! as _KeyPairData).offset = Offset(0, y);
        y += size.height + _spacing;
      }
      return constraints.constrain(Size(width, y - _spacing));
    }
    final half = _half(width), sizes = [for (final key in keys) place(key, BoxConstraints.tightFor(width: half))];
    final high = sizes.fold(0.0, (most, size) => math.max(most, size.height));
    if (!dry) {
      for (final (i, key) in keys.indexed) {
        final x = i * (half + _spacing);
        (key.parentData! as _KeyPairData).offset = Offset(_direction == TextDirection.rtl ? width - x - half : x, (high - sizes[i].height) / 2);
      }
    }
    return constraints.constrain(Size(width, high));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _layout(constraints, dry: true);

  @override
  void performLayout() => size = _layout(constraints, dry: false);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) => defaultHitTestChildren(result, position: position);
}
