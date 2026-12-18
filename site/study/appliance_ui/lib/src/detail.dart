part of '../stint_appliance.dart';

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({required this.workspace, required this.id});
  final _WorkspaceState workspace;
  final String id;
  @override
  State<_TaskEditor> createState() => _EditorState();
}

class _EditorState extends State<_TaskEditor> {
  _WorkspaceState get studio => widget.workspace;
  StintController get c => studio.c;
  StintWords get w => c.words;
  late final TextEditingController title, notes;
  @override
  void initState() {
    super.initState();
    final task = c.draft?.task;
    title = TextEditingController(text: task == null ? '' : w.text(task.title));
    notes = TextEditingController(text: task == null ? '' : w.text(task.notes));
  }

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return ApplianceEmptyState(title: Text(w.noComments));
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: studio.theme.textTheme.legend,
      ),
      bubble: (_, item) => ApplianceMessageBubble(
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
      spacing: 10,
      children: [
        Expanded(
          child: ApplianceTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        studio.keyButton(LucideIcons.arrowUp, w.send, send),
      ],
    ),
  );

  Future<void> close() async {
    if (await studio.mayLeave() && mounted) c.openTask(null);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final draft = c.draft;
      if (draft == null || draft.task.id != widget.id) {
        return const SizedBox.shrink();
      }
      return ListenableBuilder(
        listenable: draft,
        builder: (context, _) {
          final t = draft.task, thread = c.thread(draft.task.id);
          final commenting = !draft.isNew && c.taskView == TaskView.comments;
          // A wide footer holds one button's width: the comment field stands
          // under the thread there instead.
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final errors = draft.submitted
              ? draft.errors(w)
              : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: ApplianceScreen(
              topBar: ApplianceAppBar(
                title: Text(draft.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              footer: commenting && !wide ? _writeComment() : null,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  if (!draft.isNew)
                    ApplianceTabBar(
                      value: c.taskView,
                      expand: true,
                      onChanged: c.showTask,
                      tabs: [
                        ApplianceSegment(
                          value: TaskView.details,
                          label: Text(w.details),
                        ),
                        ApplianceSegment(
                          value: TaskView.comments,
                          label: Text(w.commentsTab(thread.length)),
                        ),
                      ],
                    ),
                  if (commenting) ...[
                    _comments(),
                    if (wide) _writeComment(),
                  ] else ...[
                    AppliancePanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 13,
                        children: [
                          Text(t.id, style: studio.theme.textTheme.legend),
                          ApplianceTextField(
                            labelText: w.title,
                            controller: title,
                            errorText: errors['title'],
                            onChanged: (v) => draft.title(v, w.language),
                          ),
                          ApplianceTextField(
                            labelText: w.notes,
                            controller: notes,
                            minLines: 3,
                            maxLines: 8,
                            onChanged: (v) => draft.notes(v, w.language),
                          ),
                          // One kind of field for Project and Assignee:
                          // Appliance's select is a short raised key, its
                          // combobox a recessed field as wide as Title, and
                          // the assignee has to be searchable.
                          ApplianceCombobox<String>(
                            labelText: w.project,
                            value: t.project,
                            options: [for (final p in projects) p.id],
                            displayStringForOption: c.projectName,
                            requireSelection: true,
                            onSelected: (v) =>
                                draft.edit(t.copyWith(project: v)),
                          ),
                          ApplianceCombobox<String>(
                            labelText: w.assignee,
                            hintText: w.selectPerson,
                            value: t.assignee,
                            options: [for (final p in team) p.id],
                            displayStringForOption: c.personName,
                            emptyLabel: w.noPeople,
                            requireSelection: true,
                            onSelected: (v) =>
                                draft.edit(t.copyWith(assignee: v)),
                          ),
                        ],
                      ),
                    ),
                    AppliancePanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          _DueField(
                            draft: draft,
                            words: w,
                            error: errors['due'],
                          ),
                          ApplianceField(
                            labelText: w.estimate,
                            errorText: errors['estimate'],
                            child: ApplianceStepper(
                              value: t.estimate.clamp(5, 480),
                              min: 5,
                              max: 480,
                              step: 5,
                              semanticLabel: w.estimate,
                              decreaseLabel: w.decrease,
                              increaseLabel: w.increase,
                              onChanged: (v) =>
                                  draft.edit(t.copyWith(estimate: v)),
                            ),
                          ),
                          ApplianceFieldLabel(Text(w.priority)),
                          ApplianceSegmentedButton(
                            semanticLabel: w.priority,
                            expand: true,
                            segments: [
                              for (final p in Priority.values)
                                ApplianceSegment(
                                  value: p,
                                  label: Text(w.priorityName(p)),
                                ),
                            ],
                            value: t.priority,
                            onChanged: (v) =>
                                draft.edit(t.copyWith(priority: v)),
                          ),
                          ApplianceFieldLabel(Text(w.labels)),
                          RawChipGroup(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final l in Label.values)
                                ApplianceChip(
                                  Text(w.labelName(l)),
                                  selected: t.labels.contains(l),
                                  onSelected: (_) => draft.toggle(l),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    ApplianceListGroup(
                      children: [
                        ApplianceListTile(
                          title: Text(w.done),
                          trailing: ApplianceCheckbox(
                            value: t.done,
                            semanticLabel: w.done,
                            onChanged: (v) =>
                                draft.edit(t.copyWith(done: v ?? false)),
                          ),
                        ),
                        ApplianceListTile(
                          title: Text(w.reminder),
                          trailing: ApplianceSwitch(
                            value: t.reminder,
                            semanticLabel: w.reminder,
                            onChanged: (v) =>
                                draft.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal:
                                  ApplianceListTile.keyInset +
                                  ApplianceSpacing.medium,
                              vertical: ApplianceSpacing.medium,
                            ),
                            child: _TimeWell(
                              label: w.reminderTime,
                              minute: t.reminderMinute,
                              onChanged: (v) =>
                                  draft.edit(t.copyWith(reminderMinute: v)),
                            ),
                          ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: ApplianceButton.filled(
                            onPressed: draft.dirty ? studio.saveShortcut : null,
                            child: Text(w.save),
                          ),
                        ),
                        // Beside the list, Save scrolled to the end stands
                        // above the pane's notices (52 over a 16 margin).
                        const ToastClearance(band: 68, after: 48),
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

class _TimeWell extends StatelessWidget {
  const _TimeWell({
    required this.label,
    required this.minute,
    required this.onChanged,
  });
  final String label;
  final int minute;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 5,
    children: [
      ApplianceFieldLabel(Text(label)),
      ApplianceTimePicker(
        semanticLabel: label,
        value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
        onChanged: (v) => onChanged(v.hour * 60 + v.minute),
      ),
    ],
  );
}

class _DueField extends StatelessWidget {
  const _DueField({required this.draft, required this.words, this.error});
  final TaskDraft draft;
  final StintWords words;
  final String? error;

  @override
  Widget build(BuildContext context) => ApplianceDatePicker(
    labelText: words.due,
    value: draft.task.due,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: draft.setDue,
  );
}
