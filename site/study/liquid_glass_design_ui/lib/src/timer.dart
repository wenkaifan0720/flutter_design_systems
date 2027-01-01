part of '../stint_liquid_glass_design.dart';

/// Maya's time as it runs, told every second.
class _Clock extends StatelessWidget {
  const _Clock({required this.style});

  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, running = c.data.timer;
    Widget clock(DateTime now) {
      final value = w.elapsed(running == null ? Duration.zero : now.difference(running.start));
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: Text(
          value,
          maxLines: 1,
          textDirection: TextDirection.ltr,
          style: style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
        ),
      );
    }

    return running == null
        ? clock(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => clock(now.data!),
          );
  }
}

/// Chooses the task the timer goes on with, or would start.
Future<void> _switchTask(BuildContext context) async {
  final host = context.host, c = host.c;
  final (:task, :choices, next: _) = host.timer;
  final active = task != null;
  final id = await _raise<String>(context, title: host.w.switchTask, builder: (_) => [_TaskPicker(choices)]);
  if (id != null) active ? c.track(id) : host.queue(id);
}

class _TaskPicker extends StatefulWidget {
  const _TaskPicker(this.tasks);

  final List<Task> tasks;

  @override
  State<_TaskPicker> createState() => _TaskPickerState();
}

class _TaskPickerState extends State<_TaskPicker> {
  String words = '';

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, kit = context.kit, want = words.trim().toLowerCase();
    final found = [
      for (final task in widget.tasks)
        if (w.text(task.title).toLowerCase().contains(want)) task,
    ];
    void take(Task task) => Navigator.pop(context, task.id);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): () {
          if (found.isNotEmpty) take(found.first);
        },
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: GlassTextField(
              hintText: w.search,
              semanticLabel: w.search,
              autofocus: true,
              textInputAction: TextInputAction.done,
              leading: Icon(CupertinoIcons.search, size: 18, color: _Ink.secondary.at(context)),
              onChanged: (v) => setState(() => words = v),
              onSubmitted: (_) {
                if (found.isNotEmpty) take(found.first);
              },
            ),
          ),
          if (found.isEmpty)
            kit.empty(context, title: w.noMatches)
          else
            GlassListSection(
              margin: EdgeInsets.zero,
              children: [
                for (final task in found)
                  kit.row(
                    context,
                    leading: kit.projectMark(context, task.project, small: true),
                    title: w.text(task.title),
                    facts: c.projectName(task.project),
                    onPressed: () => take(task),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The running timer over a phone's tabs, as what plays stands over Music's: its task, how long it has run, and the keys that switch it to
/// another task and stop it. A press opens it. Stopped, it offers the task it would start.
class _Playing extends StatelessWidget {
  const _Playing({super.key});

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words, kit = context.kit;
    final (:task, :choices, :next) = host.timer;
    final active = task != null && c.data.timer != null, shown = active ? task : next;
    // In the row of a bar that has shrunk there is room for the task and its key alone.
    final inline = GlassTabBar.accessoryPlaceOf(context) == GlassAccessoryPlace.inline, desk = GlassDevice.of(context) == GlassDevice.desktop;
    final spent = active ? c.estimateAt(c.repository.now()) : null;
    return MediaQuery.withNoTextScaling(
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: desk ? 4 : 6),
        child: Row(
          children: [
            Expanded(
              child: RawButton(
                onPressed: shown == null ? null : () => _openTimer(context, from: key),
                semanticLabel: [
                  if (active) w.runningTimer else w.stoppedTimer,
                  if (shown != null) w.text(shown.title) else w.noTimerTasks,
                  if (spent != null) w.spentOfEstimate(spent.spent, spent.estimate),
                ].join(w.listSeparator),
                mouseCursor: SystemMouseCursors.click,
                // The ring of the keys lies within the pill, from its start on.
                builder: (context, states, _) => GlassFocusRing(
                  shown: states.contains(WidgetState.focused),
                  inside: true,
                  child: _Paler(
                    states.contains(WidgetState.pressed) ? .5 : 1,
                    child: Container(
                      height: desk ? 36 : 44,
                      padding: EdgeInsetsDirectional.only(start: desk ? 8 : 9, end: desk ? 12 : 0),
                      child: Row(
                        spacing: 9,
                        children: [
                          if (shown != null) ExcludeSemantics(child: kit.projectMark(context, shown.project, small: true)),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Said with the button's name; the clock is heard after it.
                                ExcludeSemantics(
                                  child: Text(
                                    shown == null ? w.noTimerTasks : w.text(shown.title),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: desk ? 13 : 15, height: desk ? 16.13 / 13 : 19 / 15, fontWeight: FontWeight.w600),
                                  ),
                                ),
                                Row(
                                  spacing: 6,
                                  children: [
                                    _Clock(style: TextStyle(fontSize: desk ? 11 : 13, height: desk ? 13 / 11 : 16.13 / 13, color: active ? GlassScope.accentWordsOf(context) : _Ink.secondary.at(context))),
                                    if (shown != null && !inline)
                                      Expanded(
                                        child: Text(
                                          c.projectName(shown.project),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: desk ? 11 : 13, height: desk ? 13 / 11 : 16.13 / 13, color: _Ink.secondary.at(context)),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!inline)
              _BarKey(CupertinoIcons.arrow_right_arrow_left, label: w.switchTask, onPressed: choices.isEmpty ? null : () => _switchTask(context)),
            _BarKey(
              active ? CupertinoIcons.stop_fill : CupertinoIcons.play_fill,
              label: active ? w.stopTimer : w.startTimer,
              onPressed: active
                  ? c.stopTimer
                  : next == null
                  ? null
                  : () => c.track(next.id),
            ),
          ],
        ),
      ),
    );
  }
}

/// A sign in the ink on the glass it stands on.
class _BarKey extends StatelessWidget {
  const _BarKey(this.icon, {required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop;
    return GlassButton.plain(
      onPressed: onPressed,
      semanticLabel: label,
      color: _Ink.label.at(context),
      icon: SizedBox(width: desk ? 28 : 40, height: desk ? 28 : 44, child: Icon(icon, size: desk ? 14 : 19)),
    );
  }
}

/// The timer by itself on a sheet, as Music opens what plays: on a phone it grows out of the glass over the tabs, whose key is [from].
void _openTimer(BuildContext context, {Key? from}) => _raise<void>(
  context,
  from: from,
  title: context.host.timer.task == null ? context.host.w.stoppedTimer : context.host.w.runningTimer,
  builder: (_) => const [Padding(padding: EdgeInsets.symmetric(horizontal: 4, vertical: 12), child: _Timer(large: true))],
);

/// Maya's timer: how long it has run, on what, and how that stands against the estimate, with its keys.
class _Timer extends StatelessWidget {
  const _Timer({this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context), c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null, shown = active ? task : next;
    final desk = GlassDevice.of(context) == GlassDevice.desktop;
    final change = kit.button(context, w.switchTask, choices.isEmpty ? null : () => _switchTask(context), wide: large);
    final key = GlassSettings(
      glass: false,
      child: GlassButton(
        size: large ? GlassButtonSize.large : GlassButtonSize.medium,
        tint: active ? _Ink.red.at(context) : _Ink.accent(context),
        icon: Icon(active ? CupertinoIcons.stop_fill : CupertinoIcons.play_fill),
        onPressed: active
            ? c.stopTimer
            : next == null
            ? null
            : () => c.track(next.id),
        child: Text(active ? w.stopTimer : w.startTimer),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: large ? 20 : 12,
      children: [
        if (shown != null)
          Row(
            spacing: 12,
            children: [
              kit.projectMark(context, shown.project),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.text(shown.title), style: text.name),
                    Facts([c.projectName(shown.project), if (active) w.since(running.start)]),
                  ],
                ),
              ),
            ],
          )
        else
          Text(w.noTimerTasks, style: text.quiet),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: large ? Alignment.center : AlignmentDirectional.centerStart,
          child: _Clock(
            style: TextStyle(
              fontSize: large
                  ? 64
                  : desk
                  ? 32
                  : 46,
              height: 1.1,
              fontWeight: FontWeight.w300,
              letterSpacing: -1,
              color: active ? null : _Ink.secondary.at(context),
            ),
          ),
        ),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => GlassProgressBar(
                value: estimate == 0 ? 1 : math.min(spent / estimate, 1),
                label: Text(w.againstEstimate, style: text.small),
                valueLabel: Text(w.spentOfEstimate(spent, estimate)),
              ),
              null => const SizedBox.shrink(),
            },
          ),
        if (large)
          StintPair(first: SizedBox(width: double.infinity, child: key), second: change)
        else
          Wrap(spacing: 8, runSpacing: 8, children: [key, change]),
      ],
    );
  }
}
