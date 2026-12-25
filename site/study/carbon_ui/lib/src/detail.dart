part of '../stint_carbon.dart';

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
      return CarbonStatusView(
        status: CarbonStatus.empty,
        icon: const Icon(CarbonIcons.chat),
        title: Text(w.noComments),
      );
    }
    final theme = CarbonTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.label01.copyWith(
          color: theme.colors.textSecondary,
        ),
      ),
      bubble: (_, item) => CarbonMessageBubble(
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
      spacing: CarbonSpacing.spacing03,
      children: [
        Expanded(
          child: CarbonTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        CarbonIconButton(
          icon: const Icon(CarbonIcons.send),
          semanticLabel: w.send,
          onPressed: send,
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

  /// A file's thumbnail: its picture, the frame's picture glyph for a photo
  /// the app cannot show, a document's glyph for a document.
  Widget _thumb(Attachment a) {
    final theme = CarbonTheme.of(context);
    return SizedBox(
      width: 64,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // A document sits in the same frame as a picture, its own glyph
          // in place of the frame's.
          CarbonMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            style: a.kind == AttachmentKind.document
                ? const CarbonStyle(
                    iconColor: WidgetStatePropertyAll(Color(0x00000000)),
                  )
                : null,
          ),
          if (a.kind == AttachmentKind.document && !a.uploading)
            Icon(
              CarbonIcons.document,
              size: 20,
              color: theme.colors.textSecondary,
            ),
          if (a.uploading) CarbonSpinner(value: a.sent, size: 24),
        ],
      ),
    );
  }

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => CarbonListTile(
    // The row's thumbnail stands on the section's edge, with the label,
    // the well and the facts.
    style: const CarbonStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(
          end: CarbonSpacing.spacing05,
          top: 14,
          bottom: 14,
        ),
      ),
    ),
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? CarbonIconButton(
            icon: const Icon(CarbonIcons.close),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    showChevron: !a.uploading,
    onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CarbonSpacing.spacing03,
      children: [
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => CarbonFileUpload(
            dragging: over,
            labelText: w.attachments,
            helperText: takesDroppedFiles && !phone
                ? w.dropFiles
                : w.attachHelp,
            buttonLabel: Text(w.addFiles),
            onPressed: () => c.addFiles(t.id),
          ),
        ),
        for (final a in files) _file(a, shown),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return CarbonDescriptionList(
      entries: [
        CarbonDescription(w.createdBy, c.personName(t.createdBy)),
        CarbonDescription(w.created, w.stamp(t.created, now)),
        CarbonDescription(w.lastEdited, w.stamp(t.edited, now)),
        CarbonDescription(
          w.timeTracked,
          tracked == 0 ? w.noTimeYet : w.duration(tracked),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showCarbonDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showCarbonToast(
      widget.studio.notices.forDetail(context),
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
          final phone = MediaQuery.sizeOf(ctx).width < 600;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          // A control under its label, its error under it.
          Widget labelled(String label, Widget control, {String? error}) =>
              CarbonField(labelText: label, errorText: error, child: control);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: CarbonScreen(
              topBar: CarbonAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              maxWidth: _formWidth,
              // Save is the page's primary key, at its foot.
              footer: commenting
                  ? _writeComment()
                  : CarbonTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: StintFit(
                        names: [w.save],
                        letters: 13,
                        child: CarbonButton.primary(
                          icon: const Icon(CarbonIcons.checkmark),
                          onPressed: d.dirty ? widget.studio.save : null,
                          child: Text(w.save),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CarbonSpacing.spacing06,
                children: [
                  if (!d.isNew && !phone)
                    CarbonBreadcrumb(
                      crumbs: [
                        CarbonCrumb(label: w.projects, onPressed: up),
                        CarbonCrumb(
                          label: c.projectName(d.original.project),
                          onPressed: () => up(d.original.project),
                        ),
                        CarbonCrumb(label: w.text(d.original.title)),
                      ],
                      trailingSlash: false,
                    ),
                  if (!d.isNew)
                    CarbonTabBar<TaskView>(
                      semanticLabel: w.taskDetail,
                      value: c.taskView,
                      onChanged: c.showTask,
                      tabs: [
                        CarbonSegment(
                          value: TaskView.details,
                          label: w.details,
                        ),
                        // A tab's words are plain: the count of what is
                        // unread stands before them.
                        CarbonSegment(
                          value: TaskView.comments,
                          label: w.comments,
                          icon: unread == 0 ? null : CarbonBadge(count: unread),
                          semanticLabel: unread == 0
                              ? null
                              : '${w.comments}${w.unreadSuffix(unread)}',
                        ),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonTag(label: Text(t.id)),
                    ),
                    CarbonTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    CarbonTextField(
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
                            ? (box.maxWidth - CarbonSpacing.spacing05) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: CarbonSpacing.spacing05,
                          runSpacing: CarbonSpacing.spacing06,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: CarbonCombobox<String>(
                                labelText: w.project,
                                errorText: errors['project'],
                                value: t.project,
                                options: [for (final p in projects) p.id],
                                displayStringForOption: c.projectName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: CarbonCombobox<String>(
                                labelText: w.assignee,
                                errorText: errors['assignee'],
                                hintText: w.selectPerson,
                                value: t.assignee,
                                options: [for (final p in team) p.id],
                                displayStringForOption: c.personName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    CarbonDatePicker(
                      currentDate: studyToday,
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
                          child: CarbonNumberField(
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
                      CarbonSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        selected: {t.priority},
                        segments: [
                          for (final p in Priority.values)
                            CarbonSegment(value: p, label: w.priorityName(p)),
                        ],
                        onSelectionChanged: (p) =>
                            d.edit(t.copyWith(priority: p.first)),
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
                              CarbonChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // Carbon's form: a checkbox with its words, a toggle under
                    // its label, the time field under the toggle while on.
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonCheckbox(
                        label: Text(w.done),
                        value: t.done,
                        onChanged: (v) => d.edit(t.copyWith(done: v ?? false)),
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: CarbonSwitch(
                        labelText: w.reminder,
                        value: t.reminder,
                        onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                      ),
                    ),
                    if (t.reminder)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: CarbonTimeField(
                          labelText: w.reminderTime,
                          value: CarbonTime(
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
                    if (!d.isNew) ...[
                      _attachments(d.original, phone: phone),
                      _facts(d.original),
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

/// The widest the task's form stands: Carbon's `md` breakpoint.
const double _formWidth = 672;

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// under them turn to the next, the dots say where it is. A file there is
/// no picture of shows what it is.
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
    final theme = CarbonTheme.of(context);
    final w = widget.c.words;
    if (a.picture != null) {
      return CarbonMedia(
        image: a.picture,
        semanticLabel: w.text(a.name),
        fit: BoxFit.contain,
      );
    }
    return Semantics(
      label: w.text(a.name),
      child: ColoredBox(
        color: theme.colors.layer01,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: CarbonSpacing.spacing03,
            children: [
              Icon(
                a.kind == AttachmentKind.document
                    ? CarbonIcons.document
                    : CarbonIcons.image,
                size: 40,
                color: theme.colors.iconSecondary,
              ),
              Text('${fileType(a)}${w.dot}${w.noPreview}'),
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
    // Carbon's modal sets its own width; the picture keeps to what fits
    // the window's height.
    final width = viewerWidth(context, chrome: 300, inset: 32, widest: 960);
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          return CarbonDialog(
            size: CarbonModalSize.md,
            label: Text(w.fileOf(pager.page + 1, files.length)),
            title: Text(w.text(a.name)),
            onClose: () => Navigator.pop(ctx),
            content: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: CarbonSpacing.spacing04,
                  children: [
                    CarbonCarousel(
                      controller: pager,
                      itemCount: files.length,
                      aspectRatio: 4 / 3,
                      semanticLabel: w.attachments,
                      itemBuilder: (_, i) => _slide(files[i]),
                    ),
                    Text(
                      '${w.fileSize(a.size)}${w.dot}'
                      '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                      style: CarbonTheme.of(ctx).textTheme.helperText01,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              CarbonButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(w.close),
              ),
              CarbonButton.primary(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onRemove(a);
                },
                child: Text(w.removeFile),
              ),
            ],
          );
        },
      ),
    );
  }
}
