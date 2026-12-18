part of '../stint_neumorphism.dart';

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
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
      return NeumorphicEmptyState(
        title: Text(w.noComments),
        icon: const Icon(LucideIcons.messageSquare),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: NeumorphicTheme.of(context).textTheme.caption,
      ),
      bubble: (_, item) => NeumorphicMessageBubble(
        text: w.text(item.comment.text),
        outgoing: item.comment.person == 'maya',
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
      spacing: 12,
      children: [
        Expanded(
          child: NeumorphicTextField(
            controller: text,
            hintText: w.writeComment,
            maxLines: 3,
          ),
        ),
        NeumorphicTooltip(
          message: w.send,
          child: NeumorphicIconButton(
            const Icon(LucideIcons.arrowUp),
            semanticLabel: w.send,
            onPressed: send,
          ),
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
      final draft = c.draft;
      if (draft == null || draft.task.id != widget.id) {
        return const SizedBox.shrink();
      }
      return ListenableBuilder(
        listenable: draft,
        builder: (ctx, _) {
          final thread = c.thread(draft.task.id);
          final commenting = !draft.isNew && c.taskView == TaskView.comments;
          // A wide page's foot is only as long as a key, so there the field stands
          // under the thread.
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final t = draft.task,
              errors = draft.submitted
                  ? draft.errors(w)
                  : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: NeumorphicScaffold(
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : NeumorphicTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: NeumorphicButton.filled(
                        icon: Icon(LucideIcons.check),
                        wide: true,
                        onPressed: draft.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: NeumorphicSections(
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      NeumorphicBackButton(onPressed: close),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                draft.isNew ? w.newTask : w.taskDetail,
                                style: NeumorphicTheme.of(ctx).textTheme.title,
                              ),
                            ),
                            Text(
                              t.id,
                              style: NeumorphicTheme.of(ctx).textTheme.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (!draft.isNew)
                    NeumorphicTabBar(
                      semanticLabel: w.taskDetail,
                      selectedIndex: c.taskView.index,
                      onChanged: (i) => c.showTask(TaskView.values[i]),
                      tabs: [
                        Text(w.details),
                        Text(w.commentsTab(thread.length)),
                      ],
                    ),
                  if (commenting) ...[
                    _comments(),
                    if (wide) _writeComment(),
                  ] else ...[
                    NeumorphicTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (s) => draft.title(s, w.language),
                    ),
                    NeumorphicTextArea(
                      labelText: w.notes,
                      controller: notes,
                      maxLines: 3,
                      onChanged: (s) => draft.notes(s, w.language),
                    ),
                    NeumorphicCombobox<String>(
                      labelText: w.project,
                      requireSelection: true,
                      errorText: errors['project'],
                      options: [for (final p in projects) p.id],
                      value: t.project,
                      displayStringForOption: c.projectName,
                      onSelected: (p) => draft.edit(t.copyWith(project: p)),
                    ),
                    NeumorphicCombobox<String>(
                      labelText: w.assignee,
                      hintText: w.selectPerson,
                      requireSelection: true,
                      errorText: errors['assignee'],
                      options: [for (final p in team) p.id],
                      value: t.assignee,
                      displayStringForOption: c.personName,
                      onSelected: (p) => draft.edit(t.copyWith(assignee: p)),
                    ),
                    _FieldGroup(
                      label: w.due,
                      error: errors['due'],
                      child: Semantics(
                        label: w.due,
                        child: NeumorphicSelectField(
                          value: Text(w.dueDate(t.due)),
                          onPressed: () async {
                            final day = await showNeumorphicDatePicker(
                              ctx,
                              title: w.due,
                              value: t.due,
                              currentDate: studyToday,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2040, 12, 31),
                              confirmLabel: w.apply,
                              cancelLabel: w.cancel,
                            );
                            if (day != null &&
                                mounted &&
                                identical(draft, c.draft)) {
                              draft.setDue(day);
                            }
                          },
                        ),
                      ),
                    ),
                    _FieldGroup(
                      label: w.estimate,
                      error: errors['estimate'],
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: NeumorphicNumberField(
                          value: t.estimate.toDouble(),
                          min: 5,
                          max: 480,
                          step: 5,
                          onChanged: (n) =>
                              draft.edit(t.copyWith(estimate: n?.toInt() ?? 0)),
                        ),
                      ),
                    ),
                    _FieldGroup(
                      label: w.priority,
                      child: NeumorphicSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        segments: [
                          for (final p in Priority.values)
                            NeumorphicButtonSegment(
                              p,
                              label: Text(w.priorityName(p)),
                            ),
                        ],
                        value: t.priority,
                        onChanged: (p) => draft.edit(t.copyWith(priority: p)),
                      ),
                    ),
                    _FieldGroup(
                      label: w.labels,
                      // A group: each chip keeps its own node.
                      group: true,
                      child: RawChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in Label.values)
                            NeumorphicChip(
                              label: Text(w.labelName(l)),
                              selected: t.labels.contains(l),
                              onPressed: () => draft.toggle(l),
                            ),
                        ],
                      ),
                    ),
                    NeumorphicCard(
                      children: [
                        NeumorphicCheckRow(
                          label: Text(w.done),
                          value: t.done,
                          onChanged: (v) =>
                              draft.edit(t.copyWith(done: v ?? false)),
                        ),
                        NeumorphicSwitchRow(
                          label: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => draft.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          _ClockSetting(
                            words: w,
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            onChanged: (n) => draft.edit(
                              draft.task.copyWith(reminderMinute: n),
                            ),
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

class _ClockSetting extends StatelessWidget {
  const _ClockSetting({
    required this.words,
    required this.label,
    required this.minute,
    required this.onChanged,
  });
  final StintWords words;
  final String label;
  final int minute;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      hint: words.clock(minute),
      child: NeumorphicListTile(
        title: Text(label),
        note: Text(words.clock(minute)),
        isFirst: true,
        leading: const Icon(LucideIcons.clock3),
        onPressed: () async {
          final time = await showNeumorphicTimePicker(
            context,
            title: label,
            value: NeumorphicTime(minute ~/ 60, minute % 60),
            twentyFour: true,
            minuteStep: 1,
            confirmLabel: words.apply,
            cancelLabel: words.cancel,
          );
          if (time != null && context.mounted) {
            onChanged(time.hour * 60 + time.minute);
          }
        },
      ),
    ),
  );
}

class _FieldGroup extends StatelessWidget {
  const _FieldGroup({
    required this.label,
    this.error,
    this.group,
    required this.child,
  });
  final String label;
  final String? error;
  final bool? group;
  final Widget child;

  @override
  Widget build(BuildContext context) => NeumorphicFormField(
    labelText: label,
    errorText: error,
    group: group,
    child: child,
  );
}
