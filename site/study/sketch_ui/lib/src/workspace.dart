part of '../stint_sketch.dart';

const _places = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => SketchToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  SketchThemeData get theme => SketchTheme.of(context);
  final search = TextEditingController();
  late final tasksTable = _TaskTable(c);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, SketchTreeController<String>.new);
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
    tasksTable.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showSketchDialog<bool>(
        context: context,
        builder: (ctx) => SketchDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            SketchButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: an outlined key in the danger
            // ink, never the fill.
            SketchButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            SketchButton.primary(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(w.save),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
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
        !deciding &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showSketchToast(notices.forDetail(context), w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showSketchCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          SketchCommand(label: w.place(p), onPressed: () => go(p)),
        SketchCommand(label: w.addEntry, onPressed: addTime),
        SketchCommand(label: w.takeTour, onPressed: takeTour),
        if (c.draft != null)
          SketchCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A square key with [glyph] on it, named by [label].
  Widget glyphKey(IconData glyph, String label, VoidCallback? action) =>
      SketchTooltip(
        message: label,
        child: SketchIconButton(
          icon: Icon(glyph),
          semanticLabel: label,
          onPressed: action,
        ),
      );

  // A phone has no keyboard to press K on: there the key shows the search
  // glyph, as the palette searches the app's commands.
  Widget get command => MediaQuery.sizeOf(context).width < 600
      ? glyphKey(LucideIcons.search, w.commands, palette)
      : glyphKey(
          LucideIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
        );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => SketchStatusView(
      status: SketchStatus.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        SketchButton(
          icon: const Icon(LucideIcons.refreshCw),
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
    // Each coming row a pencilled block its height.
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: SketchSpacing.small,
        children: [
          for (var i = 0; i < 4; i++) const SketchSkeleton(height: _rowHeight),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SketchScreen(
          body: SketchStatusView(
            status: SketchStatus.success,
            title: Text(w.signedOut),
            actions: [
              SketchButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
          ),
        );
      }
      final addKey = SketchTooltip(
        message: w.addEntry,
        child: SketchIconButton(
          icon: const Icon(LucideIcons.plus),
          semanticLabel: w.addEntry,
          onPressed: addTime,
        ),
      );
      return SketchTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            SketchTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: SketchScaffold(
          destinations: [
            for (final p in Place.values)
              SketchDestination(
                icon: Icon(_places[p.index]),
                label: w.place(p),
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          header: const _StintMark(),
          // Sketch's one main action is its primary key: a new time entry,
          // from any place. Over the rail a square key, in the side column a
          // key with words.
          action: addKey,
          // The column's key keeps its words whole: where they, the plus (18,
          // and 8 to the words) and the key's ends (18 each) overrun the
          // column, the words stand alone, and where even they overrun, the
          // rail's square key stands in.
          wideAction: LayoutBuilder(
            builder: (context, box) {
              final words = textWidth(
                context,
                w.addEntry,
                SketchTheme.of(context).textTheme.label,
              );
              if (words + 36 > box.maxWidth) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: addKey,
                );
              }
              return SketchButton.primary(
                icon: words + 18 + 8 + 36 <= box.maxWidth
                    ? const Icon(LucideIcons.plus)
                    : null,
                onPressed: addTime,
                child: Text(w.addEntry),
              );
            },
          ),
          // The side column's foot: the account.
          sideFooter: _AccountKey(
            name: c.personName('maya'),
            team: w.teamName,
            label: '${w.account}, ${c.personName('maya')}',
            onPressed: () => go(Place.settings),
          ),
          body: StintPane.body(
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => tasks(),
              Place.projects => projectsPlace(),
              Place.time => time(),
              Place.settings => settings(),
            },
          ),
        ),
      );
    },
  );
}

/// Stint's mark: a pencilled square filled in the accent with a timer on
/// it, the name in the hand beside it.
class _StintMark extends StatelessWidget {
  const _StintMark();

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final colors = theme.colors;
    return Semantics(
      label: 'Stint',
      header: true,
      excludeSemantics: true,
      child: Row(
        spacing: SketchSpacing.medium,
        children: [
          SizedBox.square(
            dimension: 36,
            child: SketchFrame(
              seed: 0x57a,
              decoration: SketchDecoration(
                fill: colors.accent,
                edge: colors.pencil,
              ),
              child: Center(
                child: Icon(
                  LucideIcons.timer,
                  size: 18,
                  color: colors.onAccent,
                ),
              ),
            ),
          ),
          Flexible(child: Text('Stint', style: theme.textTheme.title)),
        ],
      ),
    );
  }
}

/// A teammate's avatar: Sketch's pencilled circle with their initials.
class _Avatar extends StatelessWidget {
  const _Avatar({super.key, required this.id, required this.name});
  final String id, name;

  @override
  Widget build(BuildContext context) =>
      ExcludeSemantics(child: SketchAvatar(name: name, size: 36));
}

/// The side column's foot: the account, a key to Settings, set as Sketch's
/// list row sets its lines (its washes, the hand's scribble under the last
/// line for focus). Its own key, as the side column measures its height and
/// Sketch's list row measures its width, which can't stand together.
class _AccountKey extends StatelessWidget {
  const _AccountKey({
    required this.name,
    required this.team,
    required this.label,
    required this.onPressed,
  });
  final String name, team, label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: label,
    excludeSemantics: true,
    builder: (context, states, _) {
      final theme = SketchTheme.of(context);
      final c = theme.colors;
      final wash = states.contains(WidgetState.pressed)
          ? c.pressOverlay
          : states.contains(WidgetState.hovered)
          ? c.hoverOverlay
          : const Color(0x00000000);
      return ColoredBox(
        color: wash,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: SketchSpacing.regular,
              vertical: SketchSpacing.small + 2,
            ),
            child: Row(
              children: [
                _Avatar(id: 'maya', name: name),
                const SizedBox(width: SketchSpacing.medium + 2),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: theme.textTheme.body.copyWith(color: c.text),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: SketchScribble(
                          shown: states.contains(WidgetState.focused),
                          seed: sketchSeed(name),
                          child: Text(team, style: theme.textTheme.bodySmall),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// From this width a short sheet opens as a dialog in the middle of the
/// window, and the task opens beside the list.
const double _tabletWidth = 600;

/// The task page's measure, for lines that read.
const double _readingWidth = 720;

/// A coming row's height while the data loads.
const double _rowHeight = 56;

/// A check box's face, for a row whose whole width is the target (a task
/// while selecting, a plan row on Today): the look's pencilled box, filled
/// in the accent with a pencilled tick when [value], drawn and not pressed,
/// so the row stays the one key and the one node.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.value});
  final bool value;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    return SizedBox.square(
      dimension: SketchTheme.of(context).metrics.checkSide,
      child: SketchFrame(
        seed: 0xc4ec,
        decoration: SketchDecoration(
          fill: value ? c.accent : c.sunk,
          edge: value ? c.accent : c.pencil,
          stroke: theme.stroke,
        ),
        child: value ? CustomPaint(painter: _Tick(c.onAccent)) : null,
      ),
    );
  }
}

/// A tick in two pencil strokes, as Sketch's check box draws its own.
class _Tick extends CustomPainter {
  const _Tick(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = SketchRandom(0x7469);
    final w = size.width, h = size.height;
    final path = Path();
    SketchPencil.stroke(
      path,
      r,
      Offset(w * 0.12, h * 0.52),
      Offset(w * 0.4, h * 0.8),
      0.6,
      0.6,
    );
    SketchPencil.stroke(
      path,
      r,
      Offset(w * 0.38, h * 0.8),
      Offset(w * 0.9, h * 0.18),
      0.8,
      0.8,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_Tick old) => old.color != color;
}

/// A ticked choice in a group of rows: its words at the start, its box at
/// the end, as a switch's row stands; the whole row is the target.
class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      checked: value,
      child: SketchListTile(
        title: Text(title),
        trailing: _CheckMark(value: value),
        onTap: () => onChanged(!value),
      ),
    ),
  );
}

/// An error under a group of rows, set as a field sets its own: the alert
/// glyph and the words in the danger ink.
class _FieldError extends StatelessWidget {
  const _FieldError(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: SketchSpacing.small),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: SketchSpacing.small,
          children: [
            Icon(LucideIcons.circleAlert, size: 16, color: theme.colors.danger),
            Expanded(
              child: Text(
                text,
                style: theme.textTheme.bodySmall.copyWith(
                  color: theme.colors.danger,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
