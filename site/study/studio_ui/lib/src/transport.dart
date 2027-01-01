part of '../stint_studio.dart';

/// The desk's upper edge over every page of a wide window: the app's name, the
/// transport on Today and Time, and the ways to Search, on the display of every
/// other page, and to something new.
class _Console extends StatelessWidget {
  const _Console();

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, desk = context.desk;
    final side = desk.beside ? _Session.widthIn(context) : _PlaceBank.railWidth;
    final named = MediaQuery.sizeOf(context).width >= 720;
    final timed = switch (context.crew.c.place) {
      Place.today || Place.time => true,
      _ => false,
    };
    return StudioSurface(
      decoration: StudioDecoration(
        fill: t.colors.bar,
        fillLow: t.colors.barLow,
        depth: StudioDepth.level,
        radius: 0,
        brushed: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SafeArea(
            bottom: false,
            child: Row(
              children: [
                // A small tablet's bar needs the room for what runs.
                if (named)
                  SizedBox(
                    width: side,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: desk.beside ? 20 : 12,
                      ),
                      child: StintTitle(
                        'Stint',
                        style: t.textTheme.headline.copyWith(
                          color: t.colors.legend,
                        ),
                        alignment: desk.beside
                            ? AlignmentDirectional.centerStart
                            : Alignment.center,
                      ),
                    ),
                  ),
                // It keeps to the page's lines, in the middle of a wide window.
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: _Page.measure + 2 * _Page.sideOf(context),
                      ),
                      child: Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          named ? _Page.sideOf(context) : 12,
                          10,
                          _Page.sideOf(context),
                          10,
                        ),
                        // As high with Search as with the transport: every page
                        // begins on one line.
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Row(
                            spacing: StudioSpacing.medium,
                            children: [
                              if (timed) ...[
                                Expanded(
                                  child: KeyedSubtree(
                                    key: desk.timerSpot,
                                    child: const _Transport(),
                                  ),
                                ),
                                KeyedSubtree(
                                  key: desk.commandSpot,
                                  child: desk.searchKey(context),
                                ),
                              ] else
                                Expanded(
                                  child: KeyedSubtree(
                                    key: desk.commandSpot,
                                    child: const _SearchDisplay(),
                                  ),
                                ),
                              Builder(
                                builder: (anchor) => StudioIconButton(
                                  icon: const Icon(LucideIcons.plus),
                                  tooltip: context.words.startNew,
                                  onPressed: () => desk.startNew(anchor),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const StudioGroove(),
        ],
      ),
    );
  }
}

/// The console's display where no transport stands on it: a press opens Search.
class _SearchDisplay extends StatelessWidget {
  const _SearchDisplay();

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, w = context.words;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final style = t.textTheme.body.copyWith(color: t.colors.onDisplayMuted);
    return StudioDisplay(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      semanticLabel: stintSearchTip(context, w, keys: keys),
      onTap: context.desk.openSearch,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: t.controlHeight),
        child: Row(
          spacing: StudioSpacing.medium,
          children: [
            Icon(LucideIcons.search, size: 20, color: t.colors.onDisplayMuted),
            Expanded(
              child: Text(
                w.searchOrAsk,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            if (context.desk.beside)
              Text(keys, textDirection: TextDirection.ltr, style: style),
          ],
        ),
      ),
    );
  }
}

/// The task that runs: what it is, how long and how much of its estimate that
/// is, and the keys to stop it
/// and to go on with another. [tall] is a phone's, which has the page's width to
/// itself.
class _Transport extends StatelessWidget {
  const _Transport({this.tall = false});

  final bool tall;

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.studioTheme, ink = t.colors, type = t.textTheme;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showStudioCommandPalette(
      context,
      hint: w.switchTask,
      commands: [
        for (final task in choices)
          rack.StudioCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final said = active ? ink.onReadout : ink.onDisplay;
    final quiet = active ? ink.onReadoutMuted : ink.onDisplayMuted;
    Widget minutely(Widget Function(DateTime now) build) =>
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (_, now) => build(now.data!),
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
          alignment: tall
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: type.readout.copyWith(
              color: active ? ink.readoutLit : ink.onDisplayMuted,
              fontSize: tall ? 52 : 32,
              height: 1.1,
            ),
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
    final lamp = StudioLamp(on: active, color: ink.danger, size: 9);
    final name = Text(
      shown == null ? w.noTimerTasks : w.text(shown.title),
      maxLines: tall ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: (tall ? type.title : type.label).copyWith(
        color: said,
        fontWeight: FontWeight.w600,
      ),
    );
    final facts = minutely((now) {
      final style = type.caption.copyWith(color: quiet);
      final project = shown == null ? null : c.projectName(shown.project);
      final state = !active
          ? w.stoppedTimer
          : switch (c.estimateAt(now)) {
              final spent? => w.spentOfEstimate(spent.spent, spent.estimate),
              null => null,
            };
      final all = [?project, ?state].join(w.dot);
      if (tall) {
        return Text(
          all,
          // Large type wraps the line rather than lose the estimate.
          maxLines: largeText(context) ? 4 : 2,
          overflow: TextOverflow.ellipsis,
          style: style,
        );
      }
      // In one line that has no room for both, what the time comes to is said,
      // not where it goes.
      return LayoutBuilder(
        builder: (context, box) => Text(
          state != null &&
                  widthOfAll(
                        context,
                        [TextSpan(text: all)],
                        DefaultTextStyle.of(context).style.merge(style),
                      ).ceil() >
                      box.maxWidth
              ? state
              : all,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      );
    });
    final share = minutely((now) {
      final spent = c.estimateAt(now);
      return _Share(
        active ? spent?.spent ?? 0 : 0,
        spent?.estimate ?? 1,
        thickness: 12,
      );
    });
    final stop = (
      active ? w.stopTimer : w.startTimer,
      active ? LucideIcons.square : LucideIcons.play,
      active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
    );
    final other = (
      w.switchTask,
      LucideIcons.arrowLeftRight,
      choices.isEmpty ? null : pick,
    );

    if (tall) {
      return StudioPanel(
        padding: const EdgeInsets.all(_inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            StudioDisplay(
              readout: active,
              padding: const EdgeInsets.fromLTRB(_inset, 12, _inset, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    spacing: StudioSpacing.small,
                    children: [
                      lamp,
                      Expanded(child: name),
                    ],
                  ),
                  const SizedBox(height: 2),
                  facts,
                  const SizedBox(height: 6),
                  clock,
                  const SizedBox(height: 8),
                  share,
                ],
              ),
            ),
            Row(
              spacing: 10,
              children: [
                for (final (label, icon, press) in [stop, other])
                  Expanded(
                    child: StudioButton(
                      StintTitle(label, alignment: Alignment.center),
                      icon: largeText(context) ? null : Icon(icon),
                      onPressed: press,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        return Row(
          spacing: StudioSpacing.small,
          children: [
            Expanded(
              child: StudioDisplay(
                readout: active,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Row(
                    spacing: StudioSpacing.medium,
                    children: [
                      lamp,
                      // In large text a narrow window has no room for the name
                      // beside the clock: it stands over it.
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [name, if (room < 440) clock else facts],
                        ),
                      ),
                      if (room >= 760) SizedBox(width: 168, child: share),
                      if (room >= 440) clock,
                    ],
                  ),
                ),
              ),
            ),
            for (final (label, icon, press) in [stop, other])
              if (room >= 640)
                StudioButton(Text(label), icon: Icon(icon), onPressed: press)
              else
                StudioIconButton(
                  icon: Icon(icon),
                  tooltip: label,
                  onPressed: press,
                ),
          ],
        );
      },
    );
  }
}
