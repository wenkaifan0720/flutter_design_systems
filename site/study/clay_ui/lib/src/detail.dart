part of '../stint_clay.dart';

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

  /// The page is laid out anew where its Save foot comes or goes with the view:
  /// under this key the tabs stay as they are, so their mark moves.
  final tabs = GlobalKey();

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return ClayCard(
        child: ClayStateView(
          state: ClayState.empty,
          icon: const Icon(LucideIcons.messageSquare),
          title: Text(w.noComments),
        ),
      );
    }
    final theme = ClayTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.label.copyWith(
          color: theme.colors.textSecondary,
        ),
      ),
      bubble: (_, item) => ClayMessageBubble(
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
      spacing: ClaySpacing.small,
      children: [
        Expanded(
          child: ClayTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        ClayIconButton(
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
                  child: ClayBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, the spinner over it.
  Widget _thumb(Attachment a) => SizedBox.square(
    // A thumbnail large enough to make out, the row's slot widened to it.
    dimension: _thumbSize,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph on the look's tile,
        // as round as a photo's: the frame's own placeholder is written for
        // a picture still to come.
        if (a.picture == null)
          ClayIconTile(
            size: _thumbSize,
            child: Icon(
              a.kind == AttachmentKind.document
                  ? LucideIcons.fileText
                  : LucideIcons.image,
            ),
          )
        else
          ClayMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            aspectRatio: 1,
            radius: _thumbSize * 0.36,
          ),
        if (a.uploading) ClayProgressRing(value: a.sent, size: 32),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  static const double _thumbSize = 48;

  Widget _file(Attachment a, List<Attachment> shown) => ClayListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    leadingSize: _thumbSize,
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    showChevron: !a.uploading,
    trailing: a.uploading
        ? ClayIconButton(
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
      spacing: ClaySpacing.regular,
      children: [
        ClayGroup(
          header: Text(w.attachments),
          children: [for (final a in files) _file(a, shown)],
        ),
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => ClayFileDrop(
            dragging: over,
            hintText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
            chooseLabel: w.addFiles,
            onChoose: () => c.addFiles(t.id),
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
        horizontal: ClayListTile.inset,
      ),
      child: ClayDescriptionList(
        entries: [
          ClayDescription(Text(w.createdBy), Text(c.personName(t.createdBy))),
          ClayDescription(Text(w.created), Text(w.stamp(t.created, now))),
          ClayDescription(Text(w.lastEdited), Text(w.stamp(t.edited, now))),
          ClayDescription(
            Text(w.timeTracked),
            Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
          ),
        ],
      ),
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) => showClayDialog<void>(
    context: context,
    builder: (_) =>
        _Viewer(c: c, files: shown, start: index, onRemove: _remove),
  );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showClayToast(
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
            child: ClayScreen(
              topBar: ClayTopBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              footer: commenting
                  ? (wide ? null : _writeComment())
                  : ClayTooltip(
                      message: widget.studio.shortcut(LogicalKeyboardKey.keyS),
                      child: ClayButton.filled(
                        icon: const Icon(LucideIcons.check),
                        onPressed: d.dirty ? widget.studio.save : null,
                        child: Text(w.save),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.roomy,
                children: [
                  if (!d.isNew && wide)
                    ClayBreadcrumb(
                      crumbs: [
                        ClayCrumb(label: Text(w.projects), onPressed: up),
                        ClayCrumb(
                          label: Text(c.projectName(d.original.project)),
                          onPressed: () => up(d.original.project),
                        ),
                        ClayCrumb(label: Text(w.text(d.original.title))),
                      ],
                    ),
                  if (!d.isNew)
                    ClayTabBar(
                      key: tabs,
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
                      child: ClayTag(Text(t.id), icon: Icon(LucideIcons.hash)),
                    ),
                    ClayTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    ClayTextArea(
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
                            ? (box.maxWidth - ClaySpacing.regular) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: ClaySpacing.regular,
                          runSpacing: ClaySpacing.roomy,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: ClayCombobox<String>(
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
                              child: ClayCombobox<String>(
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
                    ClayDatePicker(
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
                      spacing: ClaySpacing.small,
                      children: [
                        ClayFieldLabel(Text(w.estimate)),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ClayNumberField(
                            value: t.estimate.clamp(5, 480).toDouble(),
                            min: 5,
                            max: 480,
                            step: 5,
                            width: 112,
                            semanticLabel: w.estimate,
                            onChanged: (n) {
                              if (n != null) {
                                d.edit(t.copyWith(estimate: n.round()));
                              }
                            },
                          ),
                        ),
                        if (errors['estimate'] case final error?)
                          ClayFieldMessage(errorText: error),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ClaySpacing.small,
                      children: [
                        ClayFieldLabel(Text(w.priority)),
                        ClaySegmentedButton(
                          semanticLabel: w.priority,
                          expanded: true,
                          selected: t.priority,
                          segments: [
                            for (final p in Priority.values)
                              ClaySegment(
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
                      spacing: ClaySpacing.small,
                      children: [
                        ClayFieldLabel(Text(w.labels)),
                        RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              ClayChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ],
                    ),
                    ClayGroup(
                      children: [
                        // Each row is one target with its control: the words
                        // press it as the box or the switch does.
                        ClayListTile(
                          title: Text(w.done),
                          checked: t.done,
                          showChevron: false,
                          onTap: () => d.edit(t.copyWith(done: !t.done)),
                          trailing: ExcludeSemantics(
                            child: ExcludeFocus(
                              child: ClayCheckbox(
                                value: t.done,
                                onChanged: (v) =>
                                    d.edit(t.copyWith(done: v ?? false)),
                              ),
                            ),
                          ),
                        ),
                        ClayListTile(
                          title: Text(w.reminder),
                          toggled: t.reminder,
                          showChevron: false,
                          onTap: () =>
                              d.edit(t.copyWith(reminder: !t.reminder)),
                          trailing: ExcludeSemantics(
                            child: ExcludeFocus(
                              child: ClaySwitch(
                                value: t.reminder,
                                onChanged: (v) =>
                                    d.edit(t.copyWith(reminder: v)),
                              ),
                            ),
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

/// A row that names a time and opens Clay's time wheels to change it: on a
/// phone in a sheet from the foot, from 600 px in a dialog.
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
  Widget build(BuildContext context) => ClayListTile(
    title: Text(label),
    trailingText: words.clock(minute),
    onTap: () async {
      var chosen = ClayTime(hour: minute ~/ 60, minute: minute % 60);
      Widget wheels(BuildContext ctx) => StatefulBuilder(
        builder: (ctx, change) => Center(
          child: ClayTimePicker(
            value: chosen,
            onChanged: (v) => change(() => chosen = v),
            minuteInterval: 1,
            semanticLabel: label,
          ),
        ),
      );
      final ClayTime? result;
      if (MediaQuery.sizeOf(context).width < 600) {
        result = await showClayBottomSheet<ClayTime>(
          context: context,
          title: label,
          builder: wheels,
          footerBuilder: (ctx) => ClayButton.filled(
            child: Text(words.apply),
            onPressed: () => Navigator.pop(ctx, chosen),
          ),
        );
      } else {
        result = await showClayDialog<ClayTime>(
          context: context,
          builder: (ctx) => ClayDialog(
            title: Text(label),
            content: wheels(ctx),
            actions: [
              ClayDialogAction(
                label: Text(words.cancel),
                onPressed: () => Navigator.pop(ctx),
              ),
              ClayDialogAction(
                label: Text(words.apply),
                isDefaultAction: true,
                onPressed: () => Navigator.pop(ctx, chosen),
              ),
            ],
          ),
        );
      }
      if (result != null && context.mounted) {
        onChanged(result.hour * 60 + result.minute);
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
    final theme = ClayTheme.of(context);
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
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = ClayTheme.of(context);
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
          final removeKey = ClayButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ClayButton.filled(
            onPressed: shut,
            child: Text(w.close),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              LayoutBuilder(
                // The look's carousel on every screen: its well frames the
                // picture, its arrows stand either side of the dots.
                builder: (_, box) => Center(
                  child: ConstrainedBox(
                    // A phone's picture as wide as the title and the keys.
                    constraints: BoxConstraints(
                      maxWidth: phone
                          ? box.maxWidth
                          : math.min(box.maxWidth, width),
                    ),
                    child: ClayCarousel(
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
          return ClayDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, its 24 of room either side.
            style: phone
                ? null
                : ClayStyle(
                    fixedSize: WidgetStatePropertyAll(
                      Size.fromWidth(width + 48),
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
            actions: phone
                ? const []
                : [
                    ClayDialogAction(
                      isDestructiveAction: true,
                      onPressed: remove,
                      label: Text(w.removeFile),
                    ),
                    ClayDialogAction(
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
