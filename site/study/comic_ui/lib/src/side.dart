part of '../stint_comic.dart';

/// The list beside every page of a wide window: the issue's title, what is in
/// it, and its cast.
class _SideList extends StatelessWidget {
  const _SideList();

  /// As wide as its longest name needs beside a count, within reason: a page
  /// takes what a window leaves it.
  static double widthOf(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final style = context.comicTheme.type.title.copyWith(
      fontWeight: FontWeight.w800,
    );
    final longest = [
      for (final name in [
        for (final project in c.projects) c.projectName(project.id),
        for (final talk in crew.chats) crew.titleOf(talk),
        w.allProjects,
      ])
        widthOfAll(context, [TextSpan(text: name)], style),
    ].reduce(math.max);
    final large = MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4);
    // The margins of the list and of a row, the mark, the gaps and a count.
    return (longest + 16 + 2 * _SideRow.inset + 26 + 10 + 10 + 26 + 4)
        .clamp(236.0 * large, 300.0 * large)
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final t = context.comicTheme, needs = crew.needs.length;
    Widget heading(String text, String add, VoidCallback act) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(_SideRow.inset, 18, 0, 2),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: _lettered(context, text, 20)),
            ),
          ),
          _IconAct(icon: LucideIcons.plus, label: add, act: act, bare: true),
        ],
      ),
    );
    return Container(
      width: widthOf(context),
      decoration: BoxDecoration(
        color: t.colors.card,
        border: BorderDirectional(end: _ink(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 14, 14),
            // On the page title's line, the middle of its bar.
            child: StintSideName(
              middle: _barMiddle + 6,
              child: Row(
                children: [
                  const Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: ComicLogo('Stint'),
                    ),
                  ),
                  Builder(
                    builder: (anchor) => _IconAct(
                      icon: LucideIcons.plus,
                      label: w.startNew,
                      act: () => host.startNew(anchor),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 14, 0),
            child: _SearchLine(key: context.comic.commandSpot),
          ),
          Expanded(
            // Tab walks what scrolls by itself, however far it has scrolled.
            child: FocusTraversalGroup(
              policy: StintPaneTraversalPolicy(
                requestFocusCallback: FocusTraversalGroup.maybeOf(context)
                    ?.requestFocusCallback,
              ),
              child: SingleChildScrollView(
                primary: false,
                padding: const EdgeInsets.fromLTRB(8, 12, 8, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final place in const [
                      Place.today,
                      Place.tasks,
                      Place.time,
                    ])
                      _SideRow(
                        w.nameOf(place),
                        lead: host.kit.sign(signOfPlace(place), size: 20),
                        selected: c.place == place,
                        count: place == Place.today ? needs : 0,
                        counted: w.questionCount(needs),
                        onPressed: () => host.go(place),
                      ),
                    heading(w.projects, w.newProject, host.newProject),
                    for (final project in c.projects)
                      _SideRow(
                        c.projectName(project.id),
                        lead: _ProjectMark(project.id, small: true),
                        selected:
                            c.place == Place.projects &&
                            c.openedProject == project.id,
                        count: crew.roomOf(project.id).unread,
                        counted: w.unreadCount(crew.roomOf(project.id).unread),
                        onPressed: () => host.openRoom(project.id),
                      ),
                    _SideRow(
                      w.allProjects,
                      lead: host.kit.sign(StudioSign.projects, size: 20),
                      selected:
                          c.place == Place.projects && c.openedProject == null,
                      onPressed: () => host.go(Place.projects),
                    ),
                    heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                    ComicAnimatedRows<Talk>(
                      items: crew.chats,
                      keyOf: (talk) => talk.id,
                      itemBuilder: (context, talk) {
                        final agent = switch (talk.only) {
                          final who? => agentOf(who),
                          null => null,
                        };
                        return _SideRow(
                          agent?.name ?? crew.titleOf(talk),
                          lead: TalkFace(talk, size: 26),
                          selected:
                              c.place == Place.chats && c.openedChat == talk.id,
                          count: talk.unread,
                          counted: w.unreadCount(talk.unread),
                          state: agent == null ? null : crew.stateOf(agent.id),
                          onPressed: () => host.openTalk(talk.id),
                        );
                      },
                    ),
                    if (c.place == Place.chats &&
                        (c.openedChat == null || c.openedChat == 'new'))
                      _SideRow(
                        w.newChat,
                        lead: host.kit.sign(StudioSign.write, size: 20),
                        selected: true,
                        onPressed: host.newChat,
                      ),
                  ],
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(border: Border(top: _ink(context))),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 11, 8, 8),
              child: _SideRow(
                c.personName('maya'),
                spoken: '${w.settings}, ${c.personName('maya')}',
                lead: const _Face('maya', size: 26),
                end: Icon(
                  LucideIcons.settings2,
                  size: 18,
                  color: c.place == Place.settings
                      ? t.colors.onCaption
                      : t.colors.textSecondary,
                ),
                selected: c.place == Place.settings,
                onPressed: () => host.go(Place.settings),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way to Search: what it does, and the keys that open it.
class _SearchLine extends StatelessWidget {
  const _SearchLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme, w = context.words;
    return ComicPressable(
      onPressed: context.comic.openSearch,
      semanticLabel: w.searchOrAsk,
      child: ExcludeSemantics(
        child: Container(
          constraints: BoxConstraints(
            minHeight: t.density.height(ComicChromeMetrics.field),
          ),
          padding: const EdgeInsets.symmetric(horizontal: ComicSpace.near),
          decoration: BoxDecoration(
            color: _fieldFill(context),
            border: Border.fromBorderSide(_ink(context, 2)),
            borderRadius: _cornersOf(context),
          ),
          child: Row(
            spacing: ComicSpace.close,
            children: [
              Expanded(
                child: Text(
                  w.searchOrAsk,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.type.meta,
                ),
              ),
              Text(
                stintShortcut(context, LogicalKeyboardKey.keyK),
                textDirection: TextDirection.ltr,
                style: t.type.small,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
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

  static const inset = 10.0;

  @override
  Widget build(BuildContext context) {
    final t = context.comicTheme;
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    final ink = selected ? t.colors.onCaption : t.colors.text;
    return StintOpenRow(
      open: selected,
      child: ComicPressable(
        onPressed: onPressed,
        selected: selected,
        semanticLabel: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        child: ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 38),
            // Its line takes no room: the names begin on one line.
            child: DecoratedBox(
              decoration: selected ? _openFace(context) : const BoxDecoration(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: inset,
                  vertical: ComicSpace.tight,
                ),
                child: Row(
                  spacing: 10,
                  children: [
                    SizedBox(
                      width: 26,
                      child: Center(
                        child: IconTheme.merge(
                          data: IconThemeData(color: ink),
                          child: lead,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.type.title.copyWith(
                          color: ink,
                          fontWeight: selected
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (marked) ComicWorkMark(state: state!, size: 18),
                    if (count > 0) _Count(count),
                    ?end,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
