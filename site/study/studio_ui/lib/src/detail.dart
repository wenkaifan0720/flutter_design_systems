part of '../stint_studio.dart';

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
      return StudioStatusView(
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
        style: widget.studio.rack.textTheme.caption.copyWith(
          color: widget.studio.rack.colors.legendMuted,
        ),
      ),
      bubble: (_, item) => StudioMessageBubble(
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
      spacing: 10,
      children: [
        Expanded(
          child: StudioTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        StudioIconButton(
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

  /// The Comments tab's name, with the count of what is unread lit beside
  /// it; the tab bar names the tab from its words, so the count is in them
  /// too.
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
                  child: StudioBadge(count: unread),
                ),
              ),
            ],
          ),
        );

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
          AspectRatio(
            aspectRatio: 4 / 3,
            child: StudioSurface(
              decoration: StudioTheme.of(context).colors.recessDecoration
                  .copyWith(radius: StudioTheme.of(context).radiusDisplay),
              child: Padding(
                padding: const EdgeInsets.all(StudioMetrics.recessInset - 1),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(
                    StudioTheme.of(context).radiusDisplay -
                        StudioMetrics.recessInset +
                        1,
                  ),
                  child: ColoredBox(
                    color: StudioTheme.of(context).colors.readout,
                    child: Center(
                      child: Icon(
                        a.kind == AttachmentKind.document
                            ? LucideIcons.fileText
                            : LucideIcons.image,
                        size: 20,
                        color: StudioTheme.of(context).colors.legendMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          )
        else
          StudioMedia(
            image: a.picture,
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading) const StudioSpinner(size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => StudioListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? StudioIconButton(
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
    final drop = FileDropTarget(
      onDrop: (dropped) => c.attach(t.id, dropped),
      builder: (_, over) => StudioFileDrop(
        labelText: w.attachments,
        hintText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        chooseLabel: w.addFiles,
        onChoose: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: StudioSpacing.regular,
      children: [
        drop,
        if (files.isNotEmpty)
          StudioListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return StudioDescriptionList(
      entries: [
        StudioDescription(Text(w.createdBy), Text(c.personName(t.createdBy))),
        StudioDescription(Text(w.created), Text(w.stamp(t.created, now))),
        StudioDescription(Text(w.lastEdited), Text(w.stamp(t.edited, now))),
        StudioDescription(
          Text(w.timeTracked),
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showStudioDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showStudioToast(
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
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          // A wide footer holds one button's width: the comment field stands
          // under the thread there instead.
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final t = d.task,
              err = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: StudioScreen(
              topBar: StudioAppBar(
                automaticallyImplyLeading: false,
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: StudioIconButton(
                  icon: const Icon(LucideIcons.chevronLeftDir),
                  tooltip: w.back,
                  onPressed: close,
                ),
              ),
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : StudioTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: StudioButton.lit(
                        Text(w.save),
                        icon: const Icon(LucideIcons.check),
                        onPressed: d.dirty ? widget.studio.save : null,
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  if (!d.isNew && wide)
                    StudioBreadcrumb(
                      crumbs: [
                        StudioCrumb(Text(w.projects), onPressed: up),
                        StudioCrumb(
                          Text(c.projectName(d.original.project)),
                          onPressed: () => up(d.original.project),
                        ),
                        StudioCrumb(Text(w.text(d.original.title))),
                      ],
                    ),
                  if (!d.isNew)
                    StudioTabBar(
                      selectedIndex: c.taskView.index,
                      onChanged: (i) => c.showTask(TaskView.values[i]),
                      tabs: [Text(w.details), _commentsTab(unread)],
                    ),
                  if (commenting) ...[
                    _comments(),
                    if (wide) _writeComment(),
                  ] else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: StudioReadout(t.id),
                    ),
                    StudioTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: err['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    StudioTextField(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 5,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    StudioCombobox<String>(
                      labelText: w.project,
                      options: [for (final p in projects) p.id],
                      labelOf: c.projectName,
                      value: t.project,
                      requireSelection: true,
                      errorText: err['project'],
                      onSelected: (p) => d.edit(t.copyWith(project: p)),
                    ),
                    StudioCombobox<String>(
                      labelText: w.assignee,
                      hintText: w.selectPerson,
                      emptyText: w.noPeople,
                      options: [for (final p in team) p.id],
                      labelOf: c.personName,
                      value: t.assignee,
                      errorText: err['assignee'],
                      onSelected: (p) => d.edit(t.copyWith(assignee: p)),
                    ),
                    StudioDatePicker(
                      labelText: w.due,
                      value: t.due,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040, 12, 31),
                      currentDate: studyToday,
                      errorText: err['due'],
                      onChanged: d.setDue,
                    ),
                    StudioFormField(
                      labelText: w.estimate,
                      errorText: err['estimate'],
                      mergeSemantics: false,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: StudioStepper(
                          value: t.estimate.clamp(5, 480),
                          min: 5,
                          max: 480,
                          step: 5,
                          semanticLabel: w.estimate,
                          decreaseLabel: w.adjust(w.estimate, increase: false),
                          increaseLabel: w.adjust(w.estimate, increase: true),
                          onChanged: (v) => d.edit(t.copyWith(estimate: v)),
                        ),
                      ),
                    ),
                    StudioFormField(
                      labelText: w.priority,
                      mergeSemantics: false,
                      child: _PriorityBank(
                        words: w,
                        value: t.priority,
                        change: (p) => d.edit(t.copyWith(priority: p)),
                      ),
                    ),
                    StudioFormField(
                      labelText: w.labels,
                      mergeSemantics: false,
                      child: RawChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in Label.values)
                            StudioChip(
                              label: Text(w.labelName(l)),
                              selected: t.labels.contains(l),
                              onSelected: (_) => d.toggle(l),
                            ),
                        ],
                      ),
                    ),
                    // Rows touching on one pane, parted by the kit's rules,
                    // so each title and its control stand in their row's
                    // middle and the rows one pitch apart.
                    StudioListGroup(
                      children: [
                        StudioListTile.check(
                          title: Text(w.done),
                          value: t.done,
                          onChanged: (v) => d.edit(t.copyWith(done: v)),
                        ),
                        StudioListTile.toggle(
                          title: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          _ClockSetting(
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
  Widget build(BuildContext context) => StudioListTile(
    title: Text(label),
    trailingText: Text(words.clock(minute)),
    semanticLabel: '$label, ${words.clock(minute)}',
    onTap: () async {
      var time = StudioTime(hour: minute ~/ 60, minute: minute % 60);
      final chosen = await showStudioDialog<int>(
        context: context,
        builder: (sheet) => StatefulBuilder(
          builder: (_, change) => StudioDialog(
            title: Text(label),
            content: Center(
              child: StudioTimePicker(
                value: time,
                minuteInterval: 1,
                semanticLabel: label,
                onChanged: (v) => change(() => time = v),
              ),
            ),
            actions: [
              StudioButton.text(
                Text(words.cancel),
                onPressed: () => Navigator.pop(sheet),
              ),
              StudioButton.lit(
                Text(words.apply),
                onPressed: () =>
                    Navigator.pop(sheet, time.hour * 60 + time.minute),
              ),
            ],
          ),
        ),
      );
      if (context.mounted && chosen != null) onChanged(chosen);
    },
  );
}

class _PriorityBank extends StatelessWidget {
  const _PriorityBank({
    required this.words,
    required this.value,
    required this.change,
  });
  final StintWords words;
  final Priority value;
  final ValueChanged<Priority> change;
  @override
  Widget build(BuildContext context) => StudioSegmentedButton<Priority>(
    semanticLabel: words.priority,
    value: value,
    expand: true,
    segments: [
      for (final p in Priority.values)
        StudioSegment(value: p, label: Text(words.priorityName(p))),
    ],
    onChanged: change,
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
    final theme = StudioTheme.of(context);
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
                color: StudioTheme.of(context).colors.legendMuted,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.caption.copyWith(
                  color: theme.colors.legendMuted,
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
    final theme = StudioTheme.of(context);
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
                              StudioPageDots(
                                count: controls.count,
                                index: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.caption.copyWith(
                                  color: theme.colors.legendMuted,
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
                          child: StudioCarousel(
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
                  color: theme.colors.legendMuted,
                ),
              ),
            ],
          );
          // Studio's dialog shares the row between its keys on a phone.
          return StudioDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, the dialog's margin either side.
            style: phone
                ? null
                : StudioStyle(
                    maximumSize: WidgetStatePropertyAll(
                      Size(width + 2 * StudioSpacing.large, double.infinity),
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
            actions: [
              StudioButton(
                Text(w.removeFile),
                isDestructiveAction: true,
                onPressed: remove,
              ),
              StudioButton.lit(Text(w.close), onPressed: shut),
            ],
          );
        },
      ),
    );
  }
}
