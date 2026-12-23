part of '../stint_pixel_art.dart';

const _places = [
  PixelIcons.home,
  PixelIcons.tasks,
  PixelIcons.folder,
  PixelIcons.clock,
  PixelIcons.settings,
];

/// The widest Today, Time and Settings stand, in art pixels.
const int _measure = 568;

/// The widest the task list and a task's page stand, in art pixels.
const int _reading = 320;

/// An avatar's least width in art pixels where avatars stand in a column: two
/// wide initials grow a disc of 20 to 22, so every one in the column is 22.
const int _avatar = 22;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => PixelToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  PixelThemeData get theme => PixelTheme.of(context);
  PixelGrid get grid => PixelGrid.of(context);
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

  /// The reader's text size against Pixel's own: 1 where the body is set at
  /// its 10 font pixels, 2 where at twice that.
  double get em => theme.textTheme.body.fontSize! / grid.art(10);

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
      final choice = await showPixelDialog<bool>(
        context: context,
        builder: (ctx) => PixelDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            PixelButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            // Discard throws the edits away: a key in the danger colour.
            PixelButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            PixelButton.primary(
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
      showPixelToast(notices.forDetail(context), Text(w.saved));
    }
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showPixelCommandPalette(
      context,
      hintText: w.findCommand,
      emptyText: w.noMatches,
      commands: [
        for (final p in Place.values)
          PixelCommand(
            label: w.place(p),
            icon: PixelIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        PixelCommand(
          label: w.addEntry,
          icon: const PixelIcon(PixelIcons.add),
          onPressed: addTime,
        ),
        PixelCommand(
          label: w.takeTour,
          icon: const PixelIcon(PixelIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          PixelCommand(
            label: w.save,
            icon: const PixelIcon(PixelIcons.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// A key with [glyph] for its face, named by [label]; flat in a bar.
  Widget glyphKey(
    PixelIconData glyph,
    String label,
    VoidCallback? action, {
    bool flat = false,
  }) => PixelTooltip(
    message: label,
    child: PixelIconButton(
      icon: PixelIcon(glyph),
      semanticLabel: label,
      flat: flat,
      onPressed: action,
    ),
  );

  // A phone has no keyboard to press K on: there the key's glyph is the
  // search glyph, as the palette searches the app's commands.
  Widget get command => phone
      ? glyphKey(PixelIcons.search, w.commands, palette, flat: true)
      : glyphKey(
          PixelIcons.command,
          '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
          palette,
          flat: true,
        );

  /// A place's page: its bar over [body].
  Widget screen(String title, Widget body, {List<Widget> actions = const []}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PixelAppBar(title: Text(title), actions: actions, style: barRoom),
          Expanded(child: body),
        ],
      );

  /// A page's own margins: 6 art pixels on a phone, 12 past it.
  int get margin => phone ? 6 : 12;

  /// A page bar's room: its title and keys stand on the page's margins, over
  /// the body's edges.
  PixelStyle get barRoom => PixelStyle(
    padding: WidgetStatePropertyAll(
      EdgeInsets.fromLTRB(
        grid.art(margin),
        grid.art(3),
        grid.art(margin),
        grid.art(4),
      ),
    ),
  );

  /// [child] scrolled in the page's margins, from the start edge, at most
  /// [measure] art pixels wide. It is given its width in art pixels, an even
  /// count, so a half of it, or of a half, falls on the art grid.
  Widget scrolled(Widget Function(int width) child, {int measure = _measure}) =>
      LayoutBuilder(
        builder: (context, box) {
          final room = math.max(
            0,
            math.min(grid.floor(box.maxWidth) - 2 * margin, measure) & ~1,
          );
          return SingleChildScrollView(
            padding: EdgeInsetsDirectional.fromSTEB(
              grid.art(margin),
              grid.art(phone ? 4 : margin),
              0,
              grid.art(phone ? 8 : margin),
            ),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: SizedBox(width: grid.art(room), child: child(room)),
            ),
          );
        },
      );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => PixelStatusView(
      icon: PixelIcons.offline,
      tone: PixelTone.danger,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        PixelButton(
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
            if (i > 0) const PixelGapY(4),
            const PixelSkeleton(height: 26),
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
              padding: EdgeInsets.all(grid.art(12)),
              child: PixelStatusView(
                icon: PixelIcons.logOut,
                tone: PixelTone.success,
                title: Text(w.signedOut),
                actions: [
                  PixelButton.primary(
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
          PixelScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      return PixelTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            PixelTourStep(
              target: spot,
              side: side,
              title: PixelText(w.tour[i].$1),
              body: PixelText(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: PixelScaffold(
          destinations: [
            for (final p in Place.values)
              PixelDestination(
                icon: PixelIcon(_places[p.index]),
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
          // On the places' glyph edge, 3 art pixels past the head's start.
          header: Builder(
            builder: (ctx) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: PixelGrid.of(ctx).art(3),
              ),
              child: const PixelText('Stint'),
            ),
          ),
          // The one main action, a new time entry, from any place: over the
          // rail a square key, in the side column a key with words.
          action: PixelTooltip(
            message: w.addEntry,
            child: PixelIconButton(
              icon: const PixelIcon(PixelIcons.add),
              semanticLabel: w.addEntry,
              onPressed: addTime,
            ),
          ),
          // The column's key keeps its words whole: where they and the plus
          // (the key's 7 art pixels each side, the glyph's 12 and 3 to the
          // words) overrun the column, the words stand alone.
          wideAction: LayoutBuilder(
            builder: (context, box) => PixelButton.primary(
              icon:
                  textWidth(context, w.addEntry, theme.textTheme.label) +
                          grid.art(7 + 12 + 3 + 7) <=
                      box.maxWidth
                  ? const PixelIcon(PixelIcons.add)
                  : null,
              onPressed: addTime,
              child: Text(w.addEntry),
            ),
          ),
          // The avatar on the places' glyphs' middle, the tile's room at its
          // start 2 art pixels: its initials need the disc's 22 art pixels,
          // wider than the glyphs' 12, so the name follows it rather than
          // standing on the places' words.
          footer: Builder(
            builder: (ctx) {
              final grid = PixelGrid.of(ctx);
              return PixelListTile(
                style: PixelStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsetsDirectional.fromSTEB(
                      grid.art(2),
                      grid.art(3),
                      grid.art(3),
                      grid.art(3),
                    ),
                  ),
                ),
                leading: PixelAvatar(
                  initials: _initials(me),
                  tone: _tone('maya'),
                  size: _avatar,
                ),
                title: Text(me),
                subtitle: Text(w.teamName),
                onTap: () => go(Place.settings),
              );
            },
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

/// A team member's avatar tone: their place in the team.
int _tone(String person) => team.indexWhere((p) => p.id == person);

/// A section's heading, after a small square in the link colour: a plus
/// read as a sign on a count ("+30 tasks").
class _SectionHead extends StatelessWidget {
  const _SectionHead(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final accent = c.linkText;
    return Padding(
      padding: EdgeInsets.only(bottom: PixelGrid.of(context).art(3)),
      child: Row(
        children: [
          PixelPaint(
            size: (3, 3),
            painter: (canvas) => canvas.rect(0, 0, 3, 3, accent),
          ),
          const PixelGapX(3),
          Expanded(
            child: Semantics(
              header: true,
              child: PixelText(
                title,
                style: theme.textTheme.label.copyWith(color: c.text),
                maxLines: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rows in one window under their heading, a dotted rule between them.
class _Group extends StatelessWidget {
  const _Group({super.key, this.header, required this.rows});
  final String? header;
  final List<Widget> rows;

  /// The window alone, for a pair that sets the headings itself.
  Widget face({Key? key}) => PixelCard(
    key: key,
    padding: 2,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, row) in rows.indexed) ...[
          if (i > 0) const PixelDivider(indent: 5),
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

/// A row's leading mark, centred in a square of at least [size] art pixels,
/// so a section's marks share their centre line.
class _Lead extends StatelessWidget {
  const _Lead({super.key, this.size = 12, required this.child});
  final int size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final side = PixelGrid.of(context).art(size);
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: side, minHeight: side),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

/// A lamp: a gem lit in the success colour while its timer runs, dark in a
/// well while it does not.
class _Lamp extends StatelessWidget {
  const _Lamp({super.key, required this.lit});
  final bool lit;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    return PixelPaint(
      size: (5, 5),
      painter: (canvas) {
        final s = PixelShape.box(5, 5, PixelCorners.small);
        if (lit) {
          canvas
            ..shape(s, c.success.face)
            ..rect(1, 1, 1, 1, c.success.light)
            ..runs(s.outline(), c.success.edge);
        } else {
          canvas
            ..shape(s, c.well.band)
            ..runs(s.outline(), c.well.edge);
        }
      },
    );
  }
}

/// A small cap in a project's colour: the open studio in the fill, the
/// field guide in the info blue, the workshops in the success green.
class _ProjectCap extends StatelessWidget {
  const _ProjectCap({required this.project});
  final String project;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final ramp = switch (projects.indexWhere((p) => p.id == project) % 3) {
      0 => c.fill,
      1 => c.info,
      _ => c.success,
    };
    return PixelPaint(
      size: (8, 8),
      painter: (canvas) {
        final s = PixelShape.box(8, 8, PixelCorners.small);
        canvas.shape(s, ramp.face);
        if (theme.effects.bevels) {
          final (light, shade) = s.erode().bevel(rtl: canvas.rtl);
          canvas
            ..runs(light, ramp.light)
            ..runs(shade, ramp.shade);
        }
        canvas.runs(s.outline(), ramp.edge);
      },
    );
  }
}
