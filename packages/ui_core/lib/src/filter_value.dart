part of 'filter.dart';

/// What [RawFilterValue.entryBuilder] gets to draw a text field: for words, a
/// number or an amount of money. Its name for a screen reader is already round
/// it.
///
/// {@category Forms & fields}
@immutable
class RawFilterEntryDetails {
  /// Made by [RawFilterValue].
  const RawFilterEntryDetails({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.inputFormatters,
    required this.onChanged,
    required this.onEditingComplete,
    required this.sign,
    required this.signFirst,
    required this.states,
  });

  /// The field's controller.
  final TextEditingController controller;

  /// The field's focus node.
  final FocusNode focusNode;

  /// A number keyboard for a number and an amount; null for words.
  final TextInputType? keyboardType;

  /// Let through only what can become a number or an amount.
  final List<TextInputFormatter> inputFormatters;

  /// Takes the text at every key; null for an amount, which needs none.
  final ValueChanged<String>? onChanged;

  /// Takes the value and closes the condition, for Enter. Null where nothing is
  /// open, in a panel.
  final VoidCallback? onEditingComplete;

  /// The sign of an amount's currency, such as "€", to show beside the text;
  /// null for anything else. Put it in an [ExcludeSemantics]: a screen reader
  /// says the currency's name.
  final String? sign;

  /// Whether [sign] stands at the start of the line, or at the end.
  final bool signFirst;

  /// The field's states: [WidgetState.focused], [WidgetState.disabled], and
  /// [WidgetState.error] while the text isn't a number.
  final Set<WidgetState> states;

  /// Whether people can type in it.
  bool get enabled => !states.contains(WidgetState.disabled);
}

/// The control for a condition's value in a design system's filter editor, by
/// what the field holds.
///
/// Return it from [RawFilterEditor.valueBuilder]. It reads what people type,
/// has both ends of "between", and gives a screen reader the names; the
/// builders draw.
///
/// {@category Forms & fields}
class RawFilterValue extends StatelessWidget {
  /// The control for [details].
  const RawFilterValue({
    super.key,
    required this.details,
    required this.entryBuilder,
    required this.rangeBuilder,
    required this.dateBuilder,
    required this.optionsBuilder,
    required this.searchBuilder,
    required this.yesNoBuilder,
  });

  /// What the editor gave.
  final RawFilterValueDetails details;

  /// Builds a text field for words, a number or an amount. Take a
  /// [RawTextField]: what a screen reader needs is round it already.
  final Widget Function(BuildContext context, RawFilterEntryDetails details)
  entryBuilder;

  /// Lays out the two fields of "between".
  final Widget Function(BuildContext context, Widget start, Widget end)
  rangeBuilder;

  /// Builds the control for a date: [RawFilterValueDetails.dates] and a
  /// calendar, or in a panel a field that opens them.
  final WidgetBuilder dateBuilder;

  /// Builds the control for a few choices, all in sight: [RawFilterRows] with
  /// checkboxes.
  final Widget Function(BuildContext context, List<RawFilterRow> rows)
  optionsBuilder;

  /// Builds the control for many choices, for those that a search finds, and for
  /// any in a panel: a field with the chosen ones as tags, of
  /// [RawFilterValueDetails.selectedOptions].
  final WidgetBuilder searchBuilder;

  /// Builds the control for yes or no.
  final RawFilterSelectBuilder yesNoBuilder;

  // More choices than these are found by typing.
  static const int _few = 12;
  // A third or a quarter of an hour can be asked for.
  static const int _decimals = 3;

  @override
  Widget build(BuildContext context) {
    final field = details.field;
    final value = details.value;
    final onChanged = details.onChanged;
    final inRange = details.operator == RawFilterOperator.between;
    switch (field.kind) {
      case RawFilterKind.text:
        return _WordsEntry(details: details, builder: entryBuilder);
      case RawFilterKind.number:
        final (start, end) = value is (num?, num?) ? value : (null, null);
        return inRange
            ? _range(
                context,
                (label) => _number(label, start, (next) => (next, end)),
                (label) => _number(label, end, (next) => (start, next)),
              )
            : _number(field.label, value is num ? value : null, (next) => next);
      case RawFilterKind.money:
        final (start, end) = value is (RawMoney?, RawMoney?)
            ? value
            : (null, null);
        return inRange
            ? _range(
                context,
                (label) => _money(label, start, (next) => (next, end)),
                (label) => _money(label, end, (next) => (start, next)),
              )
            : _money(
                field.label,
                value is RawMoney ? value : null,
                (next) => next,
              );
      case RawFilterKind.date:
        return dateBuilder(context);
      case RawFilterKind.choice || RawFilterKind.choices:
        return details.isInPanel ||
                field.search != null ||
                field.options.length > _few
            ? searchBuilder(context)
            : optionsBuilder(context, details.optionRows);
      case RawFilterKind.yesNo:
        return yesNoBuilder(
          context,
          RawFilterSelectDetails(
            semanticLabel: field.label,
            labels: [details.words.yesLabel, details.words.noLabel],
            selected: switch (value) {
              true => 0,
              false => 1,
              _ => null,
            },
            onSelected: onChanged == null
                ? null
                : (index) => onChanged(index == 0),
          ),
        );
    }
  }

  Widget _range(
    BuildContext context,
    Widget Function(String label) start,
    Widget Function(String label) end,
  ) {
    final words = RawWidgetsLocalizations.of(context);
    final name = details.field.label;
    return rangeBuilder(
      context,
      start('$name, ${words.rangeSliderStartLabel}'),
      end('$name, ${words.rangeSliderEndLabel}'),
    );
  }

  Widget _number(
    String label,
    num? value,
    Object? Function(num? next) changed,
  ) {
    final onChanged = details.onChanged;
    final set = onChanged == null
        ? null
        : (double? next) {
            if (next != null && !next.isFinite) return;
            final whole = next != null && next == next.truncateToDouble();
            onChanged(changed(whole ? next.toInt() : next));
          };
    return RawNumberField(
      semanticLabel: label,
      value: value?.toDouble(),
      fractionDigits: _decimals,
      onChanged: set,
      layoutBuilder: (context, field, _, _) => field,
      buttonBuilder: (context, button) => const SizedBox.shrink(),
      fieldBuilder: (context, field) => entryBuilder(
        context,
        RawFilterEntryDetails(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          // At every key, as the other values. The number field itself waits for
          // Enter.
          onChanged: set == null
              ? null
              : (text) {
                  final typed = text.trim();
                  final number = RawWidgetsLocalizations.of(context)
                      .parseDecimal(typed);
                  if (number == null && typed.isNotEmpty) return;
                  set(
                    number == null
                        ? null
                        : double.parse(number.toStringAsFixed(_decimals)),
                  );
                },
          onEditingComplete: () {
            field.onEditingComplete();
            details.onSubmitted?.call();
          },
          sign: null,
          signFirst: false,
          states: field.states,
        ),
      ),
    );
  }

  Widget _money(
    String label,
    RawMoney? value,
    Object? Function(RawMoney? next) changed,
  ) => RawMoneyField(
    value: value,
    currencies: [details.field.currency!],
    onChanged: switch (details.onChanged) {
      final onChanged? => (next) => onChanged(changed(next)),
      null => null,
    },
    fieldBuilder: (context, field) => Semantics(
      label: '$label, ${field.currencyName}',
      child: entryBuilder(
        context,
        RawFilterEntryDetails(
          controller: field.controller,
          focusNode: field.focusNode,
          keyboardType: field.keyboardType,
          inputFormatters: field.inputFormatters,
          onChanged: null,
          onEditingComplete: details.onSubmitted,
          sign: field.sign,
          signFirst: field.signFirst,
          states: field.states,
        ),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawFilterValueDetails>('details', details))
      ..add(EnumProperty<RawFilterKind>('kind', details.field.kind))
      ..add(EnumProperty<RawFilterOperator>('operator', details.operator))
      ..add(DiagnosticsProperty<Object>('value', details.value))
      ..add(ObjectFlagProperty<WidgetBuilder>.has('dateBuilder', dateBuilder))
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('searchBuilder', searchBuilder),
      )
      ..add(
        ObjectFlagProperty<RawFilterSelectBuilder>.has(
          'yesNoBuilder',
          yesNoBuilder,
        ),
      );
  }
}

class _WordsEntry extends StatefulWidget {
  const _WordsEntry({required this.details, required this.builder});

  final RawFilterValueDetails details;
  final Widget Function(BuildContext context, RawFilterEntryDetails details)
  builder;

  @override
  State<_WordsEntry> createState() => _WordsEntryState();
}

class _WordsEntryState extends State<_WordsEntry> {
  late final TextEditingController _controller = TextEditingController(
    text: _textOf(widget),
  );
  final FocusNode _focusNode = FocusNode(debugLabel: 'RawFilterValue');

  static String _textOf(_WordsEntry widget) {
    final value = widget.details.value;
    return value is String ? value : '';
  }

  @override
  void didUpdateWidget(_WordsEntry oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = _textOf(widget);
    if (text != _textOf(oldWidget) && text != _controller.text) {
      _controller.text = text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = widget.details.onChanged;
    return Semantics(
      label: widget.details.field.label,
      child: ListenableBuilder(
        listenable: _focusNode,
        builder: (context, _) => widget.builder(
          context,
          RawFilterEntryDetails(
            controller: _controller,
            focusNode: _focusNode,
            keyboardType: null,
            inputFormatters: const [],
            onChanged: onChanged == null
                ? null
                : (text) => onChanged(text.isEmpty ? null : text),
            onEditingComplete: widget.details.onSubmitted,
            sign: null,
            signFirst: false,
            states: {
              if (onChanged == null) WidgetState.disabled,
              if (_focusNode.hasFocus) WidgetState.focused,
            },
          ),
        ),
      ),
    );
  }
}

/// A row of [RawFilterRows]: a field, a choice or a date by its name.
///
/// {@category Forms & fields}
@immutable
class RawFilterRow {
  /// A row with [label].
  const RawFilterRow({
    required this.label,
    required this.onPressed,
    this.leading,
    this.isCheckbox = false,
    this.isChosen = false,
    this.startsGroup = false,
  });

  /// The text, also for a screen reader.
  final String label;

  /// Chooses it; null while the editor is disabled.
  final VoidCallback? onPressed;

  /// Something before the text, such as a person's avatar.
  final Widget? leading;

  /// Whether several can be chosen, so that the row has a checkbox.
  final bool isCheckbox;

  /// Whether it is chosen.
  final bool isChosen;

  /// Whether another group starts here, as the weeks and months do after the
  /// single days.
  final bool startsGroup;
}

/// The rows of a list in a popover or a sheet of a [RawFilterEditor].
///
/// Tab reaches the list once, the arrow keys move in it, and letters go to a
/// row. The chosen row is in sight from the start.
///
/// ```dart
/// RawFilterRows(
///   semanticLabel: details.semanticLabel,
///   rows: details.rows,
///   rowBuilder: (context, row, states) => Text(row.label),
/// )
/// ```
///
/// {@category Forms & fields}
class RawFilterRows extends StatefulWidget {
  /// A list of [rows].
  const RawFilterRows({
    super.key,
    required this.semanticLabel,
    required this.rows,
    required Widget Function(
      BuildContext context,
      RawFilterRow row,
      Set<WidgetState> states,
    )
    this.rowBuilder,
    this.separator,
    this.mouseCursor,
  }) : chipBuilder = null,
       spacing = 0;

  /// The [rows] as chips in one line that scrolls, such as the dates above a
  /// phone's calendar.
  const RawFilterRows.chips({
    super.key,
    required this.semanticLabel,
    required this.rows,
    required Widget Function(
      BuildContext context,
      RawFilterRow row,
      FocusNode focusNode,
    )
    this.chipBuilder,
    this.spacing = 8,
  }) : rowBuilder = null,
       separator = null,
       mouseCursor = null;

  /// The name of the list for a screen reader.
  final String semanticLabel;

  /// The rows, in order.
  final List<RawFilterRow> rows;

  /// Draws a row in its states: [WidgetState.hovered], [WidgetState.pressed],
  /// [WidgetState.focused] and [WidgetState.disabled]. Null for chips.
  final Widget Function(
    BuildContext context,
    RawFilterRow row,
    Set<WidgetState> states,
  )?
  rowBuilder;

  /// Builds a chip, which takes the focus node and answers a press with
  /// [RawFilterRow.onPressed]. Null for rows.
  final Widget Function(
    BuildContext context,
    RawFilterRow row,
    FocusNode focusNode,
  )?
  chipBuilder;

  /// The space between two chips.
  final double spacing;

  /// Stands between two groups; null for nothing.
  final Widget? separator;

  /// The mouse cursor over a row; null for [RawButton]'s.
  final MouseCursor? mouseCursor;

  @override
  State<RawFilterRows> createState() => _RawFilterRowsState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(
        IterableProperty<String>('rows', [for (final row in rows) row.label]),
      )
      ..add(FlagProperty('chips', value: chipBuilder != null, ifTrue: 'chips'))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0))
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      );
  }
}

class _RawFilterRowsState extends State<RawFilterRows> {
  final List<FocusNode> _nodes = [];
  final GlobalKey _chosen = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = _chosen.currentContext;
      if (row == null) return;
      // Only the list round it, not the popover or the sheet.
      Scrollable.maybeOf(row)?.position
          .ensureVisible(row.findRenderObject()!, alignment: 0.5);
    });
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    while (_nodes.length < widget.rows.length) {
      _nodes.add(FocusNode(debugLabel: 'RawFilterRows row'));
    }
    final chosen = widget.rows.indexWhere(
      (row) => row.isChosen && !row.isCheckbox,
    );
    final chipBuilder = widget.chipBuilder;
    Widget item(int i, Widget child) => RawRovingFocusItem(
      focusNode: _nodes[i],
      selected: i == chosen,
      child: KeyedSubtree(key: i == chosen ? _chosen : null, child: child),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: RawRovingFocusGroup(
        orientation: chipBuilder == null ? Axis.vertical : Axis.horizontal,
        child: RawTypeToFind(
          child: chipBuilder == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, row) in widget.rows.indexed) ...[
                      if (row.startsGroup) ?widget.separator,
                      item(
                        i,
                        RawTapTargetPadding(child: _button(_nodes[i], row)),
                      ),
                    ],
                  ],
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: widget.spacing,
                    children: [
                      for (final (i, row) in widget.rows.indexed)
                        item(i, chipBuilder(context, row, _nodes[i])),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _button(FocusNode node, RawFilterRow row) => RawButton(
    focusNode: node,
    onPressed: row.onPressed,
    semanticLabel: row.label,
    excludeSemantics: true,
    role: row.isCheckbox ? RawButtonRole.checkbox : RawButtonRole.button,
    checked: row.isCheckbox ? row.isChosen : null,
    semanticSelected: row.isChosen && !row.isCheckbox ? true : null,
    mouseCursor: widget.mouseCursor,
    builder: (context, states, _) => widget.rowBuilder!(context, row, states),
  );
}
