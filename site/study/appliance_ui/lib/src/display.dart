part of '../stint_appliance.dart';

/// The words on a display's glass: faint ones, and figures of one width.
TextStyle _faint(ApplianceThemeData t, {bool tiny = false}) =>
    t.textTheme.secondary.copyWith(
      fontSize: tiny ? 12 : null,
      height: 1.4,
      color: applianceDisplayFaint(t.colors, .7),
      fontFeatures: const [FontFeature.tabularFigures()],
    );

/// Figures on the glass, faint while they stand.
class _Figures extends StatelessWidget {
  const _Figures(this.value, {required this.size, this.lit = true});

  final String value;
  final double size;
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    final style = t.textTheme.display.copyWith(
      fontSize: size,
      height: 1.06,
      letterSpacing: 0,
      color: lit ? t.colors.onDisplay : applianceDisplayFaint(t.colors, .5),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Text(value, textDirection: TextDirection.ltr, style: style);
  }
}

/// Words with a lamp before their first line.
class _LampLine extends StatelessWidget {
  const _LampLine(
    this.words, {
    required this.style,
    this.lamp = const ApplianceLamp(lit: true, size: 7),
    this.spacing = 7,
  });

  final String words;
  final TextStyle style;
  final Widget lamp;
  final double spacing;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: spacing,
    children: [
      SizedBox(
        height: MediaQuery.textScalerOf(context)
            .scale(style.fontSize! * (style.height ?? 1.4)),
        child: Center(child: lamp),
      ),
      Expanded(child: Text(words, style: style)),
    ],
  );
}

/// How much of [whole] is done, a slot in the glass that fills; what has run
/// past the end is in red.
class _Share extends StatelessWidget {
  const _Share(this.done, this.whole);

  final int done, whole;
  static const height = 8.0;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = t.colors;
    final over = done > whole;
    final all = math.max(1, over ? done : whole);
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 3),
        child: SizedBox(
          height: height,
          child: ColoredBox(
            color: applianceDisplaySlot(c),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: over ? whole : done,
                  child: ColoredBox(color: c.onDisplay),
                ),
                if (over) const SizedBox(width: 2),
                Expanded(
                  flex: math.max(0, all - (over ? whole : done)),
                  child: over
                      ? ColoredBox(color: c.danger)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The task that runs: its time in large figures, how much of its estimate that
/// is, and under the glass the keys to stop it and to go on with another. Small,
/// it stands at the foot of the side of every other page.
class _RunningTask extends StatelessWidget {
  const _RunningTask({this.small = false});

  final bool small;

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.applianceTheme, ink = t.colors;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showApplianceCommandPalette(
      context: context,
      hint: w.switchTask,
      commands: [
        for (final task in choices)
          RawCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Widget reading(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: _Figures(
            value,
            size: small
                ? 26
                : context.isPhone
                ? 60
                : 76,
            lit: active,
          ),
        ),
      );
    }

    final clock = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
    final lamp = ApplianceLamp(lit: active, size: small ? 7 : 9);
    final name = shown == null ? w.noTimerTasks : w.text(shown.title);
    final stop = (
      active ? w.stopTimer : w.startTimer,
      active ? LucideIcons.square : LucideIcons.play,
      active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
    );

    if (small) {
      return Row(
        spacing: ApplianceSpacing.small,
        children: [
          Expanded(
            child: applianceGlass(
              t,
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      lamp,
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _faint(t),
                        ),
                      ),
                    ],
                  ),
                  clock,
                ],
              ),
            ),
          ),
          ApplianceTooltip(
            message: stop.$1,
            child: ApplianceIconButton(
              icon: Icon(stop.$2),
              semanticLabel: stop.$1,
              onPressed: stop.$3,
            ),
          ),
        ],
      );
    }

    return AppliancePanel(
      padding: const EdgeInsets.all(_inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          applianceGlass(
            t,
            padding: const EdgeInsets.fromLTRB(_inset, 14, _inset, _inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _LampLine(
                  name,
                  lamp: lamp,
                  spacing: ApplianceSpacing.small,
                  style: t.textTheme.heading.copyWith(
                    color: ink.onDisplay,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                clock,
                const SizedBox(height: 10),
                StreamBuilder<DateTime>(
                  stream: c.ticks(const Duration(minutes: 1)),
                  initialData: c.repository.now(),
                  builder: (_, now) {
                    final spent = active ? c.estimateAt(now.data!) : null;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        _Share(spent?.spent ?? 0, spent?.estimate ?? 1),
                        Text(
                          [
                            if (shown != null) c.projectName(shown.project),
                            if (!active)
                              w.stoppedTimer
                            else if (spent != null)
                              w.spentOfEstimate(spent.spent, spent.estimate),
                          ].join(w.dot),
                          style: _faint(t),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          // The words of the two keys keep one size.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: context.isPhone ? 1.4 : double.infinity,
            child: Row(
              spacing: 14,
              children: [
                Expanded(
                  child: ApplianceButton.filled(
                    onPressed: stop.$3,
                    icon: largeText(context) ? null : Icon(stop.$2),
                    child: StintTitle(stop.$1, alignment: Alignment.center),
                  ),
                ),
                Expanded(
                  child: ApplianceButton(
                    onPressed: choices.isEmpty ? null : pick,
                    child: StintTitle(
                      w.switchTask,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// What else runs: everybody at work, people and agents, a line each on one
/// display. A press opens what they are at.
class _AtWorkDisplay extends StatelessWidget {
  const _AtWorkDisplay();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final t = context.applianceTheme, ink = t.colors;
    final figure = _SlipLine.figures(t).copyWith(color: ink.onDisplay);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplianceSectionHeader(Text(w.atWorkNow)),
        AppliancePanel(
          padding: const EdgeInsets.all(_inset),
          child: applianceGlass(
            t,
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: ApplianceAnimatedRows<AtWork>(
              items: crew.atWork,
              keyOf: (now) => now.who,
              itemBuilder: (context, now) {
                final task = c.data.tasks
                    .where((t) => t.id == now.task)
                    .firstOrNull;
                // Deleted, it has no row to leave with.
                if (task == null) return const SizedBox.shrink();
                return MergeSemantics(
                  child: RawButton(
                    role: RawButtonRole.link,
                    onPressed: () => context.host.open(task),
                    builder: (context, states, _) => ColoredBox(
                      color: ink.onDisplay.withValues(
                        alpha: states.contains(WidgetState.pressed)
                            ? .16
                            : states.contains(WidgetState.hovered) ||
                                  states.contains(WidgetState.focused)
                            ? .08
                            : 0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: _inset,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: ApplianceSpacing.medium,
                          children: [
                            _LineSign(now.who),
                            Expanded(
                              child: SaysHowFar(
                                task.id,
                                builder: (context) => Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      w.text(task.title),
                                      style: t.textTheme.label.copyWith(
                                        color: ink.onDisplay,
                                      ),
                                    ),
                                    Text(
                                      [
                                        crew.shortName(now.who),
                                        c.projectName(task.project),
                                        if (now.of case final of?)
                                          w.countOf(now.done!, of),
                                      ].join(w.dot),
                                      style: _faint(t),
                                    ),
                                    if (now.of case final of?)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 5),
                                        child: _Share(now.done!, of),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: crew.seconds,
                              builder: (context, _, _) => Text(
                                w.duration(
                                  math.max(
                                    1,
                                    crew.now.difference(now.since).inMinutes,
                                  ),
                                ),
                                textAlign: TextAlign.end,
                                style: figure,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Who a line on the display is about, drawn in its ink.
class _LineSign extends StatelessWidget {
  const _LineSign(this.who);

  final String who;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, ink = t.colors.onDisplay;
    final sign = _agentSigns[who], name = context.crew.c.personName(who);
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: _markWidth,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: ink, width: 1.5),
            // Round about a person, an agent's as round as its sign elsewhere.
            borderRadius: BorderRadius.circular(
              sign == null ? 14 : cornerWith(t.shapeScheme.corners, 7),
            ),
          ),
          child: Center(
            child: sign != null
                ? Icon(sign, size: 17, color: ink)
                : MediaQuery.withNoTextScaling(
                    child: Text(
                      [
                        for (final part in name.split(' ').take(2))
                          part.characters.first,
                      ].join(),
                      style: t.textTheme.label.copyWith(
                        color: ink,
                        fontSize: 12,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// The minutes of a few days as the segments of a display, today's lit.
class _DaySegments extends StatelessWidget {
  const _DaySegments({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 96,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, c = t.colors, w = context.words;
    final most = math.max(1, minutes.fold(0, math.max));
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      // The words grow with the text as far as a day is wide.
      child: LayoutBuilder(
        builder: (context, box) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: math.max(1, box.maxWidth / 7 / 42),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: ApplianceSpacing.small,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Semantics(
                    label: '$name: ${w.duration(minutes[i])}',
                    excludeSemantics: true,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            minutes[i] == 0 ? '' : w.hours(minutes[i]),
                            style: _faint(
                              t,
                              tiny: true,
                            ).copyWith(color: c.onDisplay),
                          ),
                        ),
                        Container(
                          height: height,
                          width: double.infinity,
                          alignment: Alignment.bottomCenter,
                          decoration: BoxDecoration(
                            color: applianceDisplaySlot(c),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: FractionallySizedBox(
                            heightFactor: minutes[i] / most,
                            widthFactor: 1,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: i == today
                                    ? c.displaySignal
                                    : c.onDisplay,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                        StintTitle(
                          name,
                          among: names,
                          alignment: Alignment.center,
                          style: _faint(t, tiny: true).copyWith(
                            color: i == today ? c.onDisplay : null,
                            fontWeight: i == today ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
