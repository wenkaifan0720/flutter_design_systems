part of '../stint_keycap.dart';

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
      return KeycapStatusView(
        status: KeycapStatus.empty,
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = KeycapTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name.toUpperCase(),
        textAlign: TextAlign.center,
        style: theme.textTheme.legend,
      ),
      bubble: (_, item) => KeycapMessageBubble(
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
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: KeycapSpacing.small,
      children: [
        Expanded(
          child: KeycapTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        KeycapIconButton(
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

  /// The Comments tab's legend, with the count of what is unread after it
  /// as the look's badge. A plain [WidgetSpan], so the legend's words alone
  /// size the key: the words a screen reader hears ([_commentsHeard]) made it
  /// wider than its share, and the bar hugged its keys only while a count
  /// showed.
  Widget _commentsTab(int unread) => unread == 0
      ? Text(w.comments)
      : Text.rich(
          TextSpan(
            children: [
              TextSpan(text: w.comments),
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 6),
                  child: KeycapBadge(count: unread),
                ),
              ),
            ],
          ),
        );

  /// What a screen reader hears for the Comments tab: its name and the count.
  String? _commentsHeard(int unread) =>
      unread == 0 ? null : '${w.comments}${w.unreadSuffix(unread)}';

  /// A file's thumbnail, and while it is on its way, how far it has got over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          KeycapMedia(
            semanticLabel: w.text(a.name),
            aspectRatio: 4 / 3,
            placeholder: Icon(
              a.kind == AttachmentKind.document
                  ? LucideIcons.fileText
                  : LucideIcons.image,
              size: 20,
              color: KeycapTheme.of(context).colors.textMuted,
            ),
          )
        else
          KeycapMedia(
            image: a.picture,
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading) KeycapSpinner(size: 24, value: a.sent),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => KeycapListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? KeycapIconButton(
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
      builder: (_, over) => KeycapDropZone(
        label: Text(w.attachments),
        buttonLabel: Text(w.addFiles),
        hint: Text(takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp),
        active: over,
        onPressed: () => c.addFiles(t.id),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.regular,
      children: [
        drop,
        if (files.isNotEmpty)
          KeycapListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return KeycapDescriptionList(
      items: [
        (term: Text(w.createdBy), value: Text(c.personName(t.createdBy))),
        (term: Text(w.created), value: Text(w.stamp(t.created, now))),
        (term: Text(w.lastEdited), value: Text(w.stamp(t.edited, now))),
        (
          term: Text(w.timeTracked),
          value: Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showKeycapDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showKeycapToast(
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
          final wide = MediaQuery.sizeOf(ctx).width >= 600;
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: KeycapScreen(
              topBar: KeycapAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                onBack: close,
              ),
              maxWidth: KeycapMetrics.readingWidth,
              // Save is the page's accent key, at its foot.
              // A phone's foot is the key's whole row, as its other bars are.
              footer: commenting
                  ? _writeComment()
                  : SizedBox(
                      width: wide ? null : double.infinity,
                      child: KeycapTooltip(
                        message: widget.studio.shortcut(
                          LogicalKeyboardKey.keyS,
                        ),
                        child: KeycapButton.accent(
                          icon: const Icon(LucideIcons.check),
                          onPressed: d.dirty ? widget.studio.save : null,
                          child: Text(w.save),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: KeycapSpacing.large,
                children: [
                  if (!d.isNew && wide)
                    // A place's plate pads its words: the first place's
                    // words start on the column, its plate out past it.
                    Transform.translate(
                      offset: Offset(
                        Directionality.of(context) == TextDirection.rtl
                            ? KeycapSpacing.tight + 2
                            : -(KeycapSpacing.tight + 2),
                        0,
                      ),
                      child: KeycapBreadcrumb(
                        semanticLabel: w.breadcrumb,
                        crumbs: [
                          KeycapCrumb(Text(w.projects), onPressed: up),
                          KeycapCrumb(
                            Text(c.projectName(d.original.project)),
                            onPressed: () => up(d.original.project),
                          ),
                          KeycapCrumb(Text(w.text(d.original.title))),
                        ],
                      ),
                    ),
                  if (!d.isNew)
                    KeycapTabBar<TaskView>(
                      semanticLabel: w.taskDetail,
                      value: c.taskView,
                      onChanged: c.showTask,
                      tabs: [
                        KeycapSegment(
                          value: TaskView.details,
                          label: Text(w.details),
                        ),
                        KeycapSegment(
                          value: TaskView.comments,
                          label: _commentsTab(unread),
                          semanticLabel: _commentsHeard(unread),
                        ),
                      ],
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: KeycapTag(
                        Text(t.id),
                        icon: Icon(LucideIcons.hash),
                      ),
                    ),
                    KeycapTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    KeycapTextField(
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
                            ? (box.maxWidth - KeycapSpacing.regular) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: KeycapSpacing.regular,
                          runSpacing: KeycapSpacing.large,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: KeycapCombobox<String>(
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
                              child: KeycapCombobox<String>(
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
                    KeycapDateField(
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
                      children: [
                        ExcludeSemantics(
                          child: KeycapFieldLabel(Text(w.estimate)),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: KeycapStepper(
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
                        if (errors['estimate'] case final error?)
                          KeycapFieldMessage(errorText: error),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ExcludeSemantics(
                          child: KeycapFieldLabel(Text(w.priority)),
                        ),
                        KeycapSegmentedButton<Priority>(
                          semanticLabel: w.priority,
                          expand: true,
                          selected: {t.priority},
                          segments: [
                            for (final p in Priority.values)
                              KeycapSegment(
                                value: p,
                                label: Text(w.priorityName(p)),
                              ),
                          ],
                          onSelectionChanged: (p) =>
                              d.edit(t.copyWith(priority: p.first)),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ExcludeSemantics(
                          child: KeycapFieldLabel(Text(w.labels)),
                        ),
                        RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              KeycapChip(
                                Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ],
                    ),
                    KeycapListGroup(
                      children: [
                        // The row is one target with its key: its words press
                        // the box as the box does.
                        MergeSemantics(
                          child: Semantics(
                            checked: t.done,
                            child: KeycapListTile(
                              title: Text(w.done),
                              showChevron: false,
                              onTap: () => d.edit(t.copyWith(done: !t.done)),
                              trailing: ExcludeSemantics(
                                child: ExcludeFocus(
                                  child: KeycapCheckbox(
                                    value: t.done,
                                    onChanged: (v) =>
                                        d.edit(t.copyWith(done: v ?? false)),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        KeycapSwitchListTile(
                          title: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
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

/// A row that holds a time on the small cap at its end and, pressed, opens
/// Keycap's time picker to change it: on a phone in a sheet from the foot,
/// from 600 px in a dialog.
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
  Widget build(BuildContext context) => KeycapListTile(
    title: Text(label),
    value: Text(words.clock(minute)),
    onTap: () async {
      var chosen = RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60);
      Widget picker(BuildContext ctx) => StatefulBuilder(
        builder: (ctx, change) => KeycapTimePicker(
          labelText: label,
          value: chosen,
          minuteStep: 1,
          onChanged: (v) => change(() => chosen = v),
        ),
      );
      final RawTimeOfDay? result;
      if (MediaQuery.sizeOf(context).width < 600) {
        result = await showKeycapBottomSheet<RawTimeOfDay>(
          context: context,
          title: Text(label),
          builder: picker,
          footer: [
            Builder(
              builder: (ctx) => KeycapButton.accent(
                onPressed: () => Navigator.pop(ctx, chosen),
                child: Text(words.apply),
              ),
            ),
          ],
        );
      } else {
        result = await showKeycapDialog<RawTimeOfDay>(
          context: context,
          builder: (ctx) => KeycapDialog(
            title: Text(label),
            content: picker(ctx),
            actions: [
              KeycapButton.text(
                onPressed: () => Navigator.pop(ctx),
                child: Text(words.cancel),
              ),
              KeycapButton.accent(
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
    final theme = KeycapTheme.of(context);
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
    final theme = KeycapTheme.of(context);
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
                            // Set in a well as the look's carousel sets it on a
                            // desktop.
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: KeycapWell(
                                padding: const EdgeInsets.all(
                                  KeycapSpacing.tight,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    theme.radius(RawCorner.medium) -
                                        KeycapSpacing.tight,
                                  ),
                                  child: viewport,
                                ),
                              ),
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              KeycapPageDots(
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
                    : KeycapCarousel(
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
                style: theme.textTheme.secondary,
              ),
            ],
          );
          // Keycap's dialog shares the row between its keys below 600 wide.
          return KeycapDialog(
            // On a desktop the picture is shown large: the dialog stands as
            // wide as the picture and its margins.
            style: phone
                ? null
                : KeycapStyle(
                    maximumSize: WidgetStatePropertyAll(
                      Size(width + 2 * KeycapSpacing.large, double.infinity),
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
              KeycapButton(
                isDestructiveAction: true,
                onPressed: remove,
                child: Text(w.removeFile),
              ),
              KeycapButton.accent(onPressed: shut, child: Text(w.close)),
            ],
          );
        },
      ),
    );
  }
}
