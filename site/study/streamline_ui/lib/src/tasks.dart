part of '../stint_streamline.dart';

extension _Tasks on _WorkspaceState {
  Widget tasks() => NavigatorPopHandler<void>(
    onPopWithResult: (_) => taskNavigator.currentState?.maybePop(),
    // The routes keep nodes of their own, as the app's navigator's do. Under
    // a container that merges, a route's node comes only when a list opens
    // over it, and on the web the field's input moves into it and loses the
    // focus the tap just gave it.
    // The panes split the room clear of the floating navigation.
    child: SafeArea(
      bottom: false,
      child: Semantics(
        explicitChildNodes: true,
        child: Navigator(
          key: taskNavigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (ctx, _, _) => ListenableBuilder(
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
                    listWidth: 464.0,
                    listBuilder: (_) => notices.list(
                      sideBySide: sideBySide,
                      child: _Seam(
                        shown: sideBySide,
                        child: _Column(child: taskList()),
                      ),
                    ),
                    detailRouteBuilder: (builder) =>
                        StreamlinePageRoute<void>(builder: builder),
                    detailBuilder: (_, id) => notices.detail(
                      sideBySide: sideBySide,
                      child: _Column(
                        child: LayoutBuilder(
                          builder: (ctx, box) => box.maxWidth < 96
                              ? const SizedBox.shrink()
                              : _Editor(
                                  key: ValueKey(id),
                                  studio: this,
                                  id: id,
                                ),
                        ),
                      ),
                    ),
                    // The pane keeps its bar with no task open, so the bar runs
                    // the window's width.
                    emptyDetailBuilder: (_) => screen(
                      w.taskDetail,
                      _centred(
                        Visibility(
                          visible: c.hasRowToOpen,
                          child: StreamlineStatusView(
                            icon: const StreamlineIcon(StreamlineIcons.file),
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
    ),
  );

  void reset() {
    search.clear();
    c.filter((f) => f.reset());
  }

  Widget taskList() {
    final f = c.filters, result = c.visible;
    final noMatches = c.data.tasks.isNotEmpty && f.active;
    final barKeys = [
      glyphKey(StreamlineIcons.refresh, w.refresh, c.refresh, flat: true),
      command,
    ];
    final controls = <Widget>[
      StreamlineSearchField(
        controller: search,
        hintText: w.titleOrId,
        semanticLabel: w.search,
        onChanged: (v) => c.filter((f) => f.search = v),
      ),
      // Side by side while both keys' words fit the row on one line.
      _KeyPair(
        first: StreamlineButton(
          icon: const StreamlineIcon(StreamlineIcons.filter),
          onPressed: filterSheet,
          child: Text(
            f.count == 0 ? w.filters : '${w.filters} (${w.number(f.count)})',
          ),
        ),
        second: StreamlineButton(
          icon: StreamlineIcon(
            c.selecting ? StreamlineIcons.close : StreamlineIcons.success,
          ),
          onPressed: () => c.toggleSelection(),
          child: Text(c.selecting ? w.stopSelecting : w.select),
        ),
      ),
      if (f.count > 0)
        RawChipGroup(
          spacing: 8.0,
          runSpacing: 8.0,
          children: [
            if (f.status != TaskStatus.all)
              StreamlineChip(
                label: w.statusName(f.status),
                selected: true,
                onSelected: (_) => c.filter((f) => f.status = TaskStatus.all),
              ),
            for (final id in f.projects)
              StreamlineChip(
                label: c.projectName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.projects = {...f.projects}..remove(id)),
              ),
            for (final id in f.assignees)
              StreamlineChip(
                label: c.personName(id),
                selected: true,
                onSelected: (_) =>
                    c.filter((f) => f.assignees = {...f.assignees}..remove(id)),
              ),
          ],
        ),
      if (c.selecting)
        Wrap(
          spacing: 8.0,
          runSpacing: 6.0,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StreamlineBadge(
              label: w.selected(c.selected.length),
              tone: StreamlineTone.info,
            ),
            StreamlineToolbar(
              semanticLabel: w.actions,
              children: [
                glyphKey(
                  StreamlineIcons.list,
                  w.selectAll,
                  c.selectResults,
                  flat: true,
                ),
                for (final act in acts(c.selected))
                  glyphKey(
                    act.glyph,
                    act.label,
                    c.selected.isEmpty ? null : act.run,
                    flat: true,
                  ),
              ],
            ),
          ],
        ),
    ];
    final empty = StreamlineStatusView(
      icon: StreamlineIcon(
        noMatches ? StreamlineIcons.search : StreamlineIcons.success,
      ),
      title: Text(noMatches ? w.noMatches : w.noTasks),
      message: Text(noMatches ? w.searchHelp : w.allClear),
      actions: [
        if (noMatches) StreamlineButton(onPressed: reset, child: Text(w.reset)),
      ],
    );
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          child,
        ],
      ],
    );
    if (c.state != DataState.ready) {
      return screen(
        w.tasks,
        actions: barKeys,
        StreamlineRefreshIndicator(
          onRefresh: c.refresh,
          child: scrolled(
            (_) => column([...controls, dataBody(() => empty)]),
            measure: _reading,
          ),
        ),
      );
    }
    // The rows build as they scroll into view, each on its own plate, the
    // plates stacked a hair apart.
    return screen(
      w.tasks,
      actions: barKeys,
      StreamlineRefreshIndicator(
        onRefresh: c.refresh,
        child: LayoutBuilder(
          builder: (_, box) {
            final room = math
                .max(0.0, math.min(box.maxWidth - 2 * margin, _reading))
                .floorToDouble();
            return CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    margin,
                    phone ? 8 : margin,
                    box.maxWidth - margin - room,
                    (phone ? 16 : margin) +
                        MediaQuery.paddingOf(context).bottom,
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      SliverToBoxAdapter(
                        // An empty list stands in the same page as a full
                        // one, so the search field the reader is typing in
                        // stays put (rebuilt elsewhere, it would lose the
                        // keys on the web).
                        child: column([
                          ...controls,
                          if (result.isEmpty)
                            empty
                          else
                            _SectionHead(w.totalTasks(result.length)),
                        ]),
                      ),
                      SliverList.builder(
                        itemCount: result.length,
                        itemBuilder: (_, i) => _Band(
                          key: ValueKey('task-well-row-${result[i].id}'),
                          first: i == 0,
                          last: i == result.length - 1,
                          child: _taskRow(result[i]),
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

  Widget _taskRow(Task t) {
    final ids = {t.id};
    final selected = c.selecting
        ? c.selected.contains(t.id)
        : c.draft?.task.id == t.id;
    final person = c.personName(t.assignee);
    Widget tile = StreamlineListTile(
      leading: ExcludeSemantics(
        // One box for either mark, so the titles keep their edge.
        child: _Lead(
          size: 24,
          child: c.selecting
              ? ExcludeFocus(
                  child: IgnorePointer(
                    child: StreamlineCheckbox(
                      value: selected,
                      onChanged: (_) {},
                    ),
                  ),
                )
              : StreamlineAvatar(initials: _initials(person)),
        ),
      ),
      // Large text wraps a task's name rather than lose its end.
      title: Text(w.text(t.title), maxLines: large ? 4 : null),
      subtitle: Text(
        '${c.projectName(t.project)}${w.dot}${w.shortDate(t.due)}',
      ),
      // The row's menu stands on its plate: the open task is one card
      // pressed in, the key on it. The key keeps its own node for a screen
      // reader; the swipe's actions go to the row's.
      // In the page's own theme: the band's plate shape is not its menu's.
      trailing: c.selecting
          ? null
          : StreamlineTheme(
              data: StreamlineTheme.of(context),
              child: rowActions(t),
            ),
      selected: selected,
      onTap: () => c.selecting ? c.toggleSelection(t.id) : open(t),
    );
    if (c.selecting) {
      tile = MergeSemantics(
        child: Semantics(checked: selected, child: tile),
      );
    }
    return StreamlineSwipeActions(
      endActions: [
        StreamlineSwipeAction(
          label: t.done ? w.reopen : w.complete,
          onPressed: () => act(ids, () => c.changeTasks(ids, done: !t.done)),
        ),
        StreamlineSwipeAction(
          label: w.delete,
          isDestructiveAction: true,
          onPressed: () => remove(ids),
        ),
      ],
      child: tile,
    );
  }

  /// What can be done with the tasks [ids]: a row's menu and the toolbar over
  /// the picked rows offer the same.
  List<({StreamlineIconData glyph, String label, VoidCallback run})> acts(
    Set<String> ids,
  ) {
    final done =
        ids.isNotEmpty &&
        c.data.tasks.where((t) => ids.contains(t.id)).every((t) => t.done);
    return [
      (
        glyph: StreamlineIcons.success,
        label: done ? w.reopen : w.complete,
        run: () => act(ids, () => c.changeTasks(ids, done: !done)),
      ),
      (glyph: StreamlineIcons.folder, label: w.move, run: () => move(ids)),
      (glyph: StreamlineIcons.trash, label: w.delete, run: () => remove(ids)),
    ];
  }

  Widget rowActions(Task task) {
    final name = '${w.actions}${w.dot}${task.id}';
    return StreamlineMenu(
      semanticLabel: w.actions,
      entries: [
        for (final act in acts({task.id})) ...[
          // Delete is the loss: its row stands apart, in the danger colour.
          if (act.label == w.delete) StreamlineMenuEntry.divider(),
          StreamlineMenuEntry(
            label: act.label,
            isDestructiveAction: act.label == w.delete,
            onPressed: act.run,
          ),
        ],
      ],
      builder: (_, anchor) => StreamlineTooltip(
        message: name,
        child: StreamlineIconButton(
          icon: const StreamlineIcon(StreamlineIcons.more),
          semanticLabel: name,
          flat: true,
          onPressed: anchor.toggle,
        ),
      ),
    );
  }

  Future<void> act(Set<String> ids, VoidCallback change) async {
    if (ids.contains(c.draft?.task.id) && !await mayLeave()) return;
    if (mounted) change();
  }

  void remove(Set<String> ids) => act(ids, () {
    final removed = c.deleteTasks(ids);
    showStreamlineToast(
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
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in projects)
            StreamlineListTile(
              leading: _Lead(child: _ProjectCap(project: p.id)),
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
        builder: (ctx, change) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StintColumns(
                minWidth: 160 * em,
                spacing: streamlineFieldSpacing,
                children: [
                  StreamlineSelect<TaskStatus>(
                    label: w.status,
                    value: status,
                    items: [
                      for (final s in TaskStatus.values)
                        StreamlineSelectItem(value: s, label: w.statusName(s)),
                    ],
                    onChanged: (v) => change(() => status = v),
                  ),
                  StreamlineSelect<TaskSort>(
                    label: w.sort,
                    value: sort,
                    items: [
                      for (final s in TaskSort.values)
                        StreamlineSelectItem(value: s, label: w.sortName(s)),
                    ],
                    onChanged: (v) => change(() => sort = v),
                  ),
                ],
              ),
              const SizedBox(height: streamlineFieldSpacing),
              StintColumns(
                minWidth: 160 * em,
                spacing: streamlineFieldSpacing,
                children: [
                  StreamlineCheckboxGroup<String>(
                    legendText: w.project,
                    options: [for (final p in projects) p.id],
                    labelOf: (id) =>
                        w.text(projects.firstWhere((p) => p.id == id).name),
                    value: chosen,
                    onChanged: (v) => change(() => chosen = v),
                  ),
                  StreamlineCheckboxGroup<String>(
                    legendText: w.assignee,
                    options: [for (final p in team) p.id],
                    labelOf: (id) =>
                        w.text(team.firstWhere((p) => p.id == id).name),
                    value: people,
                    onChanged: (v) => change(() => people = v),
                  ),
                ],
              ),
            ],
          );
        },
      ),
      actions: (close) => [
        StreamlineButton.text(
          onPressed: () {
            reset();
            close();
          },
          child: Text(w.reset),
        ),
        StreamlineButton.primary(
          onPressed: () {
            c.filter((f) {
              f.status = status;
              f.sort = sort;
              f.projects = chosen;
              f.assignees = people;
            });
            close();
          },
          child: Text(w.apply),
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

/// The list pane beside its detail: a line engraved at its end.
class _Seam extends StatelessWidget {
  const _Seam({required this.shown, required this.child});
  final bool shown;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!shown) return child;
    // A line engraved in the enamel, upright: its shadow, then its light.
    final night = StreamlineTheme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: child),
        ColoredBox(
          color: night ? const Color(0x8C000000) : const Color(0x2E1C2630),
          child: const SizedBox(width: 1),
        ),
        ColoredBox(
          color: night ? const Color(0x14FFFFFF) : const Color(0xB3FFFFFF),
          child: const SizedBox(width: 1),
        ),
      ],
    );
  }
}

/// One task's plate in the list: the rows build one at a time as they
/// scroll, so each stands on a plate of its own, a hair below the last.
class _Band extends StatelessWidget {
  const _Band({
    super.key,
    required this.first,
    required this.last,
    required this.child,
  });
  final bool first, last;
  final Widget child;

  // The card's bezel: its row's plate is the card's whole face, edge to
  // edge, so a row pressed in is the card pressed in.
  static const double _bezel = 3;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final shapes = theme.shapes;
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 6),
      child: StreamlineCard(
        padding: const EdgeInsets.all(_bezel),
        child: StreamlineTheme(
          data: theme.copyWith(
            shapes: shapes.copyWith(row: shapes.card - _bezel),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// A short task sheet (Filters, Move, Add entry): on a phone Streamline's sheet
/// from the foot; from 600 px a dialog in the middle of the window, as Sign
/// out is. [actions] (the main one last, each given `close`) stand at its
/// end, where Streamline puts a sheet's footer and a dialog's actions; a dialog
/// adds Cancel before the main one.
Future<T?> _raise<T>({
  required BuildContext context,
  required String title,
  required String cancel,
  required WidgetBuilder builder,
  List<Widget> Function(void Function([T? result]) close)? actions,
}) {
  if (MediaQuery.sizeOf(context).width < 600) {
    final root = Navigator.of(context, rootNavigator: true);
    return showStreamlineBottomSheet<T>(
      context: context,
      title: Text(title),
      builder: builder,
      footer: actions?.call(([result]) => root.pop(result)) ?? const [],
    );
  }
  return showStreamlineDialog<T>(
    context: context,
    builder: (ctx) {
      final own =
          actions?.call(([result]) => Navigator.pop(ctx, result)) ??
          const <Widget>[];
      return StreamlineDialog(
        title: Text(title),
        content: builder(ctx),
        actions: [
          if (own.length > 1) ...own.take(own.length - 1),
          StreamlineButton.text(
            onPressed: () => Navigator.pop(ctx),
            child: Text(cancel),
          ),
          if (own.isNotEmpty) own.last,
        ],
      );
    },
  );
}

/// Two keys in one row while both fit it on one line, each at least its own
/// width: equal halves where each fits a half, else each its own width and
/// half the room to spare. Where they do not fit, one above the other at the
/// full width. Their words are never cut or broken to keep the row.
class _KeyPair extends MultiChildRenderObjectWidget {
  _KeyPair({required Widget first, required Widget second})
    : super(children: [first, second]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderKeyPair(Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderKeyPair pair) =>
      pair.direction = Directionality.of(context);
}

class _KeySlot extends ContainerBoxParentData<RenderBox> {}

class _RenderKeyPair extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _KeySlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _KeySlot> {
  _RenderKeyPair(this._direction);

  static const double _gap = 8, _run = 6;

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _KeySlot) child.parentData = _KeySlot();
  }

  List<RenderBox> get _keys => getChildrenAsList();

  // Each key's width in a row [width] wide, or null where they do not fit.
  List<double>? _row(double width) {
    final own = [
      for (final key in _keys) key.getMaxIntrinsicWidth(double.infinity),
    ];
    final spare = width - _gap - own[0] - own[1];
    if (spare < 0) return null;
    final half = (width - _gap) / 2;
    if (own.every((w) => w <= half)) return [half, half];
    return [for (final w in own) w + spare / 2];
  }

  Size _place(BoxConstraints constraints, {required bool dry}) {
    final keys = _keys;
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : keys.fold(
                0.0,
                (w, k) => w + k.getMaxIntrinsicWidth(double.infinity),
              ) +
              _gap;
    Size lay(RenderBox key, double w) {
      final tight = BoxConstraints.tightFor(width: w);
      if (dry) return key.getDryLayout(tight);
      key.layout(tight, parentUsesSize: true);
      return key.size;
    }

    final row = _row(width);
    if (row != null) {
      final sizes = [for (final (i, key) in keys.indexed) lay(key, row[i])];
      final height = math.max(sizes[0].height, sizes[1].height);
      if (!dry) {
        var x = 0.0;
        for (final (i, key) in keys.indexed) {
          (key.parentData! as _KeySlot).offset = Offset(
            _direction == TextDirection.rtl ? width - x - row[i] : x,
            (height - sizes[i].height) / 2,
          );
          x += row[i] + _gap;
        }
      }
      return constraints.constrain(Size(width, height));
    }
    var y = 0.0;
    for (final (i, key) in keys.indexed) {
      final size = lay(key, width);
      if (!dry) (key.parentData! as _KeySlot).offset = Offset(0, y);
      y += size.height + (i == 0 ? _run : 0);
    }
    return constraints.constrain(Size(width, y));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, dry: true);

  @override
  void performLayout() => size = _place(constraints, dry: false);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _keys.map((k) => k.getMinIntrinsicWidth(height)).reduce(math.max);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _keys.fold(0.0, (w, k) => w + k.getMaxIntrinsicWidth(height)) + _gap;

  double _height(double width, double Function(RenderBox, double) of) {
    final row = _row(width);
    final keys = _keys;
    if (row != null) {
      return math.max(of(keys[0], row[0]), of(keys[1], row[1]));
    }
    return of(keys[0], width) + _run + of(keys[1], width);
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (k, w) => k.getMinIntrinsicHeight(w));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (k, w) => k.getMaxIntrinsicHeight(w));

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
