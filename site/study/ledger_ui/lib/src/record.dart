part of '../stint_ledger.dart';

class _Record extends StatefulWidget {
  const _Record({super.key, required this.book, required this.id});
  final _BookState book;
  final String id;
  @override
  State<_Record> createState() => _RecordState();
}

class _RecordState extends State<_Record> {
  StintController get c => widget.book.c;
  StintWords get w => c.words;
  late final title = TextEditingController(
    text: c.words.text(c.draft!.task.title),
  );
  late final notes = TextEditingController(
    text: c.words.text(c.draft!.task.notes),
  );
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> close() async {
    if (await widget.book.mayLeave() && mounted) c.openTask(null);
  }

  /// Raises the file viewer as Ledger raises its own dialogs: on the host's
  /// navigator, the page's themes riding along. (Ledger's dialogs take
  /// their content and actions only through its confirm and action calls.)
  Future<void> _raise(WidgetBuilder builder) {
    final navigator = LedgerHost.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      RawModalDialogRoute<void>(
        barrierDismissible: true,
        barrierColor: context.ledgerTheme.overlay,
        semanticLabel: w.attachments,
        builder: (dialog, details) => themes.wrap(
          FadeTransition(
            opacity: details.animation,
            child: SafeArea(child: Center(child: builder(dialog))),
          ),
        ),
      ),
    );
  }

  /// Up from the task, as its breadcrumb goes: to Tasks, or with [project]
  /// to that project's tasks.
  Future<void> up([String? project]) async {
    if (!await widget.book.mayLeave() || !mounted) return;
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
                  child: Text(
                    w.number(unread),
                    style: context.ledgerTheme.meta.copyWith(
                      color: context.ledgerTheme.textTertiary,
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
          AspectRatio(
            aspectRatio: 4 / 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.ledgerTheme.surfaceAlt,
                borderRadius: BorderRadius.circular(
                  context.ledgerTheme.shapeScheme.corners.radius(
                    RawCorner.small,
                  ),
                ),
                border: Border.all(color: context.ledgerTheme.border),
              ),
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? LucideIcons.fileText
                      : LucideIcons.image,
                  size: 20,
                  color: context.ledgerTheme.textSecondary,
                ),
              ),
            ),
          )
        else
          LedgerMedia(
            image: a.picture,
            aspectRatio: 4 / 3,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading)
          LedgerProgressRing(
            value: a.sent,
            size: 24,
            label: Text(w.text(a.name)),
          ),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) {
    final row = LedgerRow(
      leading: ExcludeSemantics(child: _thumb(a)),
      title: Text(w.text(a.name)),
      subtitle: Text(
        a.uploading
            ? w.uploading(a.sent)
            : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
      ),
      trailing: a.uploading
          ? LedgerIconButton(
              Icon(LucideIcons.x),
              semanticLabel: w.cancelUpload,
              onPressed: () => c.removeAttachment(a.id),
            )
          : null,
    );
    if (a.uploading) return row;
    return _PressRow(
      row,
      onTap: () => _view(shown, shown.indexOf(a)),
      // The viewer opens over the page: a button, not a link.
      opensInPlace: true,
    );
  }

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
      builder: (_, over) => LedgerFileUpload(
        labelText: w.attachments,
        hintText: w.addFiles,
        note: Text(takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp),
        onPick: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        drop,
        if (files.isNotEmpty)
          LedgerRows(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return LedgerRows(
      children: [
        LedgerLeaderLine(
          start: Text(
            w.createdBy,
            style: context.ledgerTheme.body.copyWith(
              color: context.ledgerTheme.textSecondary,
            ),
          ),
          end: Text(c.personName(t.createdBy), style: context.ledgerTheme.body),
          wrapsEnd: true,
        ),
        LedgerLeaderLine(
          start: Text(
            w.created,
            style: context.ledgerTheme.body.copyWith(
              color: context.ledgerTheme.textSecondary,
            ),
          ),
          end: Text(w.stamp(t.created, now), style: context.ledgerTheme.body),
          wrapsEnd: true,
        ),
        LedgerLeaderLine(
          start: Text(
            w.lastEdited,
            style: context.ledgerTheme.body.copyWith(
              color: context.ledgerTheme.textSecondary,
            ),
          ),
          end: Text(w.stamp(t.edited, now), style: context.ledgerTheme.body),
          wrapsEnd: true,
        ),
        LedgerLeaderLine(
          start: Text(
            w.timeTracked,
            style: context.ledgerTheme.body.copyWith(
              color: context.ledgerTheme.textSecondary,
            ),
          ),
          end: Text(
            tracked == 0 ? w.noTimeYet : w.duration(tracked),
            style: context.ledgerTheme.body,
          ),
          wrapsEnd: true,
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) => _raise(
    (_) => _Viewer(c: c, files: shown, start: index, onRemove: _remove),
  );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    LedgerToast.show(
      context,
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onActionPressed: () => c.restoreAttachment(removed),
    );
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return LedgerEmptyState(title: Text(c.words.noComments));
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.ledgerTheme.meta,
      ),
      bubble: (_, item) => LedgerMessageBubble(
        text: c.words.text(item.comment.text),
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
    builder: (_, text, send) => LedgerComposer(
      controller: text,
      hintText: c.words.writeComment,
      sendLabel: c.words.send,
      onSubmitted: send,
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      final d = c.draft;
      if (d == null || d.task.id != widget.id) return const SizedBox.shrink();
      return ListenableBuilder(
        listenable: d,
        builder: (ctx, _) {
          final w = c.words, t = d.task, ink = ctx.ledgerTheme;
          final errors = d.submitted ? d.errors(w) : const <String, String>{};
          final commenting = !d.isNew && c.taskView == TaskView.comments;
          final wide = LedgerLayout.isWide(ctx);
          final largePhone =
              MediaQuery.sizeOf(ctx).width < 600 &&
              MediaQuery.textScalerOf(ctx).scale(1) > 1.4;
          // Ledger's way back: the ringed chevron on a phone, on a desk the
          // crumb on the eyebrow's line over the title.
          final back = LedgerBack(label: Text(w.tasks), onPressed: close);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: LedgerScreen.form(
              // On a desk the wide screen's room, as the empty pane and every
              // page keep (its 20 ran the rules to the window's edge and set
              // the header 24 above the list's).
              // On a phone the form starts the 24 under its bar Ledger sets
              // a form's column (`.form-col`); 16 more over that left a band
              // over the tabs. With no bar, the back row keeps its 16.
              padding: LedgerLayout.isWide(ctx)
                  ? const EdgeInsetsDirectional.fromSTEB(56, 40, 56, 24)
                  : EdgeInsetsDirectional.fromSTEB(
                      20,
                      largePhone ? 16 : 0,
                      20,
                      24,
                    ),
              topBar: largePhone
                  ? LedgerTopBar.none
                  : LedgerTopBar(
                      title: Text(d.isNew ? w.newTask : w.taskDetail),
                      meta: Text(t.id),
                      leading: back,
                    ),
              // On a desk Save keeps to its words at the start, clear of
              // the notices standing at the end.
              footer: commenting
                  ? _writeComment()
                  : LedgerButton.filled(
                      Text(w.save),
                      expand: !LedgerLayout.isWide(ctx),
                      onPressed: d.dirty ? widget.book.save : null,
                    ),
              body: _FormColumn(
                children: [
                  if (largePhone) ...[
                    Row(
                      children: [
                        back,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              d.isNew ? w.newTask : w.taskDetail,
                              style: ink.sheetTitle,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const LedgerDivider(strong: true),
                  ],
                  if (!d.isNew && wide)
                    LedgerBreadcrumb([
                      LedgerCrumb(w.projects, onTap: up),
                      LedgerCrumb(
                        c.projectName(d.original.project),
                        onTap: () => up(d.original.project),
                      ),
                      LedgerCrumb(w.text(d.original.title)),
                    ]),
                  if (!d.isNew)
                    LedgerTabs(
                      tabs: [Text(w.details), _commentsTab(c.unread(t.id))],
                      selectedIndex: c.taskView.index,
                      onSelected: (i) => c.showTask(TaskView.values[i]),
                    ),
                  if (commenting)
                    _comments()
                  else ...[
                    if (errors.isNotEmpty) _Errors(errors.values),
                    LedgerTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    LedgerTextArea(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 8,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    // The short fields keep Ledger's field measure, as its
                    // stepper does: Project and Assignee are one field twice.
                    LedgerLayout.measured(
                      ctx,
                      LedgerCombobox<String>(
                        labelText: w.project,
                        options: [for (final p in projects) p.id],
                        value: t.project,
                        displayStringForOption: c.projectName,
                        requireSelection: true,
                        errorText: errors['project'],
                        onSelected: (v) => d.edit(t.copyWith(project: v)),
                      ),
                    ),
                    LedgerLayout.measured(
                      ctx,
                      LedgerCombobox<String>(
                        labelText: w.assignee,
                        hintText: w.selectPerson,
                        options: [for (final p in team) p.id],
                        value: t.assignee,
                        displayStringForOption: c.personName,
                        requireSelection: true,
                        errorText: errors['assignee'],
                        onSelected: (v) => d.edit(t.copyWith(assignee: v)),
                      ),
                    ),
                    LedgerLayout.measured(
                      ctx,
                      _DateLine(
                        words: w,
                        label: w.due,
                        date: t.due,
                        incomplete: d.dueIncomplete,
                        error: errors['due'],
                        change: d.setDue,
                      ),
                    ),
                    // Ledger's field stepper writes its own label and error.
                    LedgerStepper(
                      size: LedgerStepperSize.field,
                      labelText: w.estimate,
                      errorText: errors['estimate'],
                      value: t.estimate,
                      min: 5,
                      max: 480,
                      step: 5,
                      lowerLabel: w.adjust(w.estimate, increase: false),
                      raiseLabel: w.adjust(w.estimate, increase: true),
                      onChanged: (v) =>
                          d.edit(t.copyWith(estimate: v.round().clamp(5, 480))),
                    ),
                    LedgerField(
                      labelText: w.priority,
                      child: LedgerSegmentedControl(
                        value: t.priority,
                        options: Priority.values,
                        labelOf: w.priorityName,
                        onChanged: (v) => d.edit(t.copyWith(priority: v)),
                      ),
                    ),
                    LedgerField(
                      labelText: w.labels,
                      child: RawChipGroup(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final l in Label.values)
                            LedgerChip(
                              Text(w.labelName(l)),
                              selected: t.labels.contains(l),
                              onTap: () => d.toggle(l),
                            ),
                        ],
                      ),
                    ),
                    LedgerRows(
                      children: [
                        LedgerToggleRow.check(
                          title: Text(w.done),
                          value: t.done,
                          onChanged: (v) => d.edit(t.copyWith(done: v)),
                        ),
                        LedgerToggleRow(
                          title: Text(w.reminder),
                          value: t.reminder,
                          onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                        ),
                        if (t.reminder)
                          _ClockLine(
                            label: w.reminderTime,
                            minute: t.reminderMinute,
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

/// Stint's form column: 20 between its fields, the 16 a [LedgerField]
/// keeps above its label and the 6 under its control counted in.
class _FormColumn extends StatelessWidget {
  const _FormColumn({required this.children});
  final List<Widget> children;
  static const double _gap = 20;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0)
          SizedBox(
            height:
                (_gap -
                        (child is LedgerField ? LedgerSpacing.s16 : 0) -
                        (children[i - 1] is LedgerField ? LedgerSpacing.s6 : 0))
                    .clamp(0, _gap)
                    .toDouble(),
          ),
        child,
      ],
    ],
  );
}

class _DateLine extends StatelessWidget {
  const _DateLine({
    required this.words,
    required this.label,
    required this.date,
    required this.change,
    this.error,
    this.incomplete = false,
  });
  final StintWords words;
  final String label;
  final DateTime date;
  final ValueChanged<DateTime?> change;
  final String? error;
  final bool incomplete;
  // A day on the form's line, as its other fields are written, its error
  // under the rule as theirs is.
  @override
  Widget build(BuildContext context) => LedgerDateField(
    labelText: label,
    value: date,
    firstDate: DateTime(2020),
    lastDate: DateTime(2040, 12, 31),
    currentDate: studyToday,
    errorText: error,
    onChanged: change,
  );
}

class _ClockLine extends StatelessWidget {
  const _ClockLine({
    required this.label,
    required this.minute,
    required this.words,
    required this.onChanged,
  });
  final String label;
  final int minute;
  final StintWords words;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => LedgerDatePicker(
    labelText: label,
    value: DateTime(2000, 1, 1, minute ~/ 60, minute % 60),
    mode: LedgerDatePickerMode.time,
    use24hFormat: true,
    onChanged: (v) => onChanged(v.hour * 60 + v.minute),
  );
}

class _Errors extends StatelessWidget {
  const _Errors(this.messages);
  final Iterable<String> messages;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: messages.join(' '),
    excludeSemantics: true,
    child: LedgerBanner(
      title: Text(messages.first),
      text: stintText(messages.length > 1 ? messages.skip(1).join(' ') : null),
      tone: LedgerBannerTone.wrong,
    ),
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
    final theme = context.ledgerTheme;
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
                color: theme.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.meta.copyWith(color: theme.textSecondary),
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
    final theme = context.ledgerTheme;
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
                            // Its corners the look's carousel's, as on a desktop.
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  theme.shapeScheme.corners.radius(
                                    RawCorner.small,
                                  ),
                                ),
                                child: viewport,
                              ),
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              LedgerPageDots(
                                pageCount: controls.count,
                                page: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.meta.copyWith(
                                  color: theme.textSecondary,
                                ),
                              ),
                          ],
                        ),
                      )
                    : LedgerCarousel(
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
                style: theme.meta.copyWith(color: theme.textSecondary),
              ),
            ],
          );
          // Ledger's dialog shares its card's width between its acts at any
          // window: on a phone the pair already fills the row.
          return LedgerDialog(
            // On a desk the card grows from its 360 to the picture's measure.
            style: LedgerStyle(
              minimumSize: WidgetStatePropertyAll(
                Size(phone ? 0 : width + 48, 0),
              ),
            ),
            title: Text(w.text(a.name)),
            actions: [
              LedgerDialogAction(
                w.removeFile,
                isDestructiveAction: true,
                onPressed: remove,
              ),
              LedgerDialogAction(
                w.close,
                isDefaultAction: true,
                onPressed: shut,
              ),
            ],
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
            ],
          );
        },
      ),
    );
  }
}
