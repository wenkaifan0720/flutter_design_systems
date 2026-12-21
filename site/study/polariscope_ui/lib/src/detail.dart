part of '../stint_polariscope.dart';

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
      return PolariscopeStatusView(
        icon: const PolariscopeIcon(PolariscopeIcons.comment),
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
        style: PolariscopeTheme.of(ctx).textTheme.caption
            .copyWith(color: PolariscopeTheme.of(ctx).colors.inkSoft),
      ),
      bubble: (_, item) => PolariscopeChatBubble(
        side: item.comment.person == 'maya'
            ? PolariscopeChatSide.outgoing
            : PolariscopeChatSide.incoming,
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
          child: PolariscopeTextField(
            controller: text,
            hintText: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        PolariscopeButton.primary(onPressed: send, child: Text(w.send)),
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
          PolariscopeMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: Center(
              child: PolariscopeIcon(
                a.kind == AttachmentKind.document
                    ? PolariscopeIcons.document
                    : PolariscopeIcons.image,
                size: 20,
                color: PolariscopeTheme.of(context).colors.inkSoft,
              ),
            ),
          )
        else
          PolariscopeMedia(
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
            child: Image(image: a.picture!, fit: BoxFit.cover),
          ),
        if (a.uploading) const PolariscopeSpinner(size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => PolariscopeListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? PolariscopeIconButton(
            flat: true,
            small: true,
            icon: const PolariscopeIcon(PolariscopeIcons.close),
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
      builder: (_, over) => PolariscopeFileUpload(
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
          PolariscopeListGroup(
            children: [for (final a in files) _file(a, shown)],
          ),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return PolariscopeDescriptionList(
      items: [
        PolariscopeDescription(w.createdBy, Text(c.personName(t.createdBy))),
        PolariscopeDescription(w.created, Text(w.stamp(t.created, now))),
        PolariscopeDescription(w.lastEdited, Text(w.stamp(t.edited, now))),
        PolariscopeDescription(
          w.timeTracked,
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showPolariscopeDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showPolariscopeToast(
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
          final fields = <Widget>[
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PolariscopeBadge(
                label: t.id,
                tone: PolariscopeTone.neutral,
              ),
            ),
            PolariscopeTextField(
              label: w.title,
              controller: title,
              errorText: errors['title'],
              onChanged: (v) => d.title(v, w.language),
            ),
            PolariscopeTextField(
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
                  runSpacing: 12.0,
                  children: [
                    // Project and Assignee stand side by side, so they are
                    // one kind of field, and the assignee has to be
                    // searchable.
                    SizedBox(
                      width: width,
                      child: PolariscopeCombobox<String>(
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
                      child: PolariscopeCombobox<String>(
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
            PolariscopeDatePicker(
              label: w.due,
              value: t.due,
              firstDate: DateTime(2020),
              lastDate: DateTime(2040, 12, 31),
              currentDate: studyToday,
              errorText: errors['due'],
              onChanged: d.setDue,
            ),
            PolariscopeNumberField(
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
              child: PolariscopeSegmentedButton<Priority>(
                semanticLabel: w.priority,
                expanded: true,
                value: t.priority,
                options: [
                  for (final p in Priority.values)
                    PolariscopeToggleOption(value: p, label: w.priorityName(p)),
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
                    PolariscopeChip(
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
                    child: PolariscopeListTile(
                      title: Text(w.done),
                      onTap: () => d.edit(t.copyWith(done: !t.done)),
                      // The row is the target: its box hugs what it draws,
                      // so it ends on the hairlines' end.
                      trailing: _Hugged(
                        child: PolariscopeCheckbox(
                          value: t.done,
                          onChanged: (v) =>
                              d.edit(t.copyWith(done: v ?? false)),
                        ),
                      ),
                    ),
                  ),
                ),
                MergeSemantics(
                  child: Semantics(
                    toggled: t.reminder,
                    child: PolariscopeListTile(
                      title: Text(w.reminder),
                      onTap: () => d.edit(t.copyWith(reminder: !t.reminder)),
                      trailing: _Hugged(
                        child: PolariscopeSwitch(
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                        ),
                      ),
                    ),
                  ),
                ),
                // The time field under its row, on the rows' and the
                // hairlines' 16, its label as far under the hairline as the
                // rows' words.
                if (t.reminder)
                  Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      16,
                      18,
                      16,
                      12,
                    ),
                    child: PolariscopeTimeField(
                      label: w.reminderTime,
                      value: PolariscopeTimeOfDay(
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
                PolariscopeAppBar(
                  title: Text(d.isNew ? w.newTask : w.taskDetail),
                  leading: PolariscopeIconButton(
                    flat: true,
                    icon: const PolariscopeIcon(PolariscopeIcons.back),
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
                          // The first crumb's words stand on the pane's edge,
                          // the plastic round them reaching past it.
                          Transform.translate(
                            offset: Offset(
                              Directionality.of(context) == TextDirection.rtl
                                  ? 5
                                  : -5,
                              0,
                            ),
                            child: PolariscopeBreadcrumb(
                              semanticLabel: w.breadcrumb,
                              crumbs: [
                                PolariscopeCrumb(
                                  label: w.projects,
                                  onPressed: up,
                                ),
                                PolariscopeCrumb(
                                  label: c.projectName(d.original.project),
                                  onPressed: () => up(d.original.project),
                                ),
                                PolariscopeCrumb(
                                  label: w.text(d.original.title),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        if (!d.isNew)
                          PolariscopeTabBar(
                            semanticLabel: w.taskDetail,
                            tabs: [
                              PolariscopeTab(label: w.details),
                              PolariscopeTab(
                                label: w.comments,
                                badge: switch (c.unread(t.id)) {
                                  0 => null,
                                  final n => PolariscopeBadge(
                                    label: w.number(n),
                                    semanticLabel: w.unreadCount(n),
                                  ),
                                },
                              ),
                            ],
                            selectedIndex: c.taskView.index,
                            onChanged: (i) => c.showTask(TaskView.values[i]),
                          ),
                        const SizedBox(height: 12),
                        if (commenting)
                          _comments()
                        else
                          for (final (i, field) in fields.indexed) ...[
                            if (i > 0) const SizedBox(height: 12),
                            field,
                          ],
                      ],
                    ),
                    measure: _reading,
                    // Beside the list the task stands in the middle of its
                    // pane, the same room either side.
                    centred: wide,
                  ),
                ),
                // The page's primary key at its foot: Save, or the field for a
                // comment and its Send.
                _Foot(
                  child: widget.studio.atBodyEnd(
                    measure: _reading,
                    centred: wide,
                    commenting
                        ? _writeComment()
                        : PolariscopeTooltip(
                            message: widget.studio.shortcut(
                              LogicalKeyboardKey.keyS,
                            ),
                            child: PolariscopeButton.primary(
                              icon: const PolariscopeIcon(
                                PolariscopeIcons.save,
                              ),
                              onPressed: d.dirty ? widget.studio.save : null,
                              child: Text(w.save),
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
    final c = PolariscopeTheme.of(context).colors;
    // A notice stands above the foot, never over its key.
    return RawToasterKeepClear(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.stage,
          border: Border(top: BorderSide(color: c.rule)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            0,
            8.0,
            0,
            8.0 + MediaQuery.paddingOf(context).bottom.ceilToDouble(),
          ),
          child: child,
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
      PolariscopeField(labelText: label, child: child);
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
    final theme = PolariscopeTheme.of(context);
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
              PolariscopeIcon(
                a.kind == AttachmentKind.document
                    ? PolariscopeIcons.document
                    : PolariscopeIcons.image,
                size: 40,
                color: theme.colors.inkSoft,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.caption.copyWith(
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
    final theme = PolariscopeTheme.of(context);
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
          final removeKey = PolariscopeButton(
            isDestructiveAction: true,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = PolariscopeButton.primary(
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
                              PolariscopePageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.caption.copyWith(
                                  color: theme.colors.inkSoft,
                                ),
                              ),
                          ],
                        ),
                      )
                    : PolariscopeCarousel(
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
                style: theme.textTheme.caption.copyWith(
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
          return PolariscopeDialog(
            // A desktop's viewer is the look's large dialog: the picture as
            // wide as the window gives it, the dialog's 22 either side.
            maxWidth: phone ? 400 : width + 44,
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
                    PolariscopeButton(
                      isDestructiveAction: true,
                      onPressed: remove,
                      child: Text(w.removeFile),
                    ),
                    PolariscopeButton.primary(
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

/// A control in a row that is its target: no room of its own round what it
/// draws, out of the focus order and read with the row.
class _Hugged extends StatelessWidget {
  const _Hugged({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: RawTapTargetScope(
        targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
        child: child,
      ),
    ),
  );
}
