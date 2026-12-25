part of '../stint_civic.dart';

class _TaskForm extends StatefulWidget {
  const _TaskForm({super.key, required this.service, required this.id});
  final _ServiceState service;
  final String id;
  @override
  State<_TaskForm> createState() => _TaskFormState();
}

class _TaskFormState extends State<_TaskForm> {
  StintController get c => widget.service.c;
  late final title = TextEditingController(
    text: c.words.text(c.draft!.task.title),
  );
  late final notes = TextEditingController(
    text: c.words.text(c.draft!.task.notes),
  );
  final fields = {
    for (final f in ['title', 'due', 'project', 'assignee', 'estimate'])
      f: GlobalKey(),
  };
  final focus = {
    for (final f in ['title', 'due', 'project', 'assignee', 'estimate'])
      f: FocusNode(),
  };
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    for (final f in focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  StintWords get w => c.words;

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return CivicEmptyState(title: Text(w.noComments));
    }
    // On a card, as the page's own grey is the grey of a received message.
    return CivicCard(
      child: TaskThread(
        model: c,
        task: widget.id,
        day: (_, name) => Text(
          name,
          textAlign: TextAlign.center,
          style: context.civicText.bodySmall,
        ),
        bubble: (_, item) => CivicMessageBubble(
          text: w.text(item.comment.text),
          side: item.comment.person == 'maya'
              ? RawChatSide.outgoing
              : RawChatSide.incoming,
          position: item.position,
          sender: c.personName(item.comment.person),
          time: item.comment.at,
          status: item.comment.status,
        ),
      ),
    );
  }

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CivicTextField(
          controller: text,
          labelText: w.writeComment,
          keyboardType: TextInputType.multiline,
          minLines: 1,
          maxLines: 4,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: CivicButton(onPressed: send, child: Text(w.send)),
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await widget.service.canLeave() && mounted) c.openTask(null);
  }

  /// Up from the task, as its breadcrumb goes: to Projects, or with
  /// [project] to that project's page.
  Future<void> up([String? project]) async {
    if (!await widget.service.canLeave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  /// A file's thumbnail, or the missing picture's ground and its kind.
  Widget _thumb(Attachment a) => SizedBox(
    width: 64,
    child: Stack(
      alignment: Alignment.center,
      children: [
        // A file with no picture shows its kind's glyph: the look's own
        // stand-in writes its words too small to read in a thumbnail.
        if (a.picture == null)
          AspectRatio(
            aspectRatio: 4 / 3,
            // The tile a picture stands in: its ground and its corners.
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.civicTheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    context.civicTheme.shapeScheme.corners.medium,
                  ),
                ),
              ),
              // On its way, the tile holds the ring alone.
              child: a.uploading
                  ? null
                  : Icon(
                      a.kind == AttachmentKind.document
                          ? LucideIcons.fileText
                          : LucideIcons.image,
                      size: 22,
                      color: context.civicTheme.textSecondary,
                    ),
            ),
          )
        else
          CivicImage.decorative(image: a.picture, aspectRatio: 4 / 3),
        // How much has gone, as the look's spinner draws it: the arc alone,
        // since the row's words say it (the spinner's own words don't fit a
        // thumbnail).
        if (a.uploading)
          CivicSpinnerArc(
            size: 24,
            color: context.civicTheme.action,
            ring: context.civicTheme.rule,
            filled: a.sent,
          ),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) {
    final row = CivicListRow(
      leading: ExcludeSemantics(child: _thumb(a)),
      title: Text(w.fileTitle(a.name), semanticsLabel: w.text(a.name)),
      subtitle: Text(
        a.uploading
            ? w.uploading(a.sent)
            : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
      ),
      showChevron: !a.uploading,
      onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
      // The viewer opens over the page: a button, not a link.
      opensInPlace: true,
    );
    if (!a.uploading) return row;
    // The stop key stands at the row's end, as a task row's menu does: the
    // row's own end slot is for a status, which a phone sets under the title.
    return Row(
      children: [
        Expanded(child: row),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 4),
          child: CivicIconButton(
            icon: const Icon(LucideIcons.x),
            semanticLabel: w.cancelUpload,
            onPressed: () => c.removeAttachment(a.id),
          ),
        ),
      ],
    );
  }

  /// The task's files and the place to add more: the button opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (_, over) => CivicFileUpload(
            dragging: over,
            labelText: w.attachments,
            // Civic draws no place to drop at rest (only an outline while a
            // file is over the row), so the hint promises none.
            helperText: w.attachHelp,
            chooseLabel: w.addFiles,
            emptyLabel: files.isEmpty
                ? w.noAttachments
                : w.fileCount(files.length),
            onChoose: () => c.addFiles(t.id),
          ),
        ),
        if (files.isNotEmpty)
          CivicListGroup(children: [for (final a in files) _file(a, shown)]),
      ],
    );
  }

  /// The task's facts, to look up rather than change.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return CivicSummaryList(
      rows: [
        CivicSummaryRow(
          label: w.createdBy,
          value: Text(c.personName(t.createdBy)),
        ),
        CivicSummaryRow(label: w.created, value: Text(w.stamp(t.created, now))),
        CivicSummaryRow(
          label: w.lastEdited,
          value: Text(w.stamp(t.edited, now)),
        ),
        CivicSummaryRow(
          label: w.timeTracked,
          value: Text(tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showCivicDialog<void>(
        context: context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    CivicToast.show(
      widget.service.notices.forDetail(context),
      w.fileRemoved(w.text(a.name)),
      actionLabel: w.undo,
      onActionPressed: () => c.restoreAttachment(removed),
    );
  }

  void reveal(String field) {
    final target = fields[field]?.currentContext;
    if (target != null) Scrollable.ensureVisible(target, alignment: .2);
    focus[field]?.requestFocus();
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
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          final phone = MediaQuery.sizeOf(ctx).width < 600;
          final unread = c.unread(d.task.id);
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: CivicPageBody(
              // Wide, the trail up to the task's project stands in for the
              // way back: a page has one or the other.
              backLink: phone || d.isNew
                  ? CivicBackLink(label: Text(w.back), onPressed: close)
                  : CivicBreadcrumbs(
                      items: [
                        CivicBreadcrumb(label: w.projects, onPressed: up),
                        CivicBreadcrumb(
                          label: c.projectName(d.original.project),
                          onPressed: () => up(d.original.project),
                        ),
                        // USWDS ends a breadcrumb with the page itself.
                        CivicBreadcrumb(label: w.text(d.original.title)),
                      ],
                    ),
              caption: Text(t.id),
              title: Text(d.isNew ? w.newTask : w.taskDetail),
              errorSummary: errors.isEmpty
                  ? null
                  : CivicErrorSummary(
                      title: Text(_problem(w)),
                      errors: [
                        for (final e in errors.entries)
                          CivicErrorSummaryItem(
                            text: e.value,
                            onPressed: () => reveal(e.key),
                          ),
                      ],
                    ),
              action: commenting
                  ? _writeComment()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CivicButton(
                          onPressed: d.dirty ? widget.service.save : null,
                          child: Text(w.save),
                        ),
                        // Beside the list, Save scrolled to the end stands above
                        // the pane's notices (64 over a 16 margin); a foot, as
                        // narrower, keeps itself clear.
                        if (!CivicLayout.isApp(
                          MediaQuery.sizeOf(context).width,
                        ))
                          const ToastClearance(band: 80, after: 64),
                      ],
                    ),
              children: [
                if (!d.isNew)
                  CivicTabBar(
                    selectedIndex: c.taskView.index,
                    onTap: (i) => c.showTask(TaskView.values[i]),
                    tabs: [
                      CivicTab(label: Text(w.details)),
                      CivicTab(
                        label: unread == 0
                            ? Text(w.comments)
                            : CivicBadge(
                                count: unread,
                                noun: w.unreadNoun(many: false),
                                nouns: w.unreadNoun(many: true),
                                child: Text(w.comments),
                              ),
                        semanticLabel: unread == 0
                            ? null
                            : '${w.comments}${w.unreadSuffix(unread)}',
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                if (commenting)
                  _comments()
                else
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 24,
                    children: [
                      CivicTextField(
                        key: fields['title'],
                        labelText: w.title,
                        controller: title,
                        focusNode: focus['title'],
                        errorText: errors['title'],
                        onChanged: (v) => d.title(v, w.language),
                      ),
                      CivicTextField(
                        labelText: w.notes,
                        controller: notes,
                        keyboardType: TextInputType.multiline,
                        minLines: 3,
                        maxLines: 7,
                        onChanged: (v) => d.notes(v, w.language),
                      ),
                      LayoutBuilder(
                        builder: (ctx, box) {
                          final phone = MediaQuery.sizeOf(ctx).width < 600;
                          final columns =
                              box.maxWidth >= 600 &&
                              MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                          final width = phone
                              ? box.maxWidth
                              : (columns
                                        ? (box.maxWidth - 16) / 2
                                        : box.maxWidth)
                                    .clamp(0.0, 320.0);
                          return Wrap(
                            spacing: 16,
                            runSpacing: 16,
                            children: [
                              SizedBox(
                                width: width,
                                // One kind of field beside Assignee, which has
                                // to be searchable: Civic's select is a box
                                // with a chevron, its combobox a plain box.
                                child: CivicCombobox<String>(
                                  key: fields['project'],
                                  labelText: w.project,
                                  value: t.project,
                                  options: [for (final p in projects) p.id],
                                  displayStringForOption: c.projectName,
                                  focusNode: focus['project'],
                                  errorText: errors['project'],
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(project: v)),
                                ),
                              ),
                              SizedBox(
                                width: width,
                                child: CivicCombobox<String>(
                                  key: fields['assignee'],
                                  labelText: w.assignee,
                                  hintText: w.selectPerson,
                                  focusNode: focus['assignee'],
                                  value: t.assignee,
                                  options: [for (final p in team) p.id],
                                  displayStringForOption: c.personName,
                                  errorText: errors['assignee'],
                                  onSelected: (v) =>
                                      d.edit(t.copyWith(assignee: v)),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      Focus(
                        key: fields['due'],
                        focusNode: focus['due'],
                        skipTraversal: true,
                        child: _DateAnswer(
                          label: w.due,
                          words: w,
                          date: t.due,
                          incomplete: d.dueIncomplete,
                          error: errors['due'],
                          change: d.setDue,
                        ),
                      ),
                      Focus(
                        key: fields['estimate'],
                        focusNode: focus['estimate'],
                        skipTraversal: true,
                        child: CivicNumberField(
                          labelText: w.estimate,
                          errorText: errors['estimate'],
                          value: t.estimate.toDouble(),
                          min: 5,
                          max: 480,
                          step: 5,
                          fractionDigits: 0,
                          onChanged: (v) =>
                              d.edit(t.copyWith(estimate: v?.toInt() ?? 0)),
                        ),
                      ),
                      _Choices<Priority>(
                        label: w.priority,
                        values: Priority.values,
                        selected: {t.priority},
                        name: w.priorityName,
                        changed: (s) => d.edit(t.copyWith(priority: s.single)),
                      ),
                      _Choices<Label>(
                        label: w.labels,
                        values: Label.values,
                        selected: t.labels,
                        name: w.labelName,
                        many: true,
                        changed: (s) => d.edit(t.copyWith(labels: s)),
                      ),
                      CivicCheckbox(
                        labelText: w.done,
                        value: t.done,
                        onChanged: (v) => d.edit(t.copyWith(done: v)),
                      ),
                      CivicSwitch(
                        labelText: w.reminder,
                        value: t.reminder,
                        onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                      ),
                      if (t.reminder)
                        _TimeAnswer(
                          label: w.reminderTime,
                          minute: t.reminderMinute,
                          change: (v) => d.edit(t.copyWith(reminderMinute: v)),
                        ),
                      if (!d.isNew) ...[
                        _attachments(d.original, phone: phone),
                        _facts(d.original),
                      ],
                    ],
                  ),
              ],
            ),
          );
        },
      );
    },
  );
}

/// A task's files, one at a time: a swipe, the arrow keys or the keys
/// under them turn to the next, and the marks under them say where it is.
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

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final w = c.words;
    final files = widget.files;
    // The carousel's own marks, page count and keys, a title, a line of
    // facts and the dialog's keys stand round the picture.
    final width = viewerWidth(context, chrome: 430, inset: 96, widest: 480);
    return ViewerKeys(
      pager: pager,
      count: widget.files.length,
      child: ListenableBuilder(
        listenable: pager,
        builder: (ctx, _) {
          final a = files[pager.page.clamp(0, files.length - 1)];
          return CivicDialog(
            title: Text(w.text(a.name)),
            content: SizedBox(
              width: width,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  CivicCarousel(
                    controller: pager,
                    itemCount: files.length,
                    height: width * 3 / 4,
                    semanticLabel: w.attachments,
                    previousLabel: w.previousFile,
                    nextLabel: w.nextFile,
                    itemBuilder: (_, i) => CivicImage(
                      image: files[i].picture,
                      // A file with no picture says so, aloud as on screen.
                      description: files[i].picture == null
                          ? '${w.text(files[i].name)}${w.listSeparator}${w.noPreview}'
                          : w.text(files[i].name),
                      aspectRatio: 4 / 3,
                      missingLabel:
                          '${fileType(files[i])}${w.dot}${w.noPreview}',
                    ),
                  ),
                  Text(
                    '${w.fileSize(a.size)}${w.dot}'
                    '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                    style: ctx.civicText.bodySmall,
                  ),
                ],
              ),
            ),
            actions: [
              CivicButton(
                isDestructiveAction: true,
                onPressed: () {
                  Navigator.pop(ctx);
                  widget.onRemove(a);
                },
                child: Text(w.removeFile),
              ),
              CivicButton.secondary(
                onPressed: () => Navigator.pop(ctx),
                child: Text(w.close),
              ),
            ],
          );
        },
      ),
    );
  }
}
