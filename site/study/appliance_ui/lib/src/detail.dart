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
        // A file with no picture shows its kind's glyph in the window a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          ApplianceMedia(
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
            placeholder: Icon(
              a.kind == AttachmentKind.document
                  ? LucideIcons.fileText
                  : LucideIcons.image,
              size: 20,
              color: ApplianceTheme.of(context).colors.textMuted,
            ),
          )
        else
          ApplianceMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
          ),
        if (a.uploading) ApplianceProgressRing(value: a.sent, size: 28),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => ApplianceListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    showChevron: !a.uploading,
    trailing: a.uploading
        ? ApplianceIconButton(
            icon: const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it, the zone
  /// lighting while they are held over it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ApplianceListGroup(
          header: Text(w.attachments),
          children: [for (final a in files) _file(a, shown)],
        ),
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => ApplianceDropZone(
            label: Text(
              takesDroppedFiles && !phone ? w.dropFiles : w.attachments,
            ),
            hint: Text(w.attachHelp),
            buttonLabel: w.addFiles,
            active: over,
            onPressed: () => c.addFiles(t.id),
          ),
        ),
      ],
    );
  }

  /// The task's facts, to look up rather than edit, on the section
  /// headers' inset.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ApplianceSpacing.regular,
      ),
      child: ApplianceDescriptionList(
        items: [
          (w.createdBy, c.personName(t.createdBy)),
          (w.created, w.stamp(t.created, now)),
          (w.lastEdited, w.stamp(t.edited, now)),
          (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ],
      ),
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showApplianceDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showApplianceToast(
      studio.notices.forDetail(context),
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onAction: () => c.restoreAttachment(removed),
    );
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
          final t = draft.task, unread = c.unread(draft.task.id);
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
                  if (!draft.isNew && wide)
                    ApplianceBreadcrumb(
                      semanticLabel: w.breadcrumb,
                      crumbs: [
                        ApplianceCrumb(Text(w.projects), onPressed: up),
                        ApplianceCrumb(
                          Text(c.projectName(draft.original.project)),
                          onPressed: () => up(draft.original.project),
                        ),
                        ApplianceCrumb(Text(w.text(draft.original.title))),
                      ],
                    ),
                  if (!draft.isNew)
                    // The count of what is unread lights in its window beside
                    // Comments.
                    StintFit(
                      names: [w.details, w.comments],
                      letters: 8,
                      child: ApplianceTabBar(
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
                            label: Text(w.comments),
                            badge: unread == 0
                                ? null
                                : ApplianceBadge(Text(w.number(unread))),
                            semanticLabel: unread == 0
                                ? null
                                : '${w.comments}${w.unreadSuffix(unread)}',
                          ),
                        ],
                      ),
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
                            // Its keys stand 2 higher in their boxes than a
                            // field's well: 2 more keeps the label's 12.
                            child: _UnderLabel(
                              lift: 2,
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
                          ),
                          // Each label stands over its control as a field's
                          // does, 12 over what it names.
                          ApplianceField(
                            labelText: w.priority,
                            child: ApplianceSegmentedButton(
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
                          ),
                          ApplianceField(
                            labelText: w.labels,
                            child: _UnderLabel(
                              lift: 2,
                              child: RawChipGroup(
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
                            ),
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
                    if (!draft.isNew) ...[
                      _attachments(draft.original, phone: !wide),
                      _facts(draft.original),
                    ],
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
    children: [
      ApplianceFieldLabel(Text(label)),
      // The look's dial keeps its size; on a phone in large text it is
      // drawn a little smaller rather than past the panel's edge.
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: ApplianceTimePicker(
          semanticLabel: label,
          value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
          onChanged: (v) => onChanged(v.hour * 60 + v.minute),
        ),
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
  Widget build(BuildContext context) => ApplianceDateField(
    labelText: words.due,
    value: draft.task.due,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: draft.setDue,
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
    final theme = ApplianceTheme.of(context);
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
                color: theme.colors.textMuted,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.secondary,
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
    final theme = ApplianceTheme.of(context);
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
          final removeKey = ApplianceButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ApplianceButton.filled(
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
                              AppliancePageDots(
                                count: controls.count,
                                index: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.secondary,
                              ),
                          ],
                        ),
                      )
                    : ApplianceCarousel(
                        controller: pager,
                        itemCount: files.length,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.secondary,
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
          return ApplianceDialog(
            style: RawStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(phone ? double.infinity : width + 48, double.infinity),
              ),
            ),
            title: Text(w.text(a.name)),
            // The look's dialog gives its content no less than it asks, so the
            // content keeps to the window and scrolls when large text needs it.
            content: ConstrainedBox(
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
            actions: phone ? const [] : [removeKey, closeKey],
          );
        },
      ),
    );
  }
}

/// [child] [lift] lower under a field's label: a control that stands higher
/// in its box than a field's well keeps the label's gap.
class _UnderLabel extends StatelessWidget {
  const _UnderLabel({required this.lift, required this.child});

  final double lift;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: lift),
    child: child,
  );
}
