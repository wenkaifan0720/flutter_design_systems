part of '../stint_frosted.dart';

/// The list beside every page of a wide window: the places, the projects'
/// rooms, the chats, and a button that starts something new.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final needs = crew.needs.length;
    Widget place(Place place, {int count = 0, String? counted}) => _SideRow(
      label: w.nameOf(place),
      lead: context.kit.sign(signOfPlace(place)),
      selected: c.place == place,
      count: count,
      counted: counted,
      onPressed: () => host.go(place),
    );
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 2, 0),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: context.type.labelSmall),
            ),
          ),
          // A plain sign, that ends where the rows' counts do.
          FrostedTooltip(
            message: add,
            child: FrostedPressable(
              onPressed: act,
              semanticLabel: add,
              radius: context.cornerOf(20),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  LucideIcons.plus,
                  size: 18,
                  color: context.ink.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return _SideGlass(
      width: 256,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 16),
            // On the page title's line, and its button's end on the search's.
            child: StintSideName(
              middle: _titleLine(context),
              child: Row(
                spacing: 10,
                children: [
                  const Icon(LucideIcons.layers3, size: 21),
                  Expanded(
                    child: Text(
                      'Stint',
                      maxLines: 1,
                      style: context.type.titleLarge,
                    ),
                  ),
                  Builder(
                    builder: (anchor) => FrostedButton(
                      icon: const Icon(LucideIcons.plus),
                      onPressed: () => host.startNew(anchor),
                      child: Text(w.startNew),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: KeyedSubtree(
              key: context.frosted.commandSpot,
              child: FrostedSearchLink(
                hintText: w.searchOrAsk,
                onPressed: context.frosted.openSearch,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  place(
                    Place.today,
                    count: needs,
                    counted: w.questionCount(needs),
                  ),
                  place(Place.tasks),
                  place(Place.time),
                  heading(w.projects, w.newProject, host.newProject),
                  for (final project in c.projects)
                    _SideRow(
                      label: c.projectName(project.id),
                      lead: Icon(_signOf(context, project.id).$1),
                      selected:
                          c.place == Place.projects &&
                          c.openedProject == project.id,
                      count: crew.roomOf(project.id).unread,
                      counted: w.unreadCount(crew.roomOf(project.id).unread),
                      onPressed: () => host.openRoom(project.id),
                    ),
                  _SideRow(
                    label: w.allProjects,
                    lead: const Icon(LucideIcons.layoutGrid),
                    selected:
                        c.place == Place.projects && c.openedProject == null,
                    onPressed: () => host.go(Place.projects),
                  ),
                  heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                  FrostedAnimatedRows<Talk>(
                    items: crew.chats,
                    keyOf: (talk) => talk.id,
                    itemBuilder: (context, talk) => _ChatSideRow(talk),
                  ),
                  if (c.place == Place.chats &&
                      (c.openedChat == null || c.openedChat == 'new'))
                    _SideRow(
                      label: w.newChat,
                      lead: const Icon(LucideIcons.squarePen),
                      selected: true,
                      onPressed: host.newChat,
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const _Hairline(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: _SideRow(
              label: c.personName('maya'),
              spoken: '${w.settings}, ${c.personName('maya')}',
              lead: const _Face('maya', size: 24),
              end: Icon(
                LucideIcons.settings,
                size: 18,
                color: context.ink.textSecondary,
              ),
              selected: c.place == Place.settings,
              onPressed: () => host.go(Place.settings),
            ),
          ),
        ],
      ),
    );
  }
}

/// The middle of a page's title: its bar's row stands 32 down, as high as the
/// buttons in it.
double _titleLine(BuildContext context) {
  final t = context.frostedTheme;
  return 32 + t.controlHeights.atDensity(t.density).medium / 2;
}

class _ChatSideRow extends StatelessWidget {
  const _ChatSideRow(this.talk);
  final Talk talk;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, only = talk.only;
    final agent = only == null ? null : agentOf(only);
    return _SideRow(
      label: agent?.name ?? crew.titleOf(talk),
      lead: TalkFace(talk, size: 24),
      selected: c.place == Place.chats && c.openedChat == talk.id,
      count: talk.unread,
      counted: c.words.unreadCount(talk.unread),
      state: agent == null ? null : crew.stateOf(agent.id),
      onPressed: () => context.host.openTalk(talk.id),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow({
    required this.label,
    required this.lead,
    required this.selected,
    required this.onPressed,
    this.count = 0,
    this.counted,
    this.state,
    this.end,
    this.spoken,
  });

  final String label;
  final Widget lead;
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
    final t = context.frostedTheme;
    final ink = selected
        ? t.colorScheme.textPrimary
        : t.colorScheme.textSecondary;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: selected,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: RawButton(
          onPressed: onPressed,
          selected: selected,
          semanticSelected: selected,
          excludeSemantics: true,
          semanticLabel: [
            spoken ?? label,
            if (count > 0) ?counted,
            if (marked) context.words.agentState(state!),
          ].join(context.words.listSeparator),
          // Drawn at once, and the chosen one the same under the pointer: a
          // white face easing into a clear dark one passes through grey.
          builder: (context, states, _) => FrostedFocusRing(
            shown: states.contains(WidgetState.focused),
            radius: context.cornerOf(20),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(context.cornerOf(20)),
                color: selected
                    ? t.glass.navCurrent
                    : states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                    ? t.glass.tint
                    : null,
                border: Border.all(
                  color: selected ? t.glass.rim : const Color(0x00000000),
                ),
              ),
              child: Row(
                spacing: 10,
                children: [
                  SizedBox(
                    width: 24,
                    child: Center(
                      child: IconTheme(
                        data: IconThemeData(size: 19, color: ink),
                        child: lead,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodyMedium.copyWith(
                        color: ink,
                        fontWeight: selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (marked) FrostedWorkMark(state: state!, size: 16),
                  if (count > 0)
                    FrostedCounter.number(
                      count,
                      format: context.words.number,
                      textStyle: context.type.labelMedium.copyWith(
                        color: t.colorScheme.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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

/// The ground of the column at the side, the glass's own tint. Where a picture
/// stands behind the window it is glass and blurs it, so that the words read.
/// Over soft light a blur changes nothing one sees, so there is none.
class _SideGlass extends StatelessWidget {
  const _SideGlass({
    required this.width,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final double width;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme, behind = t.backdrop;
    final picture =
        behind.image != null ||
        switch (behind.decoration) {
          BoxDecoration(image: _?) => true,
          _ => false,
        };
    final inside = RawNavigationSafeArea(
      child: Padding(padding: padding, child: child),
    );
    return SizedBox(
      width: width + RawNavigationSafeArea.widthOf(context),
      child: picture
          ? FrostedSurface(material: FrostedMaterial.bar, child: inside)
          : ColoredBox(color: t.glass.sidebar, child: inside),
    );
  }
}
