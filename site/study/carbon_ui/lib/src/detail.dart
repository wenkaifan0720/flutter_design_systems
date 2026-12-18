part of '../stint_carbon.dart';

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
      return CarbonStatusView(
        status: CarbonStatus.empty,
        icon: const Icon(CarbonIcons.chat),
        title: Text(w.noComments),
      );
    }
    final theme = CarbonTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.label01.copyWith(
          color: theme.colors.textSecondary,
        ),
      ),
      bubble: (_, item) => CarbonMessageBubble(
        text: w.text(item.comment.text),
        side: item.comment.person == 'maya'
            ? RawChatSide.outgoing
            : RawChatSide.incoming,
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: CarbonSpacing.spacing03,
      children: [
        Expanded(
          child: CarbonTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        CarbonIconButton(
          icon: const Icon(CarbonIcons.send),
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
          // A control under its label, its error under it.
          Widget labelled(String label, Widget control, {String? error}) =>
              CarbonField(labelText: label, errorText: error, child: control);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: CarbonScreen(
              topBar: CarbonAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              maxWidth: _formWidth,
              // Save is the page's primary key, at its foot.
              footer: commenting
                  ? _writeComment()
                  : CarbonTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: CarbonButton.primary(
                        icon: const Icon(CarbonIcons.checkmark),
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing06,
                children: [
                  if (!d.isNew)
                    CarbonTabBar<TaskView>(
                      semanticLabel: w.taskDetail,
                      value: c.taskView,
                      onChanged: c.showTask,
                      tabs: [
                        CarbonSegment(
                          value: TaskView.details,
                          label: w.details,
                        ),
                        CarbonSegment(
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
                      child: CarbonTag(label: Text(t.id)),
                    ),
                    CarbonTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    CarbonTextField(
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
                            ? (box.maxWidth - CarbonSpacing.spacing05) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: CarbonSpacing.spacing05,
                          runSpacing: CarbonSpacing.spacing06,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: CarbonCombobox<String>(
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
                              child: CarbonCombobox<String>(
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
                    CarbonDatePicker(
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
                          child: CarbonNumberField(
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
                      CarbonSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        selected: {t.priority},
                        segments: [
                          for (final p in Priority.values)
                            CarbonSegment(value: p, label: w.priorityName(p)),
                        ],
                        onSelectionChanged: (p) =>
                            d.edit(t.copyWith(priority: p.first)),
                      ),
                    ),
                    labelled(
                      w.labels,
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              CarbonChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Carbon's form: a checkbox with its words, a toggle under
                    // its label, the time field under the toggle while on.
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonCheckbox(
                        label: Text(w.done),
                        value: t.done,
                        onChanged: (v) => d.edit(t.copyWith(done: v ?? false)),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonSwitch(
                        labelText: w.reminder,
                        value: t.reminder,
                        onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                      ),
                    ),
                    if (t.reminder)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: CarbonTimeField(
                          labelText: w.reminderTime,
                          value: CarbonTime(
                            hour: t.reminderMinute ~/ 60,
                            minute: t.reminderMinute % 60,
                          ),
                          onChanged: (v) {
                            if (v != null) {
                              d.edit(
                                d.task.copyWith(
                                  reminderMinute: v.hour * 60 + v.minute,
                                ),
                              );
                            }
                          },
                        ),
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

/// The widest the task's form stands: Carbon's `md` breakpoint.
const double _formWidth = 672;
