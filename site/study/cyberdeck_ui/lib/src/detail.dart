part of '../stint_cyberdeck.dart';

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
      return CyberdeckEmptyState(
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = CyberdeckTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name.toUpperCase(),
        textAlign: TextAlign.center,
        style: theme.textTheme.caption.copyWith(color: theme.colors.textMuted),
      ),
      bubble: (_, item) => CyberdeckMessageBubble(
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
      spacing: CyberdeckSpacing.small,
      children: [
        Expanded(
          child: CyberdeckTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        CyberdeckIconButton(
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
          // A field's own label, said by the control it names.
          Widget labelled(String label, Widget control, {String? error}) =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: CyberdeckFieldLabel(
                      Text(label),
                      isError: error != null,
                    ),
                  ),
                  control,
                  if (error != null) CyberdeckFieldMessage(errorText: error),
                ],
              );
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: CyberdeckScreen(
              topBar: CyberdeckAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
                backLabel: RawWidgetsLocalizations.of(ctx).backButtonTooltip,
              ),
              maxWidth: CyberdeckMetrics.readingWidth,
              // Save is the page's fill key, at its foot.
              footer: commenting
                  ? _writeComment()
                  : CyberdeckTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: CyberdeckButton.primary(
                        icon: const Icon(LucideIcons.check),
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [
                  if (!d.isNew)
                    CyberdeckTabBar(
                      semanticLabel: w.taskDetail,
                      selectedIndex: c.taskView.index,
                      onChanged: (i) => c.showTask(TaskView.values[i]),
                      tabs: [
                        Text(w.details),
                        Text(w.commentsTab(thread.length)),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CyberdeckTag(label: Text(t.id)),
                    ),
                    CyberdeckTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    CyberdeckTextField(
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
                            ? (box.maxWidth - CyberdeckSpacing.regular) / 2
                            : box.maxWidth;
                        Widget error(String? text, Widget field) => text == null
                            ? field
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  field,
                                  CyberdeckFieldMessage(errorText: text),
                                ],
                              );
                        return Wrap(
                          spacing: CyberdeckSpacing.regular,
                          runSpacing: CyberdeckSpacing.large,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: error(
                                errors['project'],
                                CyberdeckCombobox<String>(
                                  labelText: w.project,
                                  value: t.project,
                                  options: [for (final p in projects) p.id],
                                  displayStringForOption: c.projectName,
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(project: v)),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: error(
                                errors['assignee'],
                                CyberdeckCombobox<String>(
                                  labelText: w.assignee,
                                  hintText: w.selectPerson,
                                  value: t.assignee,
                                  options: [for (final p in team) p.id],
                                  displayStringForOption: c.personName,
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(assignee: v)),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    CyberdeckDatePicker(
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
                          child: CyberdeckNumberField(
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
                      CyberdeckSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        value: t.priority,
                        segments: [
                          for (final p in Priority.values)
                            CyberdeckSegment(
                              value: p,
                              label: Text(w.priorityName(p)),
                            ),
                        ],
                        onChanged: (p) => d.edit(t.copyWith(priority: p)),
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
                              CyberdeckChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    CyberdeckDataFrame(
                      children: [
                        CyberdeckCheckboxListTile(
                          title: Text(w.done),
                          value: t.done,
                          onChanged: (v) =>
                              d.edit(t.copyWith(done: v ?? false)),
                        ),
                        CyberdeckSwitchListTile(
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
/// Cyberdeck's time field to change it: on a phone in a sheet from the foot,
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
    final theme = CyberdeckTheme.of(context);
    final value = words.clock(minute);
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: CyberdeckListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: theme.textTheme.mono.copyWith(color: theme.colors.text),
        ),
        showRule: rule,
        onTap: () async {
          var chosen = RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60);
          Widget picker(BuildContext ctx) => StatefulBuilder(
            builder: (ctx, change) => CyberdeckTimePicker(
              labelText: label,
              value: chosen,
              onChanged: (v) {
                if (v != null) change(() => chosen = v);
              },
            ),
          );
          final RawTimeOfDay? result;
          if (MediaQuery.sizeOf(context).width < CyberdeckMetrics.tabletWidth) {
            result = await showCyberdeckBottomSheet<RawTimeOfDay>(
              context: context,
              title: Text(label),
              builder: picker,
              footer: [
                Builder(
                  builder: (ctx) => CyberdeckButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ),
              ],
            );
          } else {
            result = await showCyberdeckDialog<RawTimeOfDay>(
              context: context,
              builder: (ctx) => CyberdeckDialog(
                title: Text(label),
                content: picker(ctx),
                actions: [
                  CyberdeckButton.text(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(words.cancel),
                  ),
                  CyberdeckButton.primary(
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
