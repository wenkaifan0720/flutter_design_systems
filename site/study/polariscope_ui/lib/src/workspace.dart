part of '../stint_polariscope.dart';

const _places = [
  PolariscopeIcons.home,
  PolariscopeIcons.list,
  PolariscopeIcons.folder,
  PolariscopeIcons.clock,
  PolariscopeIcons.settings,
];

/// The widest Today, Time and Settings stand.
const double _measure = 1136;

/// The widest the task list and a task's page stand.
const double _reading = 640;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => PolariscopeToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  PolariscopeThemeData get theme => PolariscopeTheme.of(context);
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
      final choice = await showPolariscopeDialog<bool>(
        context: context,
        builder: (ctx) => PolariscopeDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            PolariscopeButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: a key in the danger colour.
            PolariscopeButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            PolariscopeButton.primary(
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
      showPolariscopeToast(notices.forDetail(context), Text(w.saved));
    }
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showPolariscopeCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          PolariscopeCommand(
            label: w.place(p),
            icon: PolariscopeIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        PolariscopeCommand(
          label: w.addEntry,
          icon: const PolariscopeIcon(PolariscopeIcons.plus),
          onPressed: addTime,
        ),
        PolariscopeCommand(
          label: w.takeTour,
          icon: const PolariscopeIcon(PolariscopeIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          PolariscopeCommand(
            label: w.save,
            icon: const PolariscopeIcon(PolariscopeIcons.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A key with [glyph] for its face, named by [label]; flat in a bar.
  Widget glyphKey(
    PolariscopeIconData glyph,
    String label,
    VoidCallback? action, {
    bool flat = false,
  }) => PolariscopeTooltip(
    message: label,
    child: PolariscopeIconButton(
      icon: PolariscopeIcon(glyph),
      semanticLabel: label,
      flat: flat,
      onPressed: action,
    ),
  );

  // A phone has no keyboard to press K on: there the key's glyph is the
  // search glyph, as the palette searches the app's commands.
  Widget get command => phone
      ? glyphKey(PolariscopeIcons.search, w.commands, palette, flat: true)
      : glyphKey(
          PolariscopeIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
          flat: true,
        );

  /// A place's page: its bar over [body].
  /// A place: its bar over [body]. Polariscope's navigation floats over the
  /// page; the page keeps clear of it on every side, so a row that takes the
  /// focus from a key scrolls into sight above a bar, not under it.
  Widget screen(String title, Widget body, {List<Widget> actions = const []}) =>
      SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The page's name on its margin, as the page under it.
            PolariscopeAppBar(
              title: Text(title),
              titleSpacing: margin,
              actions: actions,
            ),
            Expanded(child: body),
          ],
        ),
      );

  /// A page's own margins: 16 on a phone, 24 past it.
  double get margin => phone ? 16 : 24;

  /// [child] scrolled in the page's margins, from the start edge (in the
  /// middle when [centred]), at most [measure] wide. It is given its width
  /// in whole pixels.
  Widget scrolled(
    Widget Function(double width) child, {
    double measure = _measure,
    bool centred = false,
  }) => LayoutBuilder(
    builder: (context, box) {
      final room = math
          .max(0.0, math.min(box.maxWidth - 2 * margin, measure))
          .floorToDouble();
      return SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(
          margin,
          phone ? 8 : margin,
          centred ? margin : 0,
          (phone ? 16 : margin) + MediaQuery.paddingOf(context).bottom,
        ),
        child: Align(
          alignment: centred
              ? Alignment.topCenter
              : AlignmentDirectional.topStart,
          child: SizedBox(width: room, child: child(room)),
        ),
      );
    },
  );

  /// [child] at the end of the column [scrolled] sets a body of [measure]
  /// in, [centred] as it is: a foot's key lines up with the form above it.
  Widget atBodyEnd(
    Widget child, {
    double measure = _measure,
    bool centred = false,
  }) => LayoutBuilder(
    builder: (context, box) {
      final room = math
          .max(0.0, math.min(box.maxWidth - 2 * margin, measure))
          .floorToDouble();
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: margin,
          end: centred ? margin : 0,
        ),
        child: Align(
          alignment: centred
              ? Alignment.center
              : AlignmentDirectional.centerStart,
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
    DataState.error => PolariscopeStatusView(
      icon: const PolariscopeIcon(PolariscopeIcons.offline),
      tone: PolariscopeTone.danger,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        PolariscopeButton(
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
            const PolariscopeSkeleton(height: 26),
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
              child: PolariscopeStatusView(
                icon: const PolariscopeIcon(PolariscopeIcons.logOut),
                tone: PolariscopeTone.success,
                title: Text(w.signedOut),
                actions: [
                  PolariscopeButton.primary(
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
      // A phone's bar is too narrow for German's 'Zeiterfassung' and
      // 'Einstellungen', and Arabic's 'الإعدادات', at any size: there they
      // are 'Stunden' and 'Optionen', and 'الضبط'.
      final bar =
          PolariscopeScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      return PolariscopeTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            PolariscopeTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: PolariscopeScaffold(
          destinations: [
            for (final p in Place.values)
              PolariscopeDestination(
                icon: PolariscopeIcon(_places[p.index]),
                label: switch (p) {
                  Place.time when bar => w.timeShort,
                  Place.settings when bar => w.settingsShort,
                  _ => w.place(p),
                },
              ),
          ],
          selectedIndex: c.place.index,
          onDestinationSelected: (i) => go(Place.values[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          // On the places' glyph edge: the plate's inset and its rows'.
          header: const Padding(
            padding: EdgeInsetsDirectional.only(start: 12),
            child: Text('Stint'),
          ),
          // The one main action, a new time entry, from any place: over the
          // rail a square key, in the side column a key with words.
          action:
              PolariscopeScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
                  RawNavigationMode.sidebar
              ? PolariscopeButton.primary(
                  icon: const PolariscopeIcon(PolariscopeIcons.plus),
                  onPressed: addTime,
                  child: Text(w.addEntry),
                )
              : PolariscopeTooltip(
                  message: w.addEntry,
                  child: PolariscopeIconButton(
                    icon: const PolariscopeIcon(PolariscopeIcons.plus),
                    semanticLabel: w.addEntry,
                    onPressed: addTime,
                  ),
                ),
          // The avatar where the places' glyphs start (32, the tile sets its
          // leading at 28) and the name where their words do (64, the tile
          // keeps 14 before its words).
          footer: PolariscopeListTile(
            leading: StintSideAvatar(
              start: 4,
              width: 18,
              child: PolariscopeAvatar(initials: _initials(me), size: 24),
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

/// A section's heading: small capitals in the soft ink.
class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          title,
          style: theme.textTheme.caption.copyWith(
            color: theme.colors.inkSoft,
            letterSpacing: 0.8,
          ),
          maxLines: 2,
        ),
      ),
    );
  }
}

/// Rows on one plate under their heading, a hairline between them.
class _Group extends StatelessWidget {
  const _Group({super.key, this.header, required this.rows});
  final String? header;
  final List<Widget> rows;

  /// The plate alone, for a pair that sets the headings itself.
  // Polariscope's list group: its rows' words 16 in, as every card's, and a
  // press on a row runs on across the plate.
  Widget face({Key? key}) => PolariscopeListGroup(key: key, children: rows);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [if (header case final header?) _SectionHead(header), face()],
  );
}

/// A row's leading mark, centred in a square of at least [size], so a
/// section's marks share their centre line.
class _Lead extends StatelessWidget {
  const _Lead({super.key, this.size = 24, required this.child});
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: size, minHeight: size),
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

/// A small mark printed in a project's colour: the open studio in the key
/// ink, the field guide in the information blue, the workshops in the
/// success green.
class _ProjectCap extends StatelessWidget {
  const _ProjectCap({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    final ink = switch (projects.indexWhere((p) => p.id == project) % 3) {
      0 => c.key,
      1 => c.info,
      _ => c.success,
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ink,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const SizedBox.square(dimension: 14),
    );
  }
}
