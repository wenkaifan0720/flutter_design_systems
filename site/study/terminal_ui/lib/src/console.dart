part of '../stint_terminal.dart';

class _Console extends StatefulWidget {
  const _Console({super.key, required this.state});
  final StintController state;
  @override
  State<_Console> createState() => _ConsoleState();
}

class _ConsoleState extends State<_Console> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => TermToaster(child: pane));
  StintController get c => widget.state;
  StintWords get w => c.words;
  TermThemeData get ink => TermTheme.of(context);
  final navigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
  late final budget = BudgetText(c);
  final query = TextEditingController();
  bool asking = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();
  @override
  void dispose() {
    query.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  /// [key] held with the platform's shortcut key, written as the look
  /// writes every key (termKeyLabel): "⌘K" on macOS and iOS, "^K"
  /// elsewhere, as Save's "⌘S" and the places' "M-1" are.
  String shortcut(LogicalKeyboardKey key) => termKeyLabel(
    SingleActivator(key, meta: stintCommandKey, control: !stintCommandKey),
  );
  Future<bool> leave() async {
    if (c.draft?.dirty != true) return true;
    if (asking) return false;
    asking = true;
    try {
      final answer = await showTermDialog<bool>(
        context: context,
        semanticLabel: w.dirty,
        builder: (ctx) => TermDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            TermButton(
              label: Text(w.cancel),
              onPressed: () => Navigator.pop(ctx),
            ),
            // Discard throws the edits away: the danger ink.
            TermButton(
              label: Text(w.discard),
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            TermButton.filled(
              label: Text(w.save),
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      return mounted && answer != null && (!answer || c.saveTask());
    } finally {
      asking = false;
    }
  }

  Future<void> go(Place place) async {
    if (!c.signedIn || !await leave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task task) async {
    if (task.id != c.draft?.task.id && await leave() && mounted) {
      c.openTask(task);
    }
  }

  void save() {
    if (c.signedIn && !asking && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      showTermToast(
        notices.forDetail(context),
        message: w.saved,
        tone: TermTone.success,
      );
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  Future<void> commands() async {
    if (!c.signedIn || asking || c.tourStep != null) return;
    await showTermCommandPalette(
      context: context,
      title: w.commands,
      hintText: w.findCommand,
      emptyText: w.noCommands,
      commands: [
        for (final p in Place.values)
          RawCommand(
            label: w.place(p),
            shortcut: termKeyLabel(_windowKeys[p.index]),
            onPressed: () => go(p),
          ),
        RawCommand(label: w.addEntry, onPressed: addEntry),
        RawCommand(label: w.takeTour, onPressed: takeTour),
        if (c.draft != null)
          RawCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  Widget act(String glyph, String name, VoidCallback? press) => TermTooltip(
    message: name,
    child: TermIconButton(
      glyph: Text(glyph),
      semanticLabel: name,
      onPressed: press,
    ),
  );
  Widget content(Widget Function() ready) => switch (c.state) {
    DataState.error => TermStatusView(
      status: TermStatus.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      action: TermButton(
        label: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        onPressed: c.refresh,
      ),
    ),
    DataState.loading => TermSkeleton(lines: 6, semanticLabel: w.loading),
    DataState.ready => ready(),
  };
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final width = MediaQuery.sizeOf(ctx).width;
      final phone = width < 600;
      final enlarged = MediaQuery.textScalerOf(ctx).scale(1) > 1.45;
      // Each mark is in the bundled faces: a clock's quarter for Time, a
      // directory's slash for Projects.
      const glyphs = ['~', '#', '/', '◔', '='];
      final grid = ctx.termGrid;
      // The native bar drops the number and colon before shortening a name.
      // A fully named cell then needs only its mark and two inset cells.
      final namedWindows = Place.values.fold(
        grid.cols(2),
        (sum, p) =>
            sum +
            math.max(
              RawTapTargets.of(ctx).sizeOn().width,
              textWidth(ctx, w.place(p), ink.textStyle) + grid.cols(3),
            ),
      );
      final reflow = phone && c.signedIn && namedWindows > width;
      // Wrapped, the windows stand three to a line where the longest name
      // fits a third of the width, else two.
      final widestWindow = Place.values.fold(
        0.0,
        (most, p) => math.max(
          most,
          textWidth(
                ctx,
                '${w.number(p.index + 1)} ${w.place(p)}',
                ink.textStyle,
              ) +
              grid.cellWidth +
              10,
        ),
      );
      final across = widestWindow * 3 <= width ? 3 : 2;
      final body = Semantics(
        container: true,
        explicitChildNodes: true,
        child: !c.signedIn
            ? _Page(
                children: [
                  TermEmptyState(
                    title: Text(w.signedOut),
                    action: TermButton.filled(
                      label: Text(w.returnToStudio),
                      onPressed: () => c.signIn(true),
                    ),
                  ),
                ],
              )
            : StintPane.body(
                child: switch (c.place) {
                  Place.today => home(),
                  Place.tasks => queue(),
                  Place.projects => projectsPlace(),
                  Place.time => workLog(),
                  Place.settings => configuration(),
                },
              ),
      );
      return TermTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            TermTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: TermScaffold(
          title: Text(w.workspace),
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          destinations: [
            if (c.signedIn && !reflow)
              for (final p in Place.values)
                TermNavigationDestination(
                  label: Text(w.place(p)),
                  glyph: Text(glyphs[p.index]),
                  shortcut: _windowKeys[p.index],
                ),
          ],
          topBar: TermTopBar(
            title: Text('stint'),
            subtitle: stintText(
              c.signedIn && !(enlarged && phone) ? w.place(c.place) : null,
            ),
            actions: [
              if (c.signedIn) ...[
                if (c.place == Place.today) act('?', w.takeTour, takeTour),
                KeyedSubtree(
                  key: commandSpot,
                  child: act(
                    '>',
                    '${w.commands} ${shortcut(LogicalKeyboardKey.keyK)}',
                    commands,
                  ),
                ),
              ],
            ],
          ),
          statusLine: !c.signedIn || reflow
              ? null
              : TermStatusLine(
                  mode: Text(w.place(c.place).toUpperCase()),
                  segments: [TermStatusSegment(c.draft?.task.id ?? w.teamName)],
                  keys: [
                    if (!phone)
                      (
                        keys: shortcut(LogicalKeyboardKey.keyK),
                        label: w.commands,
                      ),
                  ],
                ),
          body: reflow
              ? RawAdaptiveShell(
                  mode: RawNavigationMode.bar,
                  selectedIndex: c.place.index,
                  onDestinationSelected: (i) => go(Place.values[i]),
                  destinations: [
                    for (final p in Place.values)
                      RawNavigationDestination(
                        label: w.place(p),
                        icon: Icon(const IconData(0x20)),
                      ),
                  ],
                  navigationBuilder: (ctx, nav) => ColoredBox(
                    color: ink.surface,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (
                          var i = 0;
                          i < nav.destinations.length;
                          i += across
                        )
                          Row(
                            children: [
                              for (final cell
                                  in nav.destinations.skip(i).take(across))
                                Expanded(child: cell),
                              // A short last line keeps the columns.
                              for (
                                var k = nav.destinations.length - i;
                                k < across;
                                k++
                              )
                                const Expanded(child: SizedBox.shrink()),
                            ],
                          ),
                      ],
                    ),
                  ),
                  destinationBuilder: (ctx, dest, state) {
                    final selected = state.states.contains(
                      WidgetState.selected,
                    );
                    final focused = state.states.contains(WidgetState.focused);
                    final fg = selected ? ink.background : ink.foreground;
                    return Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: selected ? ink.foreground : ink.surface,
                        border: Border.all(
                          color: focused ? ink.accent : ink.rule,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: LayoutBuilder(
                          builder: (ctx, box) {
                            final number = w.number(state.index + 1);
                            final gap = ctx.termGrid.cellWidth / 2;
                            // As the native bar does, the number goes
                            // before the name would break.
                            final numbered =
                                textWidth(ctx, number, ink.textStyle) +
                                    gap +
                                    textWidth(ctx, dest.label, ink.textStyle) <=
                                box.maxWidth;
                            return Row(
                              children: [
                                if (numbered) ...[
                                  Text(
                                    number,
                                    style: ink.textStyle.copyWith(
                                      color: selected ? fg : ink.accent,
                                    ),
                                  ),
                                  SizedBox(width: gap),
                                ],
                                Flexible(
                                  child: Text(
                                    dest.label,
                                    style: ink.textStyle.copyWith(color: fg),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    );
                  },
                  body: body,
                )
              : body,
        ),
      );
    },
  );

  String chartName(DateTime date) {
    final minutes = c.dailyMinutes(date);
    return '${w.logged}. ${[for (var i = 0; i < 7; i++) '${w.weekday(addDays(date, i))} ${w.duration(minutes[i])}'].join(', ')}';
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.value, {this.caption});
  final String value;
  final String? caption;
  @override
  Widget build(BuildContext ctx) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (caption != null) Text(caption!, style: TermTheme.of(ctx).dimStyle),
      Semantics(
        header: true,
        child: Text(value, style: TermTheme.of(ctx).boldStyle),
      ),
    ],
  );
}

class _Page extends StatelessWidget {
  const _Page({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext ctx) {
    final grid = ctx.termGrid;
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: grid.cellWidth,
        vertical: grid.lineHeight / 2,
      ),
      child: Column(
        spacing: grid.lineHeight * .65,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({required this.first, required this.second});
  final Widget first, second;
  @override
  Widget build(BuildContext ctx) => LayoutBuilder(
    builder: (ctx, box) {
      final gap = ctx.termGrid.cellWidth;
      if (box.maxWidth < ctx.termGrid.cols(75)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [first, second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          Expanded(child: first),
          Expanded(child: second),
        ],
      );
    },
  );
}

class _Line extends StatelessWidget {
  const _Line({
    required this.name,
    this.meta,
    required this.mark,
    required this.onOpen,
    this.selected = false,
    this.accessibleName,
    this.keys,
    this.titleCols,
    this.action,
  });
  final String name, mark;
  final String? meta;

  /// The row's menu key or its selection box, on the chosen bar.
  final Widget? action;

  /// The cells the mark and name take before [meta]'s column; the tile's
  /// three fifths when null.
  final int? titleCols;

  /// The key that does the same, written at the row's end.
  final SingleActivator? keys;
  final bool selected;
  final VoidCallback onOpen;
  final String? accessibleName;
  @override
  Widget build(BuildContext ctx) => TermListTile(
    leading: Text(mark),
    title: Text(name),
    subtitle: meta == null ? null : Text(meta!),
    titleCols: titleCols,
    trailing: keys == null || !termKeysShown(ctx)
        ? null
        : Text(termKeyLabel(keys!)),
    selected: selected,
    onTap: onOpen,
    semanticLabel: accessibleName ?? (meta == null ? name : '$name, $meta'),
    action: action,
  );
}
