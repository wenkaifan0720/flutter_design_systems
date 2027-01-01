part of '../stint_appliance.dart';

/// The key of a place: its sign over its name, a lamp that is lit while the
/// place is open, and how much waits there.
class _PlaceKey extends StatelessWidget {
  const _PlaceKey(this.place, {required this.states, this.named = true});

  final Place place;
  final Set<WidgetState> states;

  /// Whether its name stands under the sign.
  final bool named;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, host = context.host, w = context.words;
    final open = states.contains(WidgetState.selected);
    final waits = host.waitingIn(place);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: AnimatedApplianceSurface(
        decoration: _cap(t, states, down: open),
        child: Stack(
          children: [
            Center(
              child: Padding(
                // Clear of the lamp over it.
                padding: const EdgeInsets.fromLTRB(3, 6, 3, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 3,
                  children: [
                    context.kit.sign(
                      signOfPlace(place),
                      size: named ? 20 : 22,
                      color: t.colors.text,
                    ),
                    if (named)
                      StintTitle(
                        w.nameOf(place),
                        alignment: Alignment.center,
                        style: t.textTheme.secondary.copyWith(
                          fontSize: 12,
                          height: 15 / 12,
                          fontWeight: FontWeight.w500,
                          color: t.colors.text,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              top: ApplianceMetrics.lampInset,
              start: ApplianceMetrics.lampInset,
              child: ApplianceLamp(lit: open, size: 6),
            ),
            if (waits > 0)
              PositionedDirectional(
                top: 5,
                end: 5,
                child: ApplianceBadge(Text(w.number(waits))),
              ),
          ],
        ),
      ),
    );
  }
}

/// The places as a row of keys along a phone's foot, or down a narrow window's
/// side.
class _PlaceKeys extends StatelessWidget {
  const _PlaceKeys({required this.keys, required this.rail});

  final List<Widget> keys;
  final bool rail;

  static const railWidth = 88.0;

  @override
  Widget build(BuildContext context) => rail
      ? SizedBox(
          width: railWidth + RawNavigationSafeArea.widthOf(context),
          child: ApplianceHousing(
            seam: AxisDirection.right,
            child: RawNavigationSafeArea(
              child: SafeArea(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: ApplianceSpacing.small,
                    children: [
                      for (final key in keys)
                        SizedBox(
                          height: 60,
                          width: double.infinity,
                          child: key,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        )
      : ApplianceHousing(
          seam: AxisDirection.up,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: SizedBox(
                height: 56,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 5,
                  children: [for (final key in keys) Expanded(child: key)],
                ),
              ),
            ),
          ),
        );
}

/// The device's side with its keys, beside every page of a wide window: the
/// places, the projects and the talks, and at the foot the display with the task
/// that runs.
class _KeyPanel extends StatelessWidget {
  const _KeyPanel();

  static double widthIn(BuildContext context) =>
      252 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.device;
    final t = context.applianceTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 16, 0, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                text,
                style: t.textTheme.secondary.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          _SignAct(icon: LucideIcons.plus, label: add, act: act),
        ],
      ),
    );
    return SizedBox(
      width: widthIn(context),
      child: ApplianceHousing(
        seam: AxisDirection.right,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(22, 20, 12, 10),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    spacing: ApplianceSpacing.small,
                    children: [
                      Expanded(
                        child: StintTitle('Stint', style: t.textTheme.title),
                      ),
                      Builder(
                        builder: (anchor) => context.kit.signButton(
                          context,
                          StudioSign.add,
                          w.startNew,
                          () => host.startNew(anchor),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: KeyedSubtree(
                  key: host.commandSpot,
                  child: const _SearchKey(),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 62,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 6,
                          children: [
                            for (final place in const [
                              Place.today,
                              Place.tasks,
                              Place.time,
                            ])
                              Expanded(
                                child: RawButton(
                                  onPressed: () => host.go(place),
                                  selected: c.place == place,
                                  semanticSelected: c.place == place
                                      ? true
                                      : null,
                                  excludeSemantics: true,
                                  semanticLabel: [
                                    w.nameOf(place),
                                    if (place == Place.today && needs > 0)
                                      w.questionCount(needs),
                                  ].join(w.listSeparator),
                                  builder: (context, states, _) =>
                                      _PlaceKey(place, states: states),
                                ),
                              ),
                          ],
                        ),
                      ),
                      heading(w.projects, w.newProject, host.newProject),
                      for (final project in c.projects)
                        _SideRow(
                          c.projectName(project.id),
                          selected:
                              c.place == Place.projects &&
                              c.openedProject == project.id,
                          count: crew.roomOf(project.id).unread,
                          counted: w.unreadCount(
                            crew.roomOf(project.id).unread,
                          ),
                          onPressed: () => host.openRoom(project.id),
                        ),
                      _SideRow(
                        w.allProjects,
                        selected:
                            c.place == Place.projects &&
                            c.openedProject == null,
                        onPressed: () => host.go(Place.projects),
                      ),
                      heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                      ApplianceAnimatedRows<Talk>(
                        items: crew.chats,
                        keyOf: (talk) => talk.id,
                        itemBuilder: (context, talk) {
                          final agent = switch (talk.only) {
                            final who? => agentOf(who),
                            null => null,
                          };
                          return _SideRow(
                            agent?.name ?? crew.titleOf(talk),
                            selected:
                                c.place == Place.chats &&
                                c.openedChat == talk.id,
                            count: talk.unread,
                            counted: w.unreadCount(talk.unread),
                            state: agent == null
                                ? null
                                : crew.stateOf(agent.id),
                            onPressed: () => host.openTalk(talk.id),
                          );
                        },
                      ),
                      if (c.place == Place.chats &&
                          (c.openedChat == null || c.openedChat == 'new'))
                        _SideRow(
                          w.newChat,
                          selected: true,
                          onPressed: host.newChat,
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                child: _SideRow(
                  c.personName('maya'),
                  spoken: '${w.settings}, ${c.personName('maya')}',
                  end: Icon(
                    LucideIcons.slidersHorizontal,
                    size: 18,
                    color: t.colors.textMuted,
                  ),
                  selected: c.place == Place.settings,
                  onPressed: () => host.go(Place.settings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The key that opens Search, as long as the side it stands on.
class _SearchKey extends StatelessWidget {
  const _SearchKey();

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, w = context.words;
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    return RawButton(
      onPressed: context.device.openSearch,
      semanticLabel: '${w.searchOrAsk}${w.dot}$keys',
      excludeSemantics: true,
      builder: (context, states, _) => AnimatedApplianceSurface(
        decoration: _cap(t, states),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: t.controlHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              spacing: 10,
              children: [
                Icon(LucideIcons.search, size: 18, color: t.colors.text),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.textTheme.label,
                  ),
                ),
                Text(
                  keys,
                  textDirection: TextDirection.ltr,
                  style: t.textTheme.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of the side: a lamp, lit where one is, and what is new there at its
/// end.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme, w = context.words;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: selected,
      child: RawButton(
        onPressed: onPressed,
        selected: selected,
        semanticSelected: selected ? true : null,
        excludeSemantics: true,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) w.agentState(state!),
        ].join(w.listSeparator),
        builder: (context, states, _) => AnimatedApplianceSurface(
          decoration: _slot(t, states, chosen: selected, radius: t.radiusKey),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.density.height(34)),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 10, 5),
              child: Row(
                spacing: 10,
                children: [
                  ApplianceLamp(lit: selected, size: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.label,
                    ),
                  ),
                  if (marked)
                    ApplianceWorkMark(
                      state: state!,
                      size: 16,
                      semanticLabel: '',
                    ),
                  if (count > 0) ApplianceBadge(Text(w.number(count))),
                  ?end,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
