part of '../stint_hologram.dart';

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
      return HologramStatusView(
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = HologramTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.caption.copyWith(color: theme.colors.inkMuted),
      ),
      bubble: (_, item) => HologramChatBubble(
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
          child: HologramTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        HologramIconButton(
          icon: const Icon(LucideIcons.arrowUp),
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

  /// Where the task sits, over it on a wide window: Projects, its project,
  /// its title.
  Widget _crumbs(Task t) => HologramBreadcrumb(
    crumbs: [
      HologramCrumb(label: w.projects, onPressed: up),
      HologramCrumb(
        label: c.projectName(t.project),
        onPressed: () => up(t.project),
      ),
      HologramCrumb(label: w.text(t.title)),
    ],
  );

  /// The Comments tab, with a badge for the comments not yet read.
  Widget _commentsTab(int unread) => unread == 0
      ? Text(w.comments)
      : Text.rich(
          TextSpan(
            text: w.comments,
            children: [
              BadgeSpan(
                semanticsLabel: w.unreadSuffix(unread),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: HologramBadge(label: w.number(unread)),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail: its picture, or a glyph of what it is for a file
  /// there is no picture of.
  Widget _thumb(Attachment a) {
    final theme = HologramTheme.of(context);
    final glyph = Icon(
      a.kind == AttachmentKind.document
          ? LucideIcons.fileText
          : LucideIcons.image,
    );
    // In a row of a list group, the frame holds a glyph where there is no
    // picture, not a plane of its own.
    return HologramMedia(
      aspectRatio: 4 / 3,
      child: AttachmentPicture(
        a,
        fallback: Center(
          child: IconTheme.merge(
            data: IconThemeData(color: theme.colors.inkMuted, size: 20),
            child: glyph,
          ),
        ),
      ),
    );
  }

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => HologramListRow(
    leading: ExcludeSemantics(
      child: SizedBox(
        width: 64,
        child: Stack(
          alignment: Alignment.center,
          children: [
            _thumb(a),
            if (a.uploading) HologramSpinner(value: a.sent, size: 28),
          ],
        ),
      ),
    ),
    title: Text(w.text(a.name), maxLines: 2, overflow: TextOverflow.ellipsis),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? HologramIconButton(
            icon: const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: a press opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return HologramField(
      labelText: w.attachments,
      mergeSemantics: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          if (files.isNotEmpty)
            HologramListGroup(
              children: [for (final a in files) _file(a, shown)],
            ),
          FileDropTarget(
            onDrop: (dropped) => c.attach(t.id, dropped),
            builder: (_, over) => HologramFileUpload(
              dragging: over,
              onPressed: () => c.addFiles(t.id),
              buttonLabel: Text(w.addFiles),
              message: Text(
                takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
              ),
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
    return HologramDescriptionList(
      items: [
        HologramDescription(w.createdBy, Text(c.personName(t.createdBy))),
        HologramDescription(w.created, Text(w.stamp(t.created, now))),
        HologramDescription(w.lastEdited, Text(w.stamp(t.edited, now))),
        HologramDescription(
          w.timeTracked,
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showHologramDialog<void>(
        context: context,
        semanticLabel: w.attachments,
        builder: (_) => _Viewer(
          studio: widget.studio,
          files: shown,
          start: index,
          onRemove: _remove,
        ),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showHologramToast(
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
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final phone = MediaQuery.sizeOf(ctx).width < 600;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: _Screen(
              topBar: HologramAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: HologramIconButton(
                  icon: const Icon(LucideIcons.chevronLeftDir),
                  semanticLabel: RawWidgetsLocalizations.of(ctx)
                      .backButtonTooltip,
                  onPressed: close,
                ),
              ),
              maxWidth: 720,
              // Save is the page's one dense key, at its foot.
              footer: commenting
                  ? _writeComment()
                  // Under the thumb on a phone; at the form's end wider.
                  : Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        width: phone ? double.infinity : null,
                        child: HologramTooltip(
                          message: widget.studio.shortcut(
                            LogicalKeyboardKey.keyS,
                          ),
                          child: HologramButton.primary(
                            icon: const Icon(LucideIcons.check),
                            onPressed: d.dirty ? widget.studio.save : null,
                            child: Text(w.save),
                          ),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _section,
                children: [
                  if (!d.isNew && !phone) _crumbs(d.original),
                  if (!d.isNew)
                    HologramTabs(
                      semanticLabel: w.taskDetail,
                      // Large text scrolls the tabs rather than cut the count.
                      isScrollable:
                          MediaQuery.textScalerOf(context).scale(1) > 1.4,
                      selectedIndex: c.taskView.index,
                      onChanged: (i) => c.showTask(TaskView.values[i]),
                      tabs: [
                        Text(w.details),
                        _commentsTab(c.unread(d.task.id)),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: HologramChip(label: Text(t.id)),
                    ),
                    HologramTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    HologramTextField(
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
                            ? (box.maxWidth - 16) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: 16,
                          runSpacing: _section,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: HologramCombobox<String>(
                                labelText: w.project,
                                value: t.project,
                                errorText: errors['project'],
                                options: [for (final p in projects) p.id],
                                displayStringForOption: c.projectName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: HologramCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                value: t.assignee,
                                errorText: errors['assignee'],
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
                    HologramDatePicker(
                      labelText: w.due,
                      value: t.due,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040, 12, 31),
                      errorText: errors['due'],
                      onChanged: d.setDue,
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SizedBox(
                        width: 220,
                        child: HologramNumberField(
                          labelText: w.estimate,
                          errorText: errors['estimate'],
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
                    HologramField(
                      labelText: w.priority,
                      mergeSemantics: false,
                      child: HologramSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        value: t.priority,
                        options: [
                          for (final p in Priority.values)
                            HologramToggleOption(
                              value: p,
                              label: w.priorityName(p),
                            ),
                        ],
                        onChanged: (p) => d.edit(t.copyWith(priority: p)),
                      ),
                    ),
                    HologramField(
                      labelText: w.labels,
                      mergeSemantics: false,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              HologramChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    // One row form: each title at the row's start, its
                    // control at the end, the control naming itself.
                    HologramListGroup(
                      children: [
                        HologramListRow(
                          title: ExcludeSemantics(child: Text(w.done)),
                          trailing: HologramCheckbox(
                            semanticLabel: w.done,
                            value: t.done,
                            onChanged: (v) =>
                                d.edit(t.copyWith(done: v ?? false)),
                          ),
                        ),
                        HologramListRow(
                          title: ExcludeSemantics(child: Text(w.reminder)),
                          trailing: HologramSwitch(
                            semanticLabel: w.reminder,
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          HologramListRow(
                            title: ExcludeSemantics(
                              child: Text(w.reminderTime),
                            ),
                            trailing: HologramTimeField(
                              value: RawTimeOfDay(
                                hour: t.reminderMinute ~/ 60,
                                minute: t.reminderMinute % 60,
                              ),
                              alwaysUse24HourFormat: true,
                              semanticLabel: w.reminderTime,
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
                      ],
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

/// A row of a list group: its control, inset as a row's words are.
class _Padded extends StatelessWidget {
  const _Padded(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: child,
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or, on a wide
/// window, the keys under them turn to the next; on a phone the dots under
/// them say where it is. A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.studio,
    required this.files,
    required this.start,
    required this.onRemove,
  });
  final _WorkspaceState studio;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = HologramCarouselController(initialPage: widget.start);

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = HologramTheme.of(context);
    final w = widget.studio.c.words;
    final none = Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Icon(
          a.kind == AttachmentKind.document
              ? LucideIcons.fileText
              : LucideIcons.image,
          size: 40,
          color: theme.colors.inkMuted,
        ),
        Text(fileType(a), style: theme.textTheme.label),
        Text(
          w.noPreview,
          style: theme.textTheme.caption.copyWith(color: theme.colors.inkMuted),
        ),
      ],
    );
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(child: none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.studio.c;
    final w = c.words;
    final theme = HologramTheme.of(context);
    final phone = MediaQuery.sizeOf(context).width < 600;
    final files = widget.files;
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          final close = HologramButton.primary(
            onPressed: () => Navigator.pop(ctx),
            child: Text(w.close),
          );
          final remove = HologramButton(
            isDestructiveAction: true,
            // Half a phone's row has room for the words alone.
            icon: phone ? null : const Icon(LucideIcons.trash2),
            onPressed: () {
              Navigator.pop(ctx);
              widget.onRemove(a);
            },
            child: Text(w.removeFile),
          );
          return HologramDialog(
            style: RawStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(viewerWidth(ctx), double.infinity),
              ),
            ),
            title: Text(
              w.text(a.name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                HologramCarousel(
                  controller: pager,
                  itemCount: files.length,
                  aspectRatio: 4 / 3,
                  showControls: false,
                  semanticLabel: w.attachments,
                  itemBuilder: (_, i) => _slide(files[i]),
                ),
                // The look's page dots, which tell a screen reader the file
                // shown (the carousel's own lights it only); a wide window has
                // keys either side, off at the ends.
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!phone)
                      HologramIconButton(
                        icon: const Icon(LucideIcons.chevronLeftDir),
                        semanticLabel: w.previousFile,
                        onPressed: pager.page > 0
                            ? () => pager.animateToPage(pager.page - 1)
                            : null,
                      ),
                    Flexible(
                      child: HologramPageDots(
                        pageCount: files.length,
                        page: pager.page,
                        onPageChanged: pager.animateToPage,
                      ),
                    ),
                    if (!phone)
                      HologramIconButton(
                        icon: const Icon(LucideIcons.chevronRightDir),
                        semanticLabel: w.nextFile,
                        onPressed: pager.page < files.length - 1
                            ? () => pager.animateToPage(pager.page + 1)
                            : null,
                      ),
                  ],
                ),
                Text(
                  '${w.fileSize(a.size)}${w.dot}'
                  '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                  style: theme.textTheme.caption.copyWith(
                    color: theme.colors.inkMuted,
                  ),
                ),
                // A phone's two keys share the row under the thumb.
                if (phone)
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(child: remove),
                      Expanded(child: close),
                    ],
                  ),
              ],
            ),
            actions: phone ? const [] : [remove, close],
          );
        },
      ),
    );
  }
}
