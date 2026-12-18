part of '../stint_material_expressive.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  _WorkspaceState get studio => widget.studio;
  StintController get c => studio.c;
  StintWords get w => c.words;
  late final title = TextEditingController(text: w.text(c.draft!.task.title));
  late final notes = TextEditingController(text: w.text(c.draft!.task.notes));
  late final assignee = TextEditingController(
    text: c.personName(c.draft!.task.assignee),
  );
  late final project = TextEditingController(
    text: c.projectName(c.draft!.task.project),
  );
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    assignee.dispose();
    project.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return ExpressiveEmptyState(
        icon: const Icon(ExpressiveSymbols.comment),
        title: Text(w.noComments),
      );
    }

    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.expressiveTheme.type.labelMedium.copyWith(
          color: context.expressiveTheme.colors.onSurfaceVariant,
        ),
      ),
      bubble: (_, item) => ExpressiveMessageBubble(
        text: Text(w.text(item.comment.text)),
        side: item.comment.person == 'maya'
            ? ExpressiveMessageSide.outgoing
            : ExpressiveMessageSide.incoming,
        position: ExpressiveMessagePosition.values.byName(item.position.name),
        author: Text(c.personName(item.comment.person)),
        time: item.comment.at,
        status: ExpressiveMessageStatus.values
            .asNameMap()[item.comment.status?.name],
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: ExpressiveTextArea(
            controller: text,
            rounded: true,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        ExpressiveTooltip.plain(
          message: Text(w.send),
          child: ExpressiveIconButton.filled(
            const Icon(ExpressiveSymbols.send),
            semanticLabel: w.send,
            onPressed: send,
          ),
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await studio.mayLeave() && mounted) c.openTask(null);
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
          // A wide page's foot is only as long as a key, so there the field stands
          // under the thread.
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: ExpressiveScaffold(
              topBar: ExpressiveAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: studio.icon(
                  ExpressiveSymbols.arrowBack,
                  w.back,
                  close,
                ),
              ),
              footer: commenting && !wide ? _writeComment() : null,
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      if (!d.isNew)
                        ExpressiveTabBar(
                          selectedIndex: c.taskView.index,
                          onChanged: (i) => c.showTask(TaskView.values[i]),
                          tabs: [
                            ExpressiveTab(label: Text(w.details)),
                            ExpressiveTab(
                              label: Text(w.commentsTab(thread.length)),
                            ),
                          ],
                        ),
                      if (commenting) ...[
                        _comments(),
                        if (wide) _writeComment(),
                      ] else ...[
                        ExpressiveText(
                          t.id,
                          role: ExpressiveTextRole.label,
                          color: context.expressiveTheme.colors.primary,
                        ),
                        ExpressiveTextField(
                          labelText: w.title,
                          controller: title,
                          errorText: errors['title'],
                          onChanged: (v) => d.title(v, w.language),
                        ),
                        ExpressiveTextArea(
                          labelText: w.notes,
                          controller: notes,
                          onChanged: (v) => d.notes(v, w.language),
                        ),
                        ExpressiveCombobox<String>(
                          labelText: w.project,
                          semanticLabel: w.project,
                          leading: MediaQuery.textScalerOf(ctx).scale(1) > 1.4
                              ? null
                              : const ExpressiveIcon(ExpressiveSymbols.folder),
                          controller: project,
                          options: [
                            for (final p in projects)
                              ExpressiveSelectOption(p.id, w.text(p.name)),
                          ],
                          errorText: errors['project'],
                          onSelected: (o) =>
                              d.edit(t.copyWith(project: o.value)),
                        ),
                        ExpressiveCombobox<String>(
                          labelText: w.assignee,
                          hintText: w.selectPerson,
                          semanticLabel: w.assignee,
                          leading: const ExpressiveIcon(
                            ExpressiveSymbols.person,
                          ),
                          controller: assignee,
                          options: [
                            for (final p in team)
                              ExpressiveSelectOption(p.id, c.personName(p.id)),
                          ],
                          errorText: errors['assignee'],
                          emptyBuilder: (_) => Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(w.noPeople),
                          ),
                          onSelected: (o) =>
                              d.edit(t.copyWith(assignee: o.value)),
                        ),
                        _DateLine(
                          label: w.due,
                          calendarLabel: w.calendar,
                          value: d.dueIncomplete ? null : t.due,
                          fallback: t.due,
                          onChanged: d.setDue,
                          error: errors['due'],
                        ),
                        _Heading(w.estimate),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ExpressiveNumberField(
                            labelText: w.estimate,
                            value: t.estimate,
                            min: 5,
                            max: 480,
                            step: 5,
                            format: w.number,
                            onChanged: (v) => d.edit(t.copyWith(estimate: v)),
                          ),
                        ),
                        _Heading(w.priority),
                        ExpressiveSegmentedButton(
                          value: t.priority,
                          segments: [
                            for (final p in Priority.values)
                              ExpressiveButtonSegment(
                                p,
                                Text(w.priorityName(p)),
                              ),
                          ],
                          onChanged: (v) => d.edit(t.copyWith(priority: v)),
                        ),
                        _Heading(w.labels),
                        RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              ExpressiveChip.filter(
                                Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onPressed: () => d.toggle(l),
                              ),
                          ],
                        ),
                        ExpressiveListSection(
                          children: [
                            ExpressiveCheckboxRow(
                              label: Text(w.done),
                              value: t.done,
                              onChanged: (v) => d.edit(t.copyWith(done: v)),
                            ),
                            ExpressiveSwitchRow(
                              label: Text(w.reminder),
                              value: t.reminder,
                              onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                            ),
                            if (t.reminder)
                              _ClockLine(
                                label: w.reminderTime,
                                value: t.reminderMinute,
                                words: w,
                                onChanged: (v) =>
                                    d.edit(t.copyWith(reminderMinute: v)),
                              ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ExpressiveTooltip.plain(
                                message: Text(
                                  '${w.save}  ${studio.shortcut(LogicalKeyboardKey.keyS)}',
                                ),
                                child: ExpressiveFilledButton(
                                  icon: Icon(ExpressiveSymbols.check),
                                  onPressed: d.dirty ? studio.save : null,
                                  child: Text(w.save),
                                ),
                              ),
                            ),
                            // Beside the list, Save scrolled to the end stands
                            // above the pane's snack bar (72 with its margins).
                            const ToastClearance(band: 72, after: 8),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    },
  );
}

class _DateLine extends StatelessWidget {
  const _DateLine({
    required this.label,
    required this.calendarLabel,
    required this.value,
    required this.fallback,
    required this.onChanged,
    this.error,
  });
  final String label, calendarLabel;
  final DateTime? value;
  final DateTime fallback;
  final ValueChanged<DateTime?> onChanged;
  final String? error;
  @override
  Widget build(BuildContext context) => ExpressiveDockedDatePicker(
    label: label,
    value: value ?? fallback,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    supportingText: error,
    onChanged: onChanged,
  );
}

class _ClockLine extends StatelessWidget {
  const _ClockLine({
    required this.label,
    required this.value,
    required this.words,
    required this.onChanged,
  });
  final String label;
  final int value;
  final StintWords words;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => ExpressiveListTile(
    title: Text(label),
    subtitle: Text(words.clock(value)),
    leading: const ExpressiveIcon(ExpressiveSymbols.schedule),
    onTap: () async {
      final time = await showExpressiveTimePicker(
        context: context,
        initialHour: value ~/ 60,
        initialMinute: value % 60,
        is24Hour: true,
        initialMode: ExpressiveTimePickerMode.input,
      );
      if (context.mounted && time != null) {
        onChanged(time.hour * 60 + time.minute);
      }
    },
  );
}
