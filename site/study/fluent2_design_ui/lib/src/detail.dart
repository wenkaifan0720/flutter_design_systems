part of '../stint_fluent2_design.dart';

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
  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Widget _comments() {
    if (c.thread(widget.id).isEmpty) {
      return Fluent2EmptyState(
        title: Text(w.noComments),
        icon: const Icon(Fluent2Icons.comment),
      );
    }

    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: context.fluent2Theme.caption1.c(
          context.fluent2Theme.textSecondary,
        ),
      ),
      bubble: (_, item) => Fluent2MessageBubble(
        text: w.text(item.comment.text),
        side: item.comment.person == 'maya'
            ? RawChatSide.outgoing
            : RawChatSide.incoming,
        position: item.position,
        sender: c.personName(item.comment.person),
        time: item.comment.at,
        status: item.comment.status,
      ),
    );
  }

  Widget _writeComment() => Fluent2Composer(
    hintText: w.writeComment,
    semanticLabel: w.writeComment,
    onSend: (text) => c.comment(widget.id, text),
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
                  child: Fluent2Badge(unread, size: Fluent2BadgeSize.small),
                ),
              ),
            ],
          ),
        );

  /// A file's thumbnail, and while it is on its way, how far it has got over it.
  Widget _thumb(Attachment a) => SizedBox(
    width: 40,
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
                color: context.fluent2Theme.surfaceAlt,
                borderRadius: BorderRadius.circular(
                  context.fluent2Theme.radiusMedium,
                ),
                border: Border.all(
                  color: context.fluent2Theme.colors.neutralStroke1,
                ),
              ),
              child: Center(
                child: Icon(
                  a.kind == AttachmentKind.document
                      ? Fluent2Icons.document
                      : Fluent2Icons.image,
                  size: 20,
                  color: context.fluent2Theme.textSecondary,
                ),
              ),
            ),
          )
        else
          Fluent2Image(
            image: a.picture,
            aspectRatio: 4 / 3,
            shape: Fluent2ImageShape.rounded,
            bordered: true,
            semanticLabel: w.text(a.name),
          ),
        if (a.uploading)
          Fluent2Spinner(size: Fluent2SpinnerSize.extraSmall, value: a.sent),
      ],
    ),
  );

  /// A file of the task: on its way, how far it has got and a key to stop
  /// it; there, a row that opens it in the viewer.
  Widget _file(Attachment a, List<Attachment> shown) => Fluent2ListItem(
    leading: ExcludeSemantics(child: _thumb(a)),
    title: Text(w.text(a.name)),
    subtitle: Text(
      a.uploading
          ? w.uploading(a.sent)
          : '${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}',
    ),
    chevron: !a.uploading,
    trailing: a.uploading
        ? Fluent2IconButton(
            Icon(Fluent2Icons.dismiss),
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
      builder: (_, over) => Fluent2FileUpload(
        label: Text(w.addFiles),
        hint: Text(takesDroppedFiles && !phone ? w.dropFiles : w.attachHelp),
        onPressed: () => c.addFiles(t.id),
        dragging: over,
      ),
    );
    return Fluent2FormSection(
      title: Text(w.attachments),
      children: [for (final a in files) _file(a, shown), drop],
    );
  }

  /// The task's facts, to look up rather than edit.
  Widget _facts(Task t) {
    final now = c.repository.now();
    final tracked = c.trackedOn(t.id, now);
    return Fluent2DescriptionList(
      properties: [
        Fluent2DescriptionItem(w.createdBy, c.personName(t.createdBy)),
        Fluent2DescriptionItem(w.created, w.stamp(t.created, now)),
        Fluent2DescriptionItem(w.lastEdited, w.stamp(t.edited, now)),
        Fluent2DescriptionItem(
          w.timeTracked,
          tracked == 0 ? w.noTimeYet : w.duration(tracked),
        ),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index].
  Future<void> _view(List<Attachment> shown, int index) =>
      showFluent2Dialog<void>(
        context,
        builder: (_) =>
            _Viewer(c: c, files: shown, start: index, onRemove: _remove),
      );

  /// Takes [a] off the task, with a notice that puts it back.
  void _remove(Attachment a) {
    final removed = c.removeAttachment(a.id);
    if (removed == null || !mounted) return;
    showFluent2Toast(
      context,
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
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: Fluent2Scaffold(
              topBar: Fluent2AppBar(
                title: Text(d.isNew ? w.newTask : w.taskDetail),
                leading: studio.icon(Fluent2Icons.arrowLeft, w.back, close),
              ),
              footer: commenting
                  ? Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _writeComment(),
                      ),
                    )
                  : null,

              body: Align(
                alignment: AlignmentDirectional.topStart,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [
                      if (!d.isNew && wide)
                        Fluent2Breadcrumb(
                          semanticLabel: w.breadcrumb,
                          items: [
                            Fluent2BreadcrumbItem(w.projects, onPressed: up),
                            Fluent2BreadcrumbItem(
                              c.projectName(d.original.project),
                              onPressed: () => up(d.original.project),
                            ),
                            Fluent2BreadcrumbItem(w.text(d.original.title)),
                          ],
                        ),
                      if (!d.isNew)
                        Fluent2TabList(
                          semanticLabel: w.taskDetail,
                          selectedIndex: c.taskView.index,
                          onChanged: (i) => c.showTask(TaskView.values[i]),
                          tabs: [Text(w.details), _commentsTab(unread)],
                        ),
                      if (commenting)
                        _comments()
                      else ...[
                        Row(
                          spacing: 8,
                          children: [
                            Fluent2IconTile(
                              Icon(Fluent2Icons.documentTextFilled),
                              hue: _hue(t.project),
                              size: 28,
                            ),
                            Expanded(
                              child: Text(
                                t.id,
                                style: ctx.fluent2Theme.subtitle2,
                              ),
                            ),
                          ],
                        ),
                        Fluent2FormSection(
                          children: [
                            Fluent2FormField(
                              labelText: w.title,
                              required: true,
                              validationMessage: errors['title'],
                              validationState: errors['title'] == null
                                  ? null
                                  : Fluent2ValidationState.error,
                              child: Fluent2TextField(
                                controller: title,
                                invalid: errors['title'] != null,
                                onChanged: (v) => d.title(v, w.language),
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.notes,
                              child: Fluent2TextArea(
                                controller: notes,
                                onChanged: (v) => d.notes(v, w.language),
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.project,
                              child: Fluent2Select(
                                value: t.project,
                                options: [
                                  for (final p in projects)
                                    Fluent2Option(p.id, w.text(p.name)),
                                ],
                                onChanged: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.assignee,
                              child: Fluent2Combobox(
                                value: t.assignee,
                                hintText: w.selectPerson,
                                empty: w.noPeople,
                                options: [
                                  for (final person in team)
                                    Fluent2Option(
                                      person.id,
                                      w.text(person.name),
                                    ),
                                ],
                                onChanged: (id) =>
                                    d.edit(t.copyWith(assignee: id)),
                              ),
                            ),
                          ],
                        ),
                        Fluent2FormSection(
                          children: [
                            Fluent2FormField(
                              labelText: w.due,
                              validationMessage: errors['due'],
                              validationState: errors['due'] == null
                                  ? null
                                  : Fluent2ValidationState.error,
                              child: Fluent2DatePicker(
                                semanticLabel: w.due,
                                value: t.due,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2040, 12, 31),
                                today: studyToday,
                                invalid: errors['due'] != null,
                                onChanged: d.setDue,
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.estimate,
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Fluent2SpinButton(
                                  value: t.estimate,
                                  min: 5,
                                  max: 480,
                                  step: 5,
                                  format: w.number,
                                  onChanged: (v) =>
                                      d.edit(t.copyWith(estimate: v.toInt())),
                                ),
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.priority,
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Fluent2SegmentedButton(
                                  semanticLabel: w.priority,
                                  value: t.priority,
                                  segments: [
                                    for (final p in Priority.values)
                                      Fluent2ButtonSegment(
                                        p,
                                        w.priorityName(p),
                                      ),
                                  ],
                                  onChanged: (v) =>
                                      d.edit(t.copyWith(priority: v)),
                                ),
                              ),
                            ),
                            Fluent2FormField(
                              labelText: w.labels,
                              child: Fluent2TagGroup<Label>(
                                semanticLabel: w.labels,
                                multiple: true,
                                selected: t.labels,
                                items: [
                                  for (final l in Label.values)
                                    Fluent2TagItem(
                                      l,
                                      w.labelName(l),
                                      dismissible: false,
                                    ),
                                ],
                                onSelectionChanged: (set) =>
                                    d.edit(t.copyWith(labels: set)),
                              ),
                            ),
                            Fluent2Checkbox(
                              label: Text(w.done),
                              value: t.done,
                              onChanged: (v) => d.edit(t.copyWith(done: v)),
                            ),
                            Fluent2Switch(
                              label: Text(w.reminder),
                              value: t.reminder,
                              onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                            ),
                            if (t.reminder)
                              Fluent2FormField(
                                labelText: w.reminderTime,
                                child: _ClockField(
                                  label: w.reminderTime,
                                  value: t.reminderMinute,
                                  onChanged: (v) =>
                                      d.edit(t.copyWith(reminderMinute: v)),
                                ),
                              ),
                          ],
                        ),
                        if (!d.isNew) ...[
                          _attachments(d.original, phone: !wide),
                          _facts(d.original),
                        ],
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Fluent2Tooltip(
                            message:
                                '${w.save}  ${studio.shortcut(LogicalKeyboardKey.keyS)}',
                            child: Fluent2Button(
                              appearance: Fluent2ButtonAppearance.primary,
                              icon: Icon(Fluent2Icons.checkmark),
                              // Nothing to save until the form is edited.
                              onPressed: d.dirty
                                  ? () {
                                      if (c.saveTask()) {
                                        showFluent2Toast(context, w.saved);
                                      }
                                    }
                                  : null,
                              child: Text(w.save),
                            ),
                          ),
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

class _ClockField extends StatelessWidget {
  const _ClockField({
    required this.label,
    required this.value,
    required this.onChanged,
  });
  final String label;
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext ctx) {
    final words = StintWords(
      StintLanguage.forCode(Localizations.localeOf(ctx).languageCode),
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Fluent2Button(
        icon: Icon(Fluent2Icons.clock),
        semanticLabel: words.clock(value),
        onPressed: () async {
          var hour = value ~/ 60, minute = value % 60;
          final controls = Fluent2Localizations.of(ctx);
          final result = await showFluent2Dialog<int>(
            ctx,
            builder: (dialog) => StatefulBuilder(
              builder: (dialog, set) => Fluent2Dialog(
                title: Text(label),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    Fluent2FormField(
                      labelText: controls.hour,
                      child: Fluent2Select<int>(
                        value: hour,
                        options: [
                          for (var n = 0; n < 24; n++)
                            Fluent2Option(
                              n,
                              words.number(n).padLeft(2, words.number(0)),
                            ),
                        ],
                        onChanged: (n) => set(() => hour = n),
                      ),
                    ),
                    Fluent2FormField(
                      labelText: controls.minute,
                      child: Fluent2Select<int>(
                        value: minute,
                        options: [
                          for (var n = 0; n < 60; n++)
                            Fluent2Option(
                              n,
                              words.number(n).padLeft(2, words.number(0)),
                            ),
                        ],
                        onChanged: (n) => set(() => minute = n),
                      ),
                    ),
                  ],
                ),
                actions: [
                  Fluent2Button(
                    onPressed: () => Navigator.pop(dialog),
                    child: Text(words.cancel),
                  ),
                  Fluent2Button(
                    appearance: Fluent2ButtonAppearance.primary,
                    onPressed: () => Navigator.pop(dialog, hour * 60 + minute),
                    child: Text(
                      RawWidgetsLocalizations.of(dialog).okButtonLabel,
                    ),
                  ),
                ],
              ),
            ),
          );
          if (ctx.mounted && result != null) onChanged(result);
        },
        child: Text(words.clock(value)),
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
    final theme = context.fluent2Theme;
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
                    ? Fluent2Icons.document
                    : Fluent2Icons.image,
                size: 40,
                color: theme.textSecondary,
              ),
              Text(
                '${fileType(a)}${w.dot}${w.noPreview}',
                style: theme.caption1.c(theme.textSecondary),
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
    final theme = context.fluent2Theme;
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
          final removeKey = Fluent2Button(
            danger: true,
            expand: phone,
            onPressed: remove,
            child: Text(w.removeFile),
          );
          final closeKey = Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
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
                            // The picture as wide as the title and keys.
                            SizedBox(
                              height: box.maxWidth * 3 / 4,
                              child: viewport,
                            ),
                            if (controls.count * 48 <= box.maxWidth)
                              Fluent2PageDots(
                                semanticLabel: w.attachments,
                                count: controls.count,
                                selectedIndex: controls.page,
                                onChanged: controls.goToPage,
                              )
                            else
                              Text(
                                w.fileOf(controls.page + 1, controls.count),
                                textAlign: TextAlign.center,
                                style: theme.caption1.c(theme.textSecondary),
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
                          child: Fluent2CarouselView(
                            controller: pager,
                            aspect: 4 / 3,
                            semanticLabel: w.attachments,
                            children: [for (final f in files) _slide(f)],
                          ),
                        ),
                      ),
              ),
              Text(
                '${w.fileSize(a.size)}${w.dot}'
                '${w.addedBy(c.personName(a.person), a.at, c.repository.now())}',
                style: theme.caption1.c(theme.textSecondary),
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
          return Fluent2Dialog(
            style: Fluent2Style(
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
