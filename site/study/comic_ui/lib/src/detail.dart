part of '../stint_comic.dart';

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
  late final title = TextEditingController(text: w.text(c.draft!.task.title)),
      notes = TextEditingController(text: w.text(c.draft!.task.notes));
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return ComicPanel(child: ComicEmptyState(title: Text(w.noComments)));
    }

    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.comicTheme.type.meta,
      ),
      bubble: (_, item) => ComicMessageBubble(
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
      spacing: 8,
      children: [
        Expanded(
          child: ComicTextField(
            controller: text,
            labelText: w.writeComment,
            hintText: w.writeComment,
            showLabel: false,
            nameOnly: true,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        // The kit's act at the end of a reply field, about the one-line
        // field's height: the field starts at one line and grows from there.
        _tip(w.send, ComicSendButton(semanticLabel: w.send, onPressed: send)),
      ],
    ),
  );

  Future<void> close() async {
    if (await studio.mayLeave() && mounted) c.openTask(null);
  }

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> up([String? project]) async {
    if (!await studio.mayLeave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  /// A file's thumbnail, and while it is on its way, the ring over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          ComicMedia(
            semanticLabel: w.text(a.name),
            placeholder: ColoredBox(
              color: context.comicTheme.colors.inset,
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.comicTheme.colors.textSecondary,
                ),
              ),
            ),
          )
        else
          ComicMedia(image: a.picture, semanticLabel: w.text(a.name)),
        if (a.uploading)
          ComicCircularProgressIndicator(value: a.sent, size: 28),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(
    Attachment a,
    List<Attachment> shown, {
    required bool first,
    required bool last,
  }) => _InkRow(
    first: first,
    last: last,
    leading: ExcludeSemantics(child: _thumb(a)),
    title: w.text(a.name),
    subtitle: a.uploading
        ? w.uploading(a.sent)
        : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    trailing: a.uploading
        ? ComicIconButton(
            const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onPressed: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: the well's key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return ComicPanel(
      caption: Text(w.attachments),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (files.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final a in files)
                  _file(
                    a,
                    shown,
                    first: a == files.first,
                    last: a == files.last,
                  ),
              ],
            ),
          // A phone has nothing to let go on a well that says to drop files
          // there: the look's key opens the chooser, under what they're for.
          if (phone)
            FileDropTarget(
              onDrop: (dropped) => c.attach(t.id, dropped),
              builder: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Text(w.attachHelp, style: context.comicTheme.type.small),
                  ComicButton(
                    onPressed: () => c.addFiles(t.id),
                    child: Text(w.addFiles),
                  ),
                ],
              ),
            )
          else
            FileDropTarget(
              onDrop: (dropped) => c.attach(t.id, dropped),
              // The well's own title says to drop files: the help line says
              // what they are for.
              builder: (_, over) => ComicFileUpload(
                labelText: w.addFiles,
                hintText: w.attachHelp,
                onChoose: () => c.addFiles(t.id),
                dragging: over,
              ),
            ),
        ],
      ),
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return ComicPanel(
      child: ComicDescriptionList(
        entries: [
          ComicDescriptionItem(
            Text(w.createdBy),
            Text(c.personName(t.createdBy)),
          ),
          ComicDescriptionItem(Text(w.created), Text(w.stamp(t.created, now))),
          ComicDescriptionItem(
            Text(w.lastEdited),
            Text(w.stamp(t.edited, now)),
          ),
          ComicDescriptionItem(
            Text(w.timeTracked),
            Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
          ),
        ],
      ),
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showComicDialog<void>(
        context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showComicSnackBar(
      context,
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onAction: () => c.restoreAttachment(removed),
    );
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
          final unread = c.unread(d.task.id);
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          // A wide page's foot is only as long as a key, so there the field stands
          // under the thread.
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final t = d.task,
              err = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (p, _) {
              if (!p) close();
            },
            child: ComicScaffold(
              topBar: ComicAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: studio.icon(ComicGlyphs.back, w.back, close),
              ),
              footer: commenting && !wide ? _writeComment() : null,
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 740),
                  child: ComicSections(
                    children: [
                      if (!d.isNew && wide)
                        // A step cannot wrap in Comic's trail, so a long
                        // one is cut short to the row.
                        LayoutBuilder(
                          builder: (_, box) {
                            ComicCrumb crumb(
                              String label, [
                              VoidCallback? go,
                            ]) => ComicCrumb(
                              label,
                              onPressed: go,
                              labelWidget: ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: box.maxWidth - 48,
                                ),
                                child: Text(
                                  label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            );
                            return ComicBreadcrumb([
                              crumb(w.projects, up),
                              crumb(
                                c.projectName(d.original.project),
                                () => up(d.original.project),
                              ),
                              crumb(w.text(d.original.title)),
                            ]);
                          },
                        ),
                      if (!d.isNew)
                        ComicTabBar(
                          semanticLabel: w.taskDetail,
                          selectedIndex: c.taskView.index,
                          onTap: (i) => c.showTask(TaskView.values[i]),
                          // The words that size the tabs; the count of what
                          // is unread is drawn as the look's badge and heard
                          // after the name. Heard words sized the tab too,
                          // and the bar hugged its tabs while a count showed.
                          tabs: [w.details, w.comments],
                          semanticLabels: [
                            w.details,
                            unread == 0
                                ? w.comments
                                : '${w.comments}${w.unreadSuffix(unread)}',
                          ],
                          tabWidgets: [
                            Text(w.details),
                            if (unread == 0)
                              Text(w.comments)
                            else
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  Text(w.comments),
                                  ComicBadge(unread),
                                ],
                              ),
                          ],
                        ),
                      if (commenting) ...[
                        _comments(),
                        if (wide) _writeComment(),
                      ] else ...[
                        ComicPanel(
                          caption: Text(t.id),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 14,
                            children: [
                              _RequiredField(
                                submitted: d.submitted,
                                label: w.title,
                                controller: title,
                                error: err['title'],
                                onChanged: (v) => d.title(v, w.language),
                              ),
                              ComicTextArea(
                                labelText: w.notes,
                                minLines: 4,
                                maxLines:
                                    MediaQuery.textScalerOf(ctx).scale(1) > 1.5
                                    ? 10
                                    : 4,
                                controller: notes,
                                onChanged: (v) => d.notes(v, w.language),
                              ),
                              // One kind of field beside Assignee, which has
                              // to be searchable: Comic's select ends in a
                              // chevron, its combobox in none.
                              ComicCombobox<String>(
                                labelText: w.project,
                                initialValue: c.projectName(t.project),
                                options: [for (final p in projects) p.id],
                                search: _offer(
                                  [for (final p in projects) p.id],
                                  c.projectName,
                                  c.projectName(t.project),
                                ),
                                displayStringForOption: c.projectName,
                                onSelected: (id) =>
                                    d.edit(t.copyWith(project: id)),
                              ),
                              ComicCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                initialValue: c.personName(t.assignee),
                                options: [for (final p in team) p.id],
                                search: _offer(
                                  [for (final p in team) p.id],
                                  c.personName,
                                  c.personName(t.assignee),
                                ),
                                displayStringForOption: c.personName,
                                onSelected: (id) =>
                                    d.edit(t.copyWith(assignee: id)),
                              ),
                            ],
                          ),
                        ),
                        // Each control under its name, set as the card
                        // above sets Title and Notes.
                        ComicPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: 14,
                            children: [
                              ComicFormField(
                                Text(w.due),
                                errorText: err['due'],
                                child: _DateLine(
                                  w: w,
                                  value: d.dueIncomplete ? null : t.due,
                                  fallback: t.due,
                                  onChanged: d.setDue,
                                ),
                              ),
                              ComicFormField(
                                Text(w.estimate),
                                // Its less and more keys, kept at the
                                // count's width: each a stop of its own.
                                group: true,
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: ComicNumberField(
                                    value: t.estimate,
                                    min: 5,
                                    max: 480,
                                    step: 5,
                                    format: w.number,
                                    lessLabel: w.adjust(
                                      w.estimate,
                                      increase: false,
                                    ),
                                    moreLabel: w.adjust(
                                      w.estimate,
                                      increase: true,
                                    ),
                                    onChanged: (v) =>
                                        d.edit(t.copyWith(estimate: v)),
                                  ),
                                ),
                              ),
                              ComicFormField(
                                Text(w.priority),
                                child: ComicSegmentedButton(
                                  semanticLabel: w.priority,
                                  // As wide as the fields above and below it.
                                  expandedInsets: EdgeInsets.zero,
                                  segments: [
                                    for (final p in Priority.values)
                                      ComicButtonSegment(p, w.priorityName(p)),
                                  ],
                                  value: t.priority,
                                  onChanged: (v) =>
                                      d.edit(t.copyWith(priority: v)),
                                ),
                              ),
                              ComicFormField(
                                Text(w.labels),
                                // Each chip keeps its own node: the label
                                // names the group.
                                group: true,
                                child: RawChipGroup(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final l in Label.values)
                                      ComicChip.filter(
                                        Text(w.labelName(l)),
                                        selected: t.labels.contains(l),
                                        onSelected: (_) => d.toggle(l),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        ComicPanel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Each row's words on one edge, its control at
                              // the end: a check row's box leads, so Done is a
                              // switch, as Reminder is.
                              ComicSwitchRow(
                                label: Text(w.done),
                                isFirst: true,
                                value: t.done,
                                onChanged: (v) => d.edit(t.copyWith(done: v)),
                              ),
                              ComicSwitchRow(
                                label: Text(w.reminder),
                                value: t.reminder,
                                onChanged: (v) =>
                                    d.edit(t.copyWith(reminder: v)),
                              ),
                              if (t.reminder)
                                _ClockLine(
                                  label: w.reminderTime,
                                  value: t.reminderMinute,
                                  w: w,
                                  onChanged: (v) =>
                                      d.edit(t.copyWith(reminderMinute: v)),
                                ),
                            ],
                          ),
                        ),
                        if (!d.isNew) ...[
                          _attachments(d.original, phone: !wide),
                          _facts(d.original),
                        ],
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _tip(
                            '${w.save}  ${studio.shortcut(LogicalKeyboardKey.keyS)}',
                            ComicButton.filled(
                              icon: Icon(ComicGlyphs.check),
                              // Nothing to save on an untouched form.
                              onPressed: d.dirty
                                  ? () {
                                      if (c.saveTask()) {
                                        showComicSnackBar(context, w.saved);
                                      }
                                    }
                                  : null,
                              child: Text(w.save),
                            ),
                          ),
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
    required this.w,
    required this.value,
    required this.fallback,
    required this.onChanged,
  });
  final StintWords w;
  final DateTime? value;
  final DateTime fallback;
  final ValueChanged<DateTime?> onChanged;
  // The caps label above stands with the panel's other labels; the select
  // speaks the same name.
  @override
  Widget build(BuildContext ctx) => ComicSelectField(
    semanticLabel: w.due,
    value: w.dueDate(value ?? fallback),
    onPressed: () async {
      final selected = await _pickDay(
        ctx,
        value: value ?? fallback,
        title: w.due,
        cancel: w.cancel,
      );
      if (ctx.mounted && selected != null) {
        onChanged(calendarDay(selected));
      }
    },
  );
}

class _ClockLine extends StatelessWidget {
  const _ClockLine({
    required this.label,
    required this.value,
    required this.w,
    required this.onChanged,
  });
  final String label;
  final int value;
  final StintWords w;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext ctx) => _InkRow(
    title: label,
    subtitle: w.clock(value),
    semanticLabel: '$label, ${w.clock(value)}',
    onPressed: () async {
      var hour = value ~/ 60, minute = value % 60;
      final shared = RawWidgetsLocalizations.of(ctx);
      final chosen = await showComicDialog<int>(
        ctx,
        builder: (dialog) => StatefulBuilder(
          builder: (dialog, set) => ComicDialog(
            title: Text(label),
            content: [
              MergeSemantics(
                child: ComicSelect<int>(
                  labelText: shared.timePickerHourLabel,
                  value: hour,
                  options: [
                    for (var n = 0; n < 24; n++)
                      ComicSelectOption(n, w.number(n)),
                  ],
                  onChanged: (n) => set(() => hour = n),
                ),
              ),
              MergeSemantics(
                child: ComicSelect<int>(
                  labelText: shared.timePickerMinuteLabel,
                  value: minute,
                  options: [
                    for (var n = 0; n < 60; n++)
                      ComicSelectOption(n, w.number(n).padLeft(2, w.number(0))),
                  ],
                  onChanged: (n) => set(() => minute = n),
                ),
              ),
            ],
            actions: [
              ComicButton(
                child: Text(w.cancel),
                onPressed: () => Navigator.pop(dialog),
              ),
              ComicButton.filled(
                child: Text(ComicLocalizations.of(ctx).choose),
                onPressed: () => Navigator.pop(dialog, hour * 60 + minute),
              ),
            ],
          ),
        ),
      );
      if (ctx.mounted && chosen != null) onChanged(chosen);
    },
  );
}

// Keep the field's accessible editing connection intact while correcting a submitted
// error. Chromium replaces Comic's input when its live validation decoration changes.
class _RequiredField extends StatefulWidget {
  const _RequiredField({
    required this.label,
    required this.error,
    required this.onChanged,
    required this.submitted,
    this.controller,
    this.hint,
    this.multiline = false,
  });
  final String label;
  final String? error, hint;
  final TextEditingController? controller;
  final ValueChanged<String> onChanged;
  final bool multiline, submitted;
  @override
  State<_RequiredField> createState() => _RequiredFieldState();
}

class _RequiredFieldState extends State<_RequiredField> {
  late final focus = FocusNode()..addListener(syncError);
  late String? error = widget.error;
  void syncError() {
    if (!focus.hasFocus && error != widget.error) {
      setState(() => error = widget.error);
    }
  }

  @override
  void didUpdateWidget(_RequiredField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.submitted || !focus.hasFocus || widget.error != null) {
      error = widget.error;
    }
  }

  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.multiline
      ? ComicTextArea(
          labelText: widget.label,
          hintText: widget.hint,
          focusNode: focus,
          errorText: error,
          controller: widget.controller,
          onChanged: widget.onChanged,
        )
      : ComicTextField(
          minLines: 1,
          maxLines: MediaQuery.textScalerOf(context).scale(1) > 1.5 ? 3 : 1,
          textInputAction: TextInputAction.done,
          inputFormatters: [FilteringTextInputFormatter.singleLineFormatter],
          labelText: widget.label,
          hintText: widget.hint,
          focusNode: focus,
          errorText: error,
          controller: widget.controller,
          onChanged: widget.onChanged,
        );
}

/// What a task field's list offers: every option while the field holds the
/// one already chosen (Comic's combobox reads its starting words as typed,
/// and would offer that one alone), else the options whose names match.
Iterable<String> Function(String) _offer(
  List<String> ids,
  String Function(String) name,
  String chosen,
) => (query) {
  final words = query.trim().toLowerCase();
  if (words.isEmpty || words == chosen.toLowerCase()) return ids;
  return ids.where((id) => name(id).toLowerCase().contains(words));
};

/// A task's files, one at a time: a swipe, the arrow keys or, on a wide
/// window, the steps at its ends turn to the next; the dots say where it
/// is. A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = context.comicTheme;
    final w = widget.c.words;
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              Icon(
                a.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 40,
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.type.meta,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final w = c.words;
    final files = widget.files;
    final phone = MediaQuery.sizeOf(context).width < 600;
    // The picture's width: the dialog's, unless the window is too short for
    // a frame that wide.
    final width = viewerWidth(context, chrome: 360, inset: 0);
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          void remove() {
            Navigator.pop(ctx);
            widget.onRemove(a);
          }

          void shut() => Navigator.pop(ctx);
          final removeKey = ComicButton(
            icon: const Icon(ComicGlyphs.delete),
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ComicButton.filled(
            onPressed: shut,
            child: Text(w.close),
          );
          return ComicDialog(
            // A file's name is shown as written.
            lettered: false,
            title: Text(w.text(a.name)),
            content: [
              LayoutBuilder(
                builder: (_, box) {
                  // One file to the frame, as tall as the window leaves room
                  // for, on the title's and the keys' edges: no gap at its
                  // end, as a peeking neighbour would need. Where the window
                  // has the room, the frame is the picture's 4 by 3: one
                  // narrower than the frame left navy bars either side, a
                  // second border inside the rim.
                  return ComicCarouselView(
                    controller: pager,
                    semanticLabel: w.attachments,
                    itemWidth: box.maxWidth,
                    height: math.min(box.maxWidth, width) * 3 / 4,
                    style: const ComicStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                    ),
                    children: [for (final f in files) _slide(f)],
                  );
                },
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: ctx.comicTheme.type.meta,
              ),
              if (phone)
                Row(
                  spacing: 8,
                  children: [
                    Expanded(child: removeKey),
                    Expanded(child: closeKey),
                  ],
                ),
            ],
            // A phone's pair stands in the panel's column, each half its width;
            // the action bar would set a row at its keys' own width.
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}
