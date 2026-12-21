part of '../stint_brutal.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _StudioState studio;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.studio.c;
  late final title = TextEditingController(
    text: c.words.text(c.draft!.task.title),
  );
  late final notes = TextEditingController(
    text: c.words.text(c.draft!.task.notes),
  );

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  StintWords get w => c.words;

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return BrutalStateView(
        state: BrutalState.empty,
        title: Text(w.noComments),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.brutalTheme.textTheme.secondary,
      ),
      bubble: (_, item) => BrutalMessageBubble(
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
      spacing: 12,
      children: [
        Expanded(
          child: BrutalTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        BrutalIconButton(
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
                  child: BrutalBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, a spinner over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: BrutalSurface(
              decoration: BrutalSurfaceDecoration(
                fill: context.brutalTheme.colors.surface,
                border: context.brutalTheme.ruleColor,
                foreground: context.brutalTheme.colors.foreground,
              ),
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.brutalTheme.colors.textMuted,
                ),
              ),
            ),
          )
        else
          BrutalMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
          ),
        if (a.uploading) const BrutalSpinner(size: 20),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => BrutalListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    // A thumbnail a person makes out, 56 by 42.
    leadingSize: 56,
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    showChevron: !a.uploading,
    trailing: a.uploading
        ? BrutalIconButton(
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
      builder: (_, over) => BrutalFileDrop(
        labelText: w.attachments,
        hintText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        buttonLabel: w.addFiles,
        onChoose: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        drop,
        if (files.isNotEmpty)
          BrutalListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return BrutalDescriptionList(
      entries: [
        BrutalDescription(Text(w.createdBy), Text(c.personName(t.createdBy))),
        BrutalDescription(Text(w.created), Text(w.stamp(t.created, now))),
        BrutalDescription(Text(w.lastEdited), Text(w.stamp(t.edited, now))),
        BrutalDescription(
          Text(w.timeTracked),
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showBrutalDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showBrutalToast(
      widget.studio.notices.forDetail(context),
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onAction: () => c.restoreAttachment(removed),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (_, _) {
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
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: BrutalScreen(
              topBar: BrutalAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: BrutalAppBarAction(
                  icon: Icon(
                    w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                  ),
                  semanticLabel: w.back,
                  onPressed: close,
                ),
              ),
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : BrutalButton.filled(
                      onPressed: d.dirty ? widget.studio.save : null,
                      child: Text(w.save),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (!d.isNew && wide)
                    BrutalBreadcrumb(
                      semanticLabel: w.breadcrumb,
                      crumbs: [
                        BrutalCrumb(Text(w.projects), onPressed: up),
                        BrutalCrumb(
                          Text(c.projectName(d.original.project)),
                          onPressed: () => up(d.original.project),
                        ),
                        BrutalCrumb(Text(w.text(d.original.title))),
                      ],
                    ),
                  if (!d.isNew)
                    BrutalTabBar(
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
                      child: BrutalTag(Text(t.id)),
                    ),
                    BrutalTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    BrutalTextField(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 5,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    LayoutBuilder(
                      builder: (ctx, box) {
                        final phone = MediaQuery.sizeOf(ctx).width < 600;
                        final columns =
                            box.maxWidth >= 600 &&
                            MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                        final width = phone
                            ? box.maxWidth
                            : (columns ? (box.maxWidth - 16) / 2 : box.maxWidth)
                                  .clamp(0.0, 320.0);
                        return Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          children: [
                            SizedBox(
                              width: width,
                              // One kind of field beside Assignee, which has
                              // to be searchable: Brutal's select ends in a
                              // solid triangle, its combobox in two chevrons.
                              child: BrutalCombobox<String>(
                                labelText: w.project,
                                options: [for (final p in projects) p.id],
                                value: t.project,
                                displayStringForOption: c.projectName,
                                errorText: errors['project'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: BrutalCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                emptyText: w.noPeople,
                                options: [for (final p in team) p.id],
                                value: t.assignee,
                                displayStringForOption: c.personName,
                                errorText: errors['assignee'],
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    _Due(draft: d, words: w, error: errors['due']),
                    BrutalFormField(
                      labelText: w.estimate,
                      errorText: errors['estimate'],
                      // The stepper's keys keep their own nodes, so a screen
                      // reader's tap on one reaches it.
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: BrutalStepper(
                          value: t.estimate,
                          min: 5,
                          max: 480,
                          semanticLabel: w.estimate,
                          onChanged: (v) => d.edit(t.copyWith(estimate: v)),
                        ),
                      ),
                    ),
                    BrutalFormField(
                      labelText: w.priority,
                      child: BrutalSegmentedButton(
                        semanticLabel: w.priority,
                        value: t.priority,
                        segments: [
                          for (final p in Priority.values)
                            BrutalSegment(
                              value: p,
                              label: Text(w.priorityName(p)),
                            ),
                        ],
                        onChanged: (v) => d.edit(t.copyWith(priority: v)),
                      ),
                    ),
                    BrutalFormField(
                      labelText: w.labels,
                      child: RawChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in Label.values)
                            BrutalChip(
                              label: Text(w.labelName(l)),
                              selected: t.labels.contains(l),
                              onSelected: (_) => d.toggle(l),
                            ),
                        ],
                      ),
                    ),
                    BrutalListGroup(
                      children: [
                        BrutalListTile(
                          title: Text(w.done),
                          trailing: BrutalCheckbox(
                            semanticLabel: w.done,
                            value: t.done,
                            onChanged: (v) => d.edit(t.copyWith(done: v)),
                          ),
                        ),
                        BrutalListTile(
                          title: Text(w.reminder),
                          trailing: BrutalSwitch(
                            semanticLabel: w.reminder,
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          _TimeCell(
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            words: w,
                            onChanged: (v) =>
                                d.edit(t.copyWith(reminderMinute: v)),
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

class _Due extends StatelessWidget {
  const _Due({required this.draft, required this.words, this.error});
  final TaskDraft draft;
  final StintWords words;
  final String? error;

  @override
  Widget build(BuildContext context) => BrutalDatePicker(
    labelText: words.due,
    value: draft.task.due,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: draft.setDue,
  );
}

class _TimeCell extends StatelessWidget {
  const _TimeCell({
    required this.label,
    required this.minute,
    required this.words,
    required this.onChanged,
  });
  final String label;
  final int minute;
  final StintWords words;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => BrutalListTile(
    title: Text(label),
    subtitle: largeText(context) ? Text(words.clock(minute)) : null,
    trailingText: largeText(context) ? null : words.clock(minute),
    onTap: () async {
      var current = BrutalTime(hour: minute ~/ 60, minute: minute % 60);
      final time = await showBrutalSheet<BrutalTime>(
        context: context,
        builder: (ctx) => BrutalSheet(
          title: Text(label),
          child: StatefulBuilder(
            builder: (ctx, set) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    for (final hour in [true, false])
                      Builder(
                        builder: (ctx) {
                          final controls = RawWidgetsLocalizations.of(ctx);
                          final label = hour
                              ? controls.timePickerHourLabel
                              : controls.timePickerMinuteLabel;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              BrutalFieldLabel(Text(label)),
                              BrutalWheelPicker<int>(
                                semanticLabel: label,
                                width: 100,
                                items: List.generate(hour ? 24 : 60, (i) => i),
                                value: hour ? current.hour : current.minute,
                                labelOf: (n) =>
                                    words.number(n).padLeft(2, words.number(0)),
                                onChanged: (n) => set(
                                  () => current = BrutalTime(
                                    hour: hour ? n : current.hour,
                                    minute: hour ? current.minute : n,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
                BrutalButton.filled(
                  child: Text(RawWidgetsLocalizations.of(ctx).doneButtonLabel),
                  onPressed: () => Navigator.pop(ctx, current),
                ),
              ],
            ),
          ),
        ),
      );
      if (context.mounted && time != null) {
        onChanged(time.hour * 60 + time.minute);
      }
    },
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
    final theme = context.brutalTheme;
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
    final theme = context.brutalTheme;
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
          final removeKey = BrutalButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = BrutalButton.filled(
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
                              BrutalPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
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
                    : Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth:
                                math.min(box.maxWidth, width) * 3 / 4 * 4 / 3,
                          ),
                          child: BrutalCarousel(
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
          return BrutalDialog(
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
