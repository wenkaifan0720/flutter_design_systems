part of '../stint_hologram.dart';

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
      return HologramStatusView(
        icon: const Icon(LucideIcons.messageSquare),
        title: Text(w.noComments),
      );
    }
    final theme = HologramTheme.of(context);
    return TaskThread(
      model: c,
      task: widget.id,
      day: (_, name) => Text(
        name,
        textAlign: TextAlign.center,
        style: theme.textTheme.caption.copyWith(color: theme.colors.inkMuted),
      ),
      bubble: (_, item) => HologramChatBubble(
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

  Widget _writeComment() => CommentField(
    onSend: (text) => c.comment(widget.id, text),
    builder: (_, text, send) => Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: 8,
      children: [
        Expanded(
          child: HologramTextField(
            controller: text,
            hintText: w.writeComment,
            semanticLabel: w.writeComment,
            minLines: 1,
            maxLines: 4,
          ),
        ),
        HologramIconButton(
          icon: const Icon(LucideIcons.arrowUp),
          semanticLabel: w.send,
          onPressed: send,
        ),
      ],
    ),
  );

  Future<void> close() async {
    if (await widget.studio.mayLeave() && mounted) c.openTask(null);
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
          final thread = c.thread(d.task.id);
          final commenting = c.taskView == TaskView.comments;
          final phone = MediaQuery.sizeOf(ctx).width < 600;
          final t = d.task,
              errors = d.submitted ? d.errors(w) : const <String, String>{};
          return PopScope<Object?>(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) close();
            },
            child: _Screen(
              topBar: HologramAppBar(
                title: Text(w.taskDetail),
                leading: HologramIconButton(
                  icon: const Icon(LucideIcons.chevronLeftDir),
                  semanticLabel: RawWidgetsLocalizations.of(ctx)
                      .backButtonTooltip,
                  onPressed: close,
                ),
              ),
              maxWidth: 720,
              // Save is the page's one dense key, at its foot.
              footer: commenting
                  ? _writeComment()
                  // Under the thumb on a phone; at the form's end wider.
                  : Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: SizedBox(
                        width: phone ? double.infinity : null,
                        child: HologramTooltip(
                          message: widget.studio.shortcut(
                            LogicalKeyboardKey.keyS,
                          ),
                          child: HologramButton.primary(
                            icon: const Icon(LucideIcons.check),
                            onPressed: d.dirty ? widget.studio.save : null,
                            child: Text(w.save),
                          ),
                        ),
                      ),
                    ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _section,
                children: [
                  HologramTabs(
                    semanticLabel: w.taskDetail,
                    // Large text scrolls the tabs rather than cut the count.
                    isScrollable:
                        MediaQuery.textScalerOf(context).scale(1) > 1.4,
                    selectedIndex: c.taskView.index,
                    onChanged: (i) => c.showTask(TaskView.values[i]),
                    tabs: [Text(w.details), Text(w.commentsTab(thread.length))],
                  ),
                  if (commenting)
                    _comments()
                  else ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: HologramChip(label: Text(t.id)),
                    ),
                    HologramTextField(
                      labelText: w.title,
                      controller: title,
                      errorText: errors['title'],
                      onChanged: (v) => d.title(v, w.language),
                    ),
                    HologramTextField(
                      labelText: w.notes,
                      controller: notes,
                      minLines: 3,
                      maxLines: 7,
                      onChanged: (v) => d.notes(v, w.language),
                    ),
                    LayoutBuilder(
                      builder: (ctx, box) {
                        final columns =
                            box.maxWidth >= 560 &&
                            MediaQuery.textScalerOf(ctx).scale(1) < 1.5;
                        // Side by side the pair fills the row, its outer edges
                        // on the Title's; stacked, each takes the row.
                        final width = columns
                            ? (box.maxWidth - 16) / 2
                            : box.maxWidth;
                        return Wrap(
                          spacing: 16,
                          runSpacing: _section,
                          children: [
                            // Project and Assignee stand side by side, so they
                            // are one kind of field, and the assignee has to be
                            // searchable.
                            SizedBox(
                              width: width,
                              child: HologramCombobox<String>(
                                labelText: w.project,
                                value: t.project,
                                errorText: errors['project'],
                                options: [for (final p in projects) p.id],
                                displayStringForOption: c.projectName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(project: v)),
                              ),
                            ),
                            SizedBox(
                              width: width,
                              child: HologramCombobox<String>(
                                labelText: w.assignee,
                                hintText: w.selectPerson,
                                value: t.assignee,
                                errorText: errors['assignee'],
                                options: [for (final p in team) p.id],
                                displayStringForOption: c.personName,
                                onSelected: (v) =>
                                    d.edit(t.copyWith(assignee: v)),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    HologramField(
                      labelText: w.due,
                      errorText: errors['due'],
                      child: RawDateField(
                        value: t.due,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2040, 12, 31),
                        semanticLabel: w.due,
                        segmentBuilder: _segment,
                        frameBuilder: _segmentFrame,
                        onChanged: d.setDue,
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SizedBox(
                        width: 220,
                        child: HologramNumberField(
                          labelText: w.estimate,
                          errorText: errors['estimate'],
                          value: t.estimate.clamp(5, 480).toDouble(),
                          min: 5,
                          max: 480,
                          step: 5,
                          semanticLabel: w.estimate,
                          onChanged: (n) {
                            if (n != null) {
                              d.edit(t.copyWith(estimate: n.round()));
                            }
                          },
                        ),
                      ),
                    ),
                    HologramField(
                      labelText: w.priority,
                      mergeSemantics: false,
                      child: HologramSegmented<Priority>(
                        semanticLabel: w.priority,
                        value: t.priority,
                        options: [
                          for (final p in Priority.values)
                            HologramToggleOption(
                              value: p,
                              label: w.priorityName(p),
                            ),
                        ],
                        onChanged: (p) => d.edit(t.copyWith(priority: p)),
                      ),
                    ),
                    HologramField(
                      labelText: w.labels,
                      mergeSemantics: false,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: RawChipGroup(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final l in Label.values)
                              HologramChip(
                                label: Text(w.labelName(l)),
                                selected: t.labels.contains(l),
                                onSelected: (_) => d.toggle(l),
                              ),
                          ],
                        ),
                      ),
                    ),
                    HologramListGroup(
                      children: [
                        _Padded(
                          HologramCheckbox(
                            label: Text(w.done),
                            value: t.done,
                            onChanged: (v) =>
                                d.edit(t.copyWith(done: v ?? false)),
                          ),
                        ),
                        _Padded(
                          HologramSwitch(
                            label: Text(w.reminder),
                            value: t.reminder,
                            onChanged: (v) => d.edit(t.copyWith(reminder: v)),
                          ),
                        ),
                        if (t.reminder)
                          _Padded(
                            _ClockField(
                              label: w.reminderTime,
                              minute: t.reminderMinute,
                              onChanged: (v) =>
                                  d.edit(d.task.copyWith(reminderMinute: v)),
                            ),
                          ),
                      ],
                    ),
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

/// A row of a list group: its control, inset as a row's words are.
class _Padded extends StatelessWidget {
  const _Padded(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: child,
  );
}

/// A time typed in its hour and minute, its [label] beside it.
class _ClockField extends StatelessWidget {
  const _ClockField({
    required this.label,
    required this.minute,
    required this.onChanged,
  });
  final String label;
  final int minute;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: ExcludeSemantics(
            child: Text(
              label,
              style: theme.textTheme.body.copyWith(color: theme.colors.ink),
            ),
          ),
        ),
        RawTimeField(
          value: RawTimeOfDay(hour: minute ~/ 60, minute: minute % 60),
          alwaysUse24HourFormat: true,
          semanticLabel: label,
          segmentBuilder: _segment,
          frameBuilder: _segmentFrame,
          onChanged: (v) {
            if (v != null) onChanged(v.hour * 60 + v.minute);
          },
        ),
      ],
    );
  }
}

/// A date or time field's segment: its figures, lit while it has the focus.
Widget _segment(BuildContext context, RawDateSegmentDetails details) {
  final theme = HologramTheme.of(context);
  final c = theme.colors;
  final focused = details.states.contains(WidgetState.focused);
  return HologramSurface(
    kind: HologramSurfaceKind.quiet,
    states: focused ? const {WidgetState.selected} : const {},
    radius: 4,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
      child: Text(
        details.text,
        style: theme.textTheme.body.copyWith(
          color: details.isPlaceholder ? c.inkFaint : c.ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
  );
}

/// A date or time field's frame: a control's light round its segments.
Widget _segmentFrame(
  BuildContext context,
  Set<WidgetState> states,
  Widget segments,
) {
  final theme = HologramTheme.of(context);
  return HologramSurface(
    kind: HologramSurfaceKind.control,
    states: states,
    radius: theme.controlRadius,
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.controlHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          child: segments,
        ),
      ),
    ),
  );
}
