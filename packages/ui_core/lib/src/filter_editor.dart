part of 'filter.dart';

/// What [RawFilterEditor.chipBuilder] gets to draw a condition in the bar.
///
/// {@category Forms & fields}
@immutable
class RawFilterChipDetails {
  /// Made by the editor.
  const RawFilterChipDetails({
    required this.label,
    required this.focusNode,
    required this.isOpen,
    required this.onPressed,
    required this.onDeleted,
    required this.deleteLabel,
  });

  /// The condition, such as "Due date: before Friday".
  final String label;

  /// The focus node, which the chip must have.
  final FocusNode focusNode;

  /// Whether the condition is open. Tell a screen reader, as with
  /// `RawButton.expanded`.
  final bool isOpen;

  /// Opens or closes the condition; null while the editor is disabled.
  final VoidCallback? onPressed;

  /// Removes the condition, for the chip's remove button; null while the editor
  /// is disabled. Backspace and Delete already do so.
  final VoidCallback? onDeleted;

  /// The name of the remove button for a screen reader.
  final String deleteLabel;
}

/// What [RawFilterEditor.addButtonBuilder] gets to draw the button that adds a
/// condition or a group.
///
/// {@category Forms & fields}
@immutable
class RawFilterAddDetails {
  /// Made by the editor.
  const RawFilterAddDetails({
    required this.label,
    required this.focusNode,
    required this.isGroup,
    required this.isOpen,
    required this.onPressed,
  });

  /// "Add filter" or "Add group".
  final String label;

  /// The focus node, which the button must have.
  final FocusNode focusNode;

  /// Whether it adds a group.
  final bool isGroup;

  /// Whether the list of fields is open.
  final bool isOpen;

  /// Opens or closes the list of fields, or adds the group; null while the
  /// editor is disabled.
  final VoidCallback? onPressed;
}

/// A choice between a few names, such as the field or the operator of a
/// condition, for you to draw.
///
/// {@category Forms & fields}
@immutable
class RawFilterSelectDetails {
  /// Made by the editor.
  const RawFilterSelectDetails({
    required this.semanticLabel,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  /// What is chosen, for a screen reader, such as "Field".
  final String semanticLabel;

  /// The names, in order.
  final List<String> labels;

  /// Which of [labels] is chosen; null when none is.
  final int? selected;

  /// Chooses one of [labels]; null while the editor is disabled.
  final ValueChanged<int>? onSelected;

  /// The [labels] as the rows of a [RawFilterRows].
  List<RawFilterRow> get rows => [
    for (final (i, label) in labels.indexed)
      RawFilterRow(
        label: label,
        isChosen: i == selected,
        onPressed: switch (onSelected) {
          final onSelected? => () => onSelected(i),
          null => null,
        },
      ),
  ];
}

/// What [RawFilterEditor.valueBuilder] gets to draw the control for the value
/// of a condition: a text field, a list of dates, check boxes.
///
/// {@category Forms & fields}
@immutable
class RawFilterValueDetails {
  /// Made by the editor.
  const RawFilterValueDetails({
    required this.field,
    required this.operator,
    required this.value,
    required this.onChanged,
    required this.selectedOptions,
    required this.onOptionsChanged,
    required this.dates,
    required this.words,
    required this.isInPanel,
    required this.onSubmitted,
  });

  /// The field, whose [RawFilterField.kind] says which control to draw and
  /// whose [RawFilterField.label] is its name for a screen reader.
  final RawFilterField<Object?> field;

  /// The operator. With [RawFilterOperator.between] a number and an amount have
  /// two controls.
  final RawFilterOperator operator;

  /// The value, as [RawFilterKind] says; null when there is none yet. With
  /// [RawFilterOperator.between] it is a `(num?, num?)`, or a
  /// `(RawMoney?, RawMoney?)`.
  final Object? value;

  /// Changes the value; null takes it away. Null while the editor is disabled.
  ///
  /// The app hears of it once the condition is whole.
  final ValueChanged<Object?>? onChanged;

  /// The chosen ones of a field's choices. "…" stands for a name that isn't
  /// known yet.
  final List<RawFilterOption> selectedOptions;

  /// Chooses these of a field's choices, in place of [onChanged]. It keeps the
  /// names of those that a search found.
  final ValueChanged<List<RawFilterOption>>? onOptionsChanged;

  /// The dates to offer beside a calendar, from "today" and "this week" to the
  /// weekdays.
  final List<RawFilterDate> dates;

  /// The texts, with [RawFilterWords.dateLabel] for [dates].
  final RawFilterWords words;

  /// Whether it stands in a row of a panel, and not alone in a popover or a
  /// sheet with more room.
  final bool isInPanel;

  /// Closes the condition, for Enter in a text field; null in a panel.
  final VoidCallback? onSubmitted;

  /// The field's choices as rows with a checkbox, for a [RawFilterRows].
  List<RawFilterRow> get optionRows {
    final onChanged = onOptionsChanged;
    return [
      for (final option in {...field.options, ...selectedOptions})
        RawFilterRow(
          label: option.label,
          leading: option.leading,
          isCheckbox: true,
          isChosen: selectedOptions.contains(option),
          onPressed: onChanged == null
              ? null
              : () => onChanged([
                  for (final other in selectedOptions)
                    if (other != option) other,
                  if (!selectedOptions.contains(option)) option,
                ]),
        ),
    ];
  }

  /// The [dates] as rows, for a [RawFilterRows] beside a calendar. The single
  /// days and the longer times are groups.
  List<RawFilterRow> get dateRows => [
    for (final (i, date) in dates.indexed)
      RawFilterRow(
        label: words.dateTitle(date),
        isChosen: date == value,
        startsGroup: i > 0 && date.isSingleDay != dates[i - 1].isSingleDay,
        onPressed: switch (onChanged) {
          final onChanged? => () => onChanged(date),
          null => null,
        },
      ),
  ];

  /// The two groups of [dateRows], for two lines of chips above a calendar.
  List<List<RawFilterRow>> get dateGroups => [
    for (final isSingle in [true, false])
      [
        for (final (i, row) in dateRows.indexed)
          if (dates[i].isSingleDay == isSingle) row,
      ],
  ];

  /// The day to mark in a calendar when [today] is today; null for a longer time
  /// and for no value.
  DateTime? dayOn(DateTime today) => switch (value) {
    final RawFilterDate date when date.isSingleDay => date.rangeOn(today).start,
    _ => null,
  };
}

/// What [RawFilterEditor.conditionBuilder] gets to lay out a condition: in a
/// popover or a sheet, or as a row of a panel.
///
/// {@category Forms & fields}
@immutable
class RawFilterConditionDetails {
  /// Made by the editor.
  const RawFilterConditionDetails({
    required this.kind,
    required this.field,
    required this.operator,
    required this.value,
    required this.operatorComesLast,
    required this.isInPanel,
    required this.onDeleted,
    required this.deleteLabel,
  });

  /// What [value] is for; null for a field that the app no longer has.
  final RawFilterKind? kind;

  /// The control for the field.
  final Widget field;

  /// The control for the operator.
  final Widget operator;

  /// The control for the value; null when the operator takes none.
  final Widget? value;

  /// Whether [operator] stands after [value] in this language.
  final bool operatorComesLast;

  /// The controls in the order of the language. Lay them out in it.
  List<Widget> get parts =>
      operatorComesLast ? [field, ?value, operator] : [field, operator, ?value];

  /// Whether it is a row of a panel, and not alone in a popover or a sheet.
  final bool isInPanel;

  /// Removes the condition; null while the editor is disabled.
  final VoidCallback? onDeleted;

  /// The name of the button that removes it, for a screen reader.
  final String deleteLabel;
}

/// What [RawFilterEditor.groupBuilder] gets to lay out a panel or a group in
/// it.
///
/// {@category Forms & fields}
@immutable
class RawFilterGroupDetails {
  /// Made by the editor.
  const RawFilterGroupDetails({
    required this.match,
    required this.children,
    required this.addFilter,
    required this.addGroup,
    required this.level,
    required this.onDeleted,
    required this.deleteLabel,
  });

  /// The control for "All of these" or "Any of these", its heading.
  final Widget match;

  /// The conditions and groups in it.
  final List<Widget> children;

  /// The button that adds a condition.
  final Widget addFilter;

  /// The button that adds a group; null inside a group.
  final Widget? addGroup;

  /// 0 for the panel itself, 1 for a group in it, 2 for a group in that.
  final int level;

  /// Removes the group; null for the panel itself and while the editor is
  /// disabled.
  final VoidCallback? onDeleted;

  /// The name of the button that removes it, for a screen reader.
  final String deleteLabel;
}

/// Lets people put together a [RawFilter]: a bar of conditions, or a panel with
/// groups ([RawFilterEditor.panel]).
///
/// In the bar each condition is a chip, which opens in a popover or, with a
/// [routeBuilder], in a sheet. The arrow keys move between the chips, and
/// Backspace or Delete removes one.
///
/// It doesn't store the filter: put what [onChanged] gives you in [filter]. It
/// keeps a condition that isn't whole yet to itself, so that your list never
/// goes empty while somebody thinks.
///
/// {@category Forms & fields}
class RawFilterEditor extends StatefulWidget {
  /// A bar with a chip for each condition of [filter].
  ///
  /// A group in it is one chip, which opens as a panel.
  const RawFilterEditor({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    required RawFilterChipBuilder this.chipBuilder,
    required this.addButtonBuilder,
    required this.fieldsBuilder,
    required this.conditionBuilder,
    required this.selectBuilder,
    required this.valueBuilder,
    required this.groupBuilder,
    this.layoutBuilder,
    this.surfaceBuilder,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.motion,
    this.closeMotion,
    this.routeBuilder,
    this.useRootNavigator = false,
    this.words,
    this.semanticLabel,
  });

  /// A panel with the conditions open below each other, and groups of them.
  const RawFilterEditor.panel({
    super.key,
    required this.fields,
    required this.filter,
    required this.onChanged,
    required this.addButtonBuilder,
    required this.fieldsBuilder,
    required this.conditionBuilder,
    required this.selectBuilder,
    required this.valueBuilder,
    required this.groupBuilder,
    this.surfaceBuilder,
    this.placement = const RawPopoverPlacement(matchAnchorWidth: false),
    this.motion,
    this.closeMotion,
    this.routeBuilder,
    this.useRootNavigator = false,
    this.words,
    this.semanticLabel,
  }) : chipBuilder = null,
       layoutBuilder = null;

  /// What people can ask, in the order they see it.
  final List<RawFilterField<Object?>> fields;

  /// The filter.
  final RawFilterGroup filter;

  /// Called with the new filter at each change.
  ///
  /// {@macro design.nullDisables}
  final ValueChanged<RawFilterGroup>? onChanged;

  /// Builds a condition of the bar; null in a panel.
  final RawFilterChipBuilder? chipBuilder;

  /// Builds the button that adds a condition or a group.
  final Widget Function(BuildContext context, RawFilterAddDetails details)
  addButtonBuilder;

  /// Builds the open list of fields for a new condition, which people can search
  /// by typing.
  final RawFilterSelectBuilder fieldsBuilder;

  /// Lays out the controls of a condition.
  final Widget Function(BuildContext context, RawFilterConditionDetails details)
  conditionBuilder;

  /// Builds a control that chooses one of a few names, such as the operator.
  final RawFilterSelectBuilder selectBuilder;

  /// Builds the control for a value.
  final Widget Function(BuildContext context, RawFilterValueDetails details)
  valueBuilder;

  /// Lays out a panel or a group.
  final Widget Function(BuildContext context, RawFilterGroupDetails details)
  groupBuilder;

  /// Lays out the chips of the bar and the button after them; null puts them in
  /// a `Wrap`.
  final Widget Function(
    BuildContext context,
    List<Widget> chips,
    Widget addButton,
  )?
  layoutBuilder;

  /// Builds the surface of a popover round its content; null draws none.
  final Widget Function(
    BuildContext context,
    RawPopoverInfo info,
    Widget child,
  )?
  surfaceBuilder;

  /// Where a popover opens ([RawPopover.placement]).
  final RawPopoverPlacement placement;

  /// How a popover opens and closes ([RawPopover.motion]).
  final RawMotion? motion;

  /// How a popover closes; null uses [motion].
  final RawMotion? closeMotion;

  /// Builds the sheet or page that shows `child` in place of a popover, as on a
  /// phone. Give it a button that closes it.
  final Route<Object?> Function(
    BuildContext context,
    Widget child,
    String semanticLabel,
  )?
  routeBuilder;

  /// Whether to push the route on the root navigator, above a tab's own one.
  final bool useRootNavigator;

  /// The texts; null uses [RawFilterWords.of].
  final RawFilterWords? words;

  /// The name for a screen reader; null uses
  /// [RawWidgetsLocalizations.filtersButtonLabel].
  final String? semanticLabel;

  @override
  State<RawFilterEditor> createState() => _RawFilterEditorState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<RawFilterField<Object?>>('fields', fields))
      ..add(DiagnosticsProperty<RawFilterGroup>('filter', filter))
      ..add(
        ObjectFlagProperty<ValueChanged<RawFilterGroup>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(ObjectFlagProperty<Function>.has('chipBuilder', chipBuilder))
      ..add(
        ObjectFlagProperty<Function>.has('addButtonBuilder', addButtonBuilder),
      )
      ..add(ObjectFlagProperty<Function>.has('fieldsBuilder', fieldsBuilder))
      ..add(
        ObjectFlagProperty<Function>.has('conditionBuilder', conditionBuilder),
      )
      ..add(ObjectFlagProperty<Function>.has('selectBuilder', selectBuilder))
      ..add(ObjectFlagProperty<Function>.has('valueBuilder', valueBuilder))
      ..add(ObjectFlagProperty<Function>.has('groupBuilder', groupBuilder))
      ..add(ObjectFlagProperty<Function>.has('layoutBuilder', layoutBuilder))
      ..add(ObjectFlagProperty<Function>.has('surfaceBuilder', surfaceBuilder))
      ..add(DiagnosticsProperty<RawPopoverPlacement>('placement', placement))
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty<Function>.has('routeBuilder', routeBuilder))
      ..add(
        FlagProperty(
          'useRootNavigator',
          value: useRootNavigator,
          ifTrue: 'useRootNavigator',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<RawFilterWords>('words', words, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// Builds a condition in the bar of a [RawFilterEditor].
///
/// {@category Forms & fields}
typedef RawFilterChipBuilder = Widget Function(
  BuildContext context,
  RawFilterChipDetails details,
);

/// Builds a control of a [RawFilterEditor] that chooses one of a few names.
///
/// {@category Forms & fields}
typedef RawFilterSelectBuilder = Widget Function(
  BuildContext context,
  RawFilterSelectDetails details,
);

// A condition or a group as it stands in the editor, perhaps not whole yet.
sealed class _Draft {
  final FocusNode chipNode = FocusNode(debugLabel: 'RawFilterEditor chip');
  final GlobalKey<_OpenerState> opener = GlobalKey();
  // Its row in a panel.
  final _Place row = _Place();

  void dispose() => chipNode.dispose();
}

class _DraftCondition extends _Draft {
  _DraftCondition(this.field, this.operator, this.value);

  String field;
  RawFilterOperator operator;
  // Kept while the operator takes none, for when one does again.
  Object? value;
  final _Place valuePlace = _Place();
}

class _DraftGroup extends _Draft {
  _DraftGroup({required this.isAny, required this.drafts});

  bool isAny;
  List<_Draft> drafts;
  // The new one that still stands in the popover of the bar's button.
  _DraftCondition? adding;
  final FocusNode addNode = FocusNode(debugLabel: 'RawFilterEditor add');
  final FocusNode addGroupNode = FocusNode(
    debugLabel: 'RawFilterEditor add group',
  );
  final GlobalKey<_OpenerState> addOpener = GlobalKey();

  @override
  void dispose() {
    for (final draft in drafts) {
      draft.dispose();
    }
    addNode.dispose();
    addGroupNode.dispose();
    super.dispose();
  }
}

class _RawFilterEditorState extends State<RawFilterEditor> {
  late _DraftGroup _root;
  // What the app has or is about to get, and all it was given since it last
  // answered: an app that answers a frame later must not undo what was typed.
  late RawFilterGroup _last = widget.filter;
  final List<RawFilterGroup> _sent = [];
  // Tells the content of a route, which isn't below this widget.
  final ValueNotifier<int> _changes = ValueNotifier(0);
  // The choices that a search or [RawFilterField.optionOf] found, and the
  // futures of those still loading.
  final Map<(String, String), FutureOr<RawFilterOption?>> _choices = {};

  bool get _isPanel => widget.chipBuilder == null;

  bool get _isEnabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _root = _draftOf(_rootOf(widget.filter)) as _DraftGroup;
  }

  @override
  void didUpdateWidget(RawFilterEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final filter = widget.filter;
    if (filter == oldWidget.filter &&
        _isPanel == (oldWidget.chipBuilder == null)) {
      return;
    }
    final answer = _sent.indexOf(filter);
    if (answer >= 0) {
      _sent.removeRange(0, answer + 1);
      return;
    }
    _sent.clear();
    if (filter == _last) return;
    _last = filter;
    _adopt(_root, _rootOf(filter));
    _tellRoutes();
  }

  @override
  void dispose() {
    _root.dispose();
    _changes.dispose();
    super.dispose();
  }

  // In a bar all conditions count, so a filter of which any counts is one group
  // in it.
  RawFilterGroup _rootOf(RawFilterGroup filter) => _isPanel || !filter.isAny
      ? filter
      : RawFilterGroup.all(
          filter.filters.length > 1 ? [filter] : filter.filters,
        );

  _Draft _draftOf(RawFilter filter) => switch (filter) {
    RawFilterCondition(:final field, :final operator, :final value) =>
      _DraftCondition(field, operator, value),
    RawFilterGroup(:final isAny, :final filters) => _DraftGroup(
      isAny: isAny,
      drafts: [for (final filter in filters) _draftOf(filter)],
    ),
  };

  // Makes [group] the app's [filter] and keeps what stays in it, so that an open
  // condition stays open.
  void _adopt(_DraftGroup group, RawFilterGroup filter) {
    final old = [...group.drafts];
    _Draft? take(bool Function(_Draft draft) test) {
      final at = old.indexWhere(test);
      return at < 0 ? null : old.removeAt(at);
    }

    final next = [
      for (final part in filter.filters)
        take((draft) => _wholeOf(draft) == part),
    ];
    for (final (i, part) in filter.filters.indexed) {
      if (next[i] != null) continue;
      next[i] = switch (part) {
        RawFilterCondition() => take(
          (draft) => draft is _DraftCondition && draft.field == part.field,
        ),
        RawFilterGroup() => take((draft) => draft is _DraftGroup),
      };
      switch ((next[i], part)) {
        case (
          final _DraftCondition draft,
          RawFilterCondition(:final operator, :final value),
        ):
          draft
            ..operator = operator
            ..value = value;
        case (final _DraftGroup draft, final RawFilterGroup part):
          _adopt(draft, part);
        case _:
          next[i] = _draftOf(part);
      }
    }
    // Nobody wants half a condition back after "Clear all".
    final half = filter.filters.isEmpty
        ? const <_Draft>[]
        : [
            for (final draft in old)
              if (_wholeOf(draft) == null) draft,
          ];
    for (final draft in old) {
      if (!half.contains(draft)) _forget(draft);
    }
    group
      ..isAny = filter.isAny
      ..drafts = [...next.nonNulls, ...half];
    if (!group.drafts.contains(group.adding)) {
      if (group.adding != null) group.addOpener.currentState?.close();
      group.adding = null;
    }
  }

  // The widgets with its focus nodes go in this frame.
  void _forget(_Draft draft) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => draft.dispose())
      ..ensureVisualUpdate();
  }

  RawFilterField<Object?>? _fieldOf(String id) {
    for (final field in widget.fields) {
      if (field.id == id) return field;
    }
    return null;
  }

  // What the app gets of [draft]; null while it isn't whole.
  RawFilter? _wholeOf(_Draft draft) {
    switch (draft) {
      case _DraftCondition(:final operator):
        final value = operator.takesValue ? draft.value : null;
        final fits = _fieldOf(draft.field)?._fits(operator, value) ?? true;
        return fits ? RawFilterCondition(draft.field, operator, value) : null;
      case _DraftGroup():
        final group = _groupOf(draft);
        return group.filters.isEmpty ? null : group;
    }
  }

  RawFilterGroup _groupOf(_DraftGroup group) {
    final filters = List<RawFilter>.unmodifiable([
      for (final draft in group.drafts) ?_wholeOf(draft),
    ]);
    return group.isAny
        ? RawFilterGroup.any(filters)
        : RawFilterGroup.all(filters);
  }

  void _tellRoutes() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted) _changes.value++;
      })
      ..ensureVisualUpdate();
  }

  // Changes the drafts, and tells the app if that changes the filter.
  void _change(VoidCallback change) {
    setState(change);
    _tellRoutes();
    final next = _groupOf(_root);
    if (next == _last) return;
    _last = next;
    _sent.add(next);
    widget.onChanged?.call(next);
  }

  RawFilterWords _wordsOf(BuildContext context) =>
      widget.words ?? RawFilterWords.of(context);

  String _removeLabel(BuildContext context, String name) =>
      RawWidgetsLocalizations.of(context).removeForLabel(name);

  // The choice of [field] with [id], asked for only once.
  FutureOr<RawFilterOption?> _choiceOf(
    RawFilterField<Object?> field,
    String id,
  ) {
    final key = (field.id, id);
    if (_choices.containsKey(key)) return _choices[key];
    final found = field._choice(id);
    if (found is! Future<RawFilterOption?> ||
        identical(found, RawFilterField._unknown)) {
      return found;
    }
    _choices[key] = found;
    found.then(
      (option) {
        if (!mounted) return;
        setState(() => _choices[key] = option);
        _tellRoutes();
      },
      onError: (Object error, StackTrace stack) => FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'ui_core',
          context: ErrorDescription('while loading the name of a choice'),
        ),
      ),
    );
    return found;
  }

  RawFilterField<Object?> _named(RawFilterField<Object?> field) =>
      RawFilterField._named(field, (id) => _choiceOf(field, id));

  String _labelOf(BuildContext context, _Draft draft) {
    final words = _wordsOf(context);
    final whole = _wholeOf(draft);
    if (whole != null) {
      return words.describe(whole, [
        for (final field in widget.fields) _named(field),
      ]);
    }
    return switch (draft) {
      _DraftGroup(:final isAny) => words.groupLabel(isAny: isAny),
      _DraftCondition(:final field) =>
        _fieldOf(field)?.label ?? words.unavailableLabel,
    };
  }

  void _add(_DraftGroup group, RawFilterField<Object?> field) {
    final draft = _DraftCondition(
      field.id,
      field.operators.first,
      _firstValue(field),
    );
    final inBar = group == _root && !_isPanel;
    _change(() {
      group.drafts.add(draft);
      if (inBar) group.adding = draft;
    });
    if (!inBar) group.addOpener.currentState?.close();
    draft.valuePlace.focus();
  }

  static Object? _firstValue(RawFilterField<Object?> field) =>
      field.kind == RawFilterKind.yesNo ? true : null;

  void _addGroup(_DraftGroup group) {
    final draft = _DraftGroup(isAny: !group.isAny, drafts: []);
    _change(() => group.drafts.add(draft));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (draft.addNode.context != null) draft.addNode.requestFocus();
    });
  }

  void _setField(_DraftCondition draft, RawFilterField<Object?> field) {
    if (field.id == draft.field) return;
    _change(
      () => draft
        ..field = field.id
        ..operator = field.operators.first
        ..value = _firstValue(field),
    );
  }

  void _setOperator(_DraftCondition draft, RawFilterOperator operator) {
    final value = draft.value;
    final isRange = operator == RawFilterOperator.between;
    _change(
      () => draft
        ..operator = operator
        ..value = switch (value) {
          final num number when isRange => (number, null),
          final RawMoney money when isRange => (money, null),
          (final a, final b) when !isRange && operator.takesValue => a ?? b,
          _ => value,
        },
    );
  }

  // Removes [draft], and gives the focus it had to what is next to it.
  void _remove(
    BuildContext context,
    _DraftGroup group,
    _Draft draft, {
    bool isSaid = true,
  }) {
    final at = group.drafts.indexOf(draft);
    if (at < 0) return;
    if (isSaid) {
      rawAnnounce(
        this.context,
        _wordsOf(context).removedLabel(_labelOf(context, draft)),
      );
    }
    if (group.adding == draft) {
      _change(() => group.drafts.removeAt(at));
      group.addOpener.currentState?.close();
      return;
    }
    final opener = draft.opener.currentState;
    final hadFocus =
        draft.chipNode.hasFocus ||
        draft.row.hasFocus ||
        (opener?.isOpen ?? false);
    opener?.close();
    _change(() => group.drafts.removeAt(at));
    _forget(draft);
    if (!hadFocus) return;
    final inBar = group == _root && !_isPanel;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final drafts = group.drafts;
      if (at < drafts.length) {
        inBar ? drafts[at].chipNode.requestFocus() : drafts[at].row.focus();
      } else if (inBar && drafts.isNotEmpty) {
        drafts.last.chipNode.requestFocus();
      } else if (group.addNode.context != null) {
        group.addNode.requestFocus();
      }
    });
  }

  // The popover or sheet of [draft] closed: half a condition goes.
  void _closed(_Draft draft) {
    if (_root.drafts.contains(draft) && _wholeOf(draft) == null) {
      _remove(context, _root, draft, isSaid: false);
    }
  }

  void _addClosed(_DraftGroup group) {
    final draft = group.adding;
    if (draft == null) return;
    final isWhole = group.drafts.contains(draft) && _wholeOf(draft) != null;
    if (isWhole) rawAnnounce(context, _labelOf(context, draft));
    _change(() {
      group.adding = null;
      if (!isWhole) group.drafts.remove(draft);
    });
    if (!isWhole) _forget(draft);
  }

  KeyEventResult _chipKey(_Draft draft, KeyEvent event) {
    if (event is KeyUpEvent || isShortcutHeld || !_isEnabled) {
      return KeyEventResult.ignored;
    }
    if (event.logicalKey != LogicalKeyboardKey.backspace &&
        event.logicalKey != LogicalKeyboardKey.delete) {
      return KeyEventResult.ignored;
    }
    _remove(context, _root, draft);
    return KeyEventResult.handled;
  }

  KeyEventResult _addKey(KeyEvent event) {
    if (event is KeyUpEvent ||
        isShortcutHeld ||
        event.logicalKey != LogicalKeyboardKey.backspace ||
        _root.drafts.isEmpty) {
      return KeyEventResult.ignored;
    }
    _root.drafts.last.chipNode.requestFocus();
    return KeyEventResult.handled;
  }

  // Keys on [child] alone, not those in its popover.
  Widget _keys(Widget child, KeyEventResult Function(KeyEvent event) onKey) =>
      Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onKeyEvent: (_, event) => onKey(event),
        child: child,
      );

  Widget _chip(BuildContext context, _Draft draft) {
    final label = _labelOf(context, draft);
    return _Opener(
      key: draft.opener,
      editor: this,
      focusNode: draft.chipNode,
      semanticLabel: label,
      onClosed: () => _closed(draft),
      contentBuilder: (context) => switch (draft) {
        _DraftCondition() => _condition(
          context,
          _root,
          draft,
          isInPanel: false,
        ),
        _DraftGroup() => _group(context, draft, 0),
      },
      anchorBuilder: (context, isOpen, toggle) => _keys(
        RawRovingFocusItem(
          focusNode: draft.chipNode,
          child: widget.chipBuilder!(
            context,
            RawFilterChipDetails(
              label: label,
              focusNode: draft.chipNode,
              isOpen: isOpen,
              onPressed: _isEnabled ? toggle : null,
              onDeleted: _isEnabled
                  ? () => _remove(context, _root, draft)
                  : null,
              deleteLabel: _removeLabel(context, label),
            ),
          ),
        ),
        (event) => _chipKey(draft, event),
      ),
    );
  }

  Widget _addButton(BuildContext context, _DraftGroup group) {
    final words = _wordsOf(context);
    final inBar = group == _root && !_isPanel;
    return _Opener(
      key: group.addOpener,
      editor: this,
      focusNode: group.addNode,
      semanticLabel: words.addFilterLabel,
      onClosed: () => _addClosed(group),
      contentBuilder: (context) => switch (group.adding) {
        final adding? => _condition(context, group, adding, isInPanel: false),
        null => widget.fieldsBuilder(
          context,
          RawFilterSelectDetails(
            semanticLabel: _wordsOf(context).fieldLabel,
            labels: [for (final field in widget.fields) field.label],
            selected: null,
            onSelected: (at) => _add(group, widget.fields[at]),
          ),
        ),
      },
      anchorBuilder: (context, isOpen, toggle) {
        final button = widget.addButtonBuilder(
          context,
          RawFilterAddDetails(
            label: words.addFilterLabel,
            focusNode: group.addNode,
            isGroup: false,
            isOpen: isOpen,
            onPressed: _isEnabled ? toggle : null,
          ),
        );
        return inBar ? _keys(button, _addKey) : button;
      },
    );
  }

  Widget _condition(
    BuildContext context,
    _DraftGroup group,
    _DraftCondition draft, {
    required bool isInPanel,
  }) {
    final words = _wordsOf(context);
    final field = _fieldOf(draft.field);
    final operator = draft.operator;
    final operators = [...?field?.operators];
    // One that the app no longer offers, from a saved filter.
    if (!operators.contains(operator)) operators.add(operator);
    final value = draft.value;
    final at = widget.fields.indexWhere((field) => field.id == draft.field);
    return widget.conditionBuilder(
      context,
      RawFilterConditionDetails(
        kind: field?.kind,
        field: widget.selectBuilder(
          context,
          RawFilterSelectDetails(
            semanticLabel: words.fieldLabel,
            labels: [for (final field in widget.fields) field.label],
            selected: at < 0 ? null : at,
            onSelected: _isEnabled
                ? (at) => _setField(draft, widget.fields[at])
                : null,
          ),
        ),
        operator: widget.selectBuilder(
          context,
          RawFilterSelectDetails(
            semanticLabel: words.operatorFieldLabel,
            labels: [
              for (final operator in operators)
                words.operatorLabel(
                  operator,
                  field?.kind ?? RawFilterKind.text,
                ),
            ],
            selected: operators.indexOf(operator),
            onSelected: _isEnabled
                ? (at) => _setOperator(draft, operators[at])
                : null,
          ),
        ),
        value: field == null || !operator.takesValue
            ? null
            : _Placed(
                key: ValueKey((
                  field.id,
                  operator == RawFilterOperator.between,
                )),
                place: draft.valuePlace,
                child: widget.valueBuilder(
                  context,
                  RawFilterValueDetails(
                    field: field,
                    operator: operator,
                    value: value,
                    onChanged: _isEnabled
                        ? (value) => _change(() => draft.value = value)
                        : null,
                    selectedOptions: value is Set<String>
                        ? [for (final id in value) _optionOf(words, field, id)]
                        : const [],
                    onOptionsChanged: _isEnabled
                        ? (options) => _setOptions(draft, field, options)
                        : null,
                    dates: field.kind == RawFilterKind.date
                        ? _datesFrom(
                            RawWidgetsLocalizations.of(context).firstDayOfWeek,
                          )
                        : const [],
                    words: words,
                    isInPanel: isInPanel,
                    onSubmitted: isInPanel
                        ? null
                        : () => _openerOf(group, draft)?.close(),
                  ),
                ),
              ),
        operatorComesLast: words.operatorComesLast,
        isInPanel: isInPanel,
        onDeleted: _isEnabled ? () => _remove(context, group, draft) : null,
        deleteLabel: _removeLabel(context, _labelOf(context, draft)),
      ),
    );
  }

  _OpenerState? _openerOf(_DraftGroup group, _Draft draft) =>
      (group.adding == draft ? group.addOpener : draft.opener).currentState;

  RawFilterOption _optionOf(
    RawFilterWords words,
    RawFilterField<Object?> field,
    String id,
  ) {
    final named = _named(field);
    final found = named._choice(id);
    return found is RawFilterOption
        ? found
        : RawFilterOption(id, words._optionLabel(named, id));
  }

  void _setOptions(
    _DraftCondition draft,
    RawFilterField<Object?> field,
    List<RawFilterOption> options,
  ) {
    final ids = {for (final option in options) option.id};
    final known = draft.value;
    _change(() {
      for (final option in options) {
        final isNew = known is! Set<String> || !known.contains(option.id);
        if (isNew) _choices[(field.id, option.id)] = option;
      }
      draft.value = ids.isEmpty ? null : Set<String>.unmodifiable(ids);
    });
  }

  static List<RawFilterDate> _datesFrom(int firstWeekday) => [
    const RawFilterDate.today(),
    const RawFilterDate.daysFromToday(1),
    const RawFilterDate.daysFromToday(-1),
    RawFilterDate.thisWeek(firstWeekday: firstWeekday),
    RawFilterDate.nextWeek(firstWeekday: firstWeekday),
    RawFilterDate.lastWeek(firstWeekday: firstWeekday),
    const RawFilterDate.lastDays(7),
    const RawFilterDate.lastDays(30),
    const RawFilterDate.nextDays(7),
    const RawFilterDate.nextDays(30),
    const RawFilterDate.thisMonth(),
    const RawFilterDate.nextMonth(),
    const RawFilterDate.lastMonth(),
    const RawFilterDate.thisYear(),
    const RawFilterDate.nextYear(),
    const RawFilterDate.lastYear(),
    for (var i = 0; i < 7; i++)
      RawFilterDate.weekday((firstWeekday - 1 + i) % 7 + 1),
  ];

  Widget _group(
    BuildContext context,
    _DraftGroup group,
    int level, [
    _DraftGroup? parent,
  ]) {
    final words = _wordsOf(context);
    return widget.groupBuilder(
      context,
      RawFilterGroupDetails(
        match: widget.selectBuilder(
          context,
          RawFilterSelectDetails(
            semanticLabel: words.operatorFieldLabel,
            labels: [
              words.groupLabel(isAny: false),
              words.groupLabel(isAny: true),
            ],
            selected: group.isAny ? 1 : 0,
            onSelected: _isEnabled
                ? (at) => _change(() => group.isAny = at == 1)
                : null,
          ),
        ),
        children: [
          for (final draft in group.drafts)
            _Placed(
              key: ObjectKey(draft),
              place: draft.row,
              child: switch (draft) {
                _DraftCondition() => _condition(
                  context,
                  group,
                  draft,
                  isInPanel: true,
                ),
                _DraftGroup() => _group(context, draft, level + 1, group),
              },
            ),
        ],
        addFilter: _addButton(context, group),
        addGroup: level > 0
            ? null
            : widget.addButtonBuilder(
                context,
                RawFilterAddDetails(
                  label: words.addGroupLabel,
                  focusNode: group.addGroupNode,
                  isGroup: true,
                  isOpen: false,
                  onPressed: _isEnabled ? () => _addGroup(group) : null,
                ),
              ),
        level: level,
        onDeleted: _isEnabled && parent != null
            ? () => _remove(context, parent, group)
            : null,
        deleteLabel: _removeLabel(
          context,
          words.groupLabel(isAny: group.isAny),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final chips = [
      for (final draft in _root.drafts)
        if (draft != _root.adding) _chip(context, draft),
    ];
    final add = _addButton(context, _root);
    return RawRovingFocusGroup(
      orientation: Axis.horizontal,
      loop: false,
      child:
          widget.layoutBuilder?.call(context, chips, add) ??
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [...chips, add],
          ),
    );
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label:
        widget.semanticLabel ??
        RawWidgetsLocalizations.of(context).filtersButtonLabel,
    child: _isPanel ? _group(context, _root, 0) : _bar(context),
  );
}

// A chip or a button with what it opens: a popover, or a route of the design
// system's.
class _Opener extends StatefulWidget {
  const _Opener({
    super.key,
    required this.editor,
    required this.focusNode,
    required this.semanticLabel,
    required this.onClosed,
    required this.contentBuilder,
    required this.anchorBuilder,
  });

  final _RawFilterEditorState editor;
  final FocusNode focusNode;
  final String semanticLabel;
  final VoidCallback onClosed;
  final WidgetBuilder contentBuilder;
  final Widget Function(BuildContext context, bool isOpen, VoidCallback toggle)
  anchorBuilder;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  final MenuController _popover = MenuController();
  Route<Object?>? _route;
  bool isOpen = false;
  // What it shows, which stays as it was while it closes.
  Widget? _shown;

  Widget _content(BuildContext context) {
    if (!mounted || !isOpen) return _shown ?? const SizedBox.shrink();
    return _shown = widget.contentBuilder(context);
  }

  // The focus comes back here as it closes, however it was opened.
  void _takeFocus() {
    final node = widget.focusNode;
    if (node.hasPrimaryFocus || node.context == null) return;
    node.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  void _toggle() {
    if (isOpen) return close();
    _takeFocus();
    final build = widget.editor.widget.routeBuilder;
    if (build == null) {
      _popover.open();
    } else {
      unawaited(_push(build));
    }
  }

  Future<void> _push(
    Route<Object?> Function(BuildContext, Widget, String) build,
  ) async {
    final editor = widget.editor;
    final navigator = Navigator.of(
      context,
      rootNavigator: editor.widget.useRootNavigator,
    );
    setState(() => isOpen = true);
    final route = _route = build(
      context,
      ListenableBuilder(
        listenable: editor._changes,
        builder: (context, _) => _content(context),
      ),
      widget.semanticLabel,
    );
    // A popover round the editor stays open under the route.
    await RawPopover.stayOpenWhile(context, navigator.push(route));
    if (!mounted) return;
    _route = null;
    _onOpenChanged(false);
  }

  void close() {
    final route = _route;
    if (route == null) {
      if (isOpen) _popover.close();
    } else if (route.isCurrent) {
      route.navigator?.pop();
    } else if (route.isActive) {
      route.navigator?.removeRoute(route);
    }
  }

  void _onOpenChanged(bool open) {
    if (!mounted || isOpen == open) return;
    isOpen = open;
    // A popover can close in the middle of a layout.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {});
        if (!isOpen) widget.onClosed();
      })
      ..ensureVisualUpdate();
  }

  @override
  void dispose() {
    final route = _route;
    if (route != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (route.isActive) route.navigator?.removeRoute(route);
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editor = widget.editor.widget;
    if (editor.routeBuilder != null) {
      return widget.anchorBuilder(context, isOpen, _toggle);
    }
    return RawPopover(
      controller: _popover,
      placement: editor.placement,
      motion: editor.motion,
      closeMotion: editor.closeMotion,
      semanticLabel: widget.semanticLabel,
      onOpenChanged: _onOpenChanged,
      anchorBuilder: (context, anchor) =>
          widget.anchorBuilder(context, anchor.isOpen, _toggle),
      overlayBuilder: (context, info) {
        final content = _content(context);
        return editor.surfaceBuilder?.call(context, info, content) ?? content;
      },
    );
  }
}

// A part that can be given the focus, now or as soon as it is there.
class _Place {
  _PlacedState? _state;
  bool _isWanted = false;

  bool get hasFocus => _state?._node.hasFocus ?? false;

  void focus() {
    _isWanted = true;
    _state?._take();
  }
}

class _Placed extends StatefulWidget {
  const _Placed({super.key, required this.place, required this.child});

  final _Place place;
  final Widget child;

  @override
  State<_Placed> createState() => _PlacedState();
}

class _PlacedState extends State<_Placed> {
  final FocusNode _node = FocusNode(
    debugLabel: 'RawFilterEditor part',
    canRequestFocus: false,
    skipTraversal: true,
  );

  @override
  void initState() {
    super.initState();
    _attach();
  }

  @override
  void didUpdateWidget(_Placed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place == widget.place) return;
    if (oldWidget.place._state == this) oldWidget.place._state = null;
    _attach();
  }

  @override
  void dispose() {
    if (widget.place._state == this) widget.place._state = null;
    _node.dispose();
    super.dispose();
  }

  void _attach() {
    widget.place._state = this;
    _take();
  }

  // Gives the focus to the first control in it, once that is laid out.
  void _take() {
    if (!widget.place._isWanted) return;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !widget.place._isWanted) return;
        widget.place._isWanted = false;
        final nodes = ReadingOrderTraversalPolicy.sort(
          _node.traversalDescendants.where((node) => node.canRequestFocus),
        );
        if (nodes.isNotEmpty) nodes.first.requestFocus();
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _node,
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    child: widget.child,
  );
}
