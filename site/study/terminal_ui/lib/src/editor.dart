part of '../stint_terminal.dart';

class _Editor extends StatefulWidget {
  const _Editor({super.key, required this.console, required this.id});
  final _ConsoleState console;
  final String id;
  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  StintController get c => widget.console.c;
  late final title = TextEditingController(
    text: c.words.text(c.draft!.task.title),
  );
  final titleFocus = FocusNode();
  TaskDraft? rejectedTitle;
  @override
  void initState() {
    super.initState();
    titleFocus.addListener(releaseTitleError);
  }

  void releaseTitleError() {
    if (!titleFocus.hasFocus && rejectedTitle != null) {
      setState(() => rejectedTitle = null);
    }
  }

  late final notes = TextEditingController(
    text: c.words.text(c.draft!.task.notes),
  );
  @override
  void dispose() {
    titleFocus.removeListener(releaseTitleError);
    titleFocus.dispose();
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return TermEmptyState(title: Text(c.words.noComments));
    }
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: TermTheme.of(context).dimStyle,
      ),
      bubble: (_, item) => TermMessageBubble(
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
    builder: (_, text, send) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        TermTextField(
          controller: text,
          prompt: const Text('>'),
          hintText: c.words.writeComment,
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TermButton.filled(label: Text(c.words.send), onPressed: send),
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await widget.console.leave() && mounted) c.openTask(null);
  }

  StintWords get w => c.words;

  /// Up from the task, as its breadcrumb goes: to Tasks, or with [project]
  /// to that project's tasks.
  Future<void> up([String? project]) async {
    if (!await widget.console.leave() || !mounted) return;
    project == null ? c.navigate(Place.projects) : c.showProject(project);
  }

  /// A file's thumbnail in a frame of its own: the picture, or for a file
  /// there is none of, its type in the shade; while it is on its way, the
  /// spinner in the type's place.
  /// Three lines tall, its frame's half lines in them: the picture two
  /// lines, a line clear between one file and the next.
  Widget _thumb(Attachment a) => SizedBox(
    width: context.termGrid.cols(9),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Uploading, the spinner stands where the type is printed, not on it.
        TermMedia(
          image: a.picture,
          alt: a.uploading ? '' : fileType(a),
          lines: 3,
        ),
        if (a.uploading) const TermSpinner(),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer. Terminal's rows lead
  /// with a glyph, not a picture: the thumbnail stands before the row.
  Widget _file(Attachment a, List<Attachment> shown) => Row(
    // The name and its size on the picture's middle line, not its top.
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      ExcludeSemantics(child: _thumb(a)),
      Expanded(
        child: TermListTile(
          title: Text(w.text(a.name)),
          subtitle: Text(
            a.uploading
                ? w.uploading(a.sent)
                : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
          ),
          action: a.uploading
              ? TermIconButton(
                  glyph: const Text('×'),
                  semanticLabel: w.cancelUpload,
                  onPressed: () => c.removeAttachment(a.id),
                )
              : null,
          onTap: a.uploading ? null : () => _view(shown, shown.indexOf(a)),
        ),
      ),
    ],
  );

  /// The task's files and the place to add more: the key opens the
  /// device's chooser, and on the web files can be let go on it.
  Widget _attachments(Task t, {required bool phone}) {
    final files = c.attachments(t.id);
    final shown = [
      for (final a in files)
        if (!a.uploading) a,
    ];
    final g = context.termGrid;
    // One box holds it all: what the files are for, and where it takes
    // them that they can be let go on it, the browse key, then the files,
    // as every other section is a titled box. A dragged file over it
    // doubles its frame, as focus does.
    return FileDropTarget(
      onDrop: (dropped) => c.attach(t.id, dropped),
      builder: (_, over) => Semantics(
        container: true,
        label: w.attachments,
        child: TermPane(
          title: Text(w.attachments),
          focused: over ? true : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: g.lineHeight / 2,
            children: [
              Wrap(
                spacing: g.cellWidth,
                runSpacing: g.lineHeight / 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DefaultTextStyle.merge(
                    style: TermTheme.of(context).dimStyle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(w.attachHelp),
                        if (takesDroppedFiles && !phone) Text(w.dropFiles),
                      ],
                    ),
                  ),
                  TermButton(
                    label: Text(TermLocalizations.of(context).browseLabel),
                    onPressed: () => c.addFiles(t.id),
                  ),
                ],
              ),
              for (final a in files) _file(a, shown),
            ],
          ),
        ),
      ),
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return TermDescriptionList(
      items: [
        (w.createdBy, c.personName(t.createdBy)),
        (w.created, w.stamp(t.created, now)),
        (w.lastEdited, w.stamp(t.edited, now)),
        (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) => showTermDialog<void>(
    context: context,
    builder: (_) =>
        _Viewer(c: c, files: shown, start: index, onRemove: _remove),
  );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showTermToast(
      widget.console.notices.forDetail(context),
      message: w.fileRemoved(w.text(a.name)),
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
          final t = draft.task,
              w = c.words,
              g = ctx.termGrid,
              theme = TermTheme.of(ctx),
              rule = theme.strokeWidth * g.fontSize / theme.grid.fontSize,
              wide = MediaQuery.sizeOf(ctx).width >= 600,
              unread = c.unread(t.id),
              commenting = !draft.isNew && c.taskView == TaskView.comments,
              err = {
                if (draft.submitted) ...draft.errors(w),
                if (identical(rejectedTitle, draft) && titleFocus.hasFocus)
                  'title': w.titleError,
              };
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (popped, _) {
              if (!popped) close();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Page(
                    children: [
                      Row(
                        children: [
                          widget.console.act(
                            w.arabic ? '→' : '←',
                            w.back,
                            close,
                          ),
                          SizedBox(width: g.cellWidth),
                          // The id is the pane's title, cut into its top
                          // line below; over the heading too it was printed
                          // twice, and the back key stood between two lines.
                          Expanded(
                            child: _Heading(
                              draft.isNew ? w.newTask : w.taskDetail,
                            ),
                          ),
                        ],
                      ),
                      if (!draft.isNew && wide)
                        TermBreadcrumb(
                          crumbs: [
                            (label: w.projects, onPressed: up),
                            (
                              label: c.projectName(draft.original.project),
                              onPressed: () => up(draft.original.project),
                            ),
                            (
                              label: w.text(draft.original.title),
                              onPressed: null,
                            ),
                          ],
                        ),
                      if (!draft.isNew)
                        // Terminal's tabs print their names as plain words:
                        // the count of what is unread follows the last one.
                        Row(
                          children: [
                            Flexible(
                              child: TermTabBar(
                                showNumbers: false,
                                tabs: [Text(w.details), Text(w.comments)],
                                selectedIndex: c.taskView.index,
                                onTap: (i) => c.showTask(TaskView.values[i]),
                              ),
                            ),
                            if (unread > 0)
                              Semantics(
                                label: w.unreadCount(unread),
                                excludeSemantics: true,
                                child: TermBadge(count: unread),
                              ),
                          ],
                        ),
                      if (commenting)
                        TermPane(title: Text(t.id), child: _comments())
                      else ...[
                        if (err.isNotEmpty) _Errors(err),
                        TermPane(
                          key: ValueKey(t.id),
                          title: Text(t.id),
                          padding:
                              MediaQuery.sizeOf(ctx).width < 600 &&
                                  MediaQuery.textScalerOf(ctx).scale(1) > 1.45
                              ? EdgeInsets.zero
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: g.lineHeight / 2,
                            children: [
                              _InputValidation(
                                error: err['title'],
                                child: TermTextField(
                                  labelText: w.title,
                                  lines:
                                      MediaQuery.textScalerOf(ctx).scale(1) >
                                          1.45
                                      ? 3
                                      : 1,
                                  textInputAction: TextInputAction.done,
                                  keyboardType: TextInputType.text,
                                  inputFormatters: [
                                    FilteringTextInputFormatter
                                        .singleLineFormatter,
                                  ],
                                  controller: title,
                                  focusNode: titleFocus,
                                  errorText: err['title'],
                                  onChanged: (v) {
                                    // Keep the rejected field and its terminal banner in place until
                                    // the user finishes correcting it.
                                    if (err.containsKey('title') &&
                                        titleFocus.hasFocus) {
                                      rejectedTitle = draft;
                                    }
                                    draft.title(v, w.language);
                                  },
                                ),
                              ),
                              TermTextField(
                                labelText: w.notes,
                                controller: notes,
                                lines: 4,
                                keyboardType: TextInputType.multiline,
                                onChanged: (v) => draft.notes(v, w.language),
                              ),
                              TermSelect(
                                labelText: w.project,
                                value: t.project,
                                items: widget.console.projectChoices,
                                errorText: err['project'],
                                onChanged: (v) =>
                                    draft.edit(t.copyWith(project: v)),
                              ),
                              TermSelect(
                                labelText: w.assignee,
                                value: t.assignee,
                                items: [
                                  for (final p in team)
                                    TermSelectItem(
                                      value: p.id,
                                      label: w.text(p.name),
                                    ),
                                ],
                                errorText: err['assignee'],
                                onChanged: (v) =>
                                    draft.edit(t.copyWith(assignee: v)),
                              ),
                              _DateLine(
                                label: w.due,
                                words: w,
                                value: t.due,
                                change: draft.setDue,
                                missing: draft.dueIncomplete,
                                error: err['due'],
                              ),
                              _Field(
                                w.estimate,
                                child: TermNumberField(
                                  value: t.estimate.clamp(5, 480),
                                  min: 5,
                                  max: 480,
                                  step: 5,
                                  semanticLabel: w.estimate,
                                  onChanged: (v) =>
                                      draft.edit(t.copyWith(estimate: v)),
                                ),
                              ),
                              _Field(
                                w.priority,
                                child: TermToggleGroup<Priority>(
                                  options: Priority.values,
                                  selected: {t.priority},
                                  onSelectionChanged: (v) => draft.edit(
                                    t.copyWith(priority: v.single),
                                  ),
                                  labelOf: w.priorityName,
                                  semanticLabel: w.priority,
                                ),
                              ),
                              _Field(
                                w.labels,
                                child: RawChipGroup(
                                  spacing: g.cellWidth,
                                  runSpacing: 8,
                                  children: [
                                    for (final l in Label.values)
                                      TermChip(
                                        label: Text(w.labelName(l)),
                                        selected: t.labels.contains(l),
                                        onSelected: (_) => draft.toggle(l),
                                      ),
                                  ],
                                ),
                              ),
                              TermCheckbox(
                                // The box is three cells, the switch under it
                                // four: one cell in, the labels share a column.
                                label: Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    start: context.termGrid.cellWidth,
                                  ),
                                  child: Text(w.done),
                                ),
                                semanticLabel: w.done,
                                value: t.done,
                                onChanged: (v) =>
                                    draft.edit(t.copyWith(done: v)),
                              ),
                              TermSwitch(
                                label: Text(w.reminder),
                                value: t.reminder,
                                onChanged: (v) =>
                                    draft.edit(t.copyWith(reminder: v)),
                              ),
                              if (t.reminder)
                                _ClockLine(
                                  label: w.reminderTime,
                                  words: w,
                                  minute: t.reminderMinute,
                                  change: (v) =>
                                      draft.edit(t.copyWith(reminderMinute: v)),
                                ),
                            ],
                          ),
                        ),
                        // The files and facts stand under the form's pane, not
                        // in it: a frame in a frame is no terminal's.
                        if (!draft.isNew) ...[
                          _attachments(draft.original, phone: !wide),
                          _facts(draft.original),
                        ],
                      ],
                    ],
                  ),
                ),
                // The foot (the rule and Save) kept clear: toasts stand above it.
                RawToasterKeepClear(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // The rule is the foot's top edge, where the page above
                      // is cut off: in a line's room of its own it stood half
                      // a line down, and a frame scrolled under it stopped
                      // short of it, open.
                      TermDivider(
                        style: TermStyle.from(fixedSize: Size.fromHeight(rule)),
                      ),
                      Padding(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          g.cellWidth,
                          4 + (g.lineHeight - rule) / 2,
                          g.cellWidth,
                          4,
                        ),
                        child: commenting
                            ? _writeComment()
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TermButton.filled(
                                  label: Text(w.save),
                                  onPressed: draft.dirty
                                      ? widget.console.save
                                      : null,
                                  // A phone has no keys to press it with.
                                  shortcut: !wide
                                      ? null
                                      : SingleActivator(
                                          LogicalKeyboardKey.keyS,
                                          control:
                                              defaultTargetPlatform !=
                                              TargetPlatform.macOS,
                                          meta:
                                              defaultTargetPlatform ==
                                              TargetPlatform.macOS,
                                        ),
                                ),
                              ),
                      ),
                    ],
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

class _Field extends StatelessWidget {
  const _Field(this.label, {required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TermTheme.of(context).dimStyle),
      child,
    ],
  );
}

/// Keep the editable subtree stable when a long validation message clears.
class _InputValidation extends StatelessWidget {
  const _InputValidation({required this.error, required this.child});
  final String? error;
  final Widget child;
  @override
  Widget build(BuildContext ctx) => Semantics(
    hint: error,
    validationResult: error == null
        ? SemanticsValidationResult.none
        : SemanticsValidationResult.invalid,
    child: child,
  );
}

class _Errors extends StatelessWidget {
  const _Errors(this.errors);
  final Map<String, String> errors;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    liveRegion: true,
    label: errors.values.join(' '),
    child: ExcludeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final message in errors.values)
            TermBanner(message: Text(message), tone: TermTone.error),
        ],
      ),
    ),
  );
}

class _DateLine extends StatelessWidget {
  const _DateLine({
    required this.label,
    required this.words,
    required this.value,
    required this.change,
    this.missing = false,
    this.error,
  });
  final String label;
  final StintWords words;
  final DateTime value;
  final ValueChanged<DateTime?> change;
  final bool missing;
  final String? error;
  @override
  Widget build(BuildContext ctx) => TermDatePicker(
    labelText: label,
    value: value,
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
    required this.words,
    required this.minute,
    required this.change,
  });
  final String label;
  final StintWords words;
  final int minute;
  final ValueChanged<int> change;
  @override
  Widget build(BuildContext ctx) {
    final value = TermTime(hour: minute ~/ 60, minute: minute % 60);
    void changed(TermTime v) => change(v.hour * 60 + v.minute);
    // The field's own help line is English; other languages go without it.
    // A phone has no arrow keys to step it: its help gives the times only.
    final phone = MediaQuery.sizeOf(ctx).width < 600;
    return words.language != StintLanguage.en || phone
        ? TermTimeField(
            labelText: label,
            value: value,
            helperText: words.language == StintLanguage.en
                ? '00:00–23:59'
                : null,
            onChanged: changed,
          )
        : TermTimeField(labelText: label, value: value, onChanged: changed);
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
    final theme = TermTheme.of(context);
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
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.textStyle.copyWith(color: theme.dim),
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
    final theme = TermTheme.of(context);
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
          final removeKey = TermButton(
            label: Text(w.removeFile),
            isDestructiveAction: true,
            onPressed: remove,
          );
          final closeKey = TermButton.filled(
            label: Text(w.close),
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
                            SizedBox(
                              height: math.min(box.maxWidth, width) * 3 / 4,
                              child: viewport,
                            ),
                            // Each of Terminal's dots is a touch target 54 wide, or two
                            // cells where large text makes those wider.
                            if (controls.count *
                                    math.max(54.0, context.termGrid.cols(2)) <=
                                box.maxWidth)
                              TermPageDots(
                                count: controls.count,
                                index: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.textStyle.copyWith(
                                  color: theme.dim,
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
                              SizedBox(
                                height: math.min(box.maxWidth, width) * 3 / 4,
                                child: viewport,
                              ),
                              Row(
                                children: [
                                  TermIconButton(
                                    glyph: Text(rtl ? '→' : '←'),
                                    semanticLabel: w.previousFile,
                                    onPressed: controls.page > 0
                                        ? controls.previous
                                        : null,
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: TermPageDots(
                                        count: controls.count,
                                        index: controls.page,
                                        onChanged: controls.goToPage,
                                      ),
                                    ),
                                  ),
                                  TermIconButton(
                                    glyph: Text(rtl ? '←' : '→'),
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
                w.metaLine([
                  w.fileSize(a.size),
                  c.personName(a.person),
                  w.stampInLine(a.at, c.repository.now()),
                ]),
                style: theme.textStyle.copyWith(color: theme.dim),
              ),
              if (phone)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  // Each key as wide as its label, at the row's end; they stack
                  // only when the two don't fit side by side.
                  child: RawActionBar(children: [removeKey, closeKey]),
                ),
            ],
          );
          return TermDialog(
            // As many cells as the picture and the frame's take.
            cols: (width / context.termGrid.cellWidth).ceil() + 4,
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
            actions: phone
                ? const <Widget>[]
                : [
                    TermButton(
                      label: Text(w.removeFile),
                      isDestructiveAction: true,
                      onPressed: remove,
                    ),
                    TermButton.filled(label: Text(w.close), onPressed: shut),
                  ],
          );
        },
      ),
    );
  }
}
