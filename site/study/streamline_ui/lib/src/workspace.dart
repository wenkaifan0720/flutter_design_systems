part of '../stint_streamline.dart';

const _places = [
  StreamlineIcons.home,
  StreamlineIcons.list,
  StreamlineIcons.folder,
  StreamlineIcons.clock,
  StreamlineIcons.settings,
];

/// The widest Today, Time and Settings stand.
const double _measure = 1136;

/// The widest the task list and a task's page stand.
const double _reading = 640;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => StreamlineToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  StreamlineThemeData get theme => StreamlineTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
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

  /// The reader's text size: 1 at 100%, 2 at 200%.
  double get em => MediaQuery.textScalerOf(context).scale(15) / 15;

  /// Whether the text is large enough that a line's figures go under its words.
  bool get large => em >= 1.2;

  bool get phone => MediaQuery.sizeOf(context).width < 600;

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
      final choice = await showStreamlineDialog<bool>(
        context: context,
        builder: (ctx) => StreamlineDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            StreamlineButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: a key in the danger colour.
            StreamlineButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            StreamlineButton.primary(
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

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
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
      showStreamlineToast(notices.forDetail(context), Text(w.saved));
    }
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showStreamlineCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          StreamlineCommand(
            label: w.place(p),
            icon: StreamlineIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        StreamlineCommand(
          label: w.addEntry,
          icon: const StreamlineIcon(StreamlineIcons.plus),
          onPressed: addTime,
        ),
        StreamlineCommand(
          label: w.takeTour,
          icon: const StreamlineIcon(StreamlineIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          StreamlineCommand(
            label: w.save,
            icon: const StreamlineIcon(StreamlineIcons.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A key with [glyph] for its face, named by [label]; flat in a bar.
  Widget glyphKey(
    StreamlineIconData glyph,
    String label,
    VoidCallback? action, {
    bool flat = false,
  }) => StreamlineTooltip(
    message: label,
    child: StreamlineIconButton(
      icon: StreamlineIcon(glyph),
      semanticLabel: label,
      flat: flat,
      onPressed: action,
    ),
  );

  // A phone has no keyboard to press K on: there the key's glyph is the
  // search glyph, as the palette searches the app's commands.
  Widget get command => phone
      ? glyphKey(StreamlineIcons.search, w.commands, palette, flat: true)
      : glyphKey(
          StreamlineIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
          flat: true,
        );

  /// A place: its bar over [body].
  Widget screen(String title, Widget body, {List<Widget> actions = const []}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreamlineAppBar(
            title: Text(title),
            titleSpacing: margin,
            actions: actions,
          ),
          Expanded(child: SafeArea(top: false, child: body)),
        ],
      );

  /// A page's own margins: 16 on a phone, 24 past it.
  double get margin => phone ? 16 : 24;

  /// [child] scrolled in the page's margins, from the start edge, at most
  /// [measure] wide. It is given its width in whole pixels.
  Widget scrolled(
    Widget Function(double width) child, {
    double measure = _measure,
  }) => LayoutBuilder(
    builder: (context, box) {
      final room = math
          .max(0.0, math.min(box.maxWidth - 2 * margin, measure))
          .floorToDouble();
      return SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          margin,
          phone ? 14 : margin,
          0,
          (phone ? 16 : margin) + MediaQuery.paddingOf(context).bottom,
        ),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: SizedBox(width: room, child: child(room)),
        ),
      );
    },
  );

  /// [child] at the end of the column [scrolled] sets a body of [measure]
  /// in: a foot's key lines up with the form above it.
  Widget atBodyEnd(Widget child, {double measure = _measure}) => LayoutBuilder(
    builder: (context, box) {
      final room = math
          .max(0.0, math.min(box.maxWidth - 2 * margin, measure))
          .floorToDouble();
      return Padding(
        padding: EdgeInsetsDirectional.only(start: margin),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            width: room,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: child,
            ),
          ),
        ),
      );
    },
  );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => StreamlineStatusView(
      icon: const StreamlineIcon(StreamlineIcons.offline),
      tone: StreamlineTone.danger,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        StreamlineButton(
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
    // Each coming row a dithered block its height.
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 4; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            const StreamlineSkeleton(height: 26),
          ],
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24.0),
              child: StreamlineStatusView(
                icon: const StreamlineIcon(StreamlineIcons.logOut),
                tone: StreamlineTone.success,
                title: Text(w.signedOut),
                actions: [
                  StreamlineButton.primary(
                    onPressed: () => c.signIn(true),
                    child: Text(w.returnToStudio),
                  ),
                ],
              ),
            ),
          ),
        );
      }
      final me = c.personName('maya');
      // A phone's bar is too narrow for Arabic's 'الإعدادات': there it is
      // 'الضبط'.
      final bar =
          StreamlineScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      return StreamlineTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            StreamlineTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: StreamlineScaffold(
          destinations: [
            for (final p in Place.values)
              StreamlineDestination(
                icon: StreamlineIcon(_places[p.index]),
                label: switch (p) {
                  Place.settings when bar => w.settingsShort,
                  _ => w.place(p),
                },
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          // On the places' glyph edge: their rows' padding past the head's.
          header: Builder(
            builder: (ctx) {
              final type = StreamlineTheme.of(ctx).textTheme;
              return Padding(
                padding: const EdgeInsetsDirectional.only(start: 12),
                child: Text(
                  type.capitals
                      ? type.caps('Stint', Localizations.maybeLocaleOf(ctx))
                      : 'Stint',
                  maxLines: 1,
                ),
              );
            },
          ),
          // The one main action, a new time entry, from any place: over the
          // rail a square key, in the side column a key with words.
          action:
              StreamlineScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
                  RawNavigationMode.sidebar
              ? StreamlineButton.primary(
                  icon: const StreamlineIcon(StreamlineIcons.plus),
                  onPressed: addTime,
                  child: Text(w.addEntry),
                )
              : StreamlineTooltip(
                  message: w.addEntry,
                  child: StreamlineIconButton(
                    icon: const StreamlineIcon(StreamlineIcons.plus),
                    semanticLabel: w.addEntry,
                    onPressed: addTime,
                  ),
                ),
          // The avatar where the places' glyphs start (38, the tile sets its
          // leading at 32) and the name where their words do (71, the tile
          // keeps 14 before its words).
          footer: StreamlineListTile(
            leading: StintSideAvatar(
              start: 6,
              width: 19,
              child: StreamlineAvatar(initials: _initials(me), size: 24),
            ),
            title: Text(me),
            subtitle: Text(w.teamName),
            onTap: () => go(Place.settings),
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

/// The first letters of a name's first two words.
String _initials(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first.toUpperCase())
    .join();

/// One of two columns that stand side by side: Tab and a screen reader go
/// down it before they go to the other, not from row to row across both.
class _Column extends StatelessWidget {
  const _Column({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => FocusTraversalGroup(
    // A list in it is walked whole, a key over it before or after its rows.
    policy: StintPaneTraversalPolicy(),
    child: Semantics(container: true, explicitChildNodes: true, child: child),
  );
}

/// A section's heading: engraved capitals in the soft ink, on the edge of the
/// card under it.
class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final words = theme.textTheme.capitals
        ? theme.textTheme.caps(title, Localizations.maybeLocaleOf(context))
        : title;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        header: true,
        label: title,
        excludeSemantics: true,
        child: Text(
          words,
          style: streamlineScriptStyle(theme.textTheme.overline, words),
          maxLines: 2,
        ),
      ),
    );
  }
}

/// Rows on one card under their heading, an engraved line between them.
class _Group extends StatelessWidget {
  const _Group({super.key, this.header, required this.rows});
  final String? header;
  final List<Widget> rows;

  /// The card alone, for a pair that sets the headings itself.
  Widget face({Key? key}) => StreamlineCard(
    key: key,
    padding: const EdgeInsets.all(8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const StreamlineDivider(indent: 14, endIndent: 14),
          row,
        ],
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [if (header case final header?) _SectionHead(header), face()],
  );
}

/// A row's leading mark, centred in a square of at least [size], so a
/// section's marks share their centre line.
class _Lead extends StatelessWidget {
  const _Lead({super.key, this.size = 38, required this.child});
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: size, minHeight: size),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// A project's mark: a small enamel inlay in its chart series' colour, as
/// Report's chart draws the project. Never the accent: that marks today, the
/// chosen and the wrong.
class _ProjectCap extends StatelessWidget {
  const _ProjectCap({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final ink = streamlineSeriesInk(
      context,
      projects.indexWhere((p) => p.id == project),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(color: Color(0x33000000), offset: Offset(0, 1)),
        ],
      ),
      child: const SizedBox.square(dimension: 14),
    );
  }
}

/// [tabs] with their names whole: the look's tabs share the bar in equal
/// parts and cut a name too long for its own, so past a point large text
/// grows them no further ('COMENTARIOS' and its count on a phone).
Widget _wholeTabs(StreamlineTabBar tabs) =>
    MediaQuery.withClampedTextScaling(maxScaleFactor: 1.2, child: tabs);
