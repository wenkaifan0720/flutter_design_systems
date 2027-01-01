part of '../stint_ant_design.dart';

extension _Look on BuildContext {
  /// The app round the page, as Ant Design has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  AntThemeData get look => AntTheme.of(this);
  AntColors get colors => look.colors;
  AntTextTheme get type => look.textTheme;

  /// Whether the bar down the side is dark, as Ant Design's is; a preset may
  /// have a light one.
  bool get sideIsDark => colors.sider.computeLuminance() < 0.5;
}

/// The frame of an Ant Design back office: a dark menu down the side with
/// everything there is to open, a white header over the page, and the page's
/// cards on grey. A phone has a bar over the page and the places at its foot.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _AntKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Whether Maya drew the side in; null while the window decides.
  bool? _drawnIn;

  bool get _hasRoom => MediaQuery.sizeOf(context).width >= 1024;

  /// Whether the side shows its icons only.
  bool get drawnIn => !_hasRoom || (_drawnIn ?? false);

  void drawIn(bool next) => setState(() => _drawnIn = next);

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showAntCommandPalette(
      context: context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          AntCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The list of rooms and chats stands beside the page.
  @override
  bool get beside => !context.isPhone && !drawnIn;

  // The search stands in the header, and on a phone's Today.
  @override
  Widget? get searchAct => null;

  @override
  List<Widget> get ownDisplay => [
    if (!context.isPhone)
      SettingLine(
        w.density,
        kit.pick<bool>(
          context,
          label: w.density,
          value: c.settings.compact,
          options: [(false, w.standard), (true, w.compact)],
          onChanged: (v) => c.settings.update(() => c.settings.compact = v),
        ),
      ),
  ];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      const places = Place.tabs;
      final phone = context.isPhone;
      // Under one key, it keeps what is open as the window changes.
      final page = KeyedSubtree(
        key: _page,
        child: Semantics(
          container: true,
          child: StintPane.body(
            centred: true,
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => TasksPlace(host: this),
              Place.projects => roomsPlace(this, overview: overview),
              // It is built like Today, and a page of its own.
              Place.time => KeyedSubtree(
                key: const ValueKey(Place.time),
                child: time(),
              ),
              Place.settings => SettingsPage(told: told),
              _ => chatsPlace(this),
            },
          ),
        ),
      );
      return AntTour(
        steps: [
          for (final (i, (spot, placement)) in [
            (needsSpot, AntPlacement.bottom),
            (timerSpot, beside ? AntPlacement.start : AntPlacement.bottom),
            (planSpot, AntPlacement.top),
            (commandSpot, AntPlacement.bottom),
          ].indexed)
            AntTourStep(
              target: spot,
              placement: placement,
              title: Text(w.tourSteps[i].$1),
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: phone
            ? PageWithBar(
                shown: !opened,
                clearsKeyboard: true,
                bar: RawToasterKeepClear(
                  child: AntTabBar(
                    selectedIndex: math.max(0, places.indexOf(c.place.inBar)),
                    onChanged: (i) => go(places[i]),
                    items: [
                      for (final place in places)
                        AntTabBarItem(
                          icon: kit.sign(signOfPlace(place)),
                          label: w.nameOf(place),
                          semanticLabel: [
                            w.nameOf(place),
                            if (waitingIn(place) > 0) waitingWords(place),
                          ].join(w.listSeparator),
                          badge: waitingIn(place) > 0
                              ? AntBadge(count: waitingIn(place))
                              : null,
                        ),
                    ],
                  ),
                ),
                child: AntLayout(child: page),
              )
            : AntLayout(
                sider: _Side(narrow: drawnIn),
                // What the app says stands under it, not over the search.
                header: RawToasterKeepClear(
                  edge: RawKeepClearEdge.top,
                  child: _Header(drawnIn: drawnIn),
                ),
                child: page,
              ),
      );
    },
  );

  Widget _signedOut() => ColoredBox(
    color: context.colors.container,
    child: Center(
      child: AntResult(
        title: Text(w.signedOut),
        subtitle: Text(w.teamName),
        actions: [
          AntButton(
            type: AntButtonType.primary,
            onPressed: () => c.signIn(true),
            child: Text(w.returnToStudio),
          ),
        ],
      ),
    ),
  );
}

/// What stands over the page: the key that draws the side in, the search, New,
/// the appearance, and Maya.
class _Header extends StatelessWidget {
  const _Header({required this.drawnIn});

  /// Whether the side shows its icons only.
  final bool drawnIn;

  @override
  Widget build(BuildContext context) {
    final host = context.workspace, w = context.words, kit = context.kit;
    final c = context.crew.c, dark = context.colors.isDark;
    final said = RawWidgetsLocalizations.of(context);
    final roomy = host._hasRoom, name = c.personName('maya');
    final settings = '${w.settings}, $name';
    final face = ExcludeSemantics(child: kit.face(context, 'maya', size: 32));
    return ColoredBox(
      color: context.colors.container,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: roomy ? 16 : 24, end: 24),
          child: SizedBox(
            height: 64,
            child: Row(
              spacing: 16,
              children: [
                if (roomy)
                  _Tool(
                    drawnIn
                        ? AntIcons.menuUnfoldOutlined
                        : AntIcons.menuFoldOutlined,
                    label: drawnIn
                        ? said.showSidebarTooltip
                        : said.hideSidebarTooltip,
                    onPressed: () => host.drawIn(!drawnIn),
                  ),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: _SearchField(key: host.commandSpot),
                    ),
                  ),
                ),
                Builder(
                  builder: (anchor) => AntButton(
                    type: AntButtonType.primary,
                    icon: const AntIcon(AntIcons.plusOutlined),
                    onPressed: () => host.startNew(anchor),
                    child: Text(w.startNew, maxLines: 1),
                  ),
                ),
                _Tool(
                  dark ? AntIcons.sunOutlined : AntIcons.moonOutlined,
                  label: w.appearanceName(
                    dark ? Appearance.light : Appearance.dark,
                  ),
                  onPressed: () => c.settings.update(
                    () => c.settings.appearance = dark
                        ? Appearance.light
                        : Appearance.dark,
                  ),
                ),
                if (roomy)
                  AntButton(
                    type: AntButtonType.text,
                    style: const AntStyle(
                      minimumSize: WidgetStatePropertyAll(Size(0, 48)),
                    ),
                    semanticLabel: settings,
                    icon: face,
                    onPressed: () => host.go(Place.settings),
                    child: Text(name, maxLines: 1),
                  )
                else
                  kit.press(
                    context,
                    label: settings,
                    onPressed: () => host.go(Place.settings),
                    child: face,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The way to Search, drawn as the field it opens.
class _SearchField extends StatelessWidget {
  const _SearchField({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.type, w = context.words;
    final phone = context.isPhone;
    // As large as in a field on this device.
    final words = context.look.device == AntDevice.tablet
        ? type.large
        : type.base;
    // The line a preset draws round its fields.
    final rim = context.look.inputStyle?.side?.resolve(const {});
    return RawButton(
      onPressed: context.workspace.openSearch,
      semanticLabel: w.searchOrAsk,
      excludeSemantics: true,
      builder: (context, states, _) => AntSurface(
        face: AntFace(
          fill: c.container,
          line: rim != null
              ? rim.color
              : phone
              ? null
              : states.contains(WidgetState.hovered)
              ? c.primary.borderHover
              : c.border,
          lineWidth: rim?.width ?? 1,
          radius: context.look.corners.base,
          focus: states.contains(WidgetState.focused),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: context.look.metrics.controlHeight,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: phone ? 8 : 12),
            child: Row(
              spacing: phone ? 4 : 8,
              children: [
                AntIcon(
                  AntIcons.searchOutlined,
                  size: words.fontSize,
                  color: phone ? c.textTertiary : c.text,
                ),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: words.copyWith(color: c.textQuaternary),
                  ),
                ),
                if (!phone)
                  Text(
                    stintShortcut(context, LogicalKeyboardKey.keyK),
                    textDirection: TextDirection.ltr,
                    style: type.base.copyWith(color: c.textTertiary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
