part of '../stint_gloss.dart';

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
      return GlossStateView(
        state: GlossState.empty,
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = GlossTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) =>
          Text(name, textAlign: TextAlign.center, style: theme.textTheme.label),
      bubble: (_, item) => GlossMessageBubble(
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
      spacing: GlossSpacing.small,
      children: [
        Expanded(
          child: GlossTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        // In the middle of a one-line field, and by its last line as it
        // grows.
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: RawControlBox.grownHeight(
              context,
              GlossTheme.of(context).controlHeight,
              GlossTheme.of(context).textTheme.body,
            ),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: GlossIconButton(
              icon: const Icon(LucideIcons.arrowUp),
              tooltip: w.send,
              onPressed: send,
            ),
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

  /// The Comments tab's name, with the count of what is unread after it.
  Widget _commentsTab(int unread) => unread == 0
      ? Text(w.comments)
      : Text.rich(
          TextSpan(
            children: [
              TextSpan(text: w.comments),
              BadgeSpan(
                semanticsLabel: w.unreadSuffix(unread),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: GlossBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, the spinner over it.
  Widget _thumb(Attachment a) => SizedBox.square(
    // Large enough to make the picture out, as a file browser's row shows it.
    dimension: 40,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          GlossSurface(
            decoration: GlossSurfaceDecoration.well(
              GlossTheme.of(context).colors,
              radius: 8,
            ),
            child: Center(
              child: Icon(
                a.kind == AttachmentKind.document
                    ? LucideIcons.fileText
                    : LucideIcons.image,
                size: 20,
                color: GlossTheme.of(context).colors.textSecondary,
              ),
            ),
          )
        else
          GlossMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            aspectRatio: 1,
            radius: 8,
          ),
        if (a.uploading) const GlossSpinner(size: 20),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => GlossListTile(
    leadingSize: 40,
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    showChevron: !a.uploading,
    trailing: a.uploading
        ? GlossIconButton(
            icon: const Icon(LucideIcons.x),
            tooltip: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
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
      spacing: 6,
      children: [
        GlossFieldLabel(w.attachments),
        if (files.isNotEmpty) ...[
          GlossWell(children: [for (final a in files) _file(a, shown)]),
          // The list and the place to add more are two things, a gap
          // between them as between the page's other parts.
          const SizedBox(height: GlossSpacing.small),
        ],
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => GlossFileDrop(
            dragging: over,
            hintText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
            chooseLabel: w.addFiles,
            onChoose: () => c.addFiles(t.id),
          ),
        ),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return GlossDescriptionList(
      entries: [
        GlossDescription(Text(w.createdBy), Text(c.personName(t.createdBy))),
        GlossDescription(Text(w.created), Text(w.stamp(t.created, now))),
        GlossDescription(Text(w.lastEdited), Text(w.stamp(t.edited, now))),
        GlossDescription(
          Text(w.timeTracked),
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showGlossDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showGlossToast(
      widget.studio.notices.forDetail(context),
      Text(w.fileRemoved(w.text(a.name))),
      actionLabel: Text(w.undo),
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
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: GlossScreen(
              topBar: GlossTopBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : GlossTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: GlossButton.filled(
                        icon: const Icon(LucideIcons.check, size: 16),
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  if (!d.isNew && wide)
                    GlossBreadcrumb(
                      crumbs: [
                        GlossCrumb(Text(w.projects), onPressed: up),
                        GlossCrumb(
                          Text(c.projectName(d.original.project)),
                          onPressed: () => up(d.original.project),
                        ),
                        GlossCrumb(Text(w.text(d.original.title))),
                      ],
                    ),
                  if (!d.isNew)
                    GlossTabBar(
                      selectedIndex: c.taskView.index,
                      onTap: (i) => c.showTask(TaskView.values[i]),
                      tabs: [Text(w.details), _commentsTab(unread)],
                    ),
                  if (commenting) ...[
                    _comments(),
                    if (wide) _writeComment(),
                  ] else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: GlossTag(Text(t.id)),
                    ),
                    GlossTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    GlossTextArea(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 7,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    LayoutBuilder(
                      builder: (ctx, box) {
                        final phone = MediaQuery.sizeOf(ctx).width < 600;
                        final columns =
                            box.maxWidth >= 600 &&
                            MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                        // Side by side the pair fills the row, its outer
                        // edges on the Title's and the Due date's; alone a
                        // field keeps Gloss's select measure.
                        final width = phone
                            ? box.maxWidth
                            : columns
                            ? (box.maxWidth - 16) / 2
                            : box.maxWidth.clamp(0.0, 320.0);
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            // Project and Assignee stand side by side, so
                            // they are one kind of field: Gloss's select ends
                            // in a pearl bead and its combobox in a bare
                            // chevron, and the assignee has to be searchable.
                            SizedBox(
                              width: width,
                              child: GlossCombobox<String>(
                                labelText: w.project,
                                value: t.project,
                                options: [for (final p in projects) p.id],
                                displayStringForOption: c.projectName,
                                requireSelection: true,
                                errorText: errors['project'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: GlossCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                value: t.assignee,
                                options: [for (final p in team) p.id],
                                displayStringForOption: c.personName,
                                requireSelection: true,
                                errorText: errors['assignee'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    GlossDatePicker(
                      labelText: w.due,
                      value: t.due,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040, 12, 31),
                      currentDate: studyToday,
                      errorText: errors['due'],
                      onChanged: d.setDue,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 4,
                      children: [
                        GlossFieldLabel(w.estimate),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: GlossStepper(
                            value: t.estimate.clamp(5, 480),
                            min: 5,
                            max: 480,
                            step: 5,
                            semanticLabel: w.estimate,
                            format: w.number,
                            onChanged: (n) => d.edit(t.copyWith(estimate: n)),
                          ),
                        ),
                        if (errors['estimate'] case final error?)
                          GlossFieldMessage(errorText: error),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        GlossFieldLabel(w.priority),
                        GlossSegmentedButton(
                          semanticLabel: w.priority,
                          expanded: true,
                          selected: t.priority,
                          segments: [
                            for (final p in Priority.values)
                              GlossSegment(
                                value: p,
                                label: Text(w.priorityName(p)),
                              ),
                          ],
                          onChanged: (p) => d.edit(t.copyWith(priority: p)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        GlossFieldLabel(w.labels),
                        RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              GlossChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ],
                    ),
                    GlossWell(
                      dividerIndent: 0,
                      children: [
                        GlossListTile(
                          title: Text(w.done),
                          trailing: GlossCheckbox(
                            semanticLabel: w.done,
                            value: t.done,
                            onChanged: (v) =>
                                d.edit(t.copyWith(done: v ?? false)),
                          ),
                        ),
                        GlossListTile(
                          title: Text(w.reminder),
                          trailing: GlossSwitch(
                            semanticLabel: w.reminder,
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          _ClockRow(
                            words: w,
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            onChanged: (v) =>
                                d.edit(d.task.copyWith(reminderMinute: v)),
                          ),
                      ],
                    ),
                    if (!d.isNew) ...[
                      _attachments(d.original, phone: !wide),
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

class _ClockRow extends StatelessWidget {
  const _ClockRow({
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
  Widget build(BuildContext context) => GlossListTile(
    title: Text(label),
    subtitle: largeText(context) ? Text(words.clock(minute)) : null,
    onTap: () async {
      var chosen = GlossTime(hour: minute ~/ 60, minute: minute % 60);
      final result = await showGlossSheet<GlossTime>(
        context: context,
        title: Text(label),
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, change) => Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              GlossTimePicker(
                value: chosen,
                onChanged: (v) => change(() => chosen = v),
                minuteInterval: 1,
                semanticLabel: label,
              ),
              GlossButton.filled(
                child: Text(words.apply),
                onPressed: () => Navigator.pop(ctx, chosen),
              ),
            ],
          ),
        ),
      );
      if (result != null && context.mounted) {
        onChanged(result.hour * 60 + result.minute);
      }
    },
    value: largeText(context) ? null : Text(words.clock(minute)),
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
    final theme = GlossTheme.of(context);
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
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.textSecondary,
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
    final corner = GlossTheme.of(context).shapeScheme.corners
        .radius(RawCorner.large);
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = GlossTheme.of(context);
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
          final removeKey = GlossButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = GlossButton.filled(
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
                            // Framed as the look's carousel frames it on a
                            // desktop: a rounded well, the picture inside.
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: GlossSurface(
                                decoration: GlossSurfaceDecoration.well(
                                  theme.colors,
                                  radius: corner,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    GlossMetrics.frameBorderWidth,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      corner - GlossMetrics.frameBorderWidth,
                                    ),
                                    child: viewport,
                                  ),
                                ),
                              ),
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              GlossPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.caption.copyWith(
                                  color: theme.colors.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      )
                    : Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth:
                                math.min(box.maxWidth, width) * 3 / 4 * 4 / 3,
                          ),
                          child: GlossCarousel(
                            controller: pager,
                            itemCount: files.length,
                            aspectRatio: 4 / 3,
                            semanticLabel: w.attachments,
                            itemBuilder: (_, i) => _slide(files[i]),
                          ),
                        ),
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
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
          return GlossDialog(
            // On a desktop the picture is shown large: the dialog stands as
            // wide as the picture and its margins.
            style: phone
                ? null
                : GlossStyle(
                    maximumSize: WidgetStatePropertyAll(
                      Size(width + 2 * GlossSpacing.large, double.infinity),
                    ),
                  ),
            title: Text(w.text(a.name)), // The look's dialog gives its content no less than it asks, so the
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
            actions: phone
                ? const []
                : [
                    GlossDialogAction(
                      isDestructiveAction: true,
                      onPressed: remove,
                      label: Text(w.removeFile),
                    ),
                    GlossDialogAction(
                      isDefaultAction: true,
                      onPressed: shut,
                      label: Text(w.close),
                    ),
                  ],
          );
        },
      ),
    );
  }
}
