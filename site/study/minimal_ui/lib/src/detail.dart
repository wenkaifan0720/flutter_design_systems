part of '../stint_minimal.dart';

/// The page's column, its gutters included: the form and its footer, the
/// bar's title, the crumbs and the tabs stand in it.
const _measure = 620 + 2 * MinimalChromeMetrics.gutter;

/// [child] on the page's column: what is past [_measure] becomes padding,
/// half at each side, as the scaffold holds its bar and footer.
class _OnMeasure extends StatelessWidget {
  const _OnMeasure(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: box.hasBoundedWidth
            ? math.max(0.0, box.maxWidth - _measure) / 2
            : 0,
      ),
      child: child,
    ),
  );
}

class _TaskEditor extends StatefulWidget {
  const _TaskEditor({required this.workspace, required this.id});
  final _WorkspaceState workspace;
  final String id;
  @override
  State<_TaskEditor> createState() => _EditorState();
}

class _EditorState extends State<_TaskEditor> {
  _WorkspaceState get studio => widget.workspace;
  StintController get c => studio.c;
  StintWords get w => c.words;
  late final TextEditingController title, notes;
  @override
  void initState() {
    super.initState();
    final task = c.draft?.task;
    title = TextEditingController(text: task == null ? '' : w.text(task.title));
    notes = TextEditingController(text: task == null ? '' : w.text(task.notes));
  }

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return MinimalEmptyState(
        icon: Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final t = context.minimalTheme;
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: t.caption.copyWith(color: t.mutedForeground),
      ),
      bubble: (_, item) => MinimalMessageBubble(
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

  Future<void> close() async {
    if (await studio.mayLeave() && mounted) c.openTask(null);
  }

  /// The Comments tab's name, with the count of what is unread after it.
  Widget _commentsTab(int unread) {
    if (unread == 0) return Text(w.comments);
    final theme = context.minimalTheme;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: w.comments),
          BadgeSpan(
            semanticsLabel: w.unreadSuffix(unread),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 6),
              child: Text(
                w.number(unread),
                // Minimal's count beside a label: its mono face at 11.
                style: theme.mono.copyWith(
                  fontSize: 11,
                  color: theme.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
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
          AspectRatio(
            aspectRatio: 4 / 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.minimalTheme.muted,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: context.minimalTheme.border),
              ),
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.minimalTheme.mutedForeground,
                ),
              ),
            ),
          )
        else
          MinimalMedia.photo(
            a.picture!,
            radius: 6,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading)
          MinimalCircularProgressIndicator(value: a.sent, size: 24),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => MinimalListTile(
    leading: ExcludeSemantics(child: _thumb(a)),
    leadingWidth: 48,
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    chevron: !a.uploading,
    trailing: a.uploading
        ? MinimalIconButton(
            const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          )
        : null,
    onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
  );

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final theme = context.minimalTheme;
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    final drop = FileDropTarget(
      onDrop: (dropped) => c.attach(t.id, dropped),
      builder: (_, over) => MinimalFileUpload(
        title: w.addFiles,
        hint: takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp,
        dragOver: over,
        onBrowse: () => c.addFiles(t.id),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(w.attachments, style: theme.caption.medium.c(theme.foreground)),
        // The rows stand on the form's keyline, with the fields and facts.
        if (files.isNotEmpty)
          MinimalListSection(
            gutter: false,
            children: [for (final a in files) _file(a, shown)],
          ),
        drop,
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return MinimalDescriptionList(
      properties: [
        MinimalProperty(
          icon: const Icon(LucideIcons.user),
          label: w.createdBy,
          value: c.personName(t.createdBy),
        ),
        MinimalProperty(
          icon: const Icon(LucideIcons.calendarPlus),
          label: w.created,
          value: w.stamp(t.created, now),
        ),
        MinimalProperty(
          icon: const Icon(LucideIcons.pencil),
          label: w.lastEdited,
          value: w.stamp(t.edited, now),
        ),
        MinimalProperty(
          icon: const Icon(LucideIcons.timer),
          label: w.timeTracked,
          value: tracked == 0 ? w.noTimeYet : w.duration(tracked),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index]: a phone's sheet, which a
  /// drag down closes; from 600 px a dialog centred in the window at a
  /// sheet's measure, as the other task sheets are.
  Future<void> _view(List<Attachment> shown, int index) {
    // The sheet's title names the file in view, on the close key's line, and
    // changes as the files turn. The viewer lets the pager go with the sheet.
    final pager = RawCarouselController(initialPage: index);
    return _raise<void>(
      context,
      width: MinimalBottomSheet.centredWidth,
      title: ListenableBuilder(
        listenable: pager,
        builder: (_, _) =>
            Text(w.text(shown[pager.page.clamp(0, shown.length - 1)].name)),
      ),
      builder: (_) =>
          _Viewer(c: c, files: shown, pager: pager, onRemove: _remove),
    );
  }

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showMinimalSnackBar(
      studio.notices.forDetail(context),
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onAction: () => c.restoreAttachment(removed),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (context, _) {
      final draft = c.draft;
      if (draft == null || draft.task.id != widget.id) {
        return const SizedBox.shrink();
      }
      return ListenableBuilder(
        listenable: draft,
        builder: (context, _) {
          final t = draft.task, unread = c.unread(t.id);
          final wide = MediaQuery.sizeOf(context).width >= 600;
          final commenting = !draft.isNew && c.taskView == TaskView.comments;
          final errors = draft.submitted
              ? draft.errors(w)
              : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: MinimalScaffold(
              // The column's measure, so the footer's hairline is the
              // column's width, as the sheet's is the card's.
              maxWidth: _measure,
              topBar: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MinimalAppBar(
                    title: draft.isNew ? w.newTask : w.taskDetail,
                    subtitle: t.id,
                    large: false,
                    // Lucide's arrows don't turn with the text, so right to left
                    // the back arrow points right.
                    leading: studio.icon(
                      w.arabic ? LucideIcons.arrowRight : LucideIcons.arrowLeft,
                      w.back,
                      close,
                    ),
                  ),
                  // The crumbs and tabs stand on the column's measure, as
                  // the bar's title does.
                  // 16 under the bar's hairline, as the list's search stands.
                  if (!draft.isNew && wide)
                    _OnMeasure(
                      Padding(
                        padding: MinimalInsets.gutter.copyWith(top: 8),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: MinimalBreadcrumb(
                            crumbs: [
                              MinimalBreadcrumbItem(w.projects, onPressed: up),
                              MinimalBreadcrumbItem(
                                c.projectName(draft.original.project),
                                onPressed: () => up(draft.original.project),
                              ),
                              MinimalBreadcrumbItem(
                                w.text(draft.original.title),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (!draft.isNew)
                    // On a phone its rule runs edge to edge under the bar; in
                    // a pane it is the column's width, as the footer's is.
                    _OnMeasure(
                      Padding(
                        padding: wide ? MinimalInsets.gutter : EdgeInsets.zero,
                        child: MinimalTabBar(
                          // The count is drawn as the bar draws one, and heard
                          // as what it counts: the bar's own reads a bare
                          // number.
                          tabs: [Text(w.details), _commentsTab(unread)],
                          selectedIndex: c.taskView.index,
                          onChanged: (i) => c.showTask(TaskView.values[i]),
                          padding: wide
                              ? EdgeInsets.zero
                              : MinimalInsets.gutter,
                        ),
                      ),
                    ),
                ],
              ),
              // Save stands on the page's foot, which Minimal keeps its
              // toasts clear of: Changes saved never covers it.
              footer: Align(
                alignment: AlignmentDirectional.centerStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: commenting
                      // Enter sends and Shift+Enter starts a line, as in
                      // every look; the kit's own Command+Enter sends too.
                      ? CommentField(
                          onSend: (text) => c.comment(widget.id, text),
                          builder: (_, text, _) => MinimalComposer(
                            controller: text,
                            hintText: w.writeComment,
                            onSend: (text) => c.comment(widget.id, text),
                          ),
                        )
                      // At the column's end, as Minimal's own forms end their
                      // actions; a phone's Save is the foot's whole row.
                      : Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: MinimalButton(
                            expand: MediaQuery.sizeOf(context).width < 600,
                            onPressed: draft.dirty ? studio.saveShortcut : null,
                            child: Text(w.save),
                          ),
                        ),
                ),
              ),
              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: commenting
                      ? _comments()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 14,
                          children: [
                            MinimalTextField(
                              labelText: w.title,
                              controller: title,
                              errorText: errors['title'],
                              onChanged: (v) => draft.title(v, w.language),
                            ),
                            MinimalTextArea(
                              labelText: w.notes,
                              controller: notes,
                              onChanged: (v) => draft.notes(v, w.language),
                            ),
                            // One kind of field for Project and Assignee: Minimal's
                            // select is a short property row, its combobox a
                            // field as wide as Title, and the assignee has to be
                            // searchable.
                            MinimalCombobox<String>(
                              labelText: w.project,
                              value: t.project,
                              options: [for (final p in projects) p.id],
                              displayStringForOption: c.projectName,
                              requireSelection: true,
                              onSelected: (v) =>
                                  draft.edit(t.copyWith(project: v)),
                            ),
                            MinimalCombobox<String>(
                              labelText: w.assignee,
                              hintText: w.selectPerson,
                              value: t.assignee,
                              options: [for (final p in team) p.id],
                              displayStringForOption: c.personName,
                              requireSelection: true,
                              onSelected: (v) =>
                                  draft.edit(t.copyWith(assignee: v)),
                            ),
                            _DueField(
                              draft: draft,
                              words: w,
                              error: errors['due'],
                            ),
                            _FieldLabel(
                              w.estimate,
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: MinimalNumberField(
                                  labelText: w.estimate,
                                  value: t.estimate,
                                  min: 5,
                                  max: 480,
                                  step: 5,
                                  format: w.number,
                                  onChanged: (v) =>
                                      draft.edit(t.copyWith(estimate: v)),
                                ),
                              ),
                            ),
                            _FieldLabel(
                              w.priority,
                              child: MinimalSegmentedButton(
                                semanticLabel: w.priority,
                                expand:
                                    MediaQuery.textScalerOf(context).scale(1) <=
                                    1.4,
                                segments: [
                                  for (final p in Priority.values)
                                    MinimalButtonSegment(
                                      p,
                                      Text(w.priorityName(p)),
                                    ),
                                ],
                                value: t.priority,
                                onChanged: (v) =>
                                    draft.edit(t.copyWith(priority: v)),
                              ),
                            ),
                            _FieldLabel(
                              w.labels,
                              child: RawChipGroup(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  for (final l in Label.values)
                                    MinimalChip(
                                      Text(w.labelName(l)),
                                      selected: t.labels.contains(l),
                                      onPressed: () => draft.toggle(l),
                                    ),
                                ],
                              ),
                            ),
                            // One form group: Done and Reminder are form rows
                            // (a check, a switch at the end), Reminder time
                            // the time row under them, each ruled the same
                            // way, the controls on one edge.
                            MinimalFormSection(
                              children: [
                                MinimalFormRow(
                                  label: Text(w.done),
                                  trailing: MinimalCheckbox(
                                    semanticLabel: w.done,
                                    value: t.done,
                                    onChanged: (v) =>
                                        draft.edit(t.copyWith(done: v)),
                                  ),
                                ),
                                MinimalFormRow(
                                  label: Text(w.reminder),
                                  trailing: MinimalSwitch(
                                    label: Text(w.reminder),
                                    value: t.reminder,
                                    onChanged: (v) =>
                                        draft.edit(t.copyWith(reminder: v)),
                                  ),
                                ),
                                if (t.reminder)
                                  MinimalTimePicker(
                                    labelText: w.reminderTime,
                                    value: atMinute(t.due, t.reminderMinute),
                                    onChanged: (v) => draft.edit(
                                      t.copyWith(
                                        reminderMinute: minuteOfDay(v),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            if (!draft.isNew) ...[
                              _attachments(draft.original, phone: !wide),
                              _facts(draft.original),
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

/// A control with its label over it, set and spaced as a text field's.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label, {required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: MinimalChromeMetrics.iconGap,
      children: [
        Text(label, style: t.caption.medium.c(t.foreground)),
        child,
      ],
    );
  }
}

class _DueField extends StatelessWidget {
  const _DueField({required this.draft, required this.words, this.error});
  final TaskDraft draft;
  final StintWords words;
  final String? error;

  @override
  // A box under its label, as the form's other fields stand.
  Widget build(BuildContext context) => MinimalDatePicker(
    labelText: words.due,
    value: draft.task.due,
    mode: MinimalDatePickerMode.date,
    presentation: MinimalDatePickerPresentation.field,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: draft.setDue,
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// beside them turn to the next, and the marks under them say where it is.
/// A file there is no picture of shows what it is.
class _Viewer extends StatefulWidget {
  const _Viewer({
    required this.c,
    required this.files,
    required this.pager,
    required this.onRemove,
  });
  final StintController c;
  final List<Attachment> files;

  /// The file in view; the sheet's title follows it. The viewer disposes it.
  final RawCarouselController pager;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  RawCarouselController get pager => widget.pager;

  @override
  void dispose() {
    pager.dispose();
    super.dispose();
  }

  Widget _slide(Attachment a) {
    final theme = context.minimalTheme;
    final w = widget.c.words;
    // The picture whole, on a frame as wide as the column, as a thumbnail
    // stands on its own: a picture of another shape leaves no strips of the
    // sheet beside it.
    return Semantics(
      label: w.text(a.name),
      image: a.picture != null,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.muted,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: theme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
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
                      color: theme.mutedForeground,
                    ),
                    Text(
                      '${fileType(a)}${w.dot}${w.noPreview}',
                      style: theme.caption.copyWith(
                        color: theme.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
            ),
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
    final theme = context.minimalTheme;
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
          // One filled key, Close; removing is the quiet key beside it, its
          // words in the destructive colour.
          final removeKey = MinimalButton(
            variant: MinimalButtonVariant.secondary,
            style: MinimalStyle(
              foregroundColor: WidgetStatePropertyAll(theme.destructiveText),
            ),
            expand: phone,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = MinimalButton(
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
                              MinimalPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onPageChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.caption.copyWith(
                                  color: theme.mutedForeground,
                                ),
                              ),
                          ],
                        ),
                      )
                    : MinimalCarouselView(
                        controller: pager,
                        height: math.min(box.maxWidth, width) * 3 / 4,
                        semanticLabel: w.attachments,
                        children: [for (final f in files) _slide(f)],
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.caption.copyWith(color: theme.mutedForeground),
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
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                spacing: 8,
                children: phone ? const [] : [removeKey, closeKey],
              ),
            ],
          );
        },
      ),
    );
  }
}
