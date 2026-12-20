part of '../stint_cyberdeck.dart';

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
      return CyberdeckEmptyState(
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = CyberdeckTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name.toUpperCase(),
        textAlign: TextAlign.center,
        style: theme.textTheme.caption.copyWith(color: theme.colors.textMuted),
      ),
      bubble: (_, item) => CyberdeckMessageBubble(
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
      spacing: CyberdeckSpacing.small,
      children: [
        Expanded(
          child: CyberdeckTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        CyberdeckIconButton(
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

  /// Up from the task, as its breadcrumb goes: to Tasks, or with [project]
  /// to that project's tasks.
  Future<void> up([String? project]) async {
    if (!await widget.studio.mayLeave() || !mounted) return;
    project == null ? c.openTask(null) : c.showProject(project);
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
                  padding: const EdgeInsetsDirectional.only(start: 8),
                  child: CyberdeckBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, the spinner over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 64,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          AspectRatio(
            aspectRatio: 4 / 3,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: CyberdeckTheme.of(context).colors.well,
                shape: cyberdeckEdged(
                  cyberdeckBorder(CyberdeckTheme.of(context), RawCorner.medium),
                  null,
                  color: CyberdeckTheme.of(context).colors.edge,
                  width: CyberdeckTheme.of(context).stroke,
                ),
              ),
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: CyberdeckTheme.of(context).colors.textMuted,
                ),
              ),
            ),
          )
        else
          CyberdeckMedia(
            semanticLabel: w.text(a.name),
            image: a.picture,
            aspectRatio: 4 / 3,
          ),
        if (a.uploading) const CyberdeckSpinner(size: 20),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown, {required bool last}) =>
      CyberdeckListTile(
        leading: ExcludeSemantics(child: _thumb(a)),
        title: Text(w.text(a.name)),
        subtitle: Text(
          a.uploading
              ? w.uploading(a.sent)
              : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
        ),
        showRule: !last,
        trailing: a.uploading
            ? CyberdeckIconButton(
                icon: const Icon(LucideIcons.x),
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
    return CyberdeckFormField(
      label: Text(w.attachments),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.small,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, a) in files.indexed)
                _file(a, shown, last: i == files.length - 1),
            ],
          ),
          FileDropTarget(
            onDrop: (dropped) => c.attach(t.id, dropped),
            builder: (_, over) => CyberdeckFileUpload(
              dragging: over,
              // Where nothing can be dropped the zone names what it takes,
              // over its key; it never says the key's words twice.
              title: Text(
                takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
              ),
              subtitle: takesDroppedFiles && !phone ? Text(w.attachHelp) : null,
              buttonLabel: Text(w.addFiles),
              onPick: () => c.addFiles(t.id),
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
    // The list sets a value on one line at its end; held to a share of
    // the row, a long one wraps there instead of running off it.
    return LayoutBuilder(
      builder: (_, box) {
        CyberdeckDescriptionEntry entry(String term, String value) =>
            CyberdeckDescriptionEntry(
              term: Text(term),
              value: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.55),
                child: Text(value, textAlign: TextAlign.end),
              ),
            );
        return CyberdeckDescriptionList(
          entries: [
            entry(w.createdBy, c.personName(t.createdBy)),
            entry(w.created, w.stamp(t.created, now)),
            entry(w.lastEdited, w.stamp(t.edited, now)),
            entry(
              w.timeTracked,
              tracked == 0 ? w.noTimeYet : w.duration(tracked),
            ),
          ],
        );
      },
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showCyberdeckDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showCyberdeckToast(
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
          final phone = MediaQuery.sizeOf(ctx).width < 600;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          // A field's own label, said by the control it names.
          Widget labelled(String label, Widget control, {String? error}) =>
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: CyberdeckFieldLabel(
                      Text(label),
                      isError: error != null,
                    ),
                  ),
                  control,
                  if (error != null) CyberdeckFieldMessage(errorText: error),
                ],
              );
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: CyberdeckScreen(
              topBar: CyberdeckAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
                backLabel: RawWidgetsLocalizations.of(ctx).backButtonTooltip,
              ),
              maxWidth: CyberdeckMetrics.readingWidth,
              // Save is the page's fill key, at its foot: a phone's foot is
              // the key's whole row, as its other bars are.
              footer: commenting
                  ? _writeComment()
                  : SizedBox(
                      width: phone ? double.infinity : null,
                      child: CyberdeckTooltip(
                        message: widget.studio.shortcut(
                          LogicalKeyboardKey.keyS,
                        ),
                        child: CyberdeckButton.primary(
                          icon: const Icon(LucideIcons.check),
                          onPressed: d.dirty ? widget.studio.save : null,
                          child: Text(w.save),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [
                  if (!d.isNew && !phone)
                    CyberdeckBreadcrumb(
                      items: [
                        CyberdeckBreadcrumbItem(
                          label: Text(w.tasks),
                          onPressed: up,
                        ),
                        CyberdeckBreadcrumbItem(
                          label: Text(c.projectName(d.original.project)),
                          onPressed: () => up(d.original.project),
                        ),
                        CyberdeckBreadcrumbItem(
                          label: Text(w.text(d.original.title)),
                        ),
                      ],
                    ),
                  if (!d.isNew)
                    CyberdeckTabBar(
                      semanticLabel: w.taskDetail,
                      selectedIndex: c.taskView.index,
                      onChanged: (i) => c.showTask(TaskView.values[i]),
                      tabs: [Text(w.details), _commentsTab(unread)],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    // The task's number, read as one: a neutral tag's dash
                    // mark would read as a minus before it.
                    Text(
                      '#${t.id}',
                      style: CyberdeckTheme.of(context).textTheme.tag.copyWith(
                        color: CyberdeckTheme.of(context).colors.textMuted,
                      ),
                    ),
                    CyberdeckTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    CyberdeckTextField(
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
                            ? (box.maxWidth - CyberdeckSpacing.regular) / 2
                            : box.maxWidth;
                        Widget error(String? text, Widget field) => text == null
                            ? field
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  field,
                                  CyberdeckFieldMessage(errorText: text),
                                ],
                              );
                        return Wrap(
                          spacing: CyberdeckSpacing.regular,
                          runSpacing: CyberdeckSpacing.large,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: error(
                                errors['project'],
                                CyberdeckCombobox<String>(
                                  labelText: w.project,
                                  value: t.project,
                                  options: [for (final p in projects) p.id],
                                  displayStringForOption: c.projectName,
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(project: v)),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: error(
                                errors['assignee'],
                                CyberdeckCombobox<String>(
                                  labelText: w.assignee,
                                  hintText: w.selectPerson,
                                  value: t.assignee,
                                  options: [for (final p in team) p.id],
                                  displayStringForOption: c.personName,
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(assignee: v)),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    CyberdeckDatePicker(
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
                          child: CyberdeckNumberField(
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
                      CyberdeckSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        value: t.priority,
                        segments: [
                          for (final p in Priority.values)
                            CyberdeckSegment(
                              value: p,
                              label: Text(w.priorityName(p)),
                            ),
                        ],
                        onChanged: (p) => d.edit(t.copyWith(priority: p)),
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
                              CyberdeckChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    CyberdeckDataFrame(
                      children: [
                        CyberdeckCheckboxListTile(
                          title: Text(w.done),
                          value: t.done,
                          onChanged: (v) =>
                              d.edit(t.copyWith(done: v ?? false)),
                        ),
                        CyberdeckSwitchListTile(
                          title: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          _ClockRow(
                            words: w,
                            label: w.reminderTime,
                            minute: t.reminderMinute,
                            rule: false,
                            onChanged: (v) =>
                                d.edit(d.task.copyWith(reminderMinute: v)),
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

/// A row that holds a time in figures at its end and, pressed, opens
/// Cyberdeck's time field to change it: on a phone in a sheet from the foot,
/// from 600 px in a dialog.
class _ClockRow extends StatelessWidget {
  const _ClockRow({
    required this.words,
    required this.label,
    required this.minute,
    required this.onChanged,
    this.rule = true,
  });
  final StintWords words;
  final String label;
  final int minute;
  final bool rule;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final value = words.clock(minute);
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: CyberdeckListTile(
        title: Text(label),
        trailing: Text(
          value,
          style: theme.textTheme.mono.copyWith(color: theme.colors.text),
        ),
        showRule: rule,
        onTap: () async {
          var chosen = RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60);
          Widget picker(BuildContext ctx) => StatefulBuilder(
            builder: (ctx, change) => CyberdeckTimePicker(
              labelText: label,
              value: chosen,
              onChanged: (v) {
                if (v != null) change(() => chosen = v);
              },
            ),
          );
          final RawTimeOfDay? result;
          if (MediaQuery.sizeOf(context).width < CyberdeckMetrics.tabletWidth) {
            result = await showCyberdeckBottomSheet<RawTimeOfDay>(
              context: context,
              title: Text(label),
              builder: picker,
              footer: [
                Builder(
                  builder: (ctx) => CyberdeckButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ),
              ],
            );
          } else {
            result = await showCyberdeckDialog<RawTimeOfDay>(
              context: context,
              builder: (ctx) => CyberdeckDialog(
                title: Text(label),
                content: picker(ctx),
                actions: [
                  CyberdeckButton.text(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(words.cancel),
                  ),
                  CyberdeckButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ],
              ),
            );
          }
          if (result != null && context.mounted) {
            onChanged(result.hour * 60 + result.minute);
          }
        },
      ),
    );
  }
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, the dots say where it is. A file there is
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
    final theme = CyberdeckTheme.of(context);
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
            spacing: CyberdeckSpacing.small,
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
                style: theme.textTheme.mono.copyWith(
                  color: theme.colors.textMuted,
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
    // As wide as the window allows; the picture as tall as its height
    // leaves room for, letterboxed in the frame when that is less.
    // On a phone the whole width: the carousel's keys and a dot a file
    // need it.
    final window = MediaQuery.sizeOf(context).width;
    final width = phone ? window : min(window - 80, 720.0);
    final tall = viewerWidth(context, chrome: 330, inset: 80) * 3 / 4;
    final theme = CyberdeckTheme.of(context);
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
          return CyberdeckDialog(
            style: RawStyle(
              maximumSize: WidgetStatePropertyAll(
                Size(phone ? width : width + 48, double.infinity),
              ),
            ),
            // A file's name is data: shown as written, not in capitals.
            title: Text(w.text(a.name)),
            capitals: false,
            // A short window scrolls the file rather than cut it off.
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.small,
                children: [
                  // ui_core's carousel under Cyberdeck's keys and dots: the
                  // kit's own gives every dot a finger's width in a row that
                  // cannot shrink, so a phone runs out of room at six files.
                  // Where the dots do not fit, the row says which file it is.
                  LayoutBuilder(
                    builder: (_, box) => RawCarousel(
                      controller: pager,
                      itemCount: files.length,
                      semanticLabel: w.attachments,
                      itemBuilder: (_, i) => _slide(files[i]),
                      layoutBuilder: (ctx, viewport, controls) => Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: CyberdeckSpacing.small,
                        children: [
                          SizedBox(
                            height: min(box.maxWidth * 3 / 4, tall),
                            child: viewport,
                          ),
                          Row(
                            children: [
                              CyberdeckIconButton(
                                icon: Icon(
                                  Directionality.of(ctx) == TextDirection.rtl
                                      ? LucideIcons.chevronRight
                                      : LucideIcons.chevronLeft,
                                ),
                                semanticLabel: w.previousFile,
                                onPressed: controls.previous,
                              ),
                              Expanded(
                                child: Center(
                                  child:
                                      box.maxWidth - 96 >= controls.count * 40
                                      ? CyberdeckPageDots(
                                          count: controls.count,
                                          selectedIndex: controls.page,
                                          onChanged: controls.goToPage,
                                        )
                                      : Text(
                                          w.fileOf(
                                            controls.page + 1,
                                            controls.count,
                                          ),
                                          style: theme.textTheme.mono,
                                        ),
                                ),
                              ),
                              CyberdeckIconButton(
                                icon: Icon(
                                  Directionality.of(ctx) == TextDirection.rtl
                                      ? LucideIcons.chevronLeft
                                      : LucideIcons.chevronRight,
                                ),
                                semanticLabel: w.nextFile,
                                onPressed: controls.next,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    '${w.fileSize(a.size)}${w.dot}'
                    '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                    style: theme.textTheme.caption.copyWith(
                      color: theme.colors.textMuted,
                    ),
                  ),
                  if (phone)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: CyberdeckSpacing.small,
                      ),
                      child: Row(
                        spacing: CyberdeckSpacing.small,
                        children: [
                          Expanded(
                            child: CyberdeckButton(
                              isDestructiveAction: true,
                              onPressed: remove,
                              child: Text(w.removeFile),
                            ),
                          ),
                          Expanded(
                            child: CyberdeckButton.primary(
                              onPressed: shut,
                              child: Text(w.close),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            actions: phone
                ? const []
                : [
                    CyberdeckButton(
                      isDestructiveAction: true,
                      icon: const Icon(LucideIcons.trash2),
                      onPressed: remove,
                      child: Text(w.removeFile),
                    ),
                    CyberdeckButton.primary(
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
