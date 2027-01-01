import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// The key that opens the filters: a panel under it on a [wide] window, and where
/// the look has one for a key that is a sign ([StudioKit.signPanel]), changing the
/// tasks as it goes; elsewhere a sheet, changed on Apply.
class FiltersKey extends StatelessWidget {
  const FiltersKey(
    this.host, {
    super.key,
    required this.wide,
    required this.board,
  });

  final StudioHost host;
  final bool wide, board;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = host.c, w = host.w, set = c.filters.chosen;
    if (wide) {
      return kit.panel(
        context,
        label: w.filters,
        button: set == 0 ? w.filters : w.filtersKey(set),
        sign: StudioSign.filters,
        builder: _panel,
      );
    }
    final badge = (set, w.filtersKey(set));
    return kit.signPanel(
          context,
          StudioSign.filters,
          w.filters,
          badge: badge,
          builder: _panel,
        ) ??
        kit.signButton(
          context,
          StudioSign.filters,
          w.filters,
          _openSheet,
          badge: badge,
        );
  }

  Widget _panel(BuildContext context) {
    final kit = host.kit, c = host.c, w = host.w;
    return ConstrainedBox(
      constraints: BoxConstraints(
        // The panel opens under a key near the top of the window: it may take
        // all but the head and a margin before it scrolls.
        maxHeight: (MediaQuery.sizeOf(context).height - 240).clamp(
          240.0,
          double.infinity,
        ),
      ),
      child: ListenableBuilder(
        listenable: c,
        builder: (context, _) => SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: kit.between(14),
            children: [
              FilterFields(host, c.filters, c.filter, live: true, board: board),
              if (c.filters.chosen > 0)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: kit.button(context, w.reset, host.resetFilters),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openSheet() async {
    final kit = host.kit, c = host.c, w = host.w, draft = c.filters.copy();
    await kit.sheet<void>(
      host.context,
      title: w.filters,
      builder: (sheet) => [
        StatefulBuilder(
          builder: (context, set) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: kit.between(14),
            children: [
              FilterFields(
                host,
                draft,
                (edit) => set(() => edit(draft)),
                board: board,
              ),
              kit.ways(
                context,
                other: (
                  w.reset,
                  () {
                    host.resetFilters();
                    Navigator.pop(sheet);
                  },
                ),
                main: (
                  w.apply,
                  () {
                    c.filter((f) => f.take(draft));
                    Navigator.pop(sheet);
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The fields of the filters [f], in two columns where they fit and both are
/// about as high; [change] edits them, a sheet's copy or the list's own ([live]).
/// People and labels each take several at once.
class FilterFields extends StatelessWidget {
  const FilterFields(
    this.host,
    this.f,
    this.change, {
    super.key,
    this.live = false,
    required this.board,
  });

  /// The key of the row of its two columns.
  static const columns = ValueKey('filter columns');

  final StudioHost host;
  final TaskFilters f;
  final void Function(void Function(TaskFilters) edit) change;
  final bool live, board;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final kit = context.kit, c = host.c, w = host.w;
      // Whether people and labels have all their choices in sight.
      final open = live || kit.several == StudioSeveral.chips;
      final paired =
          (open || kit.several != StudioSeveral.row) &&
          MediaQuery.sizeOf(context).width >= 600 &&
          box.maxWidth / StintTextSize.of(context) >= 350;
      // A menu would close the panel round it, so a panel has every choice in
      // sight.
      final status = kit.choose<TaskStatus>(
        context,
        label: w.status,
        value: f.status,
        options: [for (final s in TaskStatus.values) (s, w.statusName(s))],
        open: live,
        onChanged: (v) => change((f) => f.status = v),
      );
      final sort = kit.choose<TaskSort>(
        context,
        label: w.sort,
        value: f.sort,
        options: [for (final s in TaskSort.values) (s, w.sortName(s))],
        open: live,
        onChanged: (v) => change((f) => f.sort = v),
      );
      final project = kit.chooseSeveral<String>(
        context,
        label: w.project,
        values: [...f.projects],
        options: [for (final p in c.projects) (p.id, c.projectName(p.id))],
        open: true,
        onChanged: (v) => change((f) => f.projects = v.toSet()),
      );
      final assignee = kit.chooseSeveral<String>(
        context,
        label: w.assignee,
        hint: w.anyone,
        values: [
          for (final id in everybody)
            if (f.assignees.contains(id)) id,
        ],
        options: [for (final id in everybody) (id, c.personName(id))],
        open: live,
        onChanged: (v) => change((f) => f.assignees = v.toSet()),
      );
      final labels = kit.chooseSeveral<Label>(
        context,
        label: w.labels,
        hint: w.anyLabel,
        values: [
          for (final l in Label.values)
            if (f.labels.contains(l)) l,
        ],
        options: [for (final l in Label.values) (l, w.labelName(l))],
        open: live,
        onChanged: (v) => change((f) => f.labels = v.toSet()),
      );
      // A group's name belongs to what is under it, so it stands further from the
      // choices over it.
      Widget column(List<Widget> fields) =>
          kit.form(context, fields, gap: live ? 24 : 16);
      // The board has a column for each stage, in an order of its own.
      if (!paired) {
        return column([
          if (!board) ...[status, sort],
          project,
          assignee,
          labels,
        ]);
      }
      if (live) {
        final own = kit.filterGroups(
          context,
          status: board ? null : status,
          sort: board ? null : sort,
          project: project,
          assignee: assignee,
          labels: labels,
        );
        if (own != null) return own;
      }
      return Row(
        key: columns,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: kit.along(16),
        children: [
          Expanded(
            child: column([if (!board) status, project, if (open) labels]),
          ),
          Expanded(
            child: column([if (!board) sort, assignee, if (!open) labels]),
          ),
        ],
      );
    },
  );
}
