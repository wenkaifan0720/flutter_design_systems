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
          StreamlineMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: ColoredBox(
              color: StreamlineTheme.of(context).colors.dial,
              child: Center(
                child: StreamlineIcon(
                  a.kind == AttachmentKind.document
                      ? StreamlineIcons.document
                      : StreamlineIcons.image,
                  size: 20,
                  color: StreamlineTheme.of(context).colors.inkSoft,
                ),
              ),
            ),
          )
        else
          StreamlineMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: Image(image: a.picture!, fit: BoxFit.cover),
          ),
        if (a.uploading) const StreamlineSpinner(size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => StreamlineListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? StreamlineIconButton(
            flat: true,
            small: true,
            icon: const StreamlineIcon(StreamlineIcons.close),
            semanticLabel: w.cancelUpload,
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
      builder: (_, over) => StreamlineFileUpload(
        label: w.attachments,
        buttonLabel: w.addFiles,
        message: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        onPressed: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        drop,
        if (files.isNotEmpty)
          StreamlineListGroup(
            children: [for (final a in files) _file(a, shown)],
          ),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return StreamlineDescriptionList(
      items: [
        StreamlineDescription(w.createdBy, Text(c.personName(t.createdBy))),
        StreamlineDescription(w.created, Text(w.stamp(t.created, now))),
        StreamlineDescription(w.lastEdited, Text(w.stamp(t.edited, now))),
        StreamlineDescription(
          w.timeTracked,
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showStreamlineDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showStreamlineToast(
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
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          final em = widget.studio.em;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final wide = MediaQuery.sizeOf(ctx).width >= 600;
          // Where the task covers the list the form runs the page's width;
          // beside the list it keeps a form's measure.
          final measure = MediaQuery.sizeOf(ctx).width < 1000
              ? _measure
              : _reading;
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
                // On the rows' 12 inset: its label under Done's and
                // Reminder's words, its field ending under their controls.
                if (t.reminder)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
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
            if (!d.isNew) ...[
              _attachments(d.original, phone: !wide),
              _facts(d.original),
            ],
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
                        if (!d.isNew && wide) ...[
                          StreamlineBreadcrumb(
                            semanticLabel: w.breadcrumb,
                            crumbs: [
                              StreamlineCrumb(label: w.projects, onPressed: up),
                              StreamlineCrumb(
                                label: c.projectName(d.original.project),
                                onPressed: () => up(d.original.project),
                              ),
                              StreamlineCrumb(label: w.text(d.original.title)),
                            ],
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (!d.isNew)
                          _wholeTabs(
                            StreamlineTabBar(
                              semanticLabel: w.taskDetail,
                              tabs: [
                                StreamlineTab(label: w.details),
                                StreamlineTab(
                                  label: w.comments,
                                  badge: switch (c.unread(t.id)) {
                                    0 => null,
                                    final n => StreamlineBadge(
                                      label: w.number(n),
                                      semanticLabel: w.unreadCount(n),
                                    ),
                                  },
                                ),
                              ],
                              selectedIndex: c.taskView.index,
                              onChanged: (i) => c.showTask(TaskView.values[i]),
                            ),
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
                    measure: measure,
                  ),
                ),
                // The page's primary key at its foot: Save, or the field for a
                // comment and its Send. A phone's foot is the key's whole
                // row, as its other bars are.
                _Foot(
                  child: widget.studio.atBodyEnd(
                    measure: measure,
                    commenting
                        ? _writeComment()
                        : SizedBox(
                            width: wide ? null : double.infinity,
                            child: StreamlineTooltip(
                              message: widget.studio.shortcut(
                                LogicalKeyboardKey.keyS,
                              ),
                              child: StreamlineButton.primary(
                                icon: const StreamlineIcon(
                                  StreamlineIcons.save,
                                ),
                                onPressed: d.dirty ? widget.studio.save : null,
                                child: Text(w.save),
                              ),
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
    final theme = StreamlineTheme.of(context);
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
              StreamlineIcon(
                a.kind == AttachmentKind.document
                    ? StreamlineIcons.document
                    : StreamlineIcons.image,
                size: 40,
                color: theme.colors.inkSoft,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.small.copyWith(
                  color: theme.colors.inkSoft,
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
    final theme = StreamlineTheme.of(context);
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
          final removeKey = StreamlineButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = StreamlineButton.primary(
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
                              StreamlinePageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.small.copyWith(
                                  color: theme.colors.inkSoft,
                                ),
                              ),
                          ],
                        ),
                      )
                    : StreamlineCarousel(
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
                style: theme.textTheme.small.copyWith(
                  color: theme.colors.inkSoft,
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
          return StreamlineDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, the dialog's 32 either side.
            maxWidth: phone ? 440 : width + 64,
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
                ? const <Widget>[]
                : [
                    StreamlineButton(
                      isDestructiveAction: true,
                      onPressed: remove,
                      child: Text(w.removeFile),
                    ),
                    StreamlineButton.primary(
                      onPressed: shut,
                      child: Text(w.close),
                    ),
                  ],
          );
        },
      ),
    );
  }
}
