part of '../stint_polariscope.dart';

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
      return PolariscopeStatusView(
        icon: const PolariscopeIcon(PolariscopeIcons.comment),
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
        style: PolariscopeTheme.of(ctx).textTheme.caption
            .copyWith(color: PolariscopeTheme.of(ctx).colors.inkSoft),
      ),
      bubble: (_, item) => PolariscopeChatBubble(
        side: item.comment.person == 'maya'
            ? PolariscopeChatSide.outgoing
            : PolariscopeChatSide.incoming,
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
          child: PolariscopeTextField(
            controller: text,
            hintText: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        PolariscopeButton.primary(onPressed: send, child: Text(w.send)),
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
              child: PolariscopeBadge(
                label: t.id,
                tone: PolariscopeTone.neutral,
              ),
            ),
            PolariscopeTextField(
              label: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            PolariscopeTextField(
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
                  runSpacing: 12.0,
                  children: [
                    // Project and Assignee stand side by side, so they are
                    // one kind of field, and the assignee has to be
                    // searchable.
                    SizedBox(
                      width: width,
                      child: PolariscopeCombobox<String>(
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
                      child: PolariscopeCombobox<String>(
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
            PolariscopeDatePicker(
              label: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
            PolariscopeNumberField(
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
              child: PolariscopeSegmentedButton<Priority>(
                semanticLabel: w.priority,
                expanded: true,
                value: t.priority,
                options: [
                  for (final p in Priority.values)
                    PolariscopeToggleOption(value: p, label: w.priorityName(p)),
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
                    PolariscopeChip(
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
                    child: PolariscopeListTile(
                      title: Text(w.done),
                      onTap: () => d.edit(t.copyWith(done: !t.done)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PolariscopeCheckbox(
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
                    child: PolariscopeListTile(
                      title: Text(w.reminder),
                      onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PolariscopeSwitch(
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
                    child: PolariscopeTimeField(
                      label: w.reminderTime,
                      value: PolariscopeTimeOfDay(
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
                PolariscopeAppBar(
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: PolariscopeIconButton(
                    flat: true,
                    icon: const PolariscopeIcon(PolariscopeIcons.back),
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
                          PolariscopeTabBar(
                            semanticLabel: w.taskDetail,
                            tabs: [
                              PolariscopeTab(label: w.details),
                              PolariscopeTab(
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
                            if (i > 0) const SizedBox(height: 12),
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
                        : PolariscopeTooltip(
                            message: widget.studio.shortcut(
                              LogicalKeyboardKey.keyS,
                            ),
                            child: PolariscopeButton.primary(
                              icon: const PolariscopeIcon(
                                PolariscopeIcons.save,
                              ),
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
    final c = PolariscopeTheme.of(context).colors;
    // A notice stands above the foot, never over its key.
    return RawToasterKeepClear(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.stage,
          border: Border(top: BorderSide(color: c.rule)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            0,
            8.0,
            0,
            8.0 + MediaQuery.paddingOf(context).bottom.ceilToDouble(),
          ),
          child: child,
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
      PolariscopeField(labelText: label, child: child);
}
