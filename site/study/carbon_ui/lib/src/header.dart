part of '../stint_carbon.dart';

/// What is drawn on Carbon's darkest theme in every one of them: the header of the
/// console, a phone's too.
class _Dark extends StatelessWidget {
  const _Dark({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final look = context.look, prefs = context.crew.c.settings;
    return CarbonTheme(
      data: siteTheme(
        'g100',
        prefs.accent,
        Brightness.dark,
      ).copyWith(density: look.density, metrics: look.metrics),
      child: Builder(
        builder: (context) => DefaultTextStyle(
          style: context.type.bodyCompact01,
          child: IconTheme.merge(
            data: IconThemeData(color: context.colors.iconPrimary, size: 20),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Carbon's header over the whole window: the side navigation's key, the name,
/// the search, what runs, New, and Maya.
class _Header extends StatelessWidget {
  const _Header({required this.folded});

  /// Whether the side navigation is folded away.
  final bool folded;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, c = context.crew.c, w = c.words;
    final said = RawWidgetsLocalizations.of(context);
    final wide = host.wide;
    // The timer is large on Today.
    final runs = c.place != Place.today && c.data.timer != null;
    return _Dark(
      child: Builder(
        builder: (context) => DecoratedBox(
          decoration: BoxDecoration(
            color: context.colors.background,
            border: Border(
              bottom: BorderSide(color: context.colors.borderSubtle00),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  // As wide as the side navigation, so that the search begins
                  // where the pages do.
                  SizedBox(
                    width: wide ? _Side.widthOf(context) : null,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (wide)
                          _HeaderKey(
                            CarbonIcons.menu,
                            label: folded
                                ? said.showSidebarTooltip
                                : said.hideSidebarTooltip,
                            onPressed: () => host.fold(!folded),
                          ),
                        Padding(
                          padding: EdgeInsetsDirectional.only(
                            start: wide ? 8 : 16,
                            end: 32,
                          ),
                          child: Text(
                            'Stint',
                            maxLines: 1,
                            style: context.type.headingCompact01,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 480),
                        child: _HeaderSearch(key: host.commandSpot),
                      ),
                    ),
                  ),
                  if (runs) const _HeaderTimer(),
                  Builder(
                    builder: (anchor) => _HeaderKey(
                      CarbonIcons.add,
                      label: w.startNew,
                      onPressed: () => host.startNew(anchor),
                    ),
                  ),
                  _HeaderAction(
                    label: [
                      w.settings,
                      c.personName('maya'),
                    ].join(w.listSeparator),
                    onPressed: () => host.go(Place.settings),
                    isOpen: c.place == Place.settings,
                    child: const Center(
                      child: ExcludeSemantics(child: _Face('maya', size: 24)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A part of the header one presses, 48 high and as wide as it needs.
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.label,
    required this.onPressed,
    this.isOpen = false,
    this.fill,
    required this.child,
  });

  final String label;
  final VoidCallback onPressed;
  final bool isOpen;

  /// Its ground at rest.
  final Color? fill;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return RawButton(
      onPressed: onPressed,
      semanticLabel: label,
      excludeSemantics: true,
      builder: (context, states, _) => CarbonFocusBorder(
        shown: states.contains(WidgetState.focused),
        child: ColoredBox(
          color: states.contains(WidgetState.pressed)
              ? c.backgroundActive
              : states.contains(WidgetState.hovered)
              ? c.backgroundHover
              : isOpen
              ? c.backgroundSelected
              : fill ?? const Color(0x00000000),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A sign in the header.
class _HeaderKey extends StatelessWidget {
  const _HeaderKey(this.icon, {required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CarbonTooltip(
    message: label,
    child: _HeaderAction(
      label: label,
      onPressed: onPressed,
      child: Center(widthFactor: 1, child: CarbonIcon(icon, size: 20)),
    ),
  );
}

/// The way to Search, as the header's field.
class _HeaderSearch extends StatelessWidget {
  const _HeaderSearch({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words, c = context.colors, type = context.type;
    final quiet = type.bodyCompact01.copyWith(color: c.textSecondary);
    return _HeaderAction(
      label: w.searchOrAsk,
      onPressed: context.workspace.openSearch,
      fill: c.layer01,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          spacing: 12,
          children: [
            CarbonIcon(CarbonIcons.search, size: 16, color: c.iconSecondary),
            Expanded(
              child: Text(
                w.searchOrAsk,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: quiet,
              ),
            ),
            if (!largeText(context))
              Text(
                stintShortcut(context, LogicalKeyboardKey.keyK),
                textDirection: TextDirection.ltr,
                style: quiet,
              ),
          ],
        ),
      ),
    );
  }
}

/// What runs, on every page but Today, which has it large: a press leads there.
class _HeaderTimer extends StatelessWidget {
  const _HeaderTimer();

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, c = context.crew.c, w = c.words;
    final task = host.timer.task;
    if (task == null) return const SizedBox.shrink();
    final title = w.text(task.title);
    return _HeaderAction(
      label: [w.runningTimer, title].join(w.listSeparator),
      onPressed: () => host.showTimer(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            CarbonIcon(
              CarbonIcons.timer,
              size: 16,
              color: context.colors.interactive,
            ),
            _Ticks(
              builder: (now) => Text(
                w.elapsed(now.difference(c.data.timer?.start ?? now)),
                textDirection: TextDirection.ltr,
                style: context.type.headingCompact01.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            // A narrower window has room for the time alone, and so have large
            // letters.
            if (MediaQuery.sizeOf(context).width >= 800 && !largeText(context))
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.type.bodyCompact01.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What runs, in a line under a phone's header, as a console shows a job: a press
/// leads to the timer.
class _RunningLine extends StatelessWidget {
  const _RunningLine();

  Future<void> _show(_WorkspaceState host) async {
    await host.showTimer();
    await WidgetsBinding.instance.endOfFrame;
    if (host.timerSpot.currentContext case final spot?) {
      if (!spot.mounted) return;
      await Scrollable.ensureVisible(
        spot,
        alignment: .1,
        duration: rawReduceMotionOf(spot)
            ? Duration.zero
            : CarbonMotion.moderate02,
        curve: CarbonMotion.standardCurve,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, c = context.crew.c, w = c.words;
    final task = host.timer.task;
    if (c.data.timer == null || task == null) return const SizedBox.shrink();
    final title = w.text(task.title);
    return _Dark(
      child: Builder(
        builder: (context) => _HeaderAction(
          label: [w.runningTimer, title].join(w.listSeparator),
          onPressed: () => _show(host),
          fill: context.colors.layer01,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 12,
              children: [
                CarbonIcon(
                  CarbonIcons.timer,
                  size: 16,
                  color: context.colors.interactive,
                ),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.type.bodyCompact01,
                  ),
                ),
                _Ticks(
                  builder: (now) => Text(
                    w.elapsed(now.difference(c.data.timer?.start ?? now)),
                    textDirection: TextDirection.ltr,
                    style: context.type.headingCompact01.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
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

/// Built anew each second while the timer runs.
class _Ticks extends StatelessWidget {
  const _Ticks({required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, now = c.repository.now();
    return c.data.timer == null
        ? builder(now)
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: now,
            builder: (_, tick) => builder(tick.data!),
          );
  }
}
