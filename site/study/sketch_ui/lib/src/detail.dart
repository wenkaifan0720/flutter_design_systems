part of '../stint_sketch.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.studio.c;
  StintWords get w => c.words;
  late final title = TextEditingController(text: w.text(c.draft!.task.title));
  late final notes = TextEditingController(text: w.text(c.draft!.task.notes));

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return SketchStatusView(
        status: SketchStatus.empty,
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = SketchTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall.copyWith(
          color: theme.colors.textMuted,
        ),
      ),
      bubble: (_, item) => SketchMessageBubble(
        text: w.text(item.comment.text),
        outgoing: item.comment.person == 'maya',
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
        alwaysUse24HourFormat: true,
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: SketchSpacing.small,
      children: [
        Expanded(
          child: SketchTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        SketchIconButton(
          icon: const Icon(LucideIcons.arrowUp),
          semanticLabel: w.send,
          onPressed: send,
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await widget.studio.mayLeave() && mounted) c.openTask(null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final d = c.draft;
      if (d == null || d.task.id != widget.id) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: d,
        builder: (ctx, _) {
          final thread = c.thread(d.task.id);
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          // A control under its handwritten label, its error under it.
          Widget labelled(String label, Widget control, {String? error}) =>
              SketchField(labelText: label, errorText: error, child: control);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: SketchScreen(
              topBar: SketchAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              maxWidth: _readingWidth,
              // Save is the page's primary key, at its foot.
              footer: commenting
                  ? _writeComment()
                  : SketchTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: SketchButton.primary(
                        icon: const Icon(LucideIcons.check),
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: SketchSpacing.large,
                children: [
                  if (!d.isNew)
                    SketchTabBar<TaskView>(
                      semanticLabel: w.taskDetail,
                      value: c.taskView,
                      onChanged: c.showTask,
                      tabs: [
                        SketchSegment(
                          value: TaskView.details,
                          label: w.details,
                        ),
                        SketchSegment(
                          value: TaskView.comments,
                          label: w.commentsTab(thread.length),
                        ),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SketchTag(label: Text(t.id)),
                    ),
                    SketchTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    SketchTextField(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 7,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    LayoutBuilder(
                      builder: (ctx, box) {
                        final columns =
                            box.maxWidth >= 560 &&
                            MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                        // Side by side the pair fills the row, its outer edges
                        // on the Title's; stacked, each takes the row.
                        final width = columns
                            ? (box.maxWidth - SketchSpacing.regular) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: SketchSpacing.regular,
                          runSpacing: SketchSpacing.large,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: SketchCombobox<String>(
                                labelText: w.project,
                                errorText: errors['project'],
                                value: t.project,
                                options: [for (final p in projects) p.id],
                                displayStringForOption: c.projectName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: SketchCombobox<String>(
                                labelText: w.assignee,
                                errorText: errors['assignee'],
                                hintText: w.selectPerson,
                                value: t.assignee,
                                options: [for (final p in team) p.id],
                                displayStringForOption: c.personName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SketchDatePicker(
                      currentDate: studyToday,
                      labelText: w.due,
                      value: t.due,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040, 12, 31),
                      errorText: errors['due'],
                      onChanged: d.setDue,
                    ),
                    labelled(
                      w.estimate,
                      error: errors['estimate'],
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: SizedBox(
                          width: 220,
                          child: SketchNumberField(
                            value: t.estimate.clamp(5, 480).toDouble(),
                            min: 5,
                            max: 480,
                            step: 5,
                            semanticLabel: w.estimate,
                            onChanged: (n) {
                              if (n != null) {
                                d.edit(t.copyWith(estimate: n.round()));
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    labelled(
                      w.priority,
                      SketchSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        selected: {t.priority},
                        segments: [
                          for (final p in Priority.values)
                            SketchSegment(value: p, label: w.priorityName(p)),
                        ],
                        onSelectionChanged: (p) =>
                            d.edit(t.copyWith(priority: p.single)),
                      ),
                    ),
                    labelled(
                      w.labels,
                      // Sketch's chip keeps its words on one line, so a label
                      // wider than the page (Arabic under large text) would run
                      // past it: when the widest chip can't stand in the line,
                      // the labels stand as ticked rows, each row the target.
                      LayoutBuilder(
                        builder: (context, box) {
                          final widest = Label.values
                              .map(
                                (l) => textWidth(
                                  context,
                                  w.labelName(l),
                                  SketchTheme.of(context).textTheme.label,
                                ),
                              )
                              .fold(0.0, (a, b) => a > b ? a : b);
                          // The tick, its gap, the sides and the pencil's slack.
                          final fits =
                              widest + 16 + 6 + 2 * SketchSpacing.medium + 8 <=
                              box.maxWidth;
                          return fits
                              ? Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: RawChipGroup(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final l in Label.values)
                                        SketchChip(
                                          label: Text(w.labelName(l)),
                                          selected: t.labels.contains(l),
                                          onSelected: (_) => d.toggle(l),
                                        ),
                                    ],
                                  ),
                                )
                              : SketchListGroup(
                                  children: [
                                    for (final l in Label.values)
                                      _CheckRow(
                                        title: w.labelName(l),
                                        value: t.labels.contains(l),
                                        onChanged: (_) => d.toggle(l),
                                      ),
                                  ],
                                );
                        },
                      ),
                    ),
                    SketchListGroup(
                      children: [
                        _CheckRow(
                          title: w.done,
                          value: t.done,
                          onChanged: (v) => d.edit(t.copyWith(done: v)),
                        ),
                        SketchSwitchListTile(
                          title: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          _ClockRow(
                            words: w,
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            rule: false,
                            onChanged: (v) =>
                                d.edit(d.task.copyWith(reminderMinute: v)),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

/// A row that holds a time in figures at its end and, pressed, opens
/// Sketch's time field to change it: on a phone in a sheet from the foot,
/// from 600 px in a dialog.
class _ClockRow extends StatelessWidget {
  const _ClockRow({
    required this.words,
    required this.label,
    required this.minute,
    required this.onChanged,
    this.rule = true,
  });
  final StintWords words;
  final String label;
  final int minute;
  final bool rule;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = words.clock(minute);
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: SketchListTile(
        title: Text(label),
        value: value,
        onTap: () async {
          var chosen = RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60);
          Widget picker(BuildContext ctx) => StatefulBuilder(
            builder: (ctx, change) => SketchTimeField(
              labelText: label,
              value: chosen,
              onChanged: (v) {
                if (v != null) change(() => chosen = v);
              },
            ),
          );
          final RawTimeOfDay? result;
          if (MediaQuery.sizeOf(context).width < _tabletWidth) {
            result = await showSketchBottomSheet<RawTimeOfDay>(
              context: context,
              title: Text(label),
              builder: picker,
              footer: [
                Builder(
                  builder: (ctx) => SketchButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ),
              ],
            );
          } else {
            result = await showSketchDialog<RawTimeOfDay>(
              context: context,
              builder: (ctx) => SketchDialog(
                title: Text(label),
                content: picker(ctx),
                actions: [
                  SketchButton.text(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(words.cancel),
                  ),
                  SketchButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ],
              ),
            );
          }
          if (result != null && context.mounted) {
            onChanged(result.hour * 60 + result.minute);
          }
        },
      ),
    );
  }
}
