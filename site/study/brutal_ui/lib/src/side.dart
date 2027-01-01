part of '../stint_brutal.dart';

/// Everything there is to open, in a column of its own: the places, the
/// projects and the chats, each with what is new in it. What is open is printed
/// in ink.
class _SideList extends StatelessWidget {
  const _SideList();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, host = context.host;
    final kit = context.kit, needs = crew.needs.length;
    final theme = context.brutalTheme;
    Widget heading(String title, String add, VoidCallback act) => Column(
      children: [
        const SizedBox(height: BrutalSpacing.small),
        const BrutalRule(),
        SizedBox(
          height: 44,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(width: BrutalSpacing.regular),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: BrutalSectionHeader(
                    Text(title),
                    style: const BrutalStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                  ),
                ),
              ),
              _BarCell(
                label: add,
                onPressed: act,
                width: 44,
                child: const Icon(LucideIcons.plus, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          width: 264 * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // On the page title's line, as high as its bar.
              SizedBox(
                height: _barHeight(context),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(width: BrutalSpacing.regular),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          'Stint',
                          maxLines: 1,
                          style: theme.textTheme.headline,
                        ),
                      ),
                    ),
                    const BrutalRule(vertical: true),
                    _InBar(child: context.desk._startNew),
                  ],
                ),
              ),
              const BrutalRule(),
              _SearchCell(key: context.desk.commandSpot),
              const BrutalRule(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: BrutalSpacing.regular),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: BrutalSpacing.small),
                      for (final place in const [
                        Place.today,
                        Place.tasks,
                        Place.time,
                      ])
                        _SideRow(
                          w.nameOf(place),
                          mark: kit.sign(signOfPlace(place), size: 20),
                          open: c.place == place,
                          count: place == Place.today ? needs : 0,
                          waits: true,
                          counted: w.questionCount(needs),
                          onPressed: () => host.go(place),
                        ),
                      heading(w.projects, w.newProject, host.newProject),
                      for (final project in c.projects)
                        _SideRow(
                          c.projectName(project.id),
                          mark: Icon(_signOf(context, project.id), size: 20),
                          open:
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
                        mark: kit.sign(StudioSign.projects, size: 20),
                        open:
                            c.place == Place.projects &&
                            c.openedProject == null,
                        onPressed: () => host.go(Place.projects),
                      ),
                      heading(w.nameOf(Place.chats), w.newChat, host.newChat),
                      BrutalAnimatedRows<Talk>(
                        items: crew.chats,
                        keyOf: (talk) => talk.id,
                        itemBuilder: (context, talk) {
                          final agent = switch (talk.only) {
                            final who? => agentOf(who),
                            null => null,
                          };
                          return _SideRow(
                            agent?.name ?? crew.titleOf(talk),
                            mark: TalkFace(talk, size: 24),
                            open:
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
                          mark: kit.sign(StudioSign.write, size: 20),
                          open: true,
                          onPressed: host.newChat,
                        ),
                    ],
                  ),
                ),
              ),
              const BrutalRule(),
              _SideRow(
                c.personName('maya'),
                spoken: '${w.settings}, ${c.personName('maya')}',
                mark: const _Face('maya', size: 24),
                open: c.place == Place.settings,
                high: 56,
                end: kit.sign(StudioSign.settings, size: 20),
                onPressed: () => host.go(Place.settings),
              ),
            ],
          ),
        ),
        const BrutalRule(vertical: true),
      ],
    );
  }
}

/// The way to Search, with the keys that open it.
class _SearchCell extends StatelessWidget {
  const _SearchCell({super.key});

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return _PressCell(
      label: w.searchOrAsk,
      onPressed: context.desk.openSearch,
      child: Builder(
        builder: (context) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BrutalSpacing.regular,
            ),
            child: Row(
              spacing: BrutalSpacing.medium,
              children: [
                const SizedBox(
                  width: 24,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Icon(LucideIcons.search, size: 20),
                  ),
                ),
                Expanded(
                  child: Text(
                    w.searchOrAsk,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.kit.text(context).row,
                  ),
                ),
                Text(
                  stintShortcut(context, LogicalKeyboardKey.keyK),
                  textDirection: TextDirection.ltr,
                  style: context.kit.text(context).small,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One of them: its mark, its name, and at the end what an agent is at and how
/// much is new.
class _SideRow extends StatelessWidget {
  const _SideRow(
    this.label, {
    required this.mark,
    required this.open,
    required this.onPressed,
    this.count = 0,
    this.waits = false,
    this.counted,
    this.state,
    this.end,
    this.spoken,
    this.high = 42,
  });

  final String label;
  final Widget mark;
  final bool open;
  final VoidCallback onPressed;

  /// How much is new there, and the same in words.
  final int count;
  final String? counted;

  /// Whether that waits for Maya.
  final bool waits;

  /// What an agent is at.
  final RawWorkState? state;
  final Widget? end;
  final String? spoken;
  final double high;

  @override
  Widget build(BuildContext context) {
    final marked = switch (state) {
      RawWorkState.working ||
      RawWorkState.needsYou ||
      RawWorkState.paused => true,
      _ => false,
    };
    return StintOpenRow(
      open: open,
      child: _PressCell(
        selected: open,
        marked: open,
        label: [
          spoken ?? label,
          if (count > 0) ?counted,
          if (marked) context.words.agentState(state!),
        ].join(context.words.listSeparator),
        onPressed: onPressed,
        child: Builder(
          builder: (context) {
            final text = context.kit.text(context);
            return ConstrainedBox(
              constraints: BoxConstraints(minHeight: high),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BrutalSpacing.regular,
                  vertical: BrutalSpacing.tight,
                ),
                child: Row(
                  spacing: BrutalSpacing.medium,
                  children: [
                    // It begins where the names over it do.
                    SizedBox(
                      width: 24,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        // A face is a mark, too: in large text it stays as
                        // large as the others.
                        child: MediaQuery.withNoTextScaling(child: mark),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: open ? text.name : text.row,
                      ),
                    ),
                    if (marked) _Mark(state!, size: 22),
                    if (count > 0) _Count(count, waits: waits, label: ''),
                    ?end,
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
