part of '../stint_retro_desktop.dart';

const _places = [
  RetroDesktopGlyphs.sunrise,
  RetroDesktopGlyphs.folder,
  LucideIcons.folderKanban,
  RetroDesktopGlyphs.clock,
  LucideIcons.slidersHorizontal,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => RetroDesktopToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  RetroDesktopThemeData get desk => RetroDesktopTheme.of(context);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
  late final budget = BudgetText(c);
  final search = TextEditingController();
  bool asking = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  @override
  void dispose() {
    search.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  String keys(LogicalKeyboardKey key) {
    final apple =
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.iOS;
    return rawShortcutLabel(
      context,
      SingleActivator(key, meta: apple, control: !apple),
      appleSymbols: false,
    );
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (asking) return false;
    asking = true;
    try {
      final choice = await showRetroDesktopDialog<bool>(
        context,
        builder: (ctx) => RetroDesktopDialog(
          tone: RetroDesktopTone.warning,
          title: Text(w.dirty),
          message: Text(w.leaveMessage),
          actions: [
            RetroDesktopDialogAction<bool>(Text(w.cancel)),
            RetroDesktopDialogAction(Text(w.discard), value: false),
            RetroDesktopDialogAction(
              Text(w.save),
              value: true,
              isDefaultAction: true,
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      asking = false;
    }
  }

  Future<void> go(Place place) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      showRetroDesktopSnackBar(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  Future<void> palette() async {
    if (!c.signedIn || asking || c.tourStep != null) return;
    final choice = await showRetroDesktopDialog<RawCommand>(
      context,
      builder: (ctx) => RetroDesktopDialog(
        title: Text(w.commands),
        content: [
          RawCommandPalette(
            semanticLabel: w.commands,
            onSelected: (command) => Navigator.pop(ctx, command),
            commands: [
              for (final p in Place.values)
                RawCommand(
                  label: w.place(p),
                  data: _places[p.index],
                  onPressed: () => go(p),
                ),
              RawCommand(
                label: w.addEntry,
                data: RetroDesktopGlyphs.plus,
                onPressed: addTime,
              ),
              RawCommand(
                label: w.takeTour,
                data: RetroDesktopGlyphs.info,
                onPressed: takeTour,
              ),
              if (c.draft != null)
                RawCommand(
                  label: w.save,
                  data: RetroDesktopGlyphs.check,
                  shortcut: keys(LogicalKeyboardKey.keyS),
                  onPressed: save,
                ),
            ],
            fieldBuilder: (_, f) => RetroDesktopSearchField(
              hintText: w.findCommand,
              clearLabel: w.clear,
              focusNode: f.focusNode,
              controller: f.controller,
              onEditingComplete: f.submit,
            ),
            emptyBuilder: (_) => Text(w.noCommands, style: desk.textTheme.body),
            itemBuilder: (_, command, states) {
              final active = states.contains(WidgetState.focused);
              final ink = active ? desk.colors.onHighlight : desk.colors.text;
              return ColoredBox(
                color: active ? desk.colors.highlight : desk.colors.paper,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Row(
                    spacing: 9,
                    children: [
                      Icon(command.data as IconData?, color: ink, size: 17),
                      Expanded(
                        child: Text(
                          command.label,
                          style: desk.textTheme.row.copyWith(color: ink),
                        ),
                      ),
                      if (command.shortcut != null)
                        Text(
                          command.shortcut!,
                          style: desk.textTheme.meta.copyWith(color: ink),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
    if (mounted) choice?.onPressed?.call();
  }

  Widget data(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      liveRegion: true,
      child: RetroDesktopSkeleton(semanticLabel: w.loading, lines: 5),
    ),
    DataState.error => RetroDesktopErrorState(
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      onRetry: c.refresh,
    ),
  };

  Widget get menuBar => RetroDesktopMenuBar(
    semanticLabel: w.workspace,
    leading: const ExcludeSemantics(child: RetroDesktopSystemMark()),
    menus: [
      RawMenuEntry(
        label: 'Stint',
        children: [
          for (final p in Place.values)
            RawMenuEntry(
              label: w.place(p),
              checked: c.place == p,
              onPressed: () => go(p),
            ),
        ],
      ),
      RawMenuEntry(
        label: w.file,
        children: [
          RawMenuEntry(label: w.addEntry, onPressed: addTime),
          RawMenuEntry(
            label: w.save,
            shortcut: keys(LogicalKeyboardKey.keyS),
            onPressed: c.draft == null ? null : save,
          ),
          const RawMenuEntry.divider(),
          RawMenuEntry(
            label: w.commands,
            shortcut: keys(LogicalKeyboardKey.keyK),
            onPressed: palette,
          ),
        ],
      ),
    ],
    // Two keys, apart as a toolbar's tools stand.
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: RetroDesktopSpacing.s8,
      children: [
        _ToolButton(
          RetroDesktopGlyphs.info,
          label: w.takeTour,
          onPressed: takeTour,
        ),
        KeyedSubtree(
          key: commandSpot,
          child: RetroDesktopTooltip(
            message: '${w.commands}${w.dot}${keys(LogicalKeyboardKey.keyK)}',
            child: RetroDesktopIconButton(
              Icon(RetroDesktopGlyphs.search),
              semanticLabel: w.commands,
              onPressed: palette,
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return RetroDesktopScaffold(
          body: RetroDesktopWindow(
            title: Text(w.signedOut),
            icon: Icon(RetroDesktopGlyphs.user),
            child: RetroDesktopButton(
              Text(w.returnToStudio),
              isDefaultAction: true,
              onPressed: () => c.signIn(true),
            ),
          ),
        );
      }
      final width = MediaQuery.sizeOf(ctx).width;
      final mode = width < 660
          ? RawNavigationMode.bar
          : width < 1040
          ? RawNavigationMode.rail
          : RawNavigationMode.sidebar;
      return RetroDesktopTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            RetroDesktopTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: RetroDesktopScaffold(
          scroll: false,
          fullBleed: true,
          appBar: menuBar,
          // On a desk the last window stands as far from the screen's end
          // as the windows stand apart: a pane's own 10 and 10 more.
          body: Padding(
            padding: EdgeInsetsDirectional.only(
              end: mode == RawNavigationMode.bar ? 0 : 10,
            ),
            child: RawAdaptiveShell(
              mode: mode,
              selectedIndex: c.place.index,
              showNavigation: c.draft == null && c.openedProject == null,
              destinations: [
                for (final p in Place.values)
                  RawNavigationDestination(
                    label: w.place(p),
                    icon: Icon(_places[p.index]),
                  ),
              ],
              onDestinationSelected: (i) => go(Place.values[i]),
              destinationBuilder: (ctx, d, s) {
                final bar = s.mode == RawNavigationMode.bar,
                    rail = s.mode == RawNavigationMode.rail,
                    selected = s.states.contains(WidgetState.selected);
                final style = bar ? desk.textTheme.caption : desk.textTheme.row;
                final ink = selected
                    ? desk.colors.onHighlight
                    : desk.colors.text;
                final name = StintTitle(
                  d.label,
                  style: style.copyWith(color: ink),
                  alignment: bar
                      ? Alignment.center
                      : AlignmentDirectional.centerStart,
                );
                final icon = IconTheme(
                  data: IconThemeData(size: bar ? 17 : 20, color: ink),
                  child: d.icon,
                );
                final item = Container(
                  key: ValueKey(Place.values[s.index]),
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: EdgeInsets.symmetric(
                    horizontal: bar ? 1 : 6,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? desk.colors.highlight : desk.colors.paper,
                    border: Border.all(
                      width: s.states.contains(WidgetState.focused) ? 2 : 1,
                      color: s.states.contains(WidgetState.focused)
                          ? desk.colors.text
                          : selected
                          ? desk.colors.highlightDark
                          : desk.colors.paper,
                    ),
                  ),
                  child: bar
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [icon, name],
                        )
                      : rail
                      ? icon
                      : Row(
                          spacing: 9,
                          children: [
                            icon,
                            Expanded(child: name),
                          ],
                        ),
                );
                return rail
                    ? RetroDesktopTooltip(message: d.label, child: item)
                    : item;
              },
              navigationBuilder: (ctx, n) {
                if (n.mode == RawNavigationMode.bar) {
                  return RetroDesktopSurface(
                    padding: const EdgeInsets.all(3),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          for (final p in Place.values)
                            Expanded(
                              flex:
                                  (TextPainter.computeWidth(
                                            text: TextSpan(
                                              text: w.place(p),
                                              style: desk.textTheme.caption,
                                            ),
                                            textDirection: Directionality.of(
                                              ctx,
                                            ),
                                            textScaler: MediaQuery.textScalerOf(
                                              ctx,
                                            ),
                                          ) +
                                          16)
                                      .ceil(),
                              child: n.destinations[p.index],
                            ),
                        ],
                      ),
                    ),
                  );
                }
                final full = n.mode == RawNavigationMode.sidebar;
                // As wide as its longest place in large text: the 96 are the
                // window's own edges, a row's and its icon's.
                final longest = Place.values
                    .map((p) => textWidth(ctx, w.place(p), desk.textTheme.row))
                    .reduce(math.max);
                return SizedBox(
                  width: full ? math.max(220, longest + 96) : 72,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      // The workspace window stands as far from the next as
                      // the windows stand apart, 20 with the pane's own 10.
                      padding: EdgeInsetsDirectional.fromSTEB(
                        full ? 20 : 4,
                        full ? 24 : 12,
                        full ? 10 : 2,
                        2,
                      ),
                      child: full
                          // A window of its own, with a window's shadow.
                          ? RetroDesktopSurface(
                              floating: true,
                              padding: const EdgeInsets.all(6),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Semantics(
                                    header: true,
                                    child: Padding(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            4,
                                            3,
                                            4,
                                            7,
                                          ),
                                      child: Text(
                                        w.workspace,
                                        style: desk.textTheme.chrome,
                                      ),
                                    ),
                                  ),
                                  RetroDesktopWell(
                                    padding: EdgeInsets.zero,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: n.destinations,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : RetroDesktopWell(
                              padding: const EdgeInsets.all(2),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: n.destinations,
                              ),
                            ),
                    ),
                  ),
                );
              },
              body: Semantics(
                container: true,
                child: StintPane.body(
                  child: switch (c.place) {
                    Place.today => today(),
                    Place.tasks => tasks(),
                    Place.projects => projectsPlace(),
                    Place.time => time(),
                    Place.settings => settings(),
                  },
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

// The flat icon keys carry their name on hover and keyboard focus as well.
class _ToolButton extends StatelessWidget {
  const _ToolButton(this.icon, {required this.label, required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => RetroDesktopTooltip(
    message: label,
    child: RetroDesktopIconButton(
      Icon(icon),
      semanticLabel: label,
      onPressed: onPressed,
    ),
  );
}
