part of '../stint_comic.dart';

const _glyphs = [
  ComicGlyphs.house,
  ComicGlyphs.circleCheck,
  LucideIcons.folderKanban,
  ComicGlyphs.time,
  ComicGlyphs.settings,
];

class _WorkspaceState extends State<_Workspace> {
  StintController get c => widget.model;
  StintWords get w => c.words;
  ComicThemeData get t => context.comicTheme;
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// [key] held with the platform's shortcut key: "⌘ S" on macOS and iOS,
  /// "Ctrl+S" elsewhere.
  String shortcut(LogicalKeyboardKey key) => stintShortcut(context, key);
  @override
  void dispose() {
    search.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final answer = await showComicDialog<bool>(
        context,
        builder: (ctx) => ComicDialog(
          title: Text(w.dirty),
          message: Text(w.leaveMessage),
          actions: [
            ComicButton(
              child: Text(w.cancel),
              onPressed: () => Navigator.pop(ctx),
            ),
            // Discard throws the edits away: the danger tone.
            ComicButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            ComicButton.filled(
              child: Text(w.save),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      return mounted && answer != null && (!answer || c.saveTask());
    } finally {
      deciding = false;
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
    if (c.signedIn &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      showComicSnackBar(context, w.saved);
    }
  }

  Widget icon(IconData glyph, String label, VoidCallback? press) => _tip(
    label,
    ComicIconButton(Icon(glyph), semanticLabel: label, onPressed: press),
  );
  Widget get commands => icon(
    ComicGlyphs.search,
    '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
    palette,
  );
  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showComicCommand(
      context,
      hintText: w.findCommand,
      label: w.commands,
      commands: [
        for (final p in Place.values)
          RawCommand(
            label: w.place(p),
            data: _glyphs[p.index],
            onPressed: () => go(p),
          ),
        RawCommand(
          label: w.addEntry,
          data: ComicGlyphs.plus,
          onPressed: addTime,
        ),
        RawCommand(
          label: w.takeTour,
          data: ComicGlyphs.info,
          onPressed: takeTour,
        ),
        if (c.draft != null)
          RawCommand(
            label: w.save,
            data: ComicGlyphs.check,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  Widget data(Widget Function() body) => switch (c.state) {
    DataState.ready => body(),
    // In a panel, as the loading state and the empty states stand.
    DataState.error => ComicPanel(
      child: ComicErrorState(
        title: Text(w.loadError),
        message: Text(w.retryHelp),
        onRetry: c.refresh,
      ),
    ),
    DataState.loading => Semantics(
      liveRegion: true,
      excludeSemantics: true,
      label: w.loading,
      child: ComicPanel(
        child: Column(
          spacing: 10,
          children: [
            for (var i = 0; i < 5; i++) const ComicSkeleton(height: 41),
          ],
        ),
      ),
    ),
  };
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return ComicScaffold(
          topBar: const ComicAppBar(title: Text('Stint')),
          body: ComicEmptyState(
            title: Text(w.signedOut),
            action: ComicButton.filled(
              child: Text(w.returnToStudio),
              onPressed: () => c.signIn(true),
            ),
          ),
        );
      }
      final col = t.colors;
      return ComicTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            ComicTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              body: w.tour[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: col.background,
          child: RawAdaptiveShell(
            selectedIndex: c.place.index,
            onDestinationSelected: (i) => go(Place.values[i]),
            showNavigation: c.draft == null && c.openedProject == null,
            destinations: [
              for (final p in Place.values)
                RawNavigationDestination(
                  label: w.place(p),
                  icon: Icon(_glyphs[p.index]),
                ),
            ],
            destinationBuilder: (ctx, item, d) {
              final selected = d.states.contains(WidgetState.selected),
                  side = d.mode == RawNavigationMode.sidebar,
                  phone = d.mode == RawNavigationMode.bar;
              final fill = selected
                  ? col.caption
                  : d.states.contains(WidgetState.hovered)
                  ? col.inset
                  : col.card;
              final ink = selected ? col.onCaption : col.text;
              final glyph = IconTheme(
                data: IconThemeData(size: 22, color: ink),
                child: item.icon,
              );
              final letters = Text(
                item.label,
                style: (side ? t.type.title : t.type.label).copyWith(
                  color: ink,
                ),
                textAlign: side ? TextAlign.start : TextAlign.center,
              );
              return Container(
                margin: const EdgeInsets.all(3),
                padding: EdgeInsets.symmetric(
                  horizontal: side ? 9 : 2,
                  vertical: phone ? 5 : 9,
                ),
                decoration: BoxDecoration(
                  color: fill,
                  border: Border.all(
                    width: 2,
                    color: d.states.contains(WidgetState.focused)
                        ? col.primaryText
                        : selected
                        ? col.outline
                        : fill,
                  ),
                ),
                child: side
                    ? Row(
                        spacing: 10,
                        children: [
                          glyph,
                          Expanded(child: letters),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 2,
                        children: [
                          glyph,
                          // One word per tab: a long one ("Einstellungen")
                          // shrinks to its cell instead of breaking mid-word.
                          if (phone)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                item.label,
                                maxLines: 1,
                                style: t.type.label.copyWith(color: ink),
                              ),
                            ),
                        ],
                      ),
              );
            },
            navigationBuilder: (ctx, nav) {
              final side = nav.mode == RawNavigationMode.sidebar;
              if (nav.mode == RawNavigationMode.bar) {
                return Container(
                  decoration: BoxDecoration(
                    color: col.card,
                    // The kit's bars' rule: black by day, lit at night, where
                    // black was lost on the navy.
                    border: Border(
                      top: BorderSide(
                        color: col.nightLine,
                        width: t.borderWidth(3),
                      ),
                    ),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        for (final p in Place.values)
                          Expanded(
                            flex: MediaQuery.textScalerOf(ctx).scale(1) > 1.4
                                ? (TextPainter.computeWidth(
                                            text: TextSpan(
                                              text: w.place(p),
                                              style: t.type.label,
                                            ),
                                            textDirection: Directionality.of(
                                              ctx,
                                            ),
                                            textScaler: MediaQuery.textScalerOf(
                                              ctx,
                                            ),
                                          ) +
                                          15)
                                      .ceil()
                                : 1,
                            child: nav.destinations[p.index],
                          ),
                      ],
                    ),
                  ),
                );
              }
              return Container(
                width: side
                    ? (MediaQuery.textScalerOf(ctx).scale(1) > 1.4 ? 264 : 210)
                    : 66,
                decoration: BoxDecoration(
                  color: col.card,
                  // The rule ComicNavigationRail ends on.
                  border: BorderDirectional(
                    end: BorderSide(
                      color: col.nightLine,
                      width: t.borderWidth(3),
                    ),
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
                        // On the page title's line, the middle of the 75 bar.
                        child: StintSideName(
                          middle: 75 / 2,
                          child: side
                              ? ComicLetters('Stint', style: t.type.panel)
                              : Icon(
                                  ComicGlyphs.circleCheck,
                                  color: col.primaryText,
                                  size: 30,
                                ),
                        ),
                      ),
                      ...nav.destinations,
                      const Spacer(),
                      if (side)
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: ComicIndicia(Text(w.teamName)),
                        )
                      else
                        commands,
                    ],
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
      );
    },
  );
  Widget chart(DateTime week) {
    final minutes = c.dailyMinutes(week);
    final peak = minutes.fold(1, (a, b) => a > b ? a : b);
    final dayStyle = t.type.text(14, 1.2, weight: FontWeight.w700);
    // The readings' column as wide as the widest reading's laid-out line:
    // the web's intrinsic width runs short for Japanese, and an end-aligned
    // reading on one line would lose its last glyph.
    final figures = minutes
        .map((m) => textWidth(context, w.duration(m), dayStyle))
        .fold(0.0, (a, b) => a > b ? a : b);
    return Semantics(
      image: true,
      excludeSemantics: true,
      label: [
        w.logged,
        for (var i = 0; i < minutes.length; i++)
          '${w.weekday(addDays(week, i))} ${w.duration(minutes[i])}',
      ].join(', '),
      child: Table(
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        columnWidths: {
          0: const IntrinsicColumnWidth(),
          1: const FlexColumnWidth(),
          2: FixedColumnWidth(figures.ceilToDouble() + 1),
        },
        children: [
          for (var i = 0; i < minutes.length; i++)
            TableRow(
              children: [
                Text(w.weekdayShort(addDays(week, i)), style: dayStyle),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: ComicBar(
                    value: minutes[i],
                    of: peak,
                    height: 18,
                    fill: addDays(week, i) == studyToday
                        ? ComicBarFill.leading
                        : ComicBarFill.dots,
                  ),
                ),
                Text(
                  w.duration(minutes[i]),
                  style: dayStyle,
                  textAlign: TextAlign.end,
                  softWrap: false,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required this.first, required this.second});
  final Widget first, second;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
      if (box.maxWidth <= 700 * scale) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [first, second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Expanded(flex: 5, child: first),
          Expanded(flex: 6, child: second),
        ],
      );
    },
  );
}

/// A row of a panel's list that presses. Under the pointer and in every state
/// its fill runs [_reach] past the panel's words at either side, and over the
/// rules above and under it.
class _InkRow extends StatelessWidget {
  const _InkRow({
    required this.title,
    required this.subtitle,
    this.first = true,
    this.last = true,
    this.leading,
    this.trailing,
    this.semanticLabel,
    this.onPressed,
    this.chosen = false,
    this.action,
  });
  final String title, subtitle;
  final bool first, last, chosen;
  final Widget? leading, trailing;
  final String? semanticLabel;
  final VoidCallback? onPressed;

  /// A key at the row's end, on its fill, with its own press.
  final Widget? action;

  static const _reach = 12.0, _pad = 11.0;

  @override
  Widget build(BuildContext ctx) {
    final t = ComicTheme.of(ctx), rule = last ? 0.0 : t.rule();
    // The first row's words stand closer to the panel's head than its fill
    // leaves them: it reaches up by the rest.
    final above = first ? _pad - 2 : t.rule();
    final Widget tile = ComicListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      leading: leading,
      trailing: action == null ? trailing : const StintRowSpace(),
      isFirst: true,
      semanticLabel: semanticLabel,
      selected: chosen,
      onTap: onPressed,
    );
    final style = ComicStyle(
      // The chosen row's own fill is under the tile, as wide as the rest.
      backgroundColor: chosen
          ? const WidgetStatePropertyAll(Color(0x00000000))
          : null,
      padding: WidgetStatePropertyAll(
        EdgeInsets.fromLTRB(
          _reach,
          first ? _pad : _pad + above,
          _reach,
          _pad + rule,
        ),
      ),
    );
    Widget lettered(Widget child) =>
        chosen ? ComicLetteringScope(t.colors.onCaption, child: child) : child;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(
                bottom: BorderSide(color: t.colors.divider, width: rule),
              ),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: rule),
        child: StintRow(
          reach: EdgeInsets.fromLTRB(_reach, above, _reach, rule),
          row: DecoratedBox(
            decoration: ShapeDecoration(
              color: chosen ? t.colors.caption : null,
              shape: t.shapes.small,
            ),
            // From the theme: a tile with a part at its end leaves out a style
            // of its own.
            child: ComicTheme(
              data: t.copyWith(
                components: t.components.copyWith(listTileStyle: style),
              ),
              child: lettered(tile),
            ),
          ),
          control: action == null ? null : lettered(action!),
        ),
      ),
    );
  }
}

Widget _tip(String label, Widget child) =>
    ComicTooltip(message: label, child: child);
