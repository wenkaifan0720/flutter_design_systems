part of '../stint_studio.dart';

/// The places as a bank of keys: along a phone's lower edge, or down a narrow
/// window's side. The key of the place that is open is lit from behind; a lamp
/// on a key says that something waits there.
class _PlaceBank extends StatelessWidget {
  const _PlaceBank({required this.keys, required this.rail});

  final List<Widget> keys;
  final bool rail;

  static const railWidth = 84.0;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme;
    final bank = StudioSurface(
      decoration: t.colors.recessDecoration.copyWith(radius: t.radiusBank),
      child: Padding(
        padding: const EdgeInsets.all(StudioMetrics.recessInset),
        child: rail
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: StudioMetrics.recessInset,
                children: [
                  for (final key in keys) SizedBox(height: 56, child: key),
                ],
              )
            : SizedBox(
                height: 54,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: StudioMetrics.recessInset,
                  children: [for (final key in keys) Expanded(child: key)],
                ),
              ),
      ),
    );
    final metal = StudioDecoration(
      fill: t.colors.bar,
      fillLow: t.colors.barLow,
      depth: StudioDepth.level,
      radius: 0,
      brushed: true,
    );
    return rail
        ? SizedBox(
            width: railWidth + RawNavigationSafeArea.widthOf(context),
            child: StudioSurface(
              decoration: metal,
              child: RawNavigationSafeArea(
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.all(12),
                  child: bank,
                ),
              ),
            ),
          )
        : StudioSurface(
            decoration: metal,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: bank,
              ),
            ),
          );
  }
}

class _PlaceKey extends StatelessWidget {
  const _PlaceKey(this.place, {required this.states, required this.rail});

  final Place place;
  final Set<WidgetState> states;
  final bool rail;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, ink = t.colors, host = context.host;
    final open = states.contains(WidgetState.selected);
    final color = open ? ink.litLegend : ink.onKey;
    return AnimatedStudioSurface(
      states: states,
      decoration: _keyFace(t, states, lit: open),
      child: Stack(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 3,
                children: [
                  context.kit.sign(
                    signOfPlace(place),
                    size: rail ? 22 : 20,
                    color: color,
                  ),
                  if (!rail)
                    // They grow together, as far as the longest has room.
                    MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.35,
                      child: StintTitle(
                        context.words.nameOf(place),
                        alignment: Alignment.center,
                        style: t.textTheme.caption.copyWith(
                          fontSize: 12,
                          height: 14 / 12,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (host.waitingIn(place) > 0)
            const PositionedDirectional(
              top: 6,
              end: 6,
              child: StudioLamp(on: true, size: 7),
            ),
        ],
      ),
    );
  }
}

/// The session beside every page of a wide window: the places, the projects and
/// the talks, each a track with its lamp at the end.
class _Session extends StatelessWidget {
  const _Session();

  static double widthIn(BuildContext context) =>
      240 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.desk;
    final t = context.studioTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 18, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: StudioLegend(Text(text))),
          ),
          _SignAct(icon: LucideIcons.plus, label: add, act: act),
        ],
      ),
    );
    return SizedBox(
      width: widthIn(context),
      child: StudioSurface(
        decoration: StudioDecoration(
          fill: t.colors.bar,
          fillLow: t.colors.barLow,
          depth: StudioDepth.level,
          radius: 0,
          brushed: true,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(end: BorderSide(color: t.colors.groove)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final place in const [
                        Place.today,
                        Place.tasks,
                        Place.time,
                      ])
                        _SessionKey(
                          w.nameOf(place),
                          sign: signOfPlace(place),
                          selected: c.place == place,
                          count: place == Place.today ? needs : 0,
                          counted: w.questionCount(needs),
                          onPressed: () => host.go(place),
                        ),
                      heading(w.projects, w.newProject, host.newProject),
                      for (final project in c.projects)
                        _SessionKey(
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
                      _SessionKey(
                        w.allProjects,
                        quiet: true,
                        selected:
                            c.place == Place.projects &&
                            c.openedProject == null,
                        onPressed: () => host.go(Place.projects),
                      ),
                      heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                      StudioAnimatedRows<Talk>(
                        items: crew.chats,
                        keyOf: (talk) => talk.id,
                        itemBuilder: (context, talk) {
                          final agent = switch (talk.only) {
                            final who? => agentOf(who),
                            null => null,
                          };
                          return _SessionKey(
                            agent?.name ?? crew.titleOf(talk),
                            selected:
                                c.place == Place.chats &&
                                c.openedChat == talk.id,
                            count: talk.unread,
                            counted: w.unreadCount(talk.unread),
                            agent: agent?.id,
                            state: agent == null
                                ? null
                                : crew.stateOf(agent.id),
                            onPressed: () => host.openTalk(talk.id),
                          );
                        },
                      ),
                      if (c.place == Place.chats &&
                          (c.openedChat == null || c.openedChat == 'new'))
                        _SessionKey(
                          w.newChat,
                          selected: true,
                          onPressed: host.newChat,
                        ),
                    ],
                  ),
                ),
              ),
              const StudioGroove(),
              Padding(
                padding: const EdgeInsets.all(8),
                child: _SessionKey(
                  c.personName('maya'),
                  spoken: '${w.settings}, ${c.personName('maya')}',
                  end: Icon(
                    LucideIcons.slidersHorizontal,
                    size: StudioIconSizes.medium,
                    color: t.colors.legendMuted,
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

class _SessionKey extends StatelessWidget {
  const _SessionKey(
    this.label, {
    required this.selected,
    required this.onPressed,
    this.sign,
    this.count = 0,
    this.counted,
    this.agent,
    this.state,
    this.end,
    this.spoken,
    this.quiet = false,
  });

  final String label;
  final bool selected, quiet;
  final StudioSign? sign;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// An agent, and what it is at.
  final String? agent;
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;

  @override
  Widget build(BuildContext context) {
    final t = context.studioTheme, ink = t.colors;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    final color = selected
        ? ink.litLegend
        : quiet
        ? ink.legendMuted
        : ink.legend;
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
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        builder: (context, states, _) => AnimatedStudioSurface(
          states: states,
          decoration: selected
              ? _keyFace(t, states, lit: true)
              : _slot(t, states, radius: t.radiusKey),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: t.density.height(36)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                spacing: StudioSpacing.small,
                children: [
                  if (sign case final sign?)
                    context.kit.sign(sign, size: 18, color: color),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.textTheme.label.copyWith(color: color),
                    ),
                  ),
                  if (marked)
                    state == RawWorkState.working
                        ? _Bars(who: agent!, size: 16)
                        : StudioWorkMark(state: state!, size: 16),
                  if (count > 0) ...[
                    StudioCounter(
                      value: count,
                      format: (value) => context.words.number(value.toInt()),
                      textStyle: t.textTheme.label.copyWith(
                        color: ink.litLegend,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const StudioLamp(on: true, size: 7),
                  ],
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
