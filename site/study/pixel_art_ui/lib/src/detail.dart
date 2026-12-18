part of '../stint_pixel_art.dart';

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
    final grid = PixelGrid.of(context);
    if (c.thread(widget.id).isEmpty) {
      return PixelStatusView(
        icon: PixelIcons.comment,
        title: Text(w.noComments),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      gaps: (run: grid.art(2), turn: grid.art(6), day: grid.art(10)),
      day: (ctx, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: PixelTheme.of(ctx).textTheme.caption
            .copyWith(color: PixelTheme.of(ctx).colors.textMuted),
      ),
      bubble: (_, item) => PixelChatBubble(
        side: item.comment.person == 'maya'
            ? PixelChatSide.outgoing
            : PixelChatSide.incoming,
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
      spacing: PixelGrid.of(ctx).art(4),
      children: [
        Expanded(
          child: PixelTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        PixelButton.primary(onPressed: send, child: Text(w.send)),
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
          final grid = PixelGrid.of(ctx);
          final em = widget.studio.em;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final fields = <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PixelBadge(
                label: t.id,
                icon: PixelIcons.hash,
                tone: PixelBadgeTone.neutral,
              ),
            ),
            PixelTextField(
              labelText: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            PixelTextField(
              labelText: w.notes,
              controller: notes,
              minLines: 3,
              maxLines: 7,
              onChanged: (v) => d.notes(v, w.language),
            ),
            LayoutBuilder(
              builder: (ctx, box) {
                // Side by side the pair fills the row, its outer edges on
                // the Title's; stacked, each takes the row.
                final gap = grid.art(5);
                final width = box.maxWidth >= 560 && em < 1.2
                    ? (box.maxWidth - gap) / 2
                    : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: grid.art(6),
                  children: [
                    // Project and Assignee stand side by side, so they are
                    // one kind of field, and the assignee has to be
                    // searchable.
                    SizedBox(
                      width: width,
                      child: PixelCombobox<String>(
                        labelText: w.project,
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
                      child: PixelCombobox<String>(
                        labelText: w.assignee,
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
            PixelDatePicker(
              labelText: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
            PixelNumberField(
              labelText: w.estimate,
              value: t.estimate.toDouble(),
              min: 5,
              max: 480,
              step: 5,
              errorText: errors['estimate'],
              onChanged: (n) {
                if (n != null) d.edit(t.copyWith(estimate: n.round()));
              },
            ),
            PixelField(
              labelText: w.priority,
              mergeSemantics: false,
              child: PixelSegmentedButton<Priority>(
                semanticLabel: w.priority,
                expanded: true,
                value: t.priority,
                options: [
                  for (final p in Priority.values)
                    PixelToggleOption(value: p, label: w.priorityName(p)),
                ],
                onChanged: (p) => d.edit(t.copyWith(priority: p)),
              ),
            ),
            PixelField(
              labelText: w.labels,
              mergeSemantics: false,
              child: RawChipGroup(
                spacing: grid.art(4),
                runSpacing: grid.art(4),
                children: [
                  for (final l in Label.values)
                    PixelChip(
                      label: Text(w.labelName(l)),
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
                    child: PixelListTile(
                      title: Text(w.done),
                      onTap: () => d.edit(t.copyWith(done: !t.done)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PixelCheckbox(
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
                    child: PixelListTile(
                      title: Text(w.reminder),
                      onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PixelSwitch(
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
                    padding: EdgeInsets.all(grid.art(3)),
                    child: PixelTimeField(
                      labelText: w.reminderTime,
                      value: PixelTime(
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
                PixelAppBar(
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: PixelIconButton(
                    flat: true,
                    icon: const PixelIcon(PixelIcons.back),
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
                          PixelTabBar(
                            semanticLabel: w.taskDetail,
                            expand: true,
                            tabs: [
                              PixelTab(label: Text(w.details)),
                              PixelTab(
                                label: Text(
                                  w.commentsTab(c.thread(t.id).length),
                                ),
                              ),
                            ],
                            selectedIndex: c.taskView.index,
                            onChanged: (i) => c.showTask(TaskView.values[i]),
                          ),
                        const PixelGapY(6),
                        if (commenting)
                          _comments()
                        else
                          for (final (i, field) in fields.indexed) ...[
                            if (i > 0) const PixelGapY(6),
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
                  child: commenting
                      ? _writeComment()
                      : PixelTooltip(
                          message: widget.studio.shortcut(
                            LogicalKeyboardKey.keyS,
                          ),
                          child: PixelButton.primary(
                            icon: const PixelIcon(PixelIcons.save),
                            onPressed: d.dirty ? widget.studio.save : null,
                            child: Text(w.save),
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

/// A page's foot: a bar like the top one, its key at the end.
class _Foot extends StatelessWidget {
  const _Foot({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    final grid = PixelGrid.of(context);
    // A notice stands above the foot, never over its key.
    return RawToasterKeepClear(
      child: PixelPaint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
          ..rect(0, 0, canvas.width, 1, c.edge),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            grid.art(4),
            grid.art(4),
            grid.art(4),
            grid.art(4) + grid.ceilExtent(MediaQuery.paddingOf(context).bottom),
          ),
          child: Align(alignment: AlignmentDirectional.centerEnd, child: child),
        ),
      ),
    );
  }
}
