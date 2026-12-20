part of '../stint_lacquer.dart';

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
      return LacquerStatusView(
        status: LacquerStatus.empty,
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = LacquerTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name.toUpperCase(),
        textAlign: TextAlign.center,
        style: theme.textTheme.label.copyWith(color: theme.colors.textMuted),
      ),
      bubble: (_, item) => LacquerMessageBubble(
        text: w.text(item.comment.text),
        outgoing: item.comment.person == 'maya',
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
        alwaysUse24HourFormat: true,
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      // Send stands on the field's middle while it is one line.
      spacing: LacquerSpacing.small,
      children: [
        Expanded(
          child: LacquerTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        LacquerIconButton(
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
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: LacquerBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, how far it has got over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 56,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null) ...[
          LacquerMedia(
            image: null,
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
            style: const LacquerStyle(
              iconColor: WidgetStatePropertyAll(Color(0x00000000)),
            ),
          ),
          Icon(
            a.kind == AttachmentKind.document
                ? LucideIcons.fileText
                : LucideIcons.image,
            size: 20,
            color: LacquerTheme.of(context).colors.textMuted,
          ),
        ] else
          LacquerMedia(
            image: a.picture,
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
          ),
        if (a.uploading) LacquerSpinner(value: a.sent, size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => LacquerListTile(
    // The row's thumbnail stands on the section's edge, with the well and
    // the facts.
    style: const LacquerStyle(
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.only(
          end: 14,
          top: LacquerSpacing.medium,
          bottom: LacquerSpacing.medium,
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
        ? LacquerIconButton(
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
    final drop = FileDropTarget(
      onDrop: (dropped) => c.attach(t.id, dropped),
      builder: (_, over) => LacquerFileDrop(
        labelText: w.attachments,
        hintText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        chooseLabel: Text(w.addFiles),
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
          LacquerListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return LacquerDescriptionList(
      entries: [
        LacquerDescription(Text(w.createdBy), Text(c.personName(t.createdBy))),
        LacquerDescription(Text(w.created), Text(w.stamp(t.created, now))),
        LacquerDescription(Text(w.lastEdited), Text(w.stamp(t.edited, now))),
        LacquerDescription(
          Text(w.timeTracked),
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showLacquerDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showLacquerToast(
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
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          // A control under its label, its error under it.
          Widget labelled(String label, Widget control, {String? error}) =>
              LacquerField(labelText: label, errorText: error, child: control);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: LacquerScreen(
              topBar: LacquerAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
                backLabel: RawWidgetsLocalizations.of(ctx).backButtonTooltip,
              ),
              maxWidth: LacquerTheme.of(context).metrics.readingWidth,
              // Save is the page's primary key, at its foot.
              // A phone's foot is the key's whole row, as its other bars are.
              footer: commenting
                  ? _writeComment()
                  : SizedBox(
                      width: wide ? null : double.infinity,
                      child: LacquerTooltip(
                        message: widget.studio.shortcut(
                          LogicalKeyboardKey.keyS,
                        ),
                        child: LacquerButton.primary(
                          icon: const Icon(LucideIcons.check),
                          onPressed: d.dirty ? widget.studio.save : null,
                          child: Text(w.save),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: LacquerSpacing.large,
                children: [
                  if (!d.isNew && wide)
                    // A link's plate pads its words: the first place's words start on
                    // the column, its plate out past it.
                    Transform.translate(
                      offset: Offset(
                        Directionality.of(context) == TextDirection.rtl
                            ? LacquerSpacing.small
                            : -LacquerSpacing.small,
                        0,
                      ),
                      child: LacquerBreadcrumb(
                        crumbs: [
                          LacquerCrumb(label: Text(w.tasks), onPressed: up),
                          LacquerCrumb(
                            label: Text(c.projectName(d.original.project)),
                            onPressed: () => up(d.original.project),
                          ),
                          LacquerCrumb(label: Text(w.text(d.original.title))),
                        ],
                      ),
                    ),
                  if (!d.isNew)
                    LacquerTabBar<TaskView>(
                      semanticLabel: w.taskDetail,
                      value: c.taskView,
                      onChanged: c.showTask,
                      tabs: [
                        LacquerSegment(
                          value: TaskView.details,
                          label: Text(w.details),
                        ),
                        LacquerSegment(
                          value: TaskView.comments,
                          label: _commentsTab(unread),
                        ),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: LacquerTag(Text(t.id)),
                    ),
                    LacquerTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    LacquerTextField(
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
                            ? (box.maxWidth - LacquerSpacing.regular) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: LacquerSpacing.regular,
                          runSpacing: LacquerSpacing.large,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: LacquerCombobox<String>(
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
                              child: LacquerCombobox<String>(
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
                    LacquerDatePicker(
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
                          child: LacquerNumberField(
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
                      LacquerSegmentedButton<Priority>(
                        semanticLabel: w.priority,
                        value: t.priority,
                        segments: [
                          for (final p in Priority.values)
                            LacquerSegment(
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
                              LacquerChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    LacquerListGroup(
                      children: [
                        // No card round them: the rows' words start on the
                        // column's edge and their controls end on the rules'
                        // end, as the kit sets a form's rows.
                        LacquerCheckboxListTile(
                          contentPadding: _formRow,
                          title: Text(w.done),
                          value: t.done,
                          onChanged: (v) => d.edit(t.copyWith(done: v)),
                        ),
                        LacquerSwitchListTile(
                          contentPadding: _formRow,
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

/// A row that holds a time in figures at its end and, pressed, opens
/// Lacquer's time picker to change it: on a phone in a sheet from the foot,
/// from 600 px in a dialog.
/// A form row's room: a list row's above and below, none at the ends.
const _formRow = EdgeInsets.symmetric(vertical: LacquerSpacing.medium);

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
    final value = words.clock(minute);
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: LacquerListTile(
        style: const LacquerStyle(padding: WidgetStatePropertyAll(_formRow)),
        title: Text(label),
        subtitle: largeText(context) ? Text(value) : null,
        value: largeText(context) ? null : Text(value),
        onTap: () async {
          var chosen = RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60);
          Widget picker(BuildContext ctx) => StatefulBuilder(
            builder: (ctx, change) => LacquerTimePicker(
              semanticLabel: label,
              value: chosen,
              onChanged: (v) => change(() => chosen = v),
            ),
          );
          final RawTimeOfDay? result;
          if (MediaQuery.sizeOf(context).width < _tabletWidth) {
            result = await showLacquerBottomSheet<RawTimeOfDay>(
              context: context,
              title: Text(label),
              builder: picker,
              footer: [
                Builder(
                  builder: (ctx) => LacquerButton.primary(
                    onPressed: () => Navigator.pop(ctx, chosen),
                    child: Text(words.apply),
                  ),
                ),
              ],
            );
          } else {
            result = await showLacquerDialog<RawTimeOfDay>(
              context: context,
              builder: (ctx) => LacquerDialog(
                title: Text(label),
                content: picker(ctx),
                actions: [
                  LacquerButton.text(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(words.cancel),
                  ),
                  LacquerButton.primary(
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
    final theme = LacquerTheme.of(context);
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
                style: theme.textTheme.label.copyWith(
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
    // The picture as large as the window leaves room for; a desktop's
    // keeps room for its keys under it, scrolling when it must.
    final width = phone
        ? viewerWidth(context, chrome: 360, inset: 96, widest: 720)
        : math.max(
            viewerWidth(context, chrome: 360, inset: 96, widest: 720),
            math.min(480.0, MediaQuery.sizeOf(context).width - 96),
          );
    final theme = LacquerTheme.of(context);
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
          // A phone's pair shares the row: each half keeps its words on one
          // line with less room at its ends, where nothing shows but the panel.
          final pairStyle = phone
              ? const LacquerStyle(
                  padding: WidgetStatePropertyAll(
                    EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: LacquerSpacing.small,
                    ),
                  ),
                )
              : null;
          final removeKey = LacquerButton(
            isDestructiveAction: true,
            style: pairStyle,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = LacquerButton.primary(
            style: pairStyle,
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
                            // desktop: its brass edge, rounded.
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: Builder(
                                builder: (context) {
                                  final look = LacquerTheme.of(context);
                                  final frame = RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      look.shapeScheme.corners.radius(
                                        RawCorner.medium,
                                      ),
                                    ),
                                    side: BorderSide(
                                      color: look.colors.metal,
                                      width: look.stroke,
                                    ),
                                  );
                                  return DecoratedBox(
                                    position: DecorationPosition.foreground,
                                    decoration: ShapeDecoration(shape: frame),
                                    child: ClipPath(
                                      clipper: ShapeBorderClipper(shape: frame),
                                      child: ColoredBox(
                                        color: look.colors.sunk,
                                        child: viewport,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              LacquerPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.label.copyWith(
                                  color: theme.colors.textMuted,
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
                          child: LacquerCarousel(
                            controller: pager,
                            itemCount: files.length,
                            aspectRatio: 4 / 3,
                            semanticLabel: w.attachments,
                            itemBuilder: (_, i) => _slide(files[i]),
                          ),
                        ),
                      ),
              ),
              // Size and sender on one line, the day on the next, for every
              // file: the dialog keeps one height as the files turn.
              Text(
                '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}\n'
                '${w.stamp(a.at, c.repository.now())}',
                style: theme.textTheme.label.copyWith(
                  color: theme.colors.textMuted,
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
          return LacquerDialog(
            style: LacquerStyle(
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
