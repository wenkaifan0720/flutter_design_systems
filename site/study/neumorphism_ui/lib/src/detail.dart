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

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> up([String? project]) async {
    if (!await widget.studio.mayLeave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  /// A file's thumbnail, and while it is on its way, how far it has got over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          NeumorphicMedia(
            aspect: 4 / 3,
            semanticLabel: w.text(a.name),
            glyph: Icon(
              a.kind == AttachmentKind.document
                  ? LucideIcons.fileText
                  : LucideIcons.image,
              size: 20,
              color: NeumorphicTheme.of(context).colors.quiet,
            ),
          )
        else
          NeumorphicMedia(
            image: a.picture,
            aspect: 4 / 3,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading)
          NeumorphicCircularProgressIndicator(value: a.sent, size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) {
    final name = w.text(a.name);
    final facts = a.uploading
        ? w.uploading(a.sent)
        : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}';
    return NeumorphicListTile(
      leading: ExcludeSemantics(child: _thumb(a)),
      title: Text(w.fileTitle(a.name), semanticsLabel: name),
      subtitle: Text(facts),
      semanticLabel: '$name, $facts',
      trailing: a.uploading
          ? NeumorphicIconButton(
              const Icon(LucideIcons.x),
              semanticLabel: w.cancelUpload,
              size: 36,
              onPressed: () => c.removeAttachment(a.id),
            )
          : null,
      onPressed: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
    );
  }

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    final drop = FileDropTarget(
      onDrop: (dropped) => c.attach(t.id, dropped),
      // The card names the files; the well says where they go (its own 'Drop
      // files here' where drops are taken) and what for.
      builder: (_, over) => NeumorphicFileUpload(
        buttonLabel: Text(w.addFiles),
        hint: Text(w.attachHelp),
        acceptsDrops: takesDroppedFiles && !phone,
        active: over,
        onPressed: () => c.addFiles(t.id),
      ),
    );
    return NeumorphicCard(
      title: Text(w.attachments),
      gap: 12,
      children: [for (final a in files) _file(a, shown), drop],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return NeumorphicDescriptionList([
      NeumorphicDescription(
        term: Text(w.createdBy),
        details: Text(c.personName(t.createdBy)),
      ),
      NeumorphicDescription(
        term: Text(w.created),
        details: Text(w.stamp(t.created, now)),
      ),
      NeumorphicDescription(
        term: Text(w.lastEdited),
        details: Text(w.stamp(t.edited, now)),
      ),
      NeumorphicDescription(
        term: Text(w.timeTracked),
        details: Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
      ),
    ]);
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showNeumorphicDialog<void>(
        context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showNeumorphicSnackBar(
      widget.studio.notices.forDetail(context),
      message: w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onAction: () => c.restoreAttachment(removed),
    );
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
          final unread = c.unread(draft.task.id);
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
                  if (!draft.isNew && wide)
                    NeumorphicBreadcrumb(
                      crumbs: [
                        NeumorphicCrumb(label: Text(w.projects), onPressed: up),
                        NeumorphicCrumb(
                          label: Text(c.projectName(draft.original.project)),
                          onPressed: () => up(draft.original.project),
                        ),
                        NeumorphicCrumb(
                          label: Text(w.text(draft.original.title)),
                        ),
                      ],
                    ),
                  if (!draft.isNew)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: NeumorphicTabBar(
                        semanticLabel: w.taskDetail,
                        selectedIndex: c.taskView.index,
                        onChanged: (i) => c.showTask(TaskView.values[i]),
                        tabs: [Text(w.details), Text(w.comments)],
                        badges: {
                          1: NeumorphicBadge(
                            unread,
                            semanticLabel: w.unreadCount(unread),
                          ),
                        },
                      ),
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
                        // One row form: each title in the title type on one
                        // start, its control at the end, as the switch row's.
                        NeumorphicSwitchRow.check(
                          label: Text(w.done),
                          value: t.done,
                          onChanged: (v) => draft.edit(t.copyWith(done: v)),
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
                    if (!draft.isNew) ...[
                      _attachments(draft.original, phone: !wide),
                      _facts(draft.original),
                    ],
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
        // The time at the end, where Done's and Reminder's controls stand,
        // in a field's groove with its clock, as the due date's field
        // holds its day: the row is the press, so the groove takes none.
        // The row's figure keeps a share of the row; a groove can't wrap, so
        // at a large text size that leaves it short it scales down to fit.
        trailing: RawTapTargetScope(
          targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: NeumorphicFieldBox(
              minHeight: 36,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  Text(words.clock(minute)),
                  Icon(
                    LucideIcons.clock,
                    size: 14,
                    color: NeumorphicTheme.of(context).colors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
        isFirst: true,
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

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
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
    final theme = NeumorphicTheme.of(context);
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
                color: theme.colors.quiet,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.quiet,
                ),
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
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = NeumorphicTheme.of(context);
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
          // A phone's pair shares the row: each half keeps its words (and the
          // warning mark) on one line with less room at its ends.
          final pairStyle = phone
              ? const NeumorphicStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 12),
                  ),
                )
              : null;
          final removeKey = NeumorphicButton(
            isDestructiveAction: true,
            style: pairStyle,
            wide: phone,
            alignment: AlignmentDirectional.center,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = NeumorphicButton.filled(
            style: pairStyle,
            wide: phone,
            alignment: AlignmentDirectional.center,
            onPressed: shut,
            child: Text(w.close),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                builder: (_, box) => phone
                    ? RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // A phone swipes; the look's dots say where it is, or, when
                        // they cannot all fit, the words do.
                        layoutBuilder: (_, viewport, controls) => Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: viewport,
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              NeumorphicPageDots(
                                semanticLabel: w.attachments,
                                count: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.caption.copyWith(
                                  color: theme.colors.quiet,
                                ),
                              ),
                          ],
                        ),
                      )
                    : NeumorphicCarouselView(
                        controller: pager,
                        // A pointer has no swipe: the steps stand either side of
                        // the dots.
                        stepsBesideDots: true,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        children: [for (final f in files) _slide(f)],
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                // Words to read, so at 4.5:1: the quiet ink is for marks.
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.textSecondary,
                ),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Row(
                    spacing: 8,
                    children: [
                      Expanded(child: removeKey),
                      Expanded(child: closeKey),
                    ],
                  ),
                ),
            ],
          );
          return NeumorphicDialog(
            style: NeumorphicStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(phone ? double.infinity : width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(a.name)),
            content: [
              // The look's dialog gives its content no less than it asks, so the
              // content keeps to the window and scrolls when large text needs it.
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: math.max(
                    160,
                    MediaQuery.sizeOf(context).height -
                        80 -
                        MediaQuery.textScalerOf(context).scale(184),
                  ),
                ),
                child: SingleChildScrollView(child: body),
              ),
            ],
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}
