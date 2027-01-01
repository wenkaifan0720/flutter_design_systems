part of '../stint_lacquer.dart';

/// The clock over the desk: the time of day, and along its rim the stretch since
/// the task was begun, brass as far as was estimated, red from there.
class _Clock extends StatelessWidget {
  const _Clock({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    return ExcludeSemantics(
      child: StreamBuilder<DateTime>(
        stream: c.ticks(const Duration(minutes: 1)),
        initialData: c.repository.now(),
        builder: (context, now) {
          final timer = c.data.timer, spent = c.estimateAt(now.data!);
          return CustomPaint(
            size: Size.square(size),
            painter: _ClockPainter(
              now: now.data!,
              start: timer?.start,
              planned: spent == null
                  ? null
                  : math.max(
                      0,
                      spent.estimate -
                          // What was spent before the timer was started this time.
                          math.max(
                            0,
                            spent.spent -
                                now.data!.difference(timer!.start).inMinutes,
                          ),
                    ),
              colors: context.lacquerTheme.colors,
            ),
          );
        },
      ),
    );
  }
}

class _ClockPainter extends CustomPainter {
  const _ClockPainter({
    required this.now,
    required this.start,
    required this.planned,
    required this.colors,
  });

  final DateTime now;
  final DateTime? start;

  /// The minutes the task may still take from [start] on.
  final int? planned;
  final LacquerColors colors;

  /// Where the hour hand stands at [time].
  static double _angle(DateTime time) =>
      (time.hour % 12 * 60 + time.minute) / 720 * 2 * math.pi - math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final c = colors, middle = size.center(Offset.zero);
    final r = size.shortestSide / 2, fine = r < 40;
    Offset at(double angle, double radius) =>
        middle + Offset.fromDirection(angle, radius);
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    // The face, rays from its middle, two brass rings round it.
    canvas.drawCircle(middle, r - 1, Paint()..color = c.sunk);
    if (!fine) {
      final ray = Paint()..color = c.metal.withValues(alpha: .13);
      for (var i = 0; i < 48; i += 2) {
        final a = i / 48 * 2 * math.pi, b = (i + 1) / 48 * 2 * math.pi;
        canvas.drawPath(
          Path()
            ..moveTo(middle.dx, middle.dy)
            ..lineTo(at(a, r * .66).dx, at(a, r * .66).dy)
            ..lineTo(at(b, r * .66).dx, at(b, r * .66).dy)
            ..close(),
          ray,
        );
      }
    }
    canvas
      ..drawCircle(middle, r - 1, line(c.metal, fine ? 1.5 : 2.5))
      ..drawCircle(middle, r * .72, line(c.metal.withValues(alpha: .6), 1));

    // The task's stretch of the day, on the hours' scale.
    if (start case final start?) {
      final rim = Rect.fromCircle(center: middle, radius: r * .84);
      final width = r * .15, from = _angle(start);
      final gone = now.difference(start).inMinutes.clamp(0, 720);
      final inTime = math.min(gone, planned ?? gone);
      double sweep(int minutes) => minutes / 720 * 2 * math.pi;
      Paint band(Color color) => line(color, width);
      canvas.drawArc(rim, from, sweep(inTime), false, band(c.metal));
      if (gone > inTime) {
        canvas.drawArc(
          rim,
          from + sweep(inTime),
          sweep(gone - inTime),
          false,
          band(c.seal),
        );
      }
    }

    // A baton for each hour, longer at the quarters.
    for (var hour = 0; hour < 12; hour++) {
      final a = hour / 12 * 2 * math.pi, long = hour % 3 == 0;
      if (fine && !long) continue;
      canvas.drawLine(
        at(a, r * (long ? .5 : .57)),
        at(a, r * .67),
        line(c.metal, long ? r * .045 : r * .022),
      );
    }

    // The hands.
    final hour = _angle(now),
        minute = now.minute / 60 * 2 * math.pi - math.pi / 2;
    void hand(double angle, double reach, double width) {
      final side = Offset.fromDirection(angle + math.pi / 2, width);
      canvas.drawPath(
        Path()
          ..moveTo(at(angle, -r * .1).dx, at(angle, -r * .1).dy)
          ..lineTo(
            (at(angle, r * .14) + side).dx,
            (at(angle, r * .14) + side).dy,
          )
          ..lineTo(at(angle, reach).dx, at(angle, reach).dy)
          ..lineTo(
            (at(angle, r * .14) - side).dx,
            (at(angle, r * .14) - side).dy,
          )
          ..close(),
        Paint()..color = c.text,
      );
    }

    hand(hour, r * .44, r * .055);
    hand(minute, r * .64, r * .04);
    canvas
      ..drawCircle(middle, r * .065, Paint()..color = c.metal)
      ..drawCircle(middle, r * .025, Paint()..color = c.sunk);
  }

  @override
  bool shouldRepaint(_ClockPainter old) =>
      old.now != now ||
      old.start != start ||
      old.planned != planned ||
      old.colors != colors;
}

/// How much of [whole] is done: a brass rule with a lozenge where it stands. What
/// has run past the end is in red.
class _ShareRule extends StatelessWidget {
  const _ShareRule(this.done, this.whole);

  final int done, whole;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: 10,
        width: double.infinity,
        child: CustomPaint(
          painter: _SharePainter(
            share: done / math.max(1, whole),
            rule: c.lineStrong.withValues(alpha: .6),
            metal: c.metal,
            over: c.danger,
            rtl: Directionality.of(context) == TextDirection.rtl,
          ),
        ),
      ),
    );
  }
}

class _SharePainter extends CustomPainter {
  const _SharePainter({
    required this.share,
    required this.rule,
    required this.metal,
    required this.over,
    required this.rtl,
  });

  final double share;
  final Color rule, metal, over;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final y = size.height / 2, half = size.height / 2;
    // The lozenge keeps inside the rule's ends.
    double x(double share) => half + (size.width - 2 * half) * share;
    final end = x(share > 1 ? 1 : share);
    final brink = share > 1 ? x(1 / share) : end;
    canvas
      ..drawRect(
        Rect.fromLTRB(0, y - .5, size.width, y + .5),
        Paint()..color = rule,
      )
      ..drawRect(
        Rect.fromLTRB(0, y - 1.5, brink, y + 1.5),
        Paint()..color = metal,
      );
    if (share > 1) {
      canvas.drawRect(
        Rect.fromLTRB(brink, y - 1.5, end, y + 1.5),
        Paint()..color = over,
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(end - half, y)
        ..lineTo(end, 0)
        ..lineTo(end + half, y)
        ..lineTo(end, size.height)
        ..close(),
      Paint()..color = share > 1 ? over : metal,
    );
  }

  @override
  bool shouldRepaint(_SharePainter old) =>
      old.share != share ||
      old.rule != rule ||
      old.metal != metal ||
      old.over != over ||
      old.rtl != rtl;
}

/// The task that runs, under its clock, and the keys that stop it or begin
/// another.
class _RunningTask extends StatelessWidget {
  const _RunningTask();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.lacquerTheme, phone = context.isPhone;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showLacquerCommandPalette(
      context,
      hintText: w.switchTask,
      commands: [
        for (final task in choices)
          LacquerCommand(
            label: Text(w.text(task.title)),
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
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: t.textTheme.figure.copyWith(
              fontSize: phone ? 44 : 58,
              height: 1.1,
              color: active ? null : t.colors.textMuted,
            ),
          ),
        ),
      );
    }

    final elapsed = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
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

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: t.textTheme.heading),
        const SizedBox(height: 2),
        elapsed,
        const SizedBox(height: 6),
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (_, now) {
            final spent = active ? c.estimateAt(now.data!) : null;
            return Text(
              [
                if (shown != null) c.projectName(shown.project),
                if (!active)
                  w.stoppedTimer
                else if (spent != null)
                  w.spentOfEstimate(spent.spent, spent.estimate),
              ].join(w.dot),
              style: t.textTheme.secondary,
            );
          },
        ),
      ],
    );
    return LacquerCard(
      hero: true,
      padding: phone
          ? const EdgeInsets.fromLTRB(_inset, 24, _inset, 22)
          : const EdgeInsets.symmetric(horizontal: _inset, vertical: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 22,
        children: [
          largeText(context) && phone
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [const _Clock(size: 112), words],
                )
              : Row(
                  spacing: phone ? 18 : 28,
                  children: [
                    _Clock(size: phone ? 112 : 172),
                    Expanded(child: words),
                  ],
                ),
          // The words of the two keys keep one size, and a narrow phone has room
          // for each word whole.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: phone ? 1.3 : double.infinity,
            child: Row(
              spacing: LacquerSpacing.medium,
              children: [
                Expanded(
                  child: LacquerButton.primary(
                    style: phone ? _DeskKit.small : null,
                    onPressed: stop.$3,
                    child: Text(stop.$1),
                  ),
                ),
                Expanded(
                  child: LacquerButton(
                    style: phone ? _DeskKit.small : null,
                    onPressed: choices.isEmpty ? null : pick,
                    child: Text(w.switchTask),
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

/// Who is in and at what, people and agents, a line each. A press opens the task.
class _AtWork extends StatelessWidget {
  const _AtWork();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final t = context.lacquerTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LacquerSectionHeader(Text(w.atWorkNow)),
        LacquerCard(
          ornament: LacquerCardOrnament.single,
          padding: const EdgeInsets.symmetric(horizontal: _inset, vertical: 6),
          child: LacquerAnimatedRows<AtWork>(
            items: crew.atWork,
            keyOf: (now) => now.who,
            itemBuilder: (context, now) {
              final task = c.data.tasks
                  .where((t) => t.id == now.task)
                  .firstOrNull;
              // Deleted, it has no row to leave with.
              if (task == null) return const SizedBox.shrink();
              return Column(
                children: [
                  if (now.who != crew.atWork.firstOrNull?.who) const _Seam(),
                  _Line(
                    leading: ExcludeSemantics(
                      child: _Face(now.who, size: _markWidth),
                    ),
                    onPressed: () => context.host.open(task),
                    words: SaysHowFar(
                      task.id,
                      builder: (context) => Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(w.text(task.title), style: _name(t)),
                          Text(
                            [
                              crew.shortName(now.who),
                              c.projectName(task.project),
                              if (now.of case final of?)
                                w.countOf(now.done!, of),
                            ].join(w.dot),
                            style: t.textTheme.secondary,
                          ),
                          if (now.of case final of?)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: _ShareRule(now.done!, of),
                            ),
                        ],
                      ),
                    ),
                    trailing: ValueListenableBuilder(
                      valueListenable: crew.seconds,
                      builder: (context, _, _) => Text(
                        w.duration(
                          math.max(1, crew.now.difference(now.since).inMinutes),
                        ),
                        style: _figure(t),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
