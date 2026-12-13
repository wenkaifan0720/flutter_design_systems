part of '../stint_gloss.dart';

extension _Tasks on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    child: Semantics(
      explicitChildNodes: true,
      child: Navigator(
        key: taskNavigator,
        onGenerateRoute: (_) => _root(
          (ctx) => ListenableBuilder(
            listenable: c,
            builder: (ctx, _) => LayoutBuilder(
              builder: (_, panes) {
                // Side by side, each pane has its own toaster: a notice
                // stands in the pane it is about, never across the seam.
                final sideBySide = PaneNotices.sideBySideAt(panes.maxWidth);
                return RawListDetail<String>(
                  selectedItem: c.draft?.task.id,
                  onSelectedItemChanged: (id) {
                    if (id == null) c.openTask(null);
                  },
                  listWidth: 462,
                  listBuilder: (_) =>
                      notices.list(sideBySide: sideBySide, child: taskList()),
                  detailRouteBuilder: (builder) =>
                      GlossPageRoute<void>(builder: builder),
                  detailBuilder: (_, id) => notices.detail(
                    sideBySide: sideBySide,
                    child: LayoutBuilder(
                      builder: (ctx, box) => box.maxWidth < 96
                          ? const SizedBox.shrink()
                          : _Editor(key: ValueKey(id), studio: this, id: id),
                    ),
                  ),
                  // The pane keeps its bar with no task open, so the title strip
                  // runs the window's width.
                  emptyDetailBuilder: (_) => GlossScreen(
                    topBar: GlossTopBar(title: Text(w.taskDetail)),
                    scroll: false,
                    body: _centred(
                      Visibility(
                        visible: c.hasRowToOpen,
                        child: GlossStateView(
                          state: GlossState.empty,
                          icon: const Icon(LucideIcons.clipboardList),
                          title: Text(w.chooseTask),
                          message: Text(w.chooseTaskHelp),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );

  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  Widget taskList() {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final topBar = GlossTopBar(
      title: Text(w.tasks),
      actions: [
        GlossIconButton.plain(
          tooltip: w.refresh,
          icon: const Icon(LucideIcons.refreshCw),
          onPressed: c.refresh,
        ),
        command,
      ],
    );
    final controls = <Widget>[
      GlossSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      Builder(
        builder: (_) {
          final keys = [
            GlossButton(
              icon: const Icon(LucideIcons.listFilter, size: 16),
              onPressed: filterSheet,
              child: Text(
                f.count == 0
                    ? w.filters
                    : '${w.filters} (${w.number(f.count)})',
              ),
            ),
            GlossButton(
              child: Text(c.selecting ? w.stopSelecting : w.select),
              onPressed: () => c.toggleSelection(),
            ),
          ];
          // Side by side while each key's words fit its half on one line.
          return StintPair(first: keys.first, second: keys.last, runSpacing: 6);
        },
      ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (f.status != TaskStatus.all)
              GlossChip(
                label: Text(w.statusName(f.status)),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              GlossChip(
                label: Text(c.projectName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = f.projects.difference({id})),
              ),
            for (final id in f.assignees)
              GlossChip(
                label: Text(c.personName(id)),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = f.assignees.difference({id})),
              ),
          ],
        ),
      if (c.selecting) _selectionBar(),
    ];
    final empty = GlossStateView(
      state: GlossState.empty,
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      actions: [
        if (noMatches) GlossButton(onPressed: reset, child: Text(w.reset)),
      ],
    );
    if (c.state != DataState.ready) {
      return GlossPullToRefresh(
        onRefresh: c.refresh,
        child: GlossScreen(
          topBar: topBar,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [...controls, dataBody(() => empty)],
          ),
        ),
      );
    }
    // The rows build as they scroll into view, in the well the kit presses
    // round a group: its head, its face behind the rows, an engraved line
    // between them, its corners clipping the first and last. The page keeps
    // the screen's own measure, margins and foot.
    final media = MediaQuery.of(context);
    final margin = GlossSpacing.pageMargin(media.size.width);
    final well = GlossSurfaceDecoration.well(
      theme.colors,
      radius: GlossTheme.of(context).shapeScheme.corners.medium,
    );
    final corner = Radius.circular(
      GlossTheme.of(context).shapeScheme.corners.medium,
    );
    return GlossPullToRefresh(
      onRefresh: c.refresh,
      child: GlossScreen(
        topBar: topBar,
        scroll: false,
        fullBleed: true,
        body: LayoutBuilder(
          builder: (_, box) {
            final centred = (box.maxWidth - _pageMeasure) / 2;
            final side = centred > margin ? centred : margin;
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    side,
                    GlossSpacing.large,
                    side,
                    GlossSpacing.extraLarge +
                        RawShellInsets.of(context) +
                        media.padding.bottom,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 12,
                          children: [
                            ...controls,
                            // An empty list stands in the same page as a
                            // full one, so the search field the reader is
                            // typing in stays put (rebuilt elsewhere, it
                            // would lose the keys on the web).
                            if (result.isEmpty)
                              empty
                            else
                              GlossSectionHeader(
                                child: Text(w.totalTasks(result.length)),
                              ),
                          ],
                        ),
                      ),
                      DecoratedSliver(
                        decoration: _WellFace(
                          well,
                          highContrast:
                              MediaQuery.maybeHighContrastOf(context) ?? false,
                        ),
                        sliver: SliverList.builder(
                          itemCount: result.length,
                          itemBuilder: (_, i) => ClipRRect(
                            key: ValueKey('task-well-row-${result[i].id}'),
                            borderRadius: BorderRadius.vertical(
                              top: i == 0 ? corner : Radius.zero,
                              bottom: i == result.length - 1
                                  ? corner
                                  : Radius.zero,
                            ),
                            child: IconTheme.merge(
                              data: IconThemeData(color: well.foreground),
                              child: DefaultTextStyle.merge(
                                style: TextStyle(color: well.foreground),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // The line stops at the well's wall.
                                    if (i > 0)
                                      const GlossEngravedLine(
                                        indent: 0,
                                        endIndent: 2,
                                      ),
                                    _taskRow(result[i]),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// How many rows are picked, beside the commands on them, which are off
  /// while none is.
  Widget _selectionBar() {
    final items = _items(c.selected);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      spacing: GlossSpacing.small,
      runSpacing: GlossSpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: GlossSpacing.small,
          runSpacing: GlossSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              liveRegion: true,
              child: GlossTag(Text(w.selected(c.selected.length))),
            ),
            GlossIconButton(
              tooltip: w.selectAll,
              icon: const Icon(LucideIcons.listChecks),
              onPressed: c.selectResults,
            ),
          ],
        ),
        GlossButtonGroup(
          semanticLabel: w.actions,
          iconsOnly: true,
          items: [
            for (final item in items)
              GlossButtonGroupItem(
                icon: item.icon,
                label: item.label,
                onPressed: c.selected.isEmpty ? null : item.onPressed,
              ),
          ],
        ),
      ],
    );
  }

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final tile = GlossListTile(
      leading: c.selecting
          ? Icon(selected ? LucideIcons.squareCheck : LucideIcons.square)
          : ExcludeSemantics(
              // 32, so the initials read (at 24 they were 7 px, grey on grey).
              child: GlossAvatar(name: c.personName(t.assignee), size: 32),
            ),
      title: Text(w.text(t.title)),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      selected: selected,
      showChevron: false,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    // Swipe actions merge their child's semantics. Keep the independent
    // menu bead beside the swipe target so screen readers can open it.
    return Row(
      children: [
        Expanded(
          child: GlossSwipeRow(
            endActions: [
              GlossSwipeAction(
                label: Text(t.done ? w.reopen : w.complete),
                icon: Icon(LucideIcons.check),
                onPressed: () =>
                    act(ids, () => c.changeTasks(ids, done: !t.done)),
              ),
              GlossSwipeAction(
                label: Text(w.delete),
                icon: Icon(LucideIcons.trash2),
                isDestructiveAction: true,
                onPressed: () => remove(ids),
              ),
            ],
            child: tile,
          ),
        ),
        if (!c.selecting)
          // The bead keeps the tile's own inset from the card's edge.
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: GlossSpacing.regular,
            ),
            child: actions(ids, t.id),
          ),
      ],
    );
  }

  List<GlossMenuItem> _items(Set<String> ids) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      GlossMenuItem(
        label: Text(done ? w.reopen : w.complete),
        icon: Icon(LucideIcons.check),
        onPressed: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      GlossMenuItem(
        label: Text(w.move),
        icon: Icon(LucideIcons.folder),
        onPressed: () => move(ids),
      ),
      GlossMenuItem(
        label: Text(w.delete),
        icon: Icon(LucideIcons.trash2),
        isDestructiveAction: true,
        onPressed: () => remove(ids),
      ),
    ];
  }

  Widget actions(Set<String> ids, String label) {
    return GlossMenu(
      alignEnd: true,
      semanticLabel: w.actions,
      items: _items(ids),
      builder: (_, toggle, _) => GlossIconButton(
        tooltip: '${w.actions}${w.dot}$label',
        icon: const Icon(LucideIcons.ellipsis, size: 16),
        onPressed: toggle,
      ),
    );
  }

  Future<void> act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  void remove(Set<String> ids) => act(ids, () {
    final removed = c.deleteTasks(ids);
    showGlossToast(
      notices.forList(context),
      Text(w.deleted),
      actionLabel: Text(w.undo),
      onAction: () => c.undoDelete(removed),
    );
  });

  Future<void> move(Set<String> ids) async {
    final project = await _raise<String>(
      context: context,
      cancel: w.cancel,
      title: w.move,
      builder: (ctx) => GlossWell(
        children: [
          for (final p in projects)
            GlossListTile(
              title: Text(w.text(p.name)),
              onTap: () => Navigator.pop(ctx, p.id),
            ),
        ],
      ),
    );
    if (project != null && mounted) {
      await act(ids, () => c.changeTasks(ids, project: project));
    }
  }

  Future<void> filterSheet() async {
    final f = c.filters;
    var status = f.status, sort = f.sort;
    var chosen = f.projects, people = f.assignees;
    await _raise<void>(
      context: context,
      cancel: w.cancel,
      title: w.filters,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, change) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            LayoutBuilder(
              builder: (ctx, box) {
                final paired =
                    MediaQuery.sizeOf(ctx).width >= 600 &&
                    box.maxWidth / MediaQuery.textScalerOf(ctx).scale(1) >= 350;
                const gap = GlossSpacing.large;
                final width = paired ? (box.maxWidth - gap) / 2 : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: 16,
                  children: [
                    SizedBox(
                      width: width,
                      child: GlossSelect(
                        labelText: w.status,
                        value: status,
                        items: [
                          for (final s in TaskStatus.values)
                            GlossSelectItem(
                              value: s,
                              label: Text(w.statusName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => status = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: GlossSelect(
                        labelText: w.sort,
                        value: sort,
                        items: [
                          for (final s in TaskSort.values)
                            GlossSelectItem(
                              value: s,
                              label: Text(w.sortName(s)),
                            ),
                        ],
                        onChanged: (v) => change(() => sort = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: GlossCheckboxGroup<String>(
                        labelText: w.project,
                        options: [for (final p in projects) p.id],
                        labelOf: c.projectName,
                        value: chosen,
                        onChanged: (v) => change(() => chosen = v),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: GlossCheckboxGroup<String>(
                        labelText: w.assignee,
                        options: [for (final p in team) p.id],
                        labelOf: c.personName,
                        value: people,
                        onChanged: (v) => change(() => people = v),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      actions: (close) => [
        (
          label: w.reset,
          run: () {
            reset();
            close();
          },
        ),
        (
          label: w.apply,
          run: () {
            c.filter((f) {
              f.status = status;
              f.sort = sort;
              f.projects = chosen;
              f.assignees = people;
            });
            close();
          },
        ),
      ],
    );
  }
}

/// Stands the empty detail pane's placeholder in the middle of the pane, both
/// ways, and scrolls it when the pane is shorter than it.
Widget _centred(Widget child) => LayoutBuilder(
  builder: (_, box) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: box.maxHeight),
      child: Center(child: child),
    ),
  ),
);

/// The kit's page measure between its margins.
const double _pageMeasure = 1080;

/// A well's face painted behind a sliver: what [GlossSurface] paints round a
/// box, laid along the rows' whole extent as they scroll.
class _WellFace extends Decoration {
  const _WellFace(this.face, {required this.highContrast});

  final GlossSurfaceDecoration face;
  final bool highContrast;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _WellPainter(this);

  @override
  bool operator ==(Object other) =>
      other is _WellFace &&
      other.face == face &&
      other.highContrast == highContrast;

  @override
  int get hashCode => Object.hash(face, highContrast);
}

class _WellPainter extends BoxPainter {
  _WellPainter(this.decoration);

  final _WellFace decoration;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) =>
      paintGlossSurface(
        canvas,
        offset & configuration.size!,
        decoration.face,
        highContrast: decoration.highContrast,
      );
}

/// A short task sheet (Filters, Move, Add entry): on a phone Gloss's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Start
/// a timer and Sign out are, rather than a panel set down on its foot. [actions] (the main
/// one last, each given `close`) stand at its end; a dialog adds Cancel before
/// the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<_FormKey> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    return showGlossSheet<T>(
      context: context,
      title: Text(title),
      builder: (ctx) => SingleChildScrollView(child: builder(ctx)),
      // The keys hold the sheet's foot, in sight however far the form runs.
      footerBuilder: actions == null
          ? null
          : (ctx) {
              final own = actions(([result]) => Navigator.pop(ctx, result));
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: GlossSpacing.small,
                children: [
                  if (own.isNotEmpty)
                    GlossButton.filled(
                      onPressed: own.last.run,
                      child: Text(own.last.label),
                    ),
                  for (final key in own.reversed.skip(1))
                    GlossButton.text(
                      onPressed: key.run,
                      child: Text(key.label),
                    ),
                ],
              );
            },
    );
  }
  return showGlossDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <_FormKey>[];
      return GlossDialog(
        title: Text(title),
        content: SingleChildScrollView(child: builder(ctx)),
        actions: [
          for (final key in own.reversed.skip(1))
            GlossDialogAction(label: Text(key.label), onPressed: key.run),
          GlossDialogAction(
            label: Text(cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          if (own.isNotEmpty)
            GlossDialogAction(
              label: Text(own.last.label),
              isDefaultAction: true,
              onPressed: own.last.run,
            ),
        ],
      );
    },
  );
}

/// A button of a short form: its label and what it does.
typedef _FormKey = ({String label, VoidCallback run});
