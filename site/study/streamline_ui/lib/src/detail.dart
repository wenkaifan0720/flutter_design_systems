part of '../stint_streamline.dart';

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
      return StreamlineStatusView(
        icon: const StreamlineIcon(StreamlineIcons.comment),
        title: Text(w.noComments),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      gaps: (run: 4.0, turn: 12.0, day: 20.0),
      day: (ctx, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: StreamlineTheme.of(ctx).textTheme.small
            .copyWith(color: StreamlineTheme.of(ctx).colors.inkSoft),
      ),
      bubble: (_, item) => StreamlineChatBubble(
        side: item.comment.person == 'maya'
            ? StreamlineChatSide.outgoing
            : StreamlineChatSide.incoming,
        text: w.text(item.comment.text),
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (ctx, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8.0,
      children: [
        Expanded(
          child: StreamlineTextField(
            controller: text,
            hintText: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        // A phone's line keeps its width for the words: Send is its glyph.
        if (widget.studio.phone)
          StreamlineTooltip(
            message: w.send,
            child: StreamlineIconButton(
              icon: const StreamlineIcon(StreamlineIcons.send),
              semanticLabel: w.send,
              primary: true,
              onPressed: send,
            ),
          )
        else
          StreamlineButton.primary(onPressed: send, child: Text(w.send)),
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
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          final em = widget.studio.em;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final fields = <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StreamlineBadge(label: t.id, tone: StreamlineTone.neutral),
            ),
            StreamlineTextField(
              label: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            StreamlineTextField(
              label: w.notes,
              controller: notes,
              minLines: 3,
              maxLines: 7,
              onChanged: (v) => d.notes(v, w.language),
            ),
            LayoutBuilder(
              builder: (ctx, box) {
                // Side by side the pair fills the row, its outer edges on
                // the Title's; stacked, each takes the row.
                final gap = 10.0;
                final width = box.maxWidth >= 560 && em < 1.2
                    ? (box.maxWidth - gap) / 2
                    : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: streamlineFieldSpacing,
                  children: [
                    // Project and Assignee stand side by side, so they are
                    // one kind of field, and the assignee has to be
                    // searchable.
                    SizedBox(
                      width: width,
                      child: StreamlineCombobox<String>(
                        label: w.project,
                        value: t.project,
                        options: [for (final p in projects) p.id],
                        displayStringForOption: c.projectName,
                        requireSelection: true,
                        errorText: errors['project'],
                        onSelected: (v) => d.edit(t.copyWith(project: v)),
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: StreamlineCombobox<String>(
                        label: w.assignee,
                        hintText: w.selectPerson,
                        value: t.assignee,
                        options: [for (final p in team) p.id],
                        displayStringForOption: c.personName,
                        requireSelection: true,
                        errorText: errors['assignee'],
                        onSelected: (v) => d.edit(t.copyWith(assignee: v)),
                      ),
                    ),
                  ],
                );
              },
            ),
            StreamlineDatePicker(
              label: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
            StreamlineNumberField(
              label: w.estimate,
              value: t.estimate.toDouble(),
              min: 5,
              max: 480,
              step: 5,
              errorText: errors['estimate'],
              onChanged: (n) {
                if (n != null) d.edit(t.copyWith(estimate: n.round()));
              },
            ),
            _Field(
              label: w.priority,
              child: StreamlineSegmentedButton<Priority>(
                semanticLabel: w.priority,
                expanded: true,
                value: t.priority,
                options: [
                  for (final p in Priority.values)
                    StreamlineToggleOption(value: p, label: w.priorityName(p)),
                ],
                onChanged: (p) => d.edit(t.copyWith(priority: p)),
              ),
            ),
            _Field(
              label: w.labels,
              child: RawChipGroup(
                spacing: 8.0,
                runSpacing: 8.0,
                children: [
                  for (final l in Label.values)
                    StreamlineChip(
                      label: w.labelName(l),
                      selected: t.labels.contains(l),
                      onSelected: (_) => d.toggle(l),
                    ),
                ],
              ),
            ),
            _Group(
              rows: [
                // Each row is one target with its control: its words press
                // the box as the box does.
                MergeSemantics(
                  child: Semantics(
                    checked: t.done,
                    child: StreamlineListTile(
                      title: Text(w.done),
                      onTap: () => d.edit(t.copyWith(done: !t.done)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: StreamlineCheckbox(
                            value: t.done,
                            onChanged: (v) =>
                                d.edit(t.copyWith(done: v ?? false)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                MergeSemantics(
                  child: Semantics(
                    toggled: t.reminder,
                    child: StreamlineListTile(
                      title: Text(w.reminder),
                      onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: StreamlineSwitch(
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (t.reminder)
                  Padding(
                    padding: EdgeInsets.all(6.0),
                    child: StreamlineTimePicker(
                      label: w.reminderTime,
                      value: StreamlineTimeOfDay(
                        hour: t.reminderMinute ~/ 60,
                        minute: t.reminderMinute % 60,
                      ),
                      onChanged: (v) => d.edit(
                        d.task.copyWith(reminderMinute: v.hour * 60 + v.minute),
                      ),
                    ),
                  ),
              ],
            ),
          ];
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                StreamlineAppBar(
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: StreamlineIconButton(
                    flat: true,
                    icon: const StreamlineIcon(StreamlineIcons.back),
                    semanticLabel: RawWidgetsLocalizations.of(ctx)
                        .backButtonTooltip,
                    onPressed: close,
                  ),
                ),
                Expanded(
                  child: widget.studio.scrolled(
                    (_) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!d.isNew)
                          StreamlineTabBar(
                            semanticLabel: w.taskDetail,
                            tabs: [
                              StreamlineTab(label: w.details),
                              StreamlineTab(
                                label: w.commentsTab(c.thread(t.id).length),
                              ),
                            ],
                            selectedIndex: c.taskView.index,
                            onChanged: (i) => c.showTask(TaskView.values[i]),
                          ),
                        const SizedBox(height: 12),
                        if (commenting)
                          _comments()
                        else
                          for (final (i, field) in fields.indexed) ...[
                            if (i > 0)
                              const SizedBox(height: streamlineFieldSpacing),
                            field,
                          ],
                      ],
                    ),
                    measure: _reading,
                  ),
                ),
                // The page's primary key at its foot: Save, or the field for a
                // comment and its Send.
                _Foot(
                  child: widget.studio.atBodyEnd(
                    measure: _reading,
                    commenting
                        ? _writeComment()
                        : StreamlineTooltip(
                            message: widget.studio.shortcut(
                              LogicalKeyboardKey.keyS,
                            ),
                            child: StreamlineButton.primary(
                              icon: const StreamlineIcon(StreamlineIcons.save),
                              onPressed: d.dirty ? widget.studio.save : null,
                              child: Text(w.save),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// A page's foot: a bar like the top one; [child] places its key.
class _Foot extends StatelessWidget {
  const _Foot({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = StreamlineTheme.of(context).colors;
    // A notice stands above the foot, never over its key. The foot is the
    // bar's enamel, a line engraved along its top.
    return RawToasterKeepClear(
      child: ColoredBox(
        color: c.enamel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StreamlineDivider(),
            Padding(
              padding: EdgeInsets.fromLTRB(
                0,
                10.0,
                0,
                10.0 + MediaQuery.paddingOf(context).bottom.ceilToDouble(),
              ),
              child: child,
            ),
          ],
        ),
      ),
    );
  }
}

/// A control under its label, set as a field's is.
class _Field extends StatelessWidget {
  const _Field({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      StreamlineField(label: label, group: true, child: child);
}
