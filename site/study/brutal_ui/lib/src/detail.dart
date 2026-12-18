part of '../stint_brutal.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _StudioState studio;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.studio.c;
  late final title = TextEditingController(
    text: c.words.text(c.draft!.task.title),
  );
  late final notes = TextEditingController(
    text: c.words.text(c.draft!.task.notes),
  );

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  StintWords get w => c.words;

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return BrutalStateView(
        state: BrutalState.empty,
        title: Text(w.noComments),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.brutalTheme.textTheme.secondary,
      ),
      bubble: (_, item) => BrutalMessageBubble(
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
      spacing: 12,
      children: [
        Expanded(
          child: BrutalTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        BrutalIconButton(
          icon: const Icon(LucideIcons.arrowUp),
          tooltip: w.send,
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
    builder: (_, _) {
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
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: BrutalScreen(
              topBar: BrutalAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: BrutalAppBarAction(
                  icon: Icon(
                    w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                  ),
                  semanticLabel: w.back,
                  onPressed: close,
                ),
              ),
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : BrutalButton.filled(
                      onPressed: d.dirty ? widget.studio.save : null,
                      child: Text(w.save),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (!d.isNew)
                    BrutalTabBar(
                      selectedIndex: c.taskView.index,
                      onTap: (i) => c.showTask(TaskView.values[i]),
                      tabs: [
                        Text(w.details),
                        Text(w.commentsTab(thread.length)),
                      ],
                    ),
                  if (commenting) ...[
                    _comments(),
                    if (wide) _writeComment(),
                  ] else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: BrutalTag(Text(t.id)),
                    ),
                    BrutalTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    BrutalTextField(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 5,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    LayoutBuilder(
                      builder: (ctx, box) {
                        final phone = MediaQuery.sizeOf(ctx).width < 600;
                        final columns =
                            box.maxWidth >= 600 &&
                            MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                        final width = phone
                            ? box.maxWidth
                            : (columns ? (box.maxWidth - 16) / 2 : box.maxWidth)
                                  .clamp(0.0, 320.0);
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: width,
                              // One kind of field beside Assignee, which has
                              // to be searchable: Brutal's select ends in a
                              // solid triangle, its combobox in two chevrons.
                              child: BrutalCombobox<String>(
                                labelText: w.project,
                                options: [for (final p in projects) p.id],
                                value: t.project,
                                displayStringForOption: c.projectName,
                                errorText: errors['project'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: BrutalCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                emptyText: w.noPeople,
                                options: [for (final p in team) p.id],
                                value: t.assignee,
                                displayStringForOption: c.personName,
                                errorText: errors['assignee'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    _Due(draft: d, words: w, error: errors['due']),
                    BrutalFormField(
                      labelText: w.estimate,
                      errorText: errors['estimate'],
                      // The stepper's keys keep their own nodes, so a screen
                      // reader's tap on one reaches it.
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: BrutalStepper(
                          value: t.estimate,
                          min: 5,
                          max: 480,
                          semanticLabel: w.estimate,
                          onChanged: (v) => d.edit(t.copyWith(estimate: v)),
                        ),
                      ),
                    ),
                    BrutalFormField(
                      labelText: w.priority,
                      child: BrutalSegmentedButton(
                        semanticLabel: w.priority,
                        value: t.priority,
                        segments: [
                          for (final p in Priority.values)
                            BrutalSegment(
                              value: p,
                              label: Text(w.priorityName(p)),
                            ),
                        ],
                        onChanged: (v) => d.edit(t.copyWith(priority: v)),
                      ),
                    ),
                    BrutalFormField(
                      labelText: w.labels,
                      child: RawChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in Label.values)
                            BrutalChip(
                              label: Text(w.labelName(l)),
                              selected: t.labels.contains(l),
                              onSelected: (_) => d.toggle(l),
                            ),
                        ],
                      ),
                    ),
                    BrutalListGroup(
                      children: [
                        BrutalListTile(
                          title: Text(w.done),
                          trailing: BrutalCheckbox(
                            semanticLabel: w.done,
                            value: t.done,
                            onChanged: (v) => d.edit(t.copyWith(done: v)),
                          ),
                        ),
                        BrutalListTile(
                          title: Text(w.reminder),
                          trailing: BrutalSwitch(
                            semanticLabel: w.reminder,
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          _TimeCell(
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            words: w,
                            onChanged: (v) =>
                                d.edit(t.copyWith(reminderMinute: v)),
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

class _Due extends StatelessWidget {
  const _Due({required this.draft, required this.words, this.error});
  final TaskDraft draft;
  final StintWords words;
  final String? error;

  @override
  Widget build(BuildContext context) => BrutalDatePicker(
    labelText: words.due,
    value: draft.task.due,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: draft.setDue,
  );
}

class _TimeCell extends StatelessWidget {
  const _TimeCell({
    required this.label,
    required this.minute,
    required this.words,
    required this.onChanged,
  });
  final String label;
  final int minute;
  final StintWords words;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => BrutalListTile(
    title: Text(label),
    subtitle: largeText(context) ? Text(words.clock(minute)) : null,
    trailingText: largeText(context) ? null : words.clock(minute),
    onTap: () async {
      var current = BrutalTime(hour: minute ~/ 60, minute: minute % 60);
      final time = await showBrutalSheet<BrutalTime>(
        context: context,
        builder: (ctx) => BrutalSheet(
          title: Text(label),
          child: StatefulBuilder(
            builder: (ctx, set) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final hour in [true, false])
                      Builder(
                        builder: (ctx) {
                          final controls = RawWidgetsLocalizations.of(ctx);
                          final label = hour
                              ? controls.timePickerHourLabel
                              : controls.timePickerMinuteLabel;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BrutalFieldLabel(Text(label)),
                              BrutalWheelPicker<int>(
                                semanticLabel: label,
                                width: 100,
                                items: List.generate(hour ? 24 : 60, (i) => i),
                                value: hour ? current.hour : current.minute,
                                labelOf: (n) =>
                                    words.number(n).padLeft(2, words.number(0)),
                                onChanged: (n) => set(
                                  () => current = BrutalTime(
                                    hour: hour ? n : current.hour,
                                    minute: hour ? current.minute : n,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                BrutalButton.filled(
                  child: Text(RawWidgetsLocalizations.of(ctx).doneButtonLabel),
                  onPressed: () => Navigator.pop(ctx, current),
                ),
              ],
            ),
          ),
        ),
      );
      if (context.mounted && time != null) {
        onChanged(time.hour * 60 + time.minute);
      }
    },
  );
}
