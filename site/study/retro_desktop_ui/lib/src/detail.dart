part of '../stint_retro_desktop.dart';

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
  @override
  State<_TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<_TaskEditor> {
  StintController get c => widget.studio.c;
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
      return RetroDesktopEmptyState(title: Text(w.noComments));
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: RetroDesktopTheme.of(context).textTheme.meta,
      ),
      bubble: (_, item) => RetroDesktopMessageBubble(
        text: w.text(item.comment.text),
        outgoing: item.comment.person == 'maya',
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
        // A field keeps to the look's measure in a wide window, and Send
        // stays beside it.
        Flexible(
          child: Semantics(
            container: true,
            child: RetroDesktopTextField(
              controller: text,
              hintText: w.writeComment,
            ),
          ),
        ),
        _ToolButton(RetroDesktopGlyphs.send, label: w.send, onPressed: send),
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
                  // No taller than the words' line: the badge stands into the
                  // tab's padding, so this tab is as tall as the next and the
                  // chosen one stays the tallest.
                  child: SizedBox(
                    height: 0,
                    child: OverflowBox(
                      maxHeight: double.infinity,
                      fit: OverflowBoxFit.deferToChild,
                      // A small count in the tab's own face, no taller than
                      // its words: the look's badge stood a bevelled block
                      // in the reading face, nearly the tab's height.
                      child: Builder(
                        builder: (context) => RetroDesktopBadge(
                          unread,
                          style: RetroDesktopStyle(
                            textStyle: WidgetStatePropertyAll(
                              DefaultTextStyle.of(context).style,
                            ),
                            padding: const WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                horizontal: RetroDesktopSpacing.s4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, how far it has got over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph in the frame a
        // picture stands in, so the thumbnails keep one column.
        if (a.picture == null)
          RetroDesktopMedia(
            semanticLabel: w.text(a.name),
            placeholder: ColoredBox(
              color: RetroDesktopTheme.of(context).colors.platinumDark,
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? RetroDesktopGlyphs.fileText
                      : RetroDesktopGlyphs.photos,
                  size: 20,
                  color: RetroDesktopTheme.of(context).colors.textSecondary,
                ),
              ),
            ),
          )
        else
          RetroDesktopMedia(image: a.picture, semanticLabel: w.text(a.name)),
        if (a.uploading)
          RetroDesktopCircularProgressIndicator(value: a.sent, size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => RetroDesktopListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    trailing: a.uploading
        ? RetroDesktopIconButton(
            Icon(RetroDesktopGlyphs.x),
            semanticLabel: w.cancelUpload,
            size: RetroDesktopButtonSize.small,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onPressed: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    // A phone has nothing to let go on a well that says to drop files there:
    // the look's key opens the chooser, under what the files are for. A
    // narrow window that does take drops keeps the well, lit while a file is
    // held over it.
    final drop = phone && !takesDroppedFiles
        ? FileDropTarget(
            onDrop: (dropped) => c.attach(t.id, dropped),
            builder: (_, _) => RetroDesktopFormField(
              labelText: w.attachments,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Text(
                    w.attachHelp,
                    style: RetroDesktopTheme.of(context).textTheme.meta,
                  ),
                  RetroDesktopButton(
                    Text(w.addFiles),
                    onPressed: () => c.addFiles(t.id),
                  ),
                ],
              ),
            ),
          )
        : FileDropTarget(
            onDrop: (dropped) => c.attach(t.id, dropped),
            builder: (_, over) => RetroDesktopFormField(
              labelText: w.attachments,
              child: RetroDesktopFileUpload(
                semanticLabel: w.addFiles,
                // Retro's well says itself where files go; under it, what for.
                hint: w.attachHelp,
                active: over,
                onChoose: () => c.addFiles(t.id),
              ),
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        drop,
        // In a well, as every list of the look stands: its rules are the
        // paper's, and on the machine's grey they were the grey by night.
        if (files.isNotEmpty)
          RetroDesktopWell(
            child: RetroDesktopList(
              children: [for (final a in files) _file(a, shown)],
            ),
          ),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return RetroDesktopDescriptionList([
      RetroDesktopFact(w.createdBy, c.personName(t.createdBy)),
      RetroDesktopFact(w.created, w.stamp(t.created, now)),
      RetroDesktopFact(w.lastEdited, w.stamp(t.edited, now)),
      RetroDesktopFact(
        w.timeTracked,
        tracked == 0 ? w.noTimeYet : w.duration(tracked),
      ),
    ]);
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showRetroDesktopDialog<void>(
        context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showRetroDesktopSnackBar(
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
      final draft = c.draft;
      if (draft == null || draft.task.id != widget.id) {
        return const SizedBox.shrink();
      }
      return ListenableBuilder(
        listenable: draft,
        builder: (ctx, _) {
          final unread = c.unread(draft.task.id);
          final commenting = !draft.isNew && c.taskView == TaskView.comments;
          final t = draft.task,
              e = draft.submitted ? draft.errors(w) : const <String, String>{};
          final desk = RetroDesktopTheme.of(ctx).desk;
          final save = RetroDesktopTooltip(
            message: widget.studio.keys(LogicalKeyboardKey.keyS),
            child: RetroDesktopButton(
              Text(w.save),
              wide: !desk,
              isDefaultAction: true,
              onPressed: draft.dirty ? widget.studio.save : null,
            ),
          );
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: _Pane(
              scroll: false,
              // On a phone Save stands in the page's foot strip; on the desk
              // that strip runs under the whole pane, past the window's
              // frame, so Save closes the window's form as a dialog's
              // default button does.
              footer: desk ? null : (commenting ? _writeComment() : save),
              window: RetroDesktopWindow(
                title: Text(draft.isNew ? w.newTask : w.taskDetail),
                onClose: close,
                info: Text(t.id),
                infoEnd: Text(c.projectName(t.project)),
                icon: Icon(RetroDesktopGlyphs.fileText),
                // The form scrolls under the window's title bar, which stays.
                fills: true,
                child: _WindowScroll(
                  child: RetroDesktopSections(
                    children: [
                      if (!draft.isNew && desk)
                        RetroDesktopBreadcrumb(
                          semanticLabel: w.breadcrumb,
                          items: [
                            RetroDesktopBreadcrumbItem(w.tasks, onPressed: up),
                            RetroDesktopBreadcrumbItem(
                              c.projectName(draft.original.project),
                              onPressed: () => up(draft.original.project),
                            ),
                            RetroDesktopBreadcrumbItem(
                              w.text(draft.original.title),
                            ),
                          ],
                        ),
                      if (!draft.isNew)
                        RetroDesktopTabBar(
                          semanticLabel: w.taskDetail,
                          tabs: [Text(w.details), _commentsTab(unread)],
                          selectedIndex: c.taskView.index,
                          onChanged: (i) => c.showTask(TaskView.values[i]),
                        ),
                      if (commenting) ...[
                        _comments(),
                        if (desk) _writeComment(),
                      ] else ...[
                        // Its own node, as the notes': a window takes a lone
                        // field's semantics into its own node.
                        Semantics(
                          container: true,
                          child: RetroDesktopTextField(
                            labelText: w.title,
                            controller: title,
                            errorText: e['title'],
                            onChanged: (v) => draft.title(v, w.language),
                          ),
                        ),
                        Semantics(
                          container: true,
                          child: RetroDesktopTextArea(
                            labelText: w.notes,
                            controller: notes,
                            lines: 3,
                            onChanged: (v) => draft.notes(v, w.language),
                          ),
                        ),
                        RetroDesktopCombobox<String>(
                          labelText: w.project,
                          requireSelection: true,
                          options: [for (final p in projects) p.id],
                          value: t.project,
                          displayString: c.projectName,
                          errorText: e['project'],
                          onSelected: (p) => draft.edit(t.copyWith(project: p)),
                        ),
                        RetroDesktopCombobox<String>(
                          labelText: w.assignee,
                          hintText: w.selectPerson,
                          requireSelection: true,
                          options: [for (final p in team) p.id],
                          value: t.assignee,
                          displayString: c.personName,
                          errorText: e['assignee'],
                          onSelected: (p) =>
                              draft.edit(t.copyWith(assignee: p)),
                        ),
                        RetroDesktopDateField(
                          labelText: w.due,
                          value: t.due,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2040, 12, 31),
                          errorText: e['due'],
                          onChanged: (day) {
                            if (mounted && identical(c.draft, draft)) {
                              draft.setDue(day);
                            }
                          },
                        ),
                        _FieldGroup(
                          label: w.estimate,
                          error: e['estimate'],
                          child: RetroDesktopNumberField(
                            labelText: w.estimate,
                            value: t.estimate,
                            min: 5,
                            max: 480,
                            step: 5,
                            onChanged: (v) =>
                                draft.edit(t.copyWith(estimate: v)),
                          ),
                        ),
                        // Named as the fields round it are, in the reading face.
                        _FieldGroup(
                          label: w.priority,
                          child: RetroDesktopSegmentedButton<Priority>(
                            label: Text(w.priority),
                            showLabel: false,
                            value: t.priority,
                            segments: [
                              for (final p in Priority.values)
                                RetroDesktopButtonSegment(p, w.priorityName(p)),
                            ],
                            onChanged: (p) =>
                                draft.edit(t.copyWith(priority: p)),
                          ),
                        ),
                        _FieldGroup(
                          label: w.labels,
                          child: RawChipGroup(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final l in Label.values)
                                RetroDesktopChip(
                                  Text(w.labelName(l)),
                                  selected: t.labels.contains(l),
                                  filter: true,
                                  onPressed: () => draft.toggle(l),
                                ),
                            ],
                          ),
                        ),
                        const RetroDesktopDivider.etched(),
                        RetroDesktopCheckRow(
                          label: Text(w.done),
                          value: t.done,
                          onChanged: (v) => draft.edit(t.copyWith(done: v)),
                        ),
                        // An on/off on the period's form is a check box, as
                        // Done's above it: one kind of control, not two.
                        RetroDesktopCheckRow(
                          label: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => draft.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          RetroDesktopTimeField(
                            labelText: w.reminderTime,
                            value: RetroDesktopTime(
                              t.reminderMinute ~/ 60,
                              t.reminderMinute % 60,
                            ),
                            onChanged: (time) => draft.edit(
                              draft.task.copyWith(
                                reminderMinute: time.hour * 60 + time.minute,
                              ),
                            ),
                          ),
                        if (!draft.isNew) ...[
                          _attachments(draft.original, phone: !desk),
                          _facts(draft.original),
                        ],
                        if (desk)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: AlignmentDirectional.centerEnd,
                                child: save,
                              ),
                              // Beside the list, Save scrolled to the end stands
                              // above the pane's notices (80 over a 16 margin).
                              const ToastClearance(band: 96, after: 27),
                            ],
                          ),
                      ],
                    ],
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

/// The window's form, scrolling under its title bar: at most a field's measure
/// wide, at the start of a wider window, so the fields, the rows and Save end
/// at one edge.
///
/// The window's own scroll bar stands at its side while there is more to
/// see, as a period window's does.
class _WindowScroll extends StatefulWidget {
  const _WindowScroll({required this.child});
  final Widget child;
  @override
  State<_WindowScroll> createState() => _WindowScrollState();
}

class _WindowScrollState extends State<_WindowScroll> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RetroDesktopScrollArea(
    controller: scroll,
    child: SingleChildScrollView(
      controller: scroll,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: RetroDesktopTextField.measure,
          ),
          child: widget.child,
        ),
      ),
    ),
  );
}

class _FieldGroup extends StatelessWidget {
  const _FieldGroup({required this.label, this.error, required this.child});
  final String label;
  final String? error;
  final Widget child;
  @override
  Widget build(BuildContext context) =>
      RetroDesktopFormField(labelText: label, errorText: error, child: child);
}

class _ClockSetting extends StatelessWidget {
  const _ClockSetting({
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
  Widget build(BuildContext context) => RetroDesktopListTile(
    isFirst: true,
    title: Text(label),
    note: Text(words.clock(minute)),
    leading: const Icon(RetroDesktopGlyphs.clock),
    onPressed: () async {
      final picked = await showRetroDesktopTimePicker(
        context,
        title: label,
        value: RetroDesktopTime(minute ~/ 60, minute % 60),
        use24Hour: true,
      );
      if (context.mounted && picked != null) {
        onChanged(picked.hour * 60 + picked.minute);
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
    final theme = RetroDesktopTheme.of(context);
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
                    ? RetroDesktopGlyphs.fileText
                    : RetroDesktopGlyphs.photos,
                size: 40,
                color: theme.colors.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textTheme.meta,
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
    final theme = RetroDesktopTheme.of(context);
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
          final removeKey = RetroDesktopButton(
            Text(w.removeFile),
            isDestructiveAction: true,
            wide: phone,
            onPressed: remove,
          );
          final closeKey = RetroDesktopButton(
            Text(w.close),
            isDefaultAction: true,
            wide: phone,
            onPressed: shut,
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
                            // As wide as the title and the keys.
                            SizedBox(
                              height: box.maxWidth * 3 / 4,
                              child: viewport,
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              RetroDesktopPageDots(
                                semanticLabel: w.attachments,
                                count: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.meta,
                              ),
                          ],
                        ),
                      )
                    : RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        itemBuilder: (_, i) => _slide(files[i]),
                        // Keys either side of the marks turn the files; the arrow
                        // keys and a swipe do too.
                        layoutBuilder: (_, viewport, controls) {
                          final rtl =
                              Directionality.of(context) == TextDirection.rtl;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 8,
                            children: [
                              SizedBox(
                                height: math.min(box.maxWidth, width) * 3 / 4,
                                child: viewport,
                              ),
                              Row(
                                children: [
                                  RetroDesktopIconButton(
                                    Icon(
                                      rtl
                                          ? RetroDesktopGlyphs.chevronRight
                                          : RetroDesktopGlyphs.chevronLeft,
                                    ),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: RetroDesktopPageDots(
                                        semanticLabel: w.attachments,
                                        count: controls.count,
                                        selectedIndex: controls.page,
                                        onChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  RetroDesktopIconButton(
                                    Icon(
                                      rtl
                                          ? RetroDesktopGlyphs.chevronLeft
                                          : RetroDesktopGlyphs.chevronRight,
                                    ),
                                    semanticLabel: w.nextFile,
                                    onPressed:
                                        controls.page < controls.count - 1
                                        ? controls.next
                                        : null,
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.textTheme.meta,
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
          return RetroDesktopDialog(
            title: Text(w.text(a.name)),
            content: [
              // The look's dialog gives its content no less than it asks, so the
              // content keeps to the window and scrolls when large text needs it.
              ConstrainedBox(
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
            ],
            actions: phone
                ? const <Widget>[]
                : [
                    RetroDesktopButton(
                      Text(w.removeFile),
                      isDestructiveAction: true,
                      onPressed: remove,
                    ),
                    RetroDesktopButton(
                      Text(w.close),
                      isDefaultAction: true,
                      onPressed: shut,
                    ),
                  ],
          );
        },
      ),
    );
  }
}
