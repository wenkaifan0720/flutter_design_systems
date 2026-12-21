part of '../stint_frosted.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.host, required this.id});
  final _WorkspaceState host;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.host.c;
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
      return FrostedEmptyState(title: Text(w.noComments));
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.frostedTheme.textTheme.labelSmall,
      ),
      bubble: (_, item) => FrostedMessageBubble(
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

  // Enter sends and Shift+Enter starts a line, as in every look; the kit's
  // own Command+Enter sends too.
  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, _) => FrostedComposer(
      controller: text,
      hintText: w.writeComment,
      onSend: (text) => c.comment(widget.id, text),
    ),
  );

  Future<void> close() async {
    if (await widget.host.mayLeave() && mounted) c.openTask(null);
  }

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> up([String? project]) async {
    if (!await widget.host.mayLeave() || !mounted) return;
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
          FrostedMedia(
            seed: w.text(a.name),
            aspect: 4 / 3,
            radius: 6,
            label: w.text(a.name),
            // The glyph in the night's colour the media slot sets: the
            // page's own grey was dark on the media's dark ground by day.
            child: Center(
              child: Builder(
                builder: (context) => Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.frostedTheme.colorScheme.textSecondary,
                ),
              ),
            ),
          )
        else
          FrostedMedia(
            image: a.picture,
            aspect: 4 / 3,
            radius: 6,
            label: w.text(a.name),
          ),
        if (a.uploading)
          FrostedCircularProgressIndicator(value: a.sent, size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => FrostedListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    meta: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? FrostedIconButton(
            const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onPressed: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
    // The viewer opens over the page: a button, not a link.
    opensInPlace: true,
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
      builder: (_, over) => FrostedFileUpload(
        labelText: w.attachments,
        // The well invites a drop itself where one is taken; under it, what
        // the files are for.
        hintText: w.attachHelp,
        acceptsDrops: takesDroppedFiles && !phone,
        dragging: over,
        onPressed: () => c.addFiles(t.id),
      ),
    );
    return FrostedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [drop, for (final a in files) _file(a, shown)],
      ),
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    // A term keeps to under half the line, so a long one in large text wraps
    // rather than pushing its fact off the end.
    return LayoutBuilder(
      builder: (_, box) {
        Widget term(String words) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.45),
          child: Text(words),
        );
        return FrostedDescriptionList(
          children: [
            FrostedKeyValue(
              label: term(w.createdBy),
              value: Text(c.personName(t.createdBy)),
            ),
            FrostedKeyValue(
              label: term(w.created),
              value: Text(w.stamp(t.created, now)),
            ),
            FrostedKeyValue(
              label: term(w.lastEdited),
              value: Text(w.stamp(t.edited, now)),
            ),
            FrostedKeyValue(
              label: term(w.timeTracked),
              value: Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
            ),
          ],
        );
      },
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showFrostedDialog<void>(
        context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    FrostedToast.show(
      context,
      Text(w.fileRemoved(w.text(a.name))),
      actionLabel: Text(w.undo),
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
          final task = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          final theme = ctx.frostedTheme;
          final unread = c.unread(d.task.id);
          final wide = MediaQuery.sizeOf(ctx).width >= 600;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            // Beside the list the task is a pane of its own: its title on the
            // line of the list's, its close at the bar's end. A phone pushes
            // it, the way back at the bar's start.
            child: RawRoutePresentationScope(
              presentation: wide
                  ? RawRoutePresentation.root
                  : RawRoutePresentation.pushed,
              child: FrostedScaffold(
                lights: true,
                topBar: FrostedAppBar(
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: wide
                      ? null
                      : _IconAct(
                          icon: LucideIcons.chevronLeftDir,
                          label: w.back,
                          act: close,
                        ),
                  actions: [
                    if (wide)
                      _IconAct(icon: LucideIcons.x, label: w.close, act: close),
                  ],
                ),
                body: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    if (!d.isNew && wide)
                      FrostedBreadcrumb(
                        semanticLabel: w.breadcrumb,
                        items: [
                          FrostedBreadcrumbItem(
                            Text(w.projects),
                            onPressed: up,
                          ),
                          FrostedBreadcrumbItem(
                            Text(c.projectName(d.original.project)),
                            onPressed: () => up(d.original.project),
                          ),
                          FrostedBreadcrumbItem(Text(w.text(d.original.title))),
                        ],
                      ),
                    if (!d.isNew)
                      FrostedTabBar(
                        selectedIndex: c.taskView.index,
                        expand: true,
                        onChanged: (i) => c.showTask(TaskView.values[i]),
                        tabs: [Text(w.details), Text(w.comments)],
                        badges: {
                          if (unread > 0)
                            1: FrostedBadge(
                              unread,
                              label: w.unreadCount(unread),
                            ),
                        },
                      ),
                    if (commenting)
                      _comments()
                    else ...[
                      FrostedCard.record(
                        hue: theme.hue(widget.host.projectIndex(task.project)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: _Tag(task.id),
                            ),
                            FrostedTextField(
                              labelText: w.title,
                              controller: title,
                              minLines: 1,
                              maxLines: 3,
                              textInputAction: TextInputAction.done,
                              inputFormatters: [
                                FilteringTextInputFormatter.singleLineFormatter,
                              ],
                              errorText: errors['title'],
                              onChanged: (v) => d.title(v, w.language),
                            ),
                            Semantics(
                              container: true,
                              child: FrostedTextArea(
                                labelText: w.notes,
                                controller: notes,
                                errorText: errors['notes'],
                                minLines: 3,
                                maxLines: 9,
                                onChanged: (v) => d.notes(v, w.language),
                              ),
                            ),
                          ],
                        ),
                      ),
                      FrostedCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 16,
                          children: [
                            LayoutBuilder(
                              builder: (context, bounds) {
                                final project = FrostedCombobox<String>(
                                  labelText: w.project,
                                  options: [for (final p in projects) p.id],
                                  displayStringForOption: c.projectName,
                                  value: task.project,
                                  requireSelection: true,
                                  errorText: errors['project'],
                                  onSelected: (p) =>
                                      d.edit(task.copyWith(project: p)),
                                );
                                final assignee = FrostedCombobox<String>(
                                  labelText: w.assignee,
                                  hintText: w.selectPerson,
                                  options: [
                                    for (final person in team) person.id,
                                  ],
                                  displayStringForOption: c.personName,
                                  value: task.assignee,
                                  errorText: errors['assignee'],
                                  onSelected: (p) =>
                                      d.edit(task.copyWith(assignee: p)),
                                );
                                // The form can be a narrow pane inside a desktop window.
                                if (bounds.maxWidth /
                                        MediaQuery.textScalerOf(context)
                                            .scale(1) >=
                                    520) {
                                  return Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    spacing: 16,
                                    children: [
                                      Expanded(child: project),
                                      Expanded(child: assignee),
                                    ],
                                  );
                                }
                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  spacing: 16,
                                  children: [project, assignee],
                                );
                              },
                            ),
                            FrostedDateField(
                              labelText: w.due,
                              value: task.due,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2040, 12, 31),
                              onChanged: (chosen) {
                                if (mounted && identical(d, c.draft)) {
                                  d.setDue(chosen);
                                }
                              },
                            ),
                            FrostedFormField(
                              labelText: w.estimate,
                              errorText: errors['estimate'],
                              child: FrostedNumberField(
                                value: task.estimate.clamp(5, 480),
                                min: 5,
                                max: 480,
                                step: 5,
                                labelText: w.estimate,
                                onChanged: (v) =>
                                    d.edit(task.copyWith(estimate: v)),
                              ),
                            ),
                            FrostedFormField(
                              labelText: w.priority,
                              child: FrostedSegmentedButton<Priority>(
                                label: w.priority,
                                value: task.priority,
                                fill: true,
                                segments: [
                                  for (final p in Priority.values)
                                    FrostedButtonSegment(
                                      p,
                                      Text(w.priorityName(p)),
                                    ),
                                ],
                                onChanged: (v) =>
                                    d.edit(task.copyWith(priority: v)),
                              ),
                            ),
                            FrostedFormField(
                              labelText: w.labels,
                              // A group: each chip keeps its own node.
                              mergeSemantics: false,
                              child: RawChipGroup(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final l in Label.values)
                                    FrostedChip(
                                      Text(w.labelName(l)),
                                      selected: task.labels.contains(l),
                                      onPressed: () => d.toggle(l),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      FrostedSettingsGroup(
                        children: [
                          // A yes-or-no setting in a settings group is a
                          // switch row here, as Reminder beside it is.
                          FrostedSwitchRow(
                            label: Text(w.done),
                            value: task.done,
                            onChanged: (v) => d.edit(task.copyWith(done: v)),
                          ),
                          FrostedSwitchRow(
                            label: Text(w.reminder),
                            value: task.reminder,
                            onChanged: (v) =>
                                d.edit(task.copyWith(reminder: v)),
                          ),
                          if (task.reminder)
                            _TimeRow(
                              label: w.reminderTime,
                              minute: task.reminderMinute,
                              words: w,
                              changed: (v) =>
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
                footer: commenting
                    ? _writeComment()
                    : FrostedTooltip(
                        message: widget.host.shortcut(LogicalKeyboardKey.keyS),
                        child: FrostedButton(
                          icon: Icon(LucideIcons.check),
                          expand: true,
                          onPressed: d.dirty ? widget.host.save : null,
                          child: Text(w.save),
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

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.minute,
    required this.words,
    required this.changed,
  });
  final String label;
  final int minute;
  final StintWords words;
  final ValueChanged<int> changed;
  @override
  Widget build(BuildContext context) => FrostedValueRow(
    title: Text(label),
    subtitle: largeText(context) ? Text(words.clock(minute)) : null,
    value: largeText(context) ? null : Text(words.clock(minute)),
    onPressed: () async {
      final chosen = await showFrostedTimePicker(
        context,
        initialTime: FrostedTime(hour: minute ~/ 60, minute: minute % 60),
        title: label,
      );
      if (context.mounted && chosen != null) {
        changed(chosen.hour * 60 + chosen.minute);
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
    final theme = context.frostedTheme;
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
                color: theme.colorScheme.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.labelSmall.copyWith(
                  color: theme.colorScheme.textSecondary,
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
    final theme = context.frostedTheme;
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
          final removeKey = FrostedButton.destructive(
            expand: phone,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = FrostedButton(
            expand: phone,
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
                              FrostedPageDots(
                                semanticLabel: w.attachments,
                                pageCount: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall.copyWith(
                                  color: theme.colorScheme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      )
                    : FrostedCarouselView(
                        controller: pager,
                        // The keys beside the dots, off the picture.
                        stepsBesideDots: true,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        children: [for (final f in files) _slide(f)],
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.labelSmall.copyWith(
                  color: theme.colorScheme.textSecondary,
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
          return FrostedDialog(
            style: FrostedStyle(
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
