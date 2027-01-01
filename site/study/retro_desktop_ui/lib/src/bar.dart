part of '../stint_retro_desktop.dart';

/// The bar along the top of the screen: the app's menus at its start; at its end
/// the agents and Search.
class _MenuBar extends StatelessWidget {
  const _MenuBar();

  @override
  Widget build(BuildContext context) {
    final host = context.host, w = context.words, t = context.desk;
    // Its ends keep clear of the notch of a phone held sideways.
    final notch = MediaQuery.paddingOf(context).left;
    return RetroDesktopMenuBar(
      semanticLabel: 'Stint',
      leading: Padding(
        padding: EdgeInsetsDirectional.only(start: 8 + notch),
        child: const ExcludeSemantics(child: RetroDesktopSystemMark(size: 18)),
      ),
      menus: [
        RawMenuEntry(
          label: 'Stint',
          children: [
            RawMenuEntry(
              label: w.settings,
              onPressed: () => host.go(Place.settings),
            ),
            RawMenuEntry(label: w.takeTour, onPressed: host.takeTour),
            const RawMenuEntry.divider(),
            RawMenuEntry(label: w.signOut, onPressed: host.signOut),
          ],
        ),
        RawMenuEntry(
          label: w.startNew,
          children: [
            for (final one in host.beginnings)
              RawMenuEntry(
                label: one.short,
                leading: host.kit.sign(one.sign),
                onPressed: one.act,
              ),
          ],
        ),
      ],
      trailing: DefaultTextStyle.merge(
        style: t.textTheme.chrome,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const _Tray(),
            const SizedBox(width: 4),
            KeyedSubtree(
              key: context.retro.commandSpot,
              child: const _SearchKey(),
            ),
            SizedBox(width: 4 + notch),
          ],
        ),
      ),
    );
  }
}

/// A key of the menu bar: flat, and lit while it is pressed.
class _BarKey extends StatelessWidget {
  const _BarKey({
    required this.label,
    required this.onPressed,
    required this.child,
    this.lit = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool lit;
  final Widget child;

  @override
  Widget build(BuildContext context) => RetroDesktopPressable(
    label: label,
    selected: lit ? true : null,
    onPressed: onPressed,
    builder: (context, states) {
      final on = lit || states.contains(WidgetState.pressed);
      final line = ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 30),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          color: on ? context.desk.colors.highlight : null,
          alignment: Alignment.center,
          child: child,
        ),
      );
      return on ? RetroDesktopOnHighlight(child: line) : line;
    },
  );
}

/// The agents, which run in the bar as a system's own services do: each with
/// what it is at, and what it said since.
class _Tray extends StatelessWidget {
  const _Tray();

  @override
  Widget build(BuildContext context) {
    final host = context.host, crew = context.crew, c = crew.c, w = c.words;
    final named =
        MediaQuery.sizeOf(context).width >= 1240 && !largeText(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final agent in agents)
          () {
            final talk = crew.chats
                .where((talk) => talk.only == agent.id)
                .firstOrNull;
            final state = crew.stateOf(agent.id), unread = talk?.unread ?? 0;
            return _BarKey(
              label: [
                agent.name,
                if (unread > 0) w.unreadCount(unread),
                w.agentState(state),
              ].join(w.listSeparator),
              lit:
                  c.place == Place.chats &&
                  c.openedChat == talk?.id &&
                  talk != null,
              onPressed: () => host.message(agent.id),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  _Face(agent.id, size: 22),
                  if (named) Text(agent.name),
                  if (state != RawWorkState.waiting &&
                      state != RawWorkState.done)
                    host.kit.state(state, size: 16),
                  if (unread > 0) _Count(unread),
                ],
              ),
            );
          }(),
      ],
    );
  }
}

/// Search, at the bar's end.
class _SearchKey extends StatelessWidget {
  const _SearchKey();

  @override
  Widget build(BuildContext context) {
    final w = context.words,
        keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final wide =
        MediaQuery.sizeOf(context).width >= 1240 && !largeText(context);
    final key = _BarKey(
      label: w.searchOrAsk,
      onPressed: context.retro.openSearch,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          Icon(LucideIcons.search, size: 16, color: context.desk.colors.text),
          if (wide) ...[
            Text(w.searchOrAsk),
            Text(
              keys,
              textDirection: TextDirection.ltr,
              style: TextStyle(color: context.desk.colors.textSecondary),
            ),
          ],
        ],
      ),
    );
    return wide
        ? key
        : RetroDesktopTooltip(
            message: stintSearchTip(context, w, keys: keys),
            child: key,
          );
  }
}

/// Finds one of [commands] by its name, over any page.
Future<void> _find(
  BuildContext context, {
  required String label,
  required List<RawCommand> commands,
}) async {
  final w = context.host.w;
  final chosen = await showRetroDesktopDialog<RawCommand>(
    context,
    builder: (dialog) => RetroDesktopDialog(
      title: Text(label),
      constraints: const BoxConstraints(maxWidth: 560),
      content: [
        RawCommandPalette(
          semanticLabel: label,
          commands: commands,
          onSelected: (command) => Navigator.pop(dialog, command),
          fieldBuilder: (_, field) => RetroDesktopSearchField(
            controller: field.controller,
            focusNode: field.focusNode,
            onEditingComplete: field.submit,
            name: label,
            hintText: label,
            clearLabel: w.clear,
          ),
          groupBuilder: (context, group) => Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 10, 10, 4),
            child: Text(group, style: context.desk.textTheme.caption),
          ),
          itemBuilder: (context, command, states) => _Line(
            lit: states.contains(WidgetState.focused),
            leading: switch (command.data) {
              final Widget leading => ExcludeSemantics(child: leading),
              _ => null,
            },
            child: Builder(
              builder: (context) => Text(
                command.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.desk.textTheme.row,
              ),
            ),
          ),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(w.nothingHere),
          ),
          layoutBuilder: (context, field, results) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              field,
              SizedBox(
                height: math.min(380, MediaQuery.sizeOf(context).height * .5),
                child: RetroDesktopWell(
                  padding: EdgeInsets.zero,
                  child: results,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
  chosen?.onPressed?.call();
}
