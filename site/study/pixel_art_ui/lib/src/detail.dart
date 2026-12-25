part of '../stint_pixel_art.dart';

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
    final grid = PixelGrid.of(context);
    if (c.thread(widget.id).isEmpty) {
      return PixelStatusView(
        icon: PixelIcons.comment,
        title: Text(w.noComments),
      );
    }
    return TaskThread(
      model: c,
      task: widget.id,
      gaps: (run: grid.art(2), turn: grid.art(6), day: grid.art(10)),
      day: (ctx, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: PixelTheme.of(ctx).textTheme.caption
            .copyWith(color: PixelTheme.of(ctx).colors.textMuted),
      ),
      bubble: (_, item) => PixelChatBubble(
        side: item.comment.person == 'maya'
            ? PixelChatSide.outgoing
            : PixelChatSide.incoming,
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
      // Send stands on the field's middle while it is one line.
      spacing: PixelGrid.of(ctx).art(4),
      children: [
        Expanded(
          child: PixelTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        PixelButton.primary(onPressed: send, child: Text(w.send)),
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
          PixelMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: Center(
              child: PixelIcon(
                a.kind == AttachmentKind.document
                    ? PixelIcons.document
                    : PixelIcons.image,
                scale: 1,
                color: PixelTheme.of(context).colors.textMuted,
              ),
            ),
          )
        else
          PixelMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: Image(image: a.picture!, fit: BoxFit.cover),
          ),
        if (a.uploading) const PixelSpinner(),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => PixelListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? PixelIconButton(
            flat: true,
            icon: const PixelIcon(PixelIcons.close),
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
      builder: (_, over) => PixelFileUpload(
        labelText: w.attachments,
        buttonLabel: Text(w.addFiles),
        helperText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        onPressed: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        drop,
        if (files.isNotEmpty)
          PixelListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return PixelDescriptionList(
      // Its terms on the column's edge, with the page's other labels.
      style: PixelStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: PixelGrid.of(context).art(2)),
        ),
      ),
      items: [
        PixelDescription(w.createdBy, Text(c.personName(t.createdBy))),
        PixelDescription(w.created, Text(w.stamp(t.created, now))),
        PixelDescription(w.lastEdited, Text(w.stamp(t.edited, now))),
        PixelDescription(
          w.timeTracked,
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showPixelDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showPixelToast(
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
          final grid = PixelGrid.of(ctx);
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
              child: PixelBadge(
                label: t.id,
                icon: PixelIcons.hash,
                tone: PixelBadgeTone.neutral,
              ),
            ),
            PixelTextField(
              labelText: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            PixelTextField(
              labelText: w.notes,
              controller: notes,
              minLines: 3,
              maxLines: 7,
              onChanged: (v) => d.notes(v, w.language),
            ),
            LayoutBuilder(
              builder: (ctx, box) {
                // Side by side the pair fills the row, its outer edges on
                // the Title's; stacked, each takes the row.
                final gap = grid.art(5);
                final width = box.maxWidth >= 560 && em < 1.2
                    ? (box.maxWidth - gap) / 2
                    : box.maxWidth;
                return Wrap(
                  spacing: gap,
                  runSpacing: grid.art(6),
                  children: [
                    // Project and Assignee stand side by side, so they are
                    // one kind of field, and the assignee has to be
                    // searchable.
                    SizedBox(
                      width: width,
                      child: PixelCombobox<String>(
                        labelText: w.project,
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
                      child: PixelCombobox<String>(
                        labelText: w.assignee,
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
            PixelDatePicker(
              labelText: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
            PixelNumberField(
              labelText: w.estimate,
              value: t.estimate.toDouble(),
              min: 5,
              max: 480,
              step: 5,
              errorText: errors['estimate'],
              onChanged: (n) {
                if (n != null) d.edit(t.copyWith(estimate: n.round()));
              },
            ),
            PixelField(
              labelText: w.priority,
              mergeSemantics: false,
              child: PixelSegmentedButton<Priority>(
                semanticLabel: w.priority,
                expanded: true,
                value: t.priority,
                options: [
                  for (final p in Priority.values)
                    PixelToggleOption(value: p, label: w.priorityName(p)),
                ],
                onChanged: (p) => d.edit(t.copyWith(priority: p)),
              ),
            ),
            PixelField(
              labelText: w.labels,
              mergeSemantics: false,
              child: RawChipGroup(
                spacing: grid.art(4),
                runSpacing: grid.art(4),
                children: [
                  for (final l in Label.values)
                    PixelChip(
                      label: Text(w.labelName(l)),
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
                    child: PixelListTile(
                      title: Text(w.done),
                      onTap: () => d.edit(t.copyWith(done: !t.done)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PixelCheckbox(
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
                    child: PixelListTile(
                      title: Text(w.reminder),
                      onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
                      trailing: ExcludeSemantics(
                        child: ExcludeFocus(
                          child: PixelSwitch(
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                // A row like Done's and Reminder's: its name, its time at the
                // end.
                if (t.reminder)
                  PixelListTile(
                    title: Text(w.reminderTime),
                    // The field keeps its own width at the row's end.
                    trailing: IntrinsicWidth(
                      child: PixelTimeField(
                        semanticLabel: w.reminderTime,
                        value: PixelTime(
                          hour: t.reminderMinute ~/ 60,
                          minute: t.reminderMinute % 60,
                        ),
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
                PixelAppBar(
                  style: widget.studio.barRoom,
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: PixelIconButton(
                    flat: true,
                    icon: const PixelIcon(PixelIcons.back),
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
                          PixelBreadcrumb(
                            crumbs: [
                              PixelCrumb(label: w.projects, onPressed: up),
                              PixelCrumb(
                                label: c.projectName(d.original.project),
                                onPressed: () => up(d.original.project),
                              ),
                              PixelCrumb(label: w.text(d.original.title)),
                            ],
                          ),
                          const PixelGapY(6),
                        ],
                        if (!d.isNew)
                          PixelTabBar(
                            semanticLabel: w.taskDetail,
                            expand: true,
                            tabs: [
                              PixelTab(label: Text(w.details)),
                              PixelTab(
                                label: Text(w.comments),
                                badge: switch (c.unread(t.id)) {
                                  0 => null,
                                  final n => PixelBadge(
                                    label: w.number(n),
                                    semanticLabel: w.unreadCount(n),
                                  ),
                                },
                              ),
                            ],
                            selectedIndex: c.taskView.index,
                            onChanged: (i) => c.showTask(TaskView.values[i]),
                          ),
                        const PixelGapY(6),
                        if (commenting)
                          _comments()
                        else
                          for (final (i, field) in fields.indexed) ...[
                            if (i > 0) const PixelGapY(6),
                            field,
                          ],
                      ],
                    ),
                    measure: measure,
                  ),
                ),
                // The page's primary key at its foot: Save, or the field for a
                // comment and its Send, on the form's own edges.
                _Foot(
                  margin: widget.studio.margin,
                  measure: measure,
                  child: commenting
                      ? _writeComment()
                      : PixelTooltip(
                          message: widget.studio.shortcut(
                            LogicalKeyboardKey.keyS,
                          ),
                          child: PixelButton.primary(
                            icon: const PixelIcon(PixelIcons.save),
                            onPressed: d.dirty ? widget.studio.save : null,
                            child: Text(w.save),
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

/// A page's foot: a bar like the top one, its key at the end.
class _Foot extends StatelessWidget {
  const _Foot({
    required this.margin,
    required this.measure,
    required this.child,
  });

  /// The page's margin in art pixels: the foot's row stands on the form's
  /// edges, its start on the page's margin and its end at the [measure].
  final int margin;

  /// The form's measure in art pixels.
  final int measure;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = PixelTheme.of(context).colors;
    final grid = PixelGrid.of(context);
    // A notice stands above the foot, never over its key.
    return RawToasterKeepClear(
      child: PixelPaint(
        painter: (canvas) => canvas
          ..rect(0, 0, canvas.width, canvas.height, c.surface.face)
          ..rect(0, 0, canvas.width, 1, c.edge),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            grid.art(margin),
            grid.art(4),
            0,
            grid.art(4) + grid.ceilExtent(MediaQuery.paddingOf(context).bottom),
          ),
          child: LayoutBuilder(
            builder: (context, box) {
              // The form's width: its measure, or what the margins leave, an
              // even count of art pixels as the form's is.
              final room = math.max(
                0,
                math.min(grid.floor(box.maxWidth) - margin, measure) & ~1,
              );
              return Align(
                alignment: AlignmentDirectional.centerStart,
                child: SizedBox(
                  width: grid.art(room),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: child,
                  ),
                ),
              );
            },
          ),
        ),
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
    final theme = PixelTheme.of(context);
    final w = widget.c.words;
    // The picture whole in the look's sunken frame, as wide as the column: a
    // picture of another shape leaves the well round it, not strips of sheet.
    // The frame fills the slide: its well's ratio is the slide's, less the
    // frame's own 2 art pixels round it.
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: LayoutBuilder(
        builder: (context, box) {
          final rim = 4 * PixelGrid.of(context).unit;
          final ratio = box.hasBoundedHeight && box.maxHeight > rim
              ? math.max(1.0, box.maxWidth - rim) / (box.maxHeight - rim)
              : 4 / 3;
          return Center(
            child: PixelMedia(
              aspectRatio: ratio,
              child: AttachmentPicture(
                a,
                fit: BoxFit.contain,
                fallback: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      PixelIcon(
                        a.kind == AttachmentKind.document
                            ? PixelIcons.document
                            : PixelIcons.image,
                        scale: 2,
                        color: theme.colors.textMuted,
                      ),
                      Text(
                        '${fileType(a)}${w.dot}${w.noPreview}',
                        style: theme.textTheme.caption.copyWith(
                          color: theme.colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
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
    final theme = PixelTheme.of(context);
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
          final removeKey = PixelButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = PixelButton.primary(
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
                              PixelPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.caption.copyWith(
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
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              PixelCarousel(
                                controller: pager,
                                itemCount: files.length,
                                aspectRatio: 4 / 3,
                                showControls: false,
                                semanticLabel: w.attachments,
                                itemBuilder: (_, i) => _slide(files[i]),
                              ),
                              // The look's page dots tell a screen reader the
                              // file shown (the carousel's own draw it only);
                              // the keys either side are off at the ends.
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  PixelIconButton(
                                    icon: const PixelIcon(
                                      PixelIcons.chevronStart,
                                    ),
                                    semanticLabel: w.previousFile,
                                    onPressed: pager.page > 0
                                        ? () => pager.animateToPage(
                                            pager.page - 1,
                                          )
                                        : null,
                                  ),
                                  const PixelGapX(4),
                                  Flexible(
                                    child: PixelPageDots(
                                      pageCount: files.length,
                                      page: pager.page,
                                      onPageChanged: pager.animateToPage,
                                    ),
                                  ),
                                  const PixelGapX(4),
                                  PixelIconButton(
                                    icon: const PixelIcon(
                                      PixelIcons.chevronEnd,
                                    ),
                                    semanticLabel: w.nextFile,
                                    onPressed: pager.page < files.length - 1
                                        ? () => pager.animateToPage(
                                            pager.page + 1,
                                          )
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              Text(
                w.metaLine([
                  w.fileSize(a.size),
                  c.personName(a.person),
                  w.stampInLine(a.at, c.repository.now()),
                ]),
                style: theme.textTheme.caption.copyWith(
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
          return PixelDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, the window's room either side.
            style: phone
                ? null
                : PixelStyle(
                    maximumSize: WidgetStatePropertyAll(
                      Size(
                        width + PixelGrid.of(context).art(16),
                        double.infinity,
                      ),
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
                ? const <Widget>[]
                : [
                    PixelButton(
                      isDestructiveAction: true,
                      onPressed: remove,
                      child: Text(w.removeFile),
                    ),
                    PixelButton.primary(onPressed: shut, child: Text(w.close)),
                  ],
          );
        },
      ),
    );
  }
}
