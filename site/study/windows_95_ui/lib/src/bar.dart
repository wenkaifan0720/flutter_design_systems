part of '../stint_windows_95.dart';

/// The menus of Stint's window, with all that its tool bar has and more.
class _MenuBar extends StatelessWidget {
  const _MenuBar();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    return Win95MenuBar(
      semanticLabel: 'Stint',
      menus: [
        Win95MenuEntry(
          label: w.fileMenu,
          children: [
            for (final one in host.beginnings)
              Win95MenuEntry(
                label: one.name,
                icon: host.kit.sign(one.sign),
                onPressed: one.act,
              ),
            const Win95MenuEntry.divider(),
            Win95MenuEntry(label: w.signOut, onPressed: host.signOut),
          ],
        ),
        Win95MenuEntry(
          label: w.editMenu,
          children: [
            Win95MenuEntry(
              label: w.searchOrAsk,
              icon: const Win95Picture(_Pictures.find),
              shortcut: stintShortcut(context, LogicalKeyboardKey.keyK),
              onPressed: context.win95.openSearch,
            ),
          ],
        ),
        Win95MenuEntry(
          label: w.viewMenu,
          children: [
            for (final place in Place.tabs)
              Win95MenuEntry(
                label: w.nameOf(place),
                checked: c.place == place,
                isRadio: true,
                onPressed: () => host.go(place),
              ),
            const Win95MenuEntry.divider(),
            Win95MenuEntry(
              label: w.settings,
              onPressed: () => host.go(Place.settings),
            ),
          ],
        ),
        Win95MenuEntry(label: w.timerMenu, children: _timerEntries(context)),
        Win95MenuEntry(
          label: w.helpMenu,
          children: [
            Win95MenuEntry(label: w.takeTour, onPressed: host.takeTour),
          ],
        ),
      ],
    );
  }
}

/// What the timer can do, as rows of a menu.
List<Win95MenuEntry> _timerEntries(BuildContext context) {
  final host = context.host, c = context.crew.c, w = c.words;
  final (:task, :choices, :next) = host.timer;
  final runs = c.data.timer != null && task != null;
  return [
    Win95MenuEntry(
      label: runs ? w.stopTimer : w.startTimer,
      icon: Win95Picture(runs ? _Pictures.stop : _Pictures.play),
      onPressed: runs
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
    ),
    Win95MenuEntry(
      label: w.switchTask,
      icon: const Win95Picture(_Pictures.swap),
      onPressed: choices.isEmpty ? null : () => _switchTask(context),
    ),
  ];
}

/// The commands used most, under the menus.
class _ToolBar extends StatelessWidget {
  const _ToolBar();

  @override
  Widget build(BuildContext context) {
    final host = context.host, w = context.words;
    return Win95Toolbar(
      semanticLabel: w.startNew,
      children: [
        Win95ToolButton(
          icon: const Win95Picture(_Pictures.newTask),
          onPressed: host.create,
          child: Text(w.newTask),
        ),
        Win95ToolButton(
          icon: const Win95Picture(_Pictures.folder),
          onPressed: host.newProject,
          child: Text(w.newProject),
        ),
        Win95ToolButton(
          icon: const Win95Picture(_Pictures.clock),
          onPressed: host.addTime,
          child: Text(w.addEntry),
        ),
        const Win95Divider(axis: Axis.vertical),
        KeyedSubtree(
          key: context.win95.commandSpot,
          child: Win95Tooltip(
            message: stintSearchTip(
              context,
              w,
              keys: stintShortcut(context, LogicalKeyboardKey.keyK),
            ),
            child: Win95ToolButton(
              icon: const Win95Picture(_Pictures.find),
              onPressed: context.win95.openSearch,
              child: Text(w.searchOrAsk),
            ),
          ),
        ),
      ],
    );
  }
}

/// The line under the window: what waits, what an agent is at and how far, and who
/// works here.
class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final plan = c.todayTasks;
    final large = StintTextSize.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= context.px(700) * large;
        // On the two pages that are about the work.
        final counted =
            wide && const {Place.today, Place.tasks}.contains(context.place)
            ? crew.atWork.where((now) => now.of != null).firstOrNull
            : null;
        final task = counted == null
            ? null
            : c.data.tasks.where((t) => t.id == counted.task).firstOrNull;
        double across(int pixels) => pixels * large;
        String sayIt(AtWork now, Task task) => [
          crew.shortName(now.who),
          [
            w.text(task.title),
            if (now case AtWork(:final done?, :final of?)) w.countOf(done, of),
          ].join(w.listSeparator),
        ].join(w.dot);
        double roomFor(String words) =>
            widthOfAll(context, [
              TextSpan(text: words),
            ], context.look.textTheme.body) +
            context.px(12);
        final counts = [
          w.questionCount(crew.needs.length),
          w.progress(plan.where((t) => t.done).length, plan.length),
        ].join(w.listSeparator);
        return Win95StatusBar(
          panes: [
            Win95StatusPane(
              Text(counts),
              width: box.maxWidth >= context.px(460) * large
                  ? math.max(across(210), roomFor(counts))
                  : null,
            ),
            if (counted != null && task != null) ...[
              Win95StatusPane(
                SaysHowFar(
                  task.id,
                  // Where a pane has its words.
                  builder: (context) => Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: context.px(3),
                      top: context.px(1),
                    ),
                    child: KitText(
                      sayIt(counted, task),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.look.textTheme.body.copyWith(
                        color: context.look.colors.text,
                      ),
                    ),
                  ),
                ),
                width: math.max(across(210), roomFor(sayIt(counted, task))),
              ),
              Win95StatusPane(
                SaysHowFar(
                  task.id,
                  builder: (context) => Win95ProgressBar(
                    value: (counted.done ?? 0) / math.max(1, counted.of!),
                    semanticLabel: w.countOf(counted.done ?? 0, counted.of!),
                  ),
                ),
                width: across(150),
              ),
            ],
            if (box.maxWidth >= context.px(460) * large)
              Win95StatusPane(Text(c.personName('maya'))),
          ],
        );
      },
    );
  }
}

/// A window on the task bar.
typedef _OnBar = ({
  String title,
  Win95PictureData icon,
  bool front,
  VoidCallback onPressed,
});

/// The bar under the desk: the menu with all there is, a button for each window,
/// and the time.
class _TaskBar extends StatelessWidget {
  const _TaskBar({required this.windows});

  final List<_OnBar> windows;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final colors = context.look.colors, text = context.look.textTheme;
    final large = StintTextSize.of(context);
    final under = MediaQuery.viewPaddingOf(context).bottom;
    return RawToasterKeepClear(
      child: Win95Paint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, colors.face)
          ..rect(0, 1, canvas.width, 1, colors.light),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            context.px(2),
            context.px(4),
            context.px(2),
            context.px(2) + under,
          ),
          child: StintGroup(
            child: Row(
              spacing: context.px(3),
              children: [
                Win95Menu(
                  semanticLabel: w.startMenu,
                  banner: const Text('Stint'),
                  entries: _startEntries(context),
                  builder: (context, anchor) => _BarButton(
                    label: w.startMenu,
                    icon: _Pictures.clock,
                    down: anchor.isOpen,
                    isBold: true,
                    onPressed: anchor.toggle,
                  ),
                ),
                const SizedBox(width: 0),
                Expanded(
                  child: Row(
                    spacing: context.px(3),
                    children: [
                      for (final window in windows)
                        Flexible(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth: context.px(168) * large,
                            ),
                            child: Semantics(
                              selected: window.front,
                              child: _BarButton(
                                label: window.title,
                                icon: window.icon,
                                down: window.front,
                                isBold: window.front,
                                isWide: true,
                                onPressed: window.onPressed,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Win95Paint(
                  painter: (canvas) => canvas.edge(Win95Edge.status, colors),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.px(10),
                      vertical: context.px(4),
                    ),
                    child: StreamBuilder<DateTime>(
                      stream: c.ticks(const Duration(minutes: 1)),
                      initialData: c.repository.now(),
                      builder: (context, now) => KitText(
                        crew.stamp(now.data ?? c.repository.now()),
                        style: text.body.copyWith(color: colors.text),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// All of Stint in the menu of the task bar.
List<Win95MenuEntry> _startEntries(BuildContext context) {
  final host = context.host, c = context.crew.c, w = c.words;
  return [
    Win95MenuEntry(
      label: w.startNew,
      icon: const Win95Picture(_Pictures.newTask),
      children: [
        for (final one in host.beginnings)
          Win95MenuEntry(
            label: one.short,
            icon: host.kit.sign(one.sign),
            onPressed: one.act,
          ),
      ],
    ),
    Win95MenuEntry(
      label: w.searchOrAsk,
      icon: const Win95Picture(_Pictures.find),
      onPressed: context.win95.openSearch,
    ),
    const Win95MenuEntry.divider(),
    Win95MenuEntry(
      label: w.projects,
      icon: const Win95Picture(_Pictures.folder),
      children: [
        for (final project in c.projects)
          Win95MenuEntry(
            label: c.projectName(project.id),
            icon: const Win95Picture(_Pictures.folder),
            onPressed: () => host.openRoom(project.id),
          ),
      ],
    ),
    Win95MenuEntry(
      label: w.nameOf(Place.chats),
      icon: const Win95Picture(_Pictures.people),
      children: [
        for (final talk in context.crew.chats)
          Win95MenuEntry(
            label: context.crew.titleOf(talk),
            icon: Win95Picture(_talkPicture(context, talk.id)),
            onPressed: () => host.openTalk(talk.id),
          ),
      ],
    ),
    const Win95MenuEntry.divider(),
    Win95MenuEntry(
      label: w.settings,
      icon: const Win95Picture(_Pictures.sliders),
      onPressed: () => host.go(Place.settings),
    ),
    Win95MenuEntry(
      label: w.signOut,
      icon: const Win95Picture(_Pictures.person),
      onPressed: host.signOut,
    ),
  ];
}

/// A button on the task bar, pressed for what is open.
class _BarButton extends StatelessWidget {
  const _BarButton({
    required this.label,
    required this.icon,
    required this.down,
    required this.isBold,
    this.isWide = false,
    required this.onPressed,
  });

  final String label;
  final Win95PictureData icon;
  final bool down, isBold;

  /// Whether it takes all the width there is.
  final bool isWide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.look.textTheme, c = context.look.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      mouseCursor: SystemMouseCursors.basic,
      child: const SizedBox.shrink(),
      builder: (context, states, _) {
        final held = states.contains(WidgetState.pressed);
        final words = KitText(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: (isBold ? t.title : t.body).copyWith(color: c.text),
        );
        return ExcludeSemantics(
          child: Win95Paint(
            minSize: (0, Win95Theme.isTouched(context) ? 38 : 22),
            painter: (canvas) {
              final w = canvas.width, h = canvas.height;
              canvas.rect(0, 0, w, h, c.face);
              if (down) canvas.chequer(2, 2, w - 4, h - 4, c.light, c.face);
              canvas.edge(
                down || held ? Win95Edge.pressed : Win95Edge.button,
                c,
              );
              if (states.contains(WidgetState.focused)) {
                canvas.dots(3, 3, w - 6, h - 6, c.text);
              }
            },
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                context.px(4),
                context.px(down || held ? 3 : 2),
                context.px(6),
                context.px(down || held ? 1 : 2),
              ),
              child: Row(
                mainAxisSize: isWide ? MainAxisSize.max : MainAxisSize.min,
                spacing: context.px(4),
                children: [
                  _Drawing(icon),
                  Flexible(child: words),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Finds the task that the timer turns to.
Future<void> _switchTask(BuildContext context) {
  final host = context.host, c = context.crew.c, w = c.words;
  final runs = c.data.timer != null && host.timer.task != null;
  return showWin95CommandPalette(
    context,
    hintText: w.switchTask,
    commands: [
      for (final task in host.timer.choices)
        Win95Command(
          label: w.text(task.title),
          group: c.projectName(task.project),
          onPressed: () => runs ? c.track(task.id) : host.queue(task.id),
        ),
    ],
  );
}
