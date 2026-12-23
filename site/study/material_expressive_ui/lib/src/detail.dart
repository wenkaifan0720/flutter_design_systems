part of '../stint_material_expressive.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.studio, required this.id});
  final _WorkspaceState studio;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  _WorkspaceState get studio => widget.studio;
  StintController get c => studio.c;
  StintWords get w => c.words;
  late final title = TextEditingController(text: w.text(c.draft!.task.title));
  late final notes = TextEditingController(text: w.text(c.draft!.task.notes));
  late final assignee = TextEditingController(
    text: c.personName(c.draft!.task.assignee),
  );
  late final project = TextEditingController(
    text: c.projectName(c.draft!.task.project),
  );

  /// The page is laid out anew where its Save foot comes or goes with the view:
  /// under this key the tabs stay as they are, so their mark moves.
  final tabs = GlobalKey();

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    assignee.dispose();
    project.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return ExpressiveEmptyState(
        icon: const Icon(ExpressiveSymbols.comment),
        title: Text(w.noComments),
      );
    }

    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.expressiveTheme.type.labelMedium.copyWith(
          color: context.expressiveTheme.colors.onSurfaceVariant,
        ),
      ),
      bubble: (_, item) => ExpressiveMessageBubble(
        text: Text(w.text(item.comment.text)),
        side: item.comment.person == 'maya'
            ? ExpressiveMessageSide.outgoing
            : ExpressiveMessageSide.incoming,
        position: ExpressiveMessagePosition.values.byName(item.position.name),
        author: Text(c.personName(item.comment.person)),
        time: item.comment.at,
        status: ExpressiveMessageStatus.values
            .asNameMap()[item.comment.status?.name],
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
          // A rounded field with no line under it: Expressive's tonal
          // colours fill it and draw no indicator, so no straight line stops
          // where the round corners turn.
          child: ExpressiveTextArea(
            controller: text,
            rounded: true,
            tonal: true,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        // The send circle ends on the row's end, as the bubbles over it:
        // its tap room grows inwards, not past the edge.
        RawTapTargetPadding(
          alignment: AlignmentDirectional.centerEnd,
          child: ExpressiveTooltip.plain(
            message: Text(w.send),
            child: ExpressiveIconButton.filled(
              const Icon(ExpressiveSymbols.send),
              style: const ExpressiveComponentThemeData(
                tapTargetSize: Size.zero,
              ),
              semanticLabel: w.send,
              onPressed: send,
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await studio.mayLeave() && mounted) c.openTask(null);
  }

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> up([String? project]) async {
    if (!await studio.mayLeave() || !mounted) return;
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
          ExpressiveMedia(
            aspectRatio: 4 / 3,
            corner: ExpressiveCorner.extraSmall,
            semanticLabel: w.text(a.name),
            placeholder: ColoredBox(
              color: context.expressiveTheme.colors.surfaceContainerHighest,
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? ExpressiveSymbols.description
                      : ExpressiveSymbols.image,
                  size: 20,
                  color: context.expressiveTheme.colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          ExpressiveMedia(
            image: a.picture,
            aspectRatio: 4 / 3,
            corner: ExpressiveCorner.extraSmall,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading)
          SizedBox.square(
            dimension: 24,
            child: ExpressiveCircularProgressIndicator(value: a.sent),
          ),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => ExpressiveListTile(
    // The row's thumbnail stands on the section's edge, with the field, the
    // well and the facts.
    style: ExpressiveComponentThemeData(
      padding: WidgetStatePropertyAll(
        ExpressiveListTile.defaultContentPadding.copyWith(start: 0),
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
        ? ExpressiveIconButton(
            Icon(ExpressiveSymbols.close),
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
      builder: (_, over) => ExpressiveFileUpload(
        labelText: w.attachments,
        semanticLabel: w.attachments,
        helperText: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        browseLabel: Text(w.addFiles),
        dragging: over,
        onBrowse: () => c.addFiles(t.id),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [drop, for (final a in files) _file(a, shown)],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return ExpressiveDescriptionList(
      items: [
        ExpressiveDescriptionItem(
          Text(w.createdBy),
          Text(c.personName(t.createdBy)),
        ),
        ExpressiveDescriptionItem(
          Text(w.created),
          Text(w.stamp(t.created, now)),
        ),
        ExpressiveDescriptionItem(
          Text(w.lastEdited),
          Text(w.stamp(t.edited, now)),
        ),
        ExpressiveDescriptionItem(
          Text(w.timeTracked),
          Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showExpressiveDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showExpressiveSnackBar(
      studio.notices.forDetail(context),
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      duration: ExpressiveSnackBarDuration.long,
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
            child: ExpressiveScaffold(
              topBar: ExpressiveAppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: studio.icon(
                  ExpressiveSymbols.arrowBack,
                  w.back,
                  close,
                ),
              ),
              footer: commenting && !wide ? _writeComment() : null,
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 16,
                    children: [
                      if (!d.isNew && wide)
                        // The first step's words stand on the page's edge, the
                        // press round them reaching past it, as a text
                        // button's label lines up with the words around it.
                        Transform.translate(
                          offset: Offset(
                            Directionality.of(context) == TextDirection.rtl
                                ? ExpressiveSpacing.s12
                                : -ExpressiveSpacing.s12,
                            0,
                          ),
                          child: ExpressiveBreadcrumb(
                            semanticLabel: w.breadcrumb,
                            items: [
                              ExpressiveBreadcrumbItem(
                                Text(w.projects),
                                onPressed: up,
                              ),
                              ExpressiveBreadcrumbItem(
                                Text(c.projectName(d.original.project)),
                                onPressed: () => up(d.original.project),
                              ),
                              ExpressiveBreadcrumbItem(
                                Text(w.text(d.original.title)),
                              ),
                            ],
                          ),
                        ),
                      if (!d.isNew)
                        ExpressiveTabBar(
                          key: tabs,
                          selectedIndex: c.taskView.index,
                          onChanged: (i) => c.showTask(TaskView.values[i]),
                          tabs: [
                            ExpressiveTab(label: Text(w.details)),
                            ExpressiveTab(
                              label: Text(w.comments),
                              badge: unread == 0
                                  ? null
                                  : ExpressiveBadge(
                                      label: Text(w.number(unread)),
                                      semanticLabel: w.unreadCount(unread),
                                    ),
                            ),
                          ],
                        ),
                      if (commenting) ...[
                        _comments(),
                        if (wide) _writeComment(),
                      ] else ...[
                        ExpressiveText(
                          t.id,
                          role: ExpressiveTextRole.label,
                          color: context.expressiveTheme.colors.primary,
                        ),
                        ExpressiveTextField(
                          labelText: w.title,
                          controller: title,
                          errorText: errors['title'],
                          onChanged: (v) => d.title(v, w.language),
                        ),
                        ExpressiveTextArea(
                          labelText: w.notes,
                          controller: notes,
                          onChanged: (v) => d.notes(v, w.language),
                        ),
                        ExpressiveCombobox<String>(
                          labelText: w.project,
                          semanticLabel: w.project,
                          leading: MediaQuery.textScalerOf(ctx).scale(1) > 1.4
                              ? null
                              : const ExpressiveIcon(ExpressiveSymbols.folder),
                          controller: project,
                          options: [
                            for (final p in projects)
                              ExpressiveSelectOption(p.id, w.text(p.name)),
                          ],
                          errorText: errors['project'],
                          onSelected: (o) =>
                              d.edit(t.copyWith(project: o.value)),
                        ),
                        ExpressiveCombobox<String>(
                          labelText: w.assignee,
                          hintText: w.selectPerson,
                          semanticLabel: w.assignee,
                          leading: const ExpressiveIcon(
                            ExpressiveSymbols.person,
                          ),
                          controller: assignee,
                          options: [
                            for (final p in team)
                              ExpressiveSelectOption(p.id, c.personName(p.id)),
                          ],
                          errorText: errors['assignee'],
                          emptyBuilder: (_) => Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(w.noPeople),
                          ),
                          onSelected: (o) =>
                              d.edit(t.copyWith(assignee: o.value)),
                        ),
                        _DateLine(
                          label: w.due,
                          calendarLabel: w.calendar,
                          value: d.dueIncomplete ? null : t.due,
                          fallback: t.due,
                          onChanged: d.setDue,
                          format: w.dueDate,
                          error: errors['due'],
                        ),
                        _Heading(w.estimate),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: ExpressiveNumberField(
                            labelText: w.estimate,
                            value: t.estimate,
                            min: 5,
                            max: 480,
                            step: 5,
                            format: w.number,
                            onChanged: (v) => d.edit(t.copyWith(estimate: v)),
                          ),
                        ),
                        _Heading(w.priority),
                        ExpressiveSegmentedButton(
                          value: t.priority,
                          segments: [
                            for (final p in Priority.values)
                              ExpressiveButtonSegment(
                                p,
                                Text(w.priorityName(p)),
                              ),
                          ],
                          onChanged: (v) => d.edit(t.copyWith(priority: v)),
                        ),
                        _Heading(w.labels),
                        RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              ExpressiveChip.filter(
                                Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onPressed: () => d.toggle(l),
                              ),
                          ],
                        ),
                        // One segmented list: each a list item, its title on
                        // one start and its control at the end.
                        ExpressiveListSection(
                          children: [
                            ExpressiveListTile.toggleable(
                              title: Text(w.done),
                              value: t.done,
                              onChanged: (v) => d.edit(t.copyWith(done: v)),
                              trailing: ExpressiveCheckbox.mark(value: t.done),
                            ),
                            ExpressiveListTile.toggleable(
                              title: Text(w.reminder),
                              value: t.reminder,
                              onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                              trailing: ExpressiveSwitch.mark(
                                value: t.reminder,
                              ),
                            ),
                            if (t.reminder)
                              _ClockLine(
                                label: w.reminderTime,
                                value: t.reminderMinute,
                                words: w,
                                onChanged: (v) =>
                                    d.edit(t.copyWith(reminderMinute: v)),
                              ),
                          ],
                        ),
                        if (!d.isNew) ...[
                          _attachments(d.original, phone: !wide),
                          _facts(d.original),
                        ],
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ExpressiveTooltip.plain(
                                message: Text(
                                  '${w.save}  ${studio.shortcut(LogicalKeyboardKey.keyS)}',
                                ),
                                child: ExpressiveFilledButton(
                                  icon: Icon(ExpressiveSymbols.check),
                                  onPressed: d.dirty ? studio.save : null,
                                  child: Text(w.save),
                                ),
                              ),
                            ),
                            // Beside the list, Save scrolled to the end stands
                            // above the pane's snack bar (72 with its margins).
                            const ToastClearance(band: 72, after: 8),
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

class _DateLine extends StatelessWidget {
  const _DateLine({
    required this.label,
    required this.calendarLabel,
    required this.value,
    required this.fallback,
    required this.onChanged,
    required this.format,
    this.error,
  });
  final String label, calendarLabel;
  final DateTime? value;
  final DateTime fallback;
  final ValueChanged<DateTime?> onChanged;
  // The page's own date order (Nov 20, 2026), as its stamps read.
  final String Function(DateTime day) format;
  final String? error;
  @override
  Widget build(BuildContext context) => ExpressiveDockedDatePicker(
    label: label,
    value: value ?? fallback,
    format: format,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    supportingText: error,
    onChanged: onChanged,
  );
}

class _ClockLine extends StatelessWidget {
  const _ClockLine({
    required this.label,
    required this.value,
    required this.words,
    required this.onChanged,
  });
  final String label;
  final int value;
  final StintWords words;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => ExpressiveListTile(
    title: Text(label),
    // The time at the end, where Done's and Reminder's controls stand.
    trailing: Text(words.clock(value)),
    onTap: () async {
      final time = await showExpressiveTimePicker(
        context: context,
        initialHour: value ~/ 60,
        initialMinute: value % 60,
        is24Hour: true,
        initialMode: ExpressiveTimePickerMode.input,
      );
      if (context.mounted && time != null) {
        onChanged(time.hour * 60 + time.minute);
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
    final theme = context.expressiveTheme;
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
                    ? ExpressiveSymbols.description
                    : ExpressiveSymbols.image,
                size: 40,
                color: theme.colors.onSurfaceVariant,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.type.labelMedium.copyWith(
                  color: theme.colors.onSurfaceVariant,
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
    // The look's dialog is at most 560 wide with 24 inside each edge, so the
    // picture is never wider than 512: a wider one would be squeezed and its
    // 4:3 frame left taller than the picture.
    final width = math.min(
      512.0,
      phone
          ? viewerWidth(context, chrome: 360, inset: 128, widest: 720)
          : math.max(
              viewerWidth(context, chrome: 360, inset: 128, widest: 720),
              math.min(480.0, MediaQuery.sizeOf(context).width - 96),
            ),
    );
    final theme = context.expressiveTheme;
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
          final removeKey = ExpressiveOutlinedButton(
            // Removing loses the file: its words in the error colour, as the
            // wide dialog's destructive action draws them.
            style: ExpressiveComponentThemeData(
              foregroundColor: WidgetStatePropertyAll(
                ctx.expressiveTheme.colors.error,
              ),
            ),
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = ExpressiveFilledButton(
            onPressed: shut,
            child: Text(w.close),
          );
          final body = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              // The look's dialog measures its content, so the picture keeps a
              // width of its own.
              SizedBox(
                width: width,
                child: phone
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
                            SizedBox(height: width * 3 / 4, child: viewport),
                            if (controls.count * 48 <= width)
                              ExpressivePageDots(
                                semanticLabel: w.attachments,
                                pageCount: controls.count,
                                page: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.type.labelMedium.copyWith(
                                  color: theme.colors.onSurfaceVariant,
                                ),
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
                              SizedBox(height: width * 3 / 4, child: viewport),
                              Row(
                                children: [
                                  ExpressiveIconButton(
                                    Icon(
                                      rtl
                                          ? ExpressiveSymbols.chevronRight
                                          : ExpressiveSymbols.chevronLeft,
                                    ),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: ExpressivePageDots(
                                        semanticLabel: w.attachments,
                                        pageCount: controls.count,
                                        page: controls.page,
                                        onChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  ExpressiveIconButton(
                                    Icon(
                                      rtl
                                          ? ExpressiveSymbols.chevronLeft
                                          : ExpressiveSymbols.chevronRight,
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
                style: theme.type.labelMedium.copyWith(
                  color: theme.colors.onSurfaceVariant,
                ),
              ),
              // M3's dialog keys: each as wide as its words, at the end.
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: 8,
                    overflowSpacing: 8,
                    children: [removeKey, closeKey],
                  ),
                ),
            ],
          );
          return ExpressiveDialog(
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
                ? const <ExpressiveDialogAction>[]
                : [
                    ExpressiveDialogAction(
                      Text(w.removeFile),
                      isDestructiveAction: true,
                      closesDialog: false,
                      onPressed: remove,
                    ),
                    ExpressiveDialogAction(
                      Text(w.close),
                      filled: true,
                      closesDialog: false,
                      onPressed: shut,
                    ),
                  ],
          );
        },
      ),
    );
  }
}
