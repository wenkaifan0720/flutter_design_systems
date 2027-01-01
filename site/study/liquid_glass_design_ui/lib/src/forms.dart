part of '../stint_liquid_glass_design.dart';

/// Whether what is built here is a row of a form.
class _InForm extends InheritedWidget {
  const _InForm({required super.child});
  static bool of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_InForm>() != null;
  @override
  bool updateShouldNotify(_InForm old) => false;
}

/// A form as a list: a row for each of its parts on one card, and under it what else there is to press.
class _Form extends StatelessWidget {
  const _Form(this.parts);

  final List<Widget> parts;

  @override
  Widget build(BuildContext context) => _InForm(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassListSection(
          margin: EdgeInsets.zero,
          children: [
            for (final part in parts)
              if (part case final _Choices choices) ...choices.rowsIn(context) else if (part is! _Ways) _inCard(context, part),
          ],
        ),
        ...parts.whereType<_Ways>(),
      ],
    ),
  );
}

/// What is wrong with a field, heard as it comes.
class _Wrong extends StatelessWidget {
  const _Wrong(this.error);

  final String error;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context);
    return Semantics(
      liveRegion: true,
      child: Text(error, style: text.quiet.copyWith(color: text.bad)),
    );
  }
}

/// A row of a form: its name, and the control that sets it at the row's end; where large text leaves no room beside the name, under it.
class _Field extends StatelessWidget {
  const _Field(this.label, this.control, {this.error});

  final String label;
  final Widget control;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final desk = GlassDevice.of(context) == GlassDevice.desktop, name = Text(label, style: context.kit.text(context).row);
    final row = largeText(context)
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 8, children: [name, control])
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: desk ? 38 : 52),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: SizedBox(
                width: double.infinity,
                child: Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, spacing: 16, children: [name, control]),
              ),
            ),
          );
    return error == null && !largeText(context)
        ? row
        : Padding(
            padding: EdgeInsets.only(top: largeText(context) ? 10 : 0, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 4,
              children: [row, if (error case final error?) _Wrong(error)],
            ),
          );
  }
}

/// A row of a form with its name over the control, which takes the whole line.
class _Under extends StatelessWidget {
  const _Under(this.label, this.control);

  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), name = Text(label, style: text.row);
    // Beyond a phone a switch is as wide as its words, and has room at the end of the line.
    if (control case _Switch(:final control) when !context.isPhone && GlassDevice.of(context) != GlassDevice.desktop) return _Field(label, control);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: GlassDevice.of(context) == GlassDevice.desktop ? 6 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: GlassDevice.of(context) == GlassDevice.desktop ? 6 : 10,
        children: [name, if (control case _Switch(:final control)) Align(alignment: AlignmentDirectional.centerStart, child: control) else control],
      ),
    );
  }
}

/// Words to fill in: a row of a form, or on a card a field of its own.
class _Write extends StatefulWidget implements _Bleeds {
  const _Write({
    required this.label,
    this.hint,
    this.error,
    this.unit,
    this.controller,
    this.value,
    required this.lines,
    this.most,
    required this.wraps,
    required this.autofocus,
    required this.onChanged,
  });

  final String label;
  final String? hint, error, unit, value;
  final TextEditingController? controller;
  final int lines;
  final int? most;
  final bool wraps, autofocus;
  final ValueChanged<String> onChanged;

  @override
  State<_Write> createState() => _WriteState();
}

class _WriteState extends State<_Write> {
  TextEditingController? _own;
  TextEditingController get _text => widget.controller ?? (_own ??= TextEditingController(text: widget.value));

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = widget, text = context.kit.text(context), form = _InForm.of(context), side = _inset(context).left;
    final line = field.lines == 1 && !field.wraps, beside = line && form && !largeText(context);
    // What a field is for stands beside it or over it; a task's title and its notes say it themselves.
    final named = line || field.hint != null || !form;
    final input = GlassTextField(
      controller: _text,
      hintText: field.hint ?? (named && field.value == null && form ? null : field.label),
      // Beside its name what is wrong stands under both.
      errorText: beside ? null : field.error,
      semanticLabel: field.label,
      fieldStyle: form ? GlassTextFieldStyle.plain : null,
      textAlign: beside ? TextAlign.end : TextAlign.start,
      keyboardType: field.unit == null ? null : TextInputType.number,
      minLines: line ? null : field.lines,
      maxLines: line
          ? 1
          : field.wraps
          ? 3
          : field.most ?? 8,
      textInputAction: field.wraps ? TextInputAction.done : null,
      inputFormatters: field.wraps ? [FilteringTextInputFormatter.singleLineFormatter] : null,
      autofocus: field.autofocus,
      trailing: field.unit == null ? null : ExcludeSemantics(child: Text(field.unit!, style: text.row.copyWith(color: text.faint))),
      onChanged: field.onChanged,
    );
    final name = ExcludeSemantics(child: Text(field.label, style: beside ? text.row : text.quiet));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (beside)
          Row(
            children: [
              Padding(padding: EdgeInsetsDirectional.only(start: side), child: name),
              Expanded(child: input),
            ],
          )
        else ...[
          if (named)
            Padding(
              padding: form ? EdgeInsets.fromLTRB(side, 12, side, 0) : const EdgeInsets.only(bottom: 6),
              child: name,
            ),
          input,
        ],
        if (field.error case final error?)
          beside
              ? Padding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, 10),
                  child: _Wrong(error),
                )
              : SizedBox(height: form ? 10 : 0),
      ],
    );
  }
}

/// Something that is on or off, a row of a list.
class _Toggle extends StatelessWidget implements _Bleeds {
  const _Toggle({required this.label, this.note, required this.value, required this.onChanged});

  final String label;
  final String? note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => GlassListRow(
    title: ExcludeSemantics(child: Text(label)),
    subtitle: stintText(note),
    trailing: GlassSwitch(value: value, semanticLabel: label, onChanged: onChanged),
  );
}

/// Several to choose from, all in sight: a row for each, the chosen ones checked. In a form each is a row of the form's card, which has a line
/// under every row but its last.
class _Choices<T extends Object> extends StatelessWidget implements _Bleeds, _HasRows {
  const _Choices({required this.label, this.error, this.named = true, this.paired = false, required this.chosen, required this.options, required this.onPressed});

  final String label;
  final String? error;

  /// Whether its name stands over it.
  final bool named;

  /// Whether two of them stand beside each other.
  final bool paired;
  final Set<T> chosen;
  final List<(T, String)> options;
  final ValueChanged<T> onPressed;

  _Choices<T> get inPairs => _Choices(label: label, error: error, named: named, paired: true, chosen: chosen, options: options, onPressed: onPressed);

  Widget _row((T, String) option) => Semantics(
    checked: chosen.contains(option.$1),
    child: GlassListRow(
      title: Text(option.$2),
      accessory: chosen.contains(option.$1) ? GlassRowAccessory.checkmark : GlassRowAccessory.none,
      onTap: () => onPressed(option.$1),
    ),
  );

  @override
  List<Widget> rowsIn(BuildContext context) {
    final text = context.kit.text(context), side = _inset(context).left;
    final lines = [for (var i = 0; i < options.length; i += paired ? 2 : 1) options.sublist(i, math.min(i + (paired ? 2 : 1), options.length))];
    return [
      for (final (i, line) in lines.indexed)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (named && i == 0)
              Padding(
                padding: EdgeInsets.fromLTRB(side, 12, side, 2),
                child: Semantics(header: true, child: Text(label, style: text.quiet)),
              ),
            if (paired)
              // As far apart as the two cards over them.
              Row(spacing: 16, children: [for (final option in line) Expanded(child: _row(option)), if (line.length == 1) const Spacer()])
            else
              _row(line.single),
            if (error case final error? when i == lines.length - 1) Padding(padding: EdgeInsets.fromLTRB(side, 0, side, 10), child: _Wrong(error)),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rowsIn(context)),
  );
}

/// A row of a form that opens what sets it under itself, and Escape shuts.
class _Opens extends StatefulWidget {
  const _Opens({required this.label, required this.value, this.quiet = false, this.error, required this.child});

  final String label, value;

  /// Whether [value] is only a hint.
  final bool quiet;
  final String? error;
  final Widget child;

  @override
  State<_Opens> createState() => _OpensState();
}

class _OpensState extends State<_Opens> {
  final _inside = FocusScopeNode(debugLabel: 'what a row opens');
  bool open = false;

  void _set(bool to) {
    setState(() => open = to);
    if (to) _inside.requestFocus();
  }

  @override
  void dispose() {
    _inside.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FocusScope(
    node: _inside,
    onKeyEvent: (_, event) {
      if (!open || event is! KeyDownEvent || event.logicalKey != LogicalKeyboardKey.escape) return KeyEventResult.ignored;
      _set(false);
      return KeyEventResult.handled;
    },
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          expanded: open,
          child: GlassListRow(
            title: Text(widget.label),
            additionalInfo: Text(
              widget.value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: widget.quiet && !open ? null : TextStyle(color: _Ink.accent(context)),
            ),
            onTap: () => _set(!open),
          ),
        ),
        if (widget.error case final error?)
          Padding(
            padding: EdgeInsets.fromLTRB(_inset(context).left, 0, _inset(context).left, 10),
            child: _Wrong(error),
          ),
        AnimatedSize(
          duration: rawReduceMotionOf(context) ? Duration.zero : const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: open ? widget.child : const SizedBox(width: double.infinity),
        ),
      ],
    ),
  );
}

/// From when to when: a press opens the calendar under the row.
class _Dates extends StatelessWidget implements _Bleeds {
  const _Dates({required this.label, required this.value, required this.first, required this.last, required this.onChanged});

  final String label;
  final RawDateRange value;
  final DateTime first, last;
  final ValueChanged<RawDateRange> onChanged;

  @override
  Widget build(BuildContext context) => _Opens(
    label: label,
    value: context.words.dateRange(value.start, value.end ?? value.start),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
      child: GlassCalendar.range(range: value, firstDate: first, lastDate: last, currentDate: studyToday, onRangeChanged: onChanged),
    ),
  );
}

/// The two ways out of a form. On a sheet they are its bar's: the cross at its start and the tinted check at its end; what doesn't merely
/// close it stands under the form.
class _Ways extends StatefulWidget {
  const _Ways({required this.other, required this.main, this.ready = true});

  final (String, VoidCallback) other, main;

  /// Whether the main one is awake: until then the form lacks what it can't do without.
  final bool ready;

  @override
  State<_Ways> createState() => _WaysState();
}

class _WaysState extends State<_Ways> {
  @override
  Widget build(BuildContext context) {
    final bar = _SheetBar.maybeOf(context), closes = widget.other.$1 == context.words.cancel;
    if (bar == null) {
      final kit = context.kit;
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(
          alignment: WrapAlignment.end,
          spacing: 8,
          runSpacing: 8,
          children: [
            kit.button(context, widget.other.$1, widget.other.$2),
            kit.button(context, widget.main.$1, widget.ready ? widget.main.$2 : null, act: StudioAct.main),
          ],
        ),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) bar.value = widget;
    });
    if (closes) return const SizedBox.shrink();
    return GlassListSection(
      margin: EdgeInsets.zero,
      children: [GlassListRow(title: Text(widget.other.$1), role: GlassRowRole.action, onTap: widget.other.$2)],
    );
  }
}
