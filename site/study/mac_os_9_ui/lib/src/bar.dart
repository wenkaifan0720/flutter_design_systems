part of '../stint_mac_os_9.dart';

/// The bar along the top of the screen: the menus of the app, and at its end the
/// time and the way to Search.
class _MenuBar extends StatelessWidget {
  const _MenuBar();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final wide =
        MediaQuery.sizeOf(context).width >= 1240 && !largeText(context);
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final (:task, :choices, :next) = host.timer;
    final runs = c.data.timer != null && task != null;
    return MacOs9MenuBar(
      semanticLabel: 'Stint',
      menus: [
        MacOs9MenuEntry(
          label: 'Stint',
          icon: const _Picture(_clock),
          children: [
            MacOs9MenuEntry(
              label: w.settings,
              onPressed: () => host.go(Place.settings),
            ),
            MacOs9MenuEntry(label: w.takeTour, onPressed: host.takeTour),
            const MacOs9MenuEntry.divider(),
            MacOs9MenuEntry(label: w.signOut, onPressed: host.signOut),
          ],
        ),
        MacOs9MenuEntry(
          label: w.startNew,
          children: [
            for (final one in host.beginnings)
              MacOs9MenuEntry(
                label: one.short,
                icon: host.kit.sign(one.sign),
                onPressed: one.act,
              ),
          ],
        ),
        MacOs9MenuEntry(
          label: w.go,
          children: [
            for (final place in Place.tabs)
              MacOs9MenuEntry(
                label: w.nameOf(place),
                checked: c.place == place,
                onPressed: () => host.go(place),
              ),
            const MacOs9MenuEntry.divider(),
            for (final project in c.projects)
              MacOs9MenuEntry(
                label: c.projectName(project.id),
                checked:
                    c.place == Place.projects && c.openedProject == project.id,
                onPressed: () => host.openRoom(project.id),
              ),
          ],
        ),
        MacOs9MenuEntry(
          label: w.timerMenu,
          children: [
            MacOs9MenuEntry(
              label: runs ? w.stopTimer : w.startTimer,
              onPressed: runs
                  ? c.stopTimer
                  : next == null
                  ? null
                  : () => c.track(next.id),
            ),
            MacOs9MenuEntry(
              label: w.switchTask,
              onPressed: choices.isEmpty ? null : () => _switchTask(context),
            ),
          ],
        ),
      ],
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: context.px(12),
        children: [
          KeyedSubtree(
            key: context.macOs9.commandSpot,
            child: MacOs9Tooltip(
              message: stintSearchTip(context, w, keys: keys),
              child: _Press(
                label: w.searchOrAsk,
                onPressed: context.macOs9.openSearch,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: context.px(4)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: context.px(5),
                    children: [
                      const MacOs9Icon(MacOs9Icons.search),
                      if (wide)
                        KitText(
                          w.searchOrAsk,
                          style: context.look.textTheme.body.copyWith(
                            color: context.look.colors.text,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) =>
                Text(context.crew.stamp(now.data ?? c.repository.now())),
          ),
        ],
      ),
    );
  }
}

/// Finds the task that the timer turns to.
Future<void> _switchTask(BuildContext context) {
  final host = context.host, c = context.crew.c, w = c.words;
  final runs = c.data.timer != null && host.timer.task != null;
  return showMacOs9CommandPalette(
    context,
    hintText: w.switchTask,
    commands: [
      for (final task in host.timer.choices)
        MacOs9Command(
          label: w.text(task.title),
          group: c.projectName(task.project),
          onPressed: () => runs ? c.track(task.id) : host.queue(task.id),
        ),
    ],
  );
}
