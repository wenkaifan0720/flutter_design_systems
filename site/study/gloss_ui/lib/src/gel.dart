part of '../stint_gloss.dart';

/// How much of [whole] is done: gel in a glass tube. What has run past the end is
/// ruby.
class _Tube extends StatelessWidget {
  const _Tube(this.done, this.whole, {this.height = 14});

  final int done, whole;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.glossTheme.colors;
    final all = math.max(1, math.max(done, whole));
    final inTime = math.min(done, whole), over = done - inTime;
    final round = Radius.circular(height / 2);
    Widget gel(
      int minutes,
      GlossSurfaceDecoration face, {
      bool first = false,
    }) => Expanded(
      flex: minutes,
      child: GlossSurface(
        decoration: face.copyWith(
          lift: .2,
          // The surface turns them round itself, right to left.
          corners: BorderRadius.horizontal(
            left: first ? round : Radius.zero,
            right: first && over > 0 ? Radius.zero : round,
          ),
        ),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: GlossSurface(
          decoration: GlossSurfaceDecoration.well(c, radius: height / 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (inTime > 0)
                gel(inTime, GlossSurfaceDecoration.gel(c), first: true),
              if (over > 0) gel(over, GlossSurfaceDecoration.ruby(c)),
              if (all - done > 0) Spacer(flex: all - done),
            ],
          ),
        ),
      ),
    );
  }
}

/// The task that runs: its name, the time it has taken and how much of its
/// estimate that is, and the keys that stop it or begin another.
class _RunningTask extends StatelessWidget {
  const _RunningTask();

  // What a key keeps free beside its words on a phone.
  static const _side = 14.0;
  static const _narrow = GlossStyle(
    padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: _side)),
  );

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.glossTheme, phone = context.isPhone;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showGlossCommandPalette(
      context,
      hintText: w.switchTask,
      commands: [
        for (final task in choices)
          GlossCommand(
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
            style: t.textTheme.display.copyWith(
              fontSize: phone ? 52 : 62,
              height: 1.1,
              letterSpacing: -1,
              color: active ? t.colors.jadeText : t.colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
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

    final keys = [
      GlossButton.filled(
        style: phone ? _narrow : null,
        onPressed: stop.$3,
        icon: largeText(context) ? null : Icon(stop.$2),
        child: Text(stop.$1),
      ),
      GlossButton(
        style: phone ? _narrow : null,
        onPressed: choices.isEmpty ? null : pick,
        child: Text(w.switchTask),
      ),
    ];
    return GlossCard(
      padding: const EdgeInsets.all(_Well.inset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(name, style: t.textTheme.title),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (_, now) {
              final spent = active ? c.estimateAt(now.data!) : null;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    [
                      if (shown != null) c.projectName(shown.project),
                      if (!active)
                        w.stoppedTimer
                      else if (spent != null)
                        w.spentOfEstimate(spent.spent, spent.estimate),
                    ].join(w.dot),
                    style: t.textTheme.secondary,
                  ),
                  const SizedBox(height: 10),
                  elapsed,
                  const SizedBox(height: 12),
                  _Tube(spent?.spent ?? 0, spent?.estimate ?? 1),
                ],
              );
            },
          ),
          const SizedBox(height: 18),
          // The words of the two keys keep one size.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: phone ? 1.3 : double.infinity,
            child: phone
                ? LayoutBuilder(
                    builder: (context, box) {
                      // Alike, unless a longer word needs more than its half.
                      final rooms = [
                        for (final (i, name) in [stop.$1, w.switchTask].indexed)
                          widestOf(
                                context,
                                [name],
                                t.textTheme.label,
                                least: 1,
                              ) +
                              2 * _side +
                              (i == 0 && !largeText(context) ? 30 : 4),
                      ];
                      final alike = rooms.every(
                        (room) => room <= (box.maxWidth - 10) / 2,
                      );
                      if (rooms.reduce((a, b) => a + b) + 10 > box.maxWidth) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 10,
                          children: keys,
                        );
                      }
                      return Row(
                        spacing: 10,
                        children: [
                          for (final (i, key) in keys.indexed)
                            Expanded(
                              flex: alike ? 1 : rooms[i].round(),
                              child: key,
                            ),
                        ],
                      );
                    },
                  )
                // As in a dialog of the time: at the end, the one meant last.
                : Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [...keys.reversed],
                  ),
          ),
        ],
      ),
    );
  }
}

/// What the marks of today's lists take: the words after them begin on one line.
const _markWidth = 28.0;

/// Everybody at work now, people and agents, a line each. A press opens the task.
class _AtWork extends StatelessWidget {
  const _AtWork();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final t = context.glossTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(w.atWorkNow),
        _Well(
          child: GlossAnimatedRows<AtWork>(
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
                              padding: const EdgeInsets.only(top: 5, bottom: 2),
                              child: _Tube(now.done!, of, height: 9),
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

/// A project's folder, its sign pressed into the front.
class _Folder extends StatelessWidget {
  const _Folder(this.project, {required this.width});

  final String project;
  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.glossTheme.colors;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * .78,
        child: CustomPaint(
          painter: _FolderPainter(
            top: c.jadeTop,
            middle: c.jade,
            bottom: c.jadeBottom,
            edge: c.jadeEdge,
            shadow: c.shadow,
          ),
          child: Padding(
            padding: EdgeInsets.only(top: width * .2),
            child: Icon(
              _projectSigns[project] ?? LucideIcons.folder,
              size: width * .3,
              color: c.onJade.withValues(alpha: .92),
              shadows: [
                Shadow(
                  color: c.jadeEdge.withValues(alpha: .8),
                  offset: const Offset(0, -1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FolderPainter extends CustomPainter {
  const _FolderPainter({
    required this.top,
    required this.middle,
    required this.bottom,
    required this.edge,
    required this.shadow,
  });

  final Color top, middle, bottom, edge, shadow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, r = w * .05;
    Paint fall(Rect over, List<Color> colors, [List<double>? stops]) =>
        Paint()
          ..shader = RawLinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
            stops: stops,
          ).createShader(over);
    final line = Paint()
      ..color = edge.withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, w / 130);

    // What it stands on.
    canvas.drawOval(
      Rect.fromLTRB(w * .04, h * .93, w * .96, h * 1.03),
      Paint()
        ..color = shadow.withValues(alpha: .3)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * .025),
    );
    // The back with its tab.
    final back = Path()
      ..moveTo(w * .03, h * .96)
      ..lineTo(w * .03, h * .1 + r)
      ..quadraticBezierTo(w * .03, h * .1, w * .03 + r, h * .1)
      ..lineTo(w * .3, h * .1)
      ..quadraticBezierTo(w * .34, h * .1, w * .37, h * .16)
      ..lineTo(w * .4, h * .2)
      ..lineTo(w * .97 - r, h * .2)
      ..quadraticBezierTo(w * .97, h * .2, w * .97, h * .2 + r)
      ..lineTo(w * .97, h * .96)
      ..close();
    canvas
      ..drawPath(
        back,
        fall(Offset.zero & size, [
          Color.lerp(middle, edge, .15)!,
          Color.lerp(middle, edge, .45)!,
        ]),
      )
      ..drawPath(back, line);
    // Papers in it.
    final paper = RRect.fromLTRBR(
      w * .08,
      h * .24,
      w * .92,
      h * .6,
      Radius.circular(r * .5),
    );
    canvas.drawRRect(paper, Paint()..color = const Color(0xFFF7FAFC));
    // The front, a sheen over its upper half.
    final front = RRect.fromLTRBR(0, h * .31, w, h * .97, Radius.circular(r));
    canvas
      ..drawRRect(
        front,
        fall(front.outerRect, [top, middle, bottom], const [0, .5, 1]),
      )
      ..drawRRect(front, line)
      ..save()
      ..clipRRect(front.deflate(w * .012))
      ..drawRect(
        Rect.fromLTRB(0, h * .31, w, h * .58),
        fall(Rect.fromLTRB(0, h * .31, w, h * .58), [
          const Color(0xFFFFFFFF).withValues(alpha: .5),
          const Color(0xFFFFFFFF).withValues(alpha: .1),
        ]),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_FolderPainter old) =>
      old.top != top || old.middle != middle || old.edge != edge;
}
