part of '../stint_liquid_glass_design.dart';

extension _Detail on _Desk {
  /// An open task, pushed over Tasks: its fields as a form, or what the team wrote on it, a segmented control between them.
  Widget taskDetail() {
    final d = c.draft!;
    return ListenableBuilder(
      listenable: d,
      builder: (context, _) {
        final comments = !d.isNew && c.taskView == TaskView.comments;
        final count = d.isNew ? 0 : c.thread(d.task.id).length;
        // As wide as its words want.
        final Widget? views = d.isNew
            ? null
            : GlassSegmentedControl<TaskView>(
                key: taskViews,
                value: c.taskView,
                onChanged: c.showTask,
                children: {TaskView.details: Text(w.details), TaskView.comments: _commentsTab(count, c.unread(d.task.id))},
              );
        // On a wide window the views stand in the middle of the bar in the title's place, as Calendar's do on an iPad, as long as they fit
        // there beside its keys; else, and on a phone, on a line of their own under the title.
        final wide = MediaQuery.sizeOf(context).width >= 600, free = _besideKeys(context), inBar = wide && !d.isNew && viewsWide < free;
        final measured = wide && views != null
            ? _Measured(
                onSize: (size) => _measured(views: size.width),
                child: views,
              )
            : views;
        // After a save with the check, the bar says so until the next change, and a screen reader hears it: under the title, or before the check.
        final said = identical(savedDraft, d) && !d.dirty ? Semantics(container: true, liveRegion: true, child: Text(w.saved)) : null;
        return page(
          scroll: detailScroll,
          title: d.isNew ? w.newTask : w.taskDetail,
          middle: inBar ? SizedBox(height: GlassBarPlace.top.height, child: measured) : null,
          large: false,
          foot: false,
          subtitle: inBar ? null : said,
          // Where the sidebar is hidden, Show Sidebar comes before Back, each in its own glass (at 10 and 66).
          leading: [if (sidebarKey(context)) sidebarButton(), _backGroup(back)],
          trailing: [
            // No wider than leaves the views in the middle.
            if (inBar && said != null)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: math.max(0, (free - viewsWide) / 2 - 12)),
                child: DefaultTextStyle.merge(
                  style: TextStyle(fontSize: 13, height: 1.2, color: _Ink.secondary.at(context)),
                  textAlign: TextAlign.end,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  child: said,
                ),
              ),
            if (!comments)
              GlassButtonGroup(
                // iOS 26's tinted check, which holds its size in any language and at any text size.
                tint: _Ink.accent(context),
                items: [GlassBarItem(icon: const Icon(CupertinoIcons.checkmark), semanticLabel: w.save, onPressed: d.dirty ? save : null)],
              ),
          ],
          body: (room) {
            final line = inBar || views == null
                ? null
                : Padding(
                    padding: _sides(context).copyWith(bottom: 18),
                    child: Center(child: measured),
                  );
            if (comments) return _thread(d.task, room, line);
            return _Scroll(controller: detailScroll, padding: room, children: [?line, ..._form(d)]);
          },
        );
      },
    );
  }

  /// The widest a thing may be to stand in the middle of a pushed page's bar, clear of the keys on both sides: Back, and Show Sidebar before it
  /// where the sidebar is hidden, each 44 wide, 12 between things and at the bar's ends its inset.
  double _besideKeys(BuildContext context) {
    final size = MediaQuery.sizeOf(context), inset = size.shortestSide >= 600 ? 10.0 : _sides(context).left;
    return size.width - MediaQuery.paddingOf(context).horizontal - 2 * (inset + (sidebarKey(context) ? 44 + 12 : 0) + 44 + 12);
  }

  List<Widget> _form(TaskDraft d) {
    final t = d.task, errors = d.submitted ? d.errors(w) : const <String, String>{};
    final red = _Ink.red.at(context);
    Widget? said(String key) => switch (errors[key]) {
      final error? => Semantics(
        liveRegion: true,
        child: Text(error, style: TextStyle(color: red)),
      ),
      null => null,
    };
    return [
      GlassListSection(
        footer: said('title'),
        children: [
          GlassTextField(
            key: ValueKey('title-${t.id}'),
            controller: _field(d, 'title', w.text(t.title)),
            hintText: w.title,
            semanticLabel: w.title,
            fieldStyle: GlassTextFieldStyle.plain,
            onChanged: (v) => d.title(v, w.language),
          ),
          GlassTextField(
            key: ValueKey('notes-${t.id}'),
            controller: _field(d, 'notes', w.text(t.notes)),
            hintText: w.notes,
            semanticLabel: w.notes,
            fieldStyle: GlassTextFieldStyle.plain,
            minLines: 3,
            maxLines: 6,
            onChanged: (v) => d.notes(v, w.language),
          ),
        ],
      ),
      GlassListSection(
        footer: said('project') ?? said('assignee') ?? said('due'),
        children: [
          _Field(
            w.project,
            GlassMenuPicker<String>(
              value: t.project,
              options: [for (final p in projects) p.id],
              labelOf: c.projectName,
              semanticLabel: w.project,
              onChanged: (v) => d.edit(t.copyWith(project: v)),
            ),
          ),
          _Field(
            w.assignee,
            GlassMenuPicker<String>(
              value: t.assignee,
              options: [for (final p in team) p.id],
              labelOf: c.personName,
              semanticLabel: w.assignee,
              onChanged: (v) => d.edit(t.copyWith(assignee: v)),
            ),
          ),
          _Field(w.due, GlassDatePicker(value: t.due, firstDate: DateTime(2026), lastDate: DateTime(2028), currentDate: studyToday, semanticLabel: w.due, onChanged: d.setDue)),
        ],
      ),
      GlassListSection(
        footer: said('estimate'),
        children: [
          _Field(
            w.estimate,
            info: Text(w.duration(t.estimate)),
            GlassStepper(
              value: t.estimate.toDouble(),
              min: 15,
              max: 480,
              step: 15,
              semanticLabel: w.estimate,
              semanticFormatterCallback: (v) => w.duration(v.round()),
              onChanged: (v) => d.edit(t.copyWith(estimate: v.round())),
            ),
          ),
          // At the row's end as the stepper is, as wide as its words want.
          _Field(
            w.priority,
            GlassSegmentedControl<Priority>(
              value: t.priority,
              semanticLabel: w.priority,
              onChanged: (v) => d.edit(t.copyWith(priority: v)),
              children: {for (final p in Priority.values) p: Text(w.priorityName(p))},
            ),
          ),
        ],
      ),
      GlassListSection(
        header: Text(w.labels),
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: GlassChips(
              children: [for (final l in Label.values) GlassChip(label: Text(w.labelName(l)), selected: t.labels.contains(l), onSelected: (_) => d.toggle(l))],
            ),
          ),
        ],
      ),
      GlassListSection(
        children: [
          GlassListRow(
            title: Text(w.done),
            trailing: GlassSwitch(
              value: t.done,
              semanticLabel: w.done,
              onChanged: (v) => d.edit(t.copyWith(done: v)),
            ),
          ),
          GlassListRow(
            title: Text(w.reminder),
            trailing: GlassSwitch(
              value: t.reminder,
              semanticLabel: w.reminder,
              onChanged: (v) => d.edit(t.copyWith(reminder: v)),
            ),
          ),
          if (t.reminder)
            _Field(
              w.reminderTime,
              GlassDatePicker(
                value: atMinute(t.due, t.reminderMinute),
                firstDate: DateTime(2026),
                lastDate: DateTime(2028),
                mode: GlassDateWheelMode.time,
                use24HourFormat: true,
                semanticLabel: w.reminderTime,
                onChanged: (v) => d.edit(t.copyWith(reminderMinute: minuteOfDay(v))),
              ),
            ),
        ],
      ),
      if (!d.isNew) ...[_files(d.original), _facts(d.original)],
    ];
  }

  /// The Comments segment's name and, while some of the thread is unread, a red count after it in the package's badge capsule (18.33 high,
  /// its words 12 in white, 5 in from each end), heard as one name: "Comments, 2 unread". As wide either way: opening it reads them all, and
  /// the segments stay where they are as the pill slides over.
  Widget _commentsTab(int count, int unread) => Stack(
    alignment: Alignment.center,
    children: [
      _kept(Text(w.commentsTab(count)), shown: unread == 0),
      _kept(_unreadTab(unread), shown: unread > 0),
    ],
  );

  Widget _kept(Widget child, {required bool shown}) => Visibility(visible: shown, maintainState: true, maintainAnimation: true, maintainSize: true, child: child);

  Widget _unreadTab(int unread) => Semantics(
    label: '${w.comments}${w.unreadSuffix(unread)}',
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        Flexible(child: Text(w.comments, maxLines: 1, overflow: TextOverflow.ellipsis)),
        Container(
          height: 18.33,
          constraints: const BoxConstraints(minWidth: 18.33),
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: ShapeDecoration(color: _Ink.red.at(context), shape: const StadiumBorder()),
          child: Center(
            widthFactor: 1,
            child: Text(
              w.number(unread),
              maxLines: 1,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 12, height: 1, fontWeight: FontWeight.w500, color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
      ],
    ),
  );

  /// The task's files, each opening the viewer, and last the way to add more: a row that opens the device's chooser, or on a wide window
  /// where the browser hands over files dragged in, the package's place to drop them, which lights while they are over it. A file on its
  /// way shows how far it has got and a cross to stop it; one just removed leaves a row to put it back.
  Widget _files(Task t) {
    final files = c.attachments(t.id),
        shown = [
          for (final a in files)
            if (!a.uploading) a,
        ];
    final tray = takesDroppedFiles && MediaQuery.sizeOf(context).shortestSide >= 600;
    return GlassListSection(
      header: Text(w.attachments),
      footer: tray ? null : Text(w.attachHelp),
      children: [
        for (final a in files)
          if (a.uploading)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 10),
              child: GlassUploadRow(
                name: Text(w.text(a.name)),
                progress: a.sent,
                detail: Text(w.uploading(a.sent)),
                onCancel: () => c.removeAttachment(a.id),
                cancelLabel: w.cancelUpload,
              ),
            )
          else
            GlassListRow(
              leading: _thumb(a),
              title: Text(w.text(a.name)),
              subtitle: Text('${w.fileSize(a.size)}${w.dot}${c.personName(a.person)}'),
              accessory: GlassRowAccessory.chevron,
              onTap: () => _view(shown, shown.indexOf(a)),
            ),
        // A row of words and its own key, so that Undo is a key of its own for a screen reader, not merged into a row's name.
        if (removed case (:final task, :final file) when task == t.id)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 12, 8),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(child: Text(w.fileRemoved(w.text(file.name)), style: const TextStyle(fontSize: 17))),
                  GlassButton(
                    size: GlassButtonSize.small,
                    onPressed: () {
                      c.restoreAttachment(file);
                      redraw(() => removed = null);
                    },
                    child: Text(w.undo),
                  ),
                ],
              ),
            ),
          ),
        FileDropTarget(
          onDrop: (dropped) => c.attach(t.id, dropped),
          builder: (context, over) => tray
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: GlassFileDrop(onChoose: () => c.addFiles(t.id), dragging: over, label: Text(w.dropFiles), buttonLabel: Text(w.addFiles)),
                )
              : GlassListRow(
                  leading: Icon(CupertinoIcons.paperclip, color: _Ink.accent(context)),
                  title: Text(w.addFiles),
                  role: GlassRowRole.action,
                  onTap: () => c.addFiles(t.id),
                ),
        ),
      ],
    );
  }

  // A file's picture fitted in a square of 37, as Quick Look's list of files shows them (a picture 4 by 3 is 36.7
  // by 27.3 points, a page 27 by 37.3); a file it can't show, its kind's symbol.
  Widget _thumb(Attachment a, [double size = 37]) => SizedBox.square(
    dimension: size,
    child: AttachmentPicture(
      a,
      fit: BoxFit.contain,
      fallback: Icon(a.kind == AttachmentKind.picture ? CupertinoIcons.photo : CupertinoIcons.doc, size: size * 30 / 37, color: _Ink.secondary.at(context)),
    ),
  );

  /// Takes [a] off the task; a row in its section puts it back.
  void _remove(Attachment a) {
    final gone = c.removeAttachment(a.id);
    if (gone != null && mounted) redraw(() => removed = (task: gone.task, file: gone));
  }

  /// The task's facts, to look up rather than edit, their values at the rows' ends.
  Widget _facts(Task t) {
    final now = c.repository.now(), tracked = c.trackedOn(t.id, now);
    return GlassListSection(
      children: [
        for (final (name, said) in [
          (w.createdBy, c.personName(t.createdBy)),
          (w.created, w.stamp(t.created, now)),
          (w.lastEdited, w.stamp(t.edited, now)),
          (w.timeTracked, tracked == 0 ? w.noTimeYet : w.duration(tracked)),
        ])
          GlassListRow(title: Text(name), additionalInfo: Text(said)),
      ],
    );
  }

  /// Opens the viewer on [shown]'s file at [index], over the whole window as Quick Look opens: up from the foot, or with Reduce Motion
  /// fading in.
  Future<void> _view(List<Attachment> shown, int index) {
    final calm = MediaQuery.disableAnimationsOf(context);
    return Navigator.of(context).push(
      PageRouteBuilder<void>(
        fullscreenDialog: true,
        transitionDuration: Duration(milliseconds: calm ? 200 : 450),
        reverseTransitionDuration: Duration(milliseconds: calm ? 200 : 350),
        pageBuilder: (_, _, _) => _Viewer(c: c, files: shown, start: index, onRemove: _remove),
        transitionsBuilder: (context, animation, _, child) => calm
            ? FadeTransition(opacity: animation, child: child)
            : SlideTransition(
                position: Tween(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic)),
                child: child,
              ),
      ),
    );
  }

  /// The words of a field of [d], kept while the page rebuilds: one controller a field and task, made when it first shows.
  TextEditingController _field(TaskDraft d, String name, String text) => fields.putIfAbsent(_fieldKey(d, name), () => TextEditingController(text: text));

  String _fieldKey(TaskDraft d, String name) => '${d.task.id}/${d.isNew}/$name';

  /// The fields of a task that opens say what it says, not what was typed on it before and discarded.
  void _freshFields() {
    final d = c.draft;
    if (d == null) return;
    fields[_fieldKey(d, 'title')]?.text = w.text(d.task.title);
    fields[_fieldKey(d, 'notes')]?.text = w.text(d.task.notes);
  }

  /// What the team wrote on [task], day by day, with a field at the foot to write more.
  Widget _thread(Task task, EdgeInsets room, Widget? views) {
    final safe = MediaQuery.paddingOf(context);
    return Column(
      children: [
        Expanded(child: _threadList(task, room, views)),
        // Messages' field: a capsule, its send key at its end, over the foot of the screen.
        Padding(padding: EdgeInsets.fromLTRB(16 + room.left, 8, 16 + room.right, math.max(safe.bottom, 12)), child: _commentField(task)),
      ],
    );
  }

  Widget _threadList(Task task, EdgeInsets room, Widget? views) {
    final thread = c.thread(task.id), now = c.repository.now(), muted = _Ink.secondary.at(context);
    return ListView(
      controller: detailScroll,
      padding: room.copyWith(bottom: 16),
      children: [
        ?views,
        if (thread.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: GlassEmptyState(icon: const Icon(CupertinoIcons.chat_bubble_2), title: Text(w.noComments)),
          ),
        for (final entry in thread) ...[
          if (entry.opensDay)
            Padding(
              padding: _sides(context).copyWith(top: 14, bottom: 8),
              child: Center(
                child: Text(
                  w.commentDay(entry.comment.at, now),
                  style: TextStyle(fontSize: _mac(context) ? 11 : 12, fontWeight: FontWeight.w500, color: muted),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 1),
            child: GlassChatBubble(
              side: entry.comment.person == 'maya' ? RawChatSide.outgoing : RawChatSide.incoming,
              text: w.text(entry.comment.text),
              position: entry.position,
              sender: entry.comment.person == 'maya' ? null : c.personName(entry.comment.person),
              time: entry.comment.at,
              status: entry.comment.status,
            ),
          ),
        ],
      ],
    );
  }

  /// Where a comment is written, the key that sends it at its end.
  Widget _commentField(Task task) => ListenableBuilder(
    listenable: comment,
    builder: (context, _) {
      final mac = _mac(context), empty = comment.text.trim().isEmpty, scaler = MediaQuery.textScalerOf(context);
      void send() {
        if (empty) return;
        final text = comment.text;
        comment.clear();
        c.comment(task.id, text);
      }

      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 8,
        children: [
          Expanded(
            child: GlassTextField(
              controller: comment,
              hintText: w.writeComment,
              semanticLabel: w.writeComment,
              fieldStyle: mac ? GlassTextFieldStyle.glass : GlassTextFieldStyle.filled,
              minLines: 1,
              maxLines: 5,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => send(),
            ),
          ),
          // As high as the field with one line, so that the key's middle stays on the field's last line: 13.8 above and below lines
          // 1.12 times the words and 3.1 high; on a Mac 10 and lines of 16.
          SizedBox(
            height: mac ? 2 * 10 + scaler.scale(16) : 2 * 13.8 + 1.12 * scaler.scale(17) + 3.1,
            child: Center(
              widthFactor: 1,
              child: GlassButton.round(
                diameter: mac ? 28 : 36,
                tint: empty ? null : _Ink.accent(context),
                semanticLabel: w.send,
                onPressed: empty ? null : send,
                icon: Icon(CupertinoIcons.arrow_up, size: mac ? 15 : 20),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// A task's files one at a time, as Quick Look shows them over the whole window, on a phone and on a wide window alike: the page's ground under the file, white or black in the dark; a bar over it with Close at its start and the file's name;
/// keys at its foot. A tap on a picture takes the bars away and leaves it on black, as Quick Look's does, and another brings them back. A
/// file it can't show stands as its name, its kind and its size in the middle (22 bold, then lines of 15 in the grey, 20 apart).
class _Viewer extends StatefulWidget {
  const _Viewer({required this.c, required this.files, required this.start, required this.onRemove});

  final StintController c;
  final List<Attachment> files;
  final int start;
  final ValueChanged<Attachment> onRemove;

  @override
  State<_Viewer> createState() => _ViewerState();
}

class _ViewerState extends State<_Viewer> {
  late final pager = RawCarouselController(initialPage: widget.start);

  // The bars put away by a tap on a picture, and the system's bars with them: Quick Look hides the status bar too.
  bool bare = false;

  void _bare(bool to) {
    setState(() => bare = to);
    SystemChrome.setEnabledSystemUIMode(to ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge);
  }

  @override
  void dispose() {
    if (bare) SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    pager.dispose();
    super.dispose();
  }

  // A file's name as Quick Look titles it, without its extension: its kind is said apart.
  static String _stem(String name) {
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  Widget _slide(Attachment a, StintWords w) {
    final muted = TextStyle(fontSize: 15, height: 20 / 15, color: _Ink.secondary.at(context));
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: a.picture == null ? null : () => _bare(!bare),
      child: AttachmentPicture(
        a,
        fit: BoxFit.contain,
        fallback: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _stem(w.text(a.name)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text('${fileType(a)}${w.dot}${w.noPreview}', textAlign: TextAlign.center, style: muted),
                Text(w.fileSize(a.size), textAlign: TextAlign.center, style: muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c, w = c.words, files = widget.files;
    final wide = MediaQuery.sizeOf(context).shortestSide >= 600;
    final fade = Duration(milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250);
    void close() => Navigator.pop(context);
    // Escape closes it: round the keys' own focus, so that it is heard wherever the focus is in the viewer.
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): close},
      child: ViewerKeys(
        pager: pager,
        count: files.length,
        child: ListenableBuilder(
          listenable: pager,
          builder: (context, _) {
            final i = pager.page.clamp(0, files.length - 1), a = files[i];
            void remove() {
              close();
              widget.onRemove(a);
            }

            Widget chrome(Widget bar) => IgnorePointer(
              ignoring: bare,
              child: AnimatedOpacity(opacity: bare ? 0 : 1, duration: fade, child: bar),
            );
            return AnimatedContainer(
              duration: fade,
              color: bare || _dark(context) ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
              child: Stack(
                children: [
                  // On a wide window a picture fills the height, so while the bars show it keeps between them, clear of the words in the bar,
                  // and takes the whole window when they go. On a phone it is as wide as the screen and stands between them already.
                  Positioned.fill(
                    child: AnimatedPadding(
                      duration: fade,
                      curve: Curves.easeOutCubic,
                      padding: wide && !bare
                          ? EdgeInsets.only(
                              top: GlassNavigationBar.topOf(context) + GlassBarPlace.top.height + 8,
                              bottom: GlassBarPlace.bottom.height + math.max(MediaQuery.paddingOf(context).bottom - 6, 12) + 8,
                            )
                          : EdgeInsets.zero,
                      child: RawCarousel(
                        controller: pager,
                        itemCount: files.length,
                        semanticLabel: w.attachments,
                        slideLabel: (i, n) => w.fileOf(i + 1, n),
                        itemBuilder: (_, i) => _slide(files[i], w),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: chrome(
                      // Nothing scrolls under it, so no edge effect.
                      GlassNavigationBar(
                        scrollEdge: false,
                        title: Text(_stem(w.text(a.name))),
                        subtitle: Text(w.metaLine([w.fileSize(a.size), w.addedBy(c.personName(a.person), a.at, c.repository.now())])),
                        leading: [
                          GlassButtonGroup(
                            items: [GlassBarItem(icon: const Icon(CupertinoIcons.xmark), semanticLabel: w.close, onPressed: close)],
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: chrome(
                      GlassToolbar(
                        semanticLabel: w.actions,
                        children: [
                          // A wide window's keys to the file before and after, and where it is among them.
                          if (wide && files.length > 1) ...[
                            GlassButtonGroup(
                              items: [
                                GlassBarItem(
                                  icon: const Icon(CupertinoIcons.left_chevron),
                                  semanticLabel: w.previousFile,
                                  onPressed: i > 0 ? () => pager.animateToPage(i - 1) : null,
                                ),
                                GlassBarItem(
                                  icon: const Icon(CupertinoIcons.right_chevron),
                                  semanticLabel: w.nextFile,
                                  onPressed: i < files.length - 1 ? () => pager.animateToPage(i + 1) : null,
                                ),
                              ],
                            ),
                            const GlassBarSpacer(),
                            Text(w.fileOf(i + 1, files.length), style: _mac(context) ? _Mac.body : null),
                          ],
                          const GlassBarSpacer(),
                          GlassButtonGroup(
                            items: [
                              GlassBarItem(
                                icon: Icon(CupertinoIcons.trash, color: _Ink.red.at(context)),
                                semanticLabel: w.removeFile,
                                onPressed: remove,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
