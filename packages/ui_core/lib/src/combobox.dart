/// A text field that suggests options while the user types.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart' show RawPopoverSide, RawPopoverTapRegion;
import 'internal/focus_leaving.dart';
import 'internal/focus_visible.dart';
import 'internal/list_going.dart';
import 'internal/list_open.dart';
import 'internal/list_side.dart';
import 'internal/list_words.dart';
import 'internal/menu_scope.dart';
import 'internal/option_list.dart';
import 'internal/overlay_order.dart';
import 'internal/flutter_portal.dart';
import 'localizations.dart' show RawWidgetsLocalizations;
import 'motion.dart' show RawMotion;
import 'select.dart' show RawSelectOpenPlace;

// A search's view while a search that found nothing closes the list: no
// options show.
const Widget _nothing = SizedBox.shrink();

/// What [RawCombobox.fieldBuilder] gets to build the text field: give it the
/// [controller] and [focusNode], and [submit] as its `onEditingComplete`.
///
/// {@category Forms & fields}
@immutable
class RawComboboxField {
  /// What the field needs.
  const RawComboboxField({
    required this.controller,
    required this.focusNode,
    required this.submit,
    this.isOpen = false,
  });

  /// The field's controller. You dispose it only if you gave it to the
  /// combobox.
  final TextEditingController controller;

  /// The field's focus node. You dispose it only if you gave it to the
  /// combobox.
  final FocusNode focusNode;

  /// Selects the highlighted option. Give it to the text field as
  /// `onEditingComplete: field.submit`, and leave out `onSubmitted`, with which
  /// the field loses the keyboard on the web after Enter.
  final VoidCallback submit;

  /// Whether the list is open, or its message while it loads, finds nothing or
  /// fails. Use it to turn an arrow. A `RawTextField` tells a screen reader
  /// itself; with another text field, tell it with this:
  ///
  /// ```dart
  /// Semantics(
  ///   expanded: field.isOpen,
  ///   child: EditableText(
  ///     controller: field.controller,
  ///     focusNode: field.focusNode,
  ///     onEditingComplete: field.submit,
  ///     style: const TextStyle(),
  ///     cursorColor: const Color(0xFF000000),
  ///     backgroundCursorColor: const Color(0xFF808080),
  ///   ),
  /// )
  /// ```
  final bool isOpen;
}

/// Builds the text field.
///
/// {@category Forms & fields}
typedef RawComboboxFieldBuilder = Widget Function(
  BuildContext context,
  RawComboboxField field,
);

/// Builds an option for its [states]: [WidgetState.focused] when highlighted,
/// [WidgetState.selected] when it is the value, [WidgetState.disabled] when it
/// can't be selected.
///
/// {@category Forms & fields}
typedef RawOptionBuilder<T> = Widget Function(
  BuildContext context,
  T option,
  Set<WidgetState> states,
);

/// Builds the surface round [list].
///
/// {@category Forms & fields}
typedef RawOptionsSurfaceBuilder = Widget Function(
  BuildContext context,
  Widget list,
);

/// Finds the options for [query].
///
/// {@category Forms & fields}
typedef RawOptionSearch<T> = FutureOr<Iterable<T>> Function(String query);

/// A search that failed, for an `errorBuilder`. Show a message and a "Try
/// again" button ([RawWidgetsLocalizations.retryButtonLabel]) that calls
/// [retry] and is highlighted while [focused].
///
/// ```dart
/// RawSearchError(error: StateError('offline'), retry: () {})
/// ```
///
/// {@category Forms & fields}
@immutable
class RawSearchError {
  /// A search that failed with [error].
  const RawSearchError({
    required this.error,
    this.stackTrace,
    required this.retry,
    this.focused = false,
  });

  /// What the search threw.
  final Object error;

  /// The stack trace, when there is one.
  final StackTrace? stackTrace;

  /// Searches again for the same text.
  final VoidCallback retry;

  /// Whether "Try again" is highlighted by the keyboard. Down moves there from
  /// the field, and Enter then calls [retry].
  final bool focused;
}

/// Builds the message for a search that failed.
///
/// {@category Forms & fields}
typedef RawSearchErrorBuilder = Widget Function(
  BuildContext context,
  RawSearchError error,
);

/// Stands for "nothing matches" in the list of options.
class _NoMatch {
  const _NoMatch();
}

const Object _noMatch = _NoMatch();

/// Stands for a search that is running, has failed or has ended.
class _Searching {
  const _Searching();
}

const Object _searching = _Searching();

/// A text field that suggests options while the user types.
///
/// Give it [options], which it filters by their text, or a [search]. Draw the
/// text field in [fieldBuilder], each option in [optionBuilder] and the list in
/// [surfaceBuilder]. Up and Down move through the options, Enter selects one
/// and Escape closes the list.
///
/// With [onCreate] the user can also enter a text that is no option, and with
/// [onSubmitted] it is a search field with suggestions.
///
/// ```dart
/// RawCombobox<String>(
///   options: const ['Apple', 'Pear'],
///   fieldBuilder: (context, field) => EditableText(
///     controller: field.controller,
///     focusNode: field.focusNode,
///     style: const TextStyle(),
///     cursorColor: const Color(0xFF000000),
///     backgroundCursorColor: const Color(0xFF808080),
///     onEditingComplete: field.submit,
///   ),
///   optionBuilder: (context, option, states) => Text(option),
/// )
/// ```
///
/// {@category Forms & fields}
class RawCombobox<T extends Object> extends StatefulWidget {
  /// A combobox with [options] or a [search].
  const RawCombobox({
    super.key,
    required this.fieldBuilder,
    required this.optionBuilder,
    this.options = const [],
    this.search,
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.surfaceBuilder,
    this.onSelected,
    this.onCreate,
    this.onSubmitted,
    this.value,
    this.isOptionEnabled,
    this.highlightFollowsPointer = false,
    this.focusedByKeysOnly = false,
    this.pointerOpenPlace = RawSelectOpenPlace.chosenNotHighlighted,
    this.requireSelection = false,
    this.controller,
    this.focusNode,
    this.optionsViewOpenDirection = OptionsViewOpenDirection.down,
    this.optionsMaxHeight = 300,
    this.optionsPadding = EdgeInsets.zero,
    this.semanticLabel,
    this.emptyBuilder,
    this.debounceDuration,
    this.loadingBuilder,
    this.errorBuilder,
    this.motion,
    this.closeMotion,
  }) : assert(optionsMaxHeight > 0),
       assert(
         onCreate == null || onSubmitted == null,
         'Enter either makes an option of the text or submits it.',
       ),
       assert(
         pointerOpenPlace != RawSelectOpenPlace.none,
         'Enter takes the chosen option as the list opens: it has a place.',
       );

  /// Builds the text field.
  final RawComboboxFieldBuilder fieldBuilder;

  /// Builds an option.
  final RawOptionBuilder<T> optionBuilder;

  /// The options to filter; not used with a [search].
  final Iterable<T> options;

  /// Finds the options for the typed text, in place of [options].
  final RawOptionSearch<T>? search;

  /// The text of an option, for the filter and for the field after it is
  /// selected. `toString()` by default.
  final String Function(T option) displayStringForOption;

  /// Builds the surface round the list; null draws none. [sideOf] says on which
  /// side of the field it is.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  /// Called with the option the user selects.
  final ValueChanged<T>? onSelected;

  /// Makes an option of a text that is none, or returns null to refuse it. When
  /// this is null, only options can be selected.
  ///
  /// It is called when the user presses Enter or leaves the field, and
  /// [onSelected] gets the new option. While the user types, no option is
  /// highlighted, so that Enter doesn't select another one.
  ///
  /// ```dart
  /// RawCombobox<String>(
  ///   options: const ['10', '12', '14'],
  ///   value: size,
  ///   requireSelection: true,
  ///   onSelected: (value) => setState(() => size = value),
  ///   onCreate: (text) => double.tryParse(text) == null ? null : text,
  ///   fieldBuilder: buildField,
  ///   optionBuilder: buildOption,
  /// )
  /// ```
  final T? Function(String text)? onCreate;

  /// Called with the text when the user presses Enter without having moved to an
  /// option, as in a search field. While the user types, no option is
  /// highlighted.
  final ValueChanged<String>? onSubmitted;

  /// The selected option. The field shows its text unless the user is typing.
  /// While it shows that text, the list has all options and starts on this one.
  final T? value;

  /// Whether an option can be selected; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the pointer moves the highlight. When false, the option under the
  /// pointer is [WidgetState.hovered] and the keyboard's one
  /// [WidgetState.focused]. When true, there is only one, as in a native menu.
  final bool highlightFollowsPointer;

  /// Whether an option is [WidgetState.focused] only after an arrow key was
  /// pressed. When false, the highlighted option is so as soon as the list
  /// opens.
  ///
  /// When true, an option highlighted by typing or the pointer is
  /// [WidgetState.hovered], as in a `RawSelect`. Use it when a focused option
  /// has a ring that shouldn't show after a click.
  final bool focusedByKeysOnly;

  /// With [focusedByKeysOnly], how a list that wasn't opened with a key shows
  /// its [value]: only as selected ([RawSelectOpenPlace.chosenNotHighlighted]),
  /// or also as [WidgetState.hovered] ([RawSelectOpenPlace.chosen]).
  /// [RawSelectOpenPlace.none] isn't allowed here.
  final RawSelectOpenPlace pointerOpenPlace;

  /// Whether the field returns to the text of [value] when it loses the focus,
  /// so that it never keeps a text that is no option.
  final bool requireSelection;

  /// The field's controller, which you dispose; null creates one.
  final TextEditingController? controller;

  /// The field's focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// The side on which the list opens: below by default. It takes the other
  /// side when its own can't hold the list, or 200 pixels of a long one, and
  /// the other has more space.
  ///
  /// [OptionsViewOpenDirection.mostSpace] always takes the side with more
  /// space.
  final OptionsViewOpenDirection optionsViewOpenDirection;

  /// The greatest height of the list; a longer one scrolls.
  final double optionsMaxHeight;

  /// The space round the options, inside the scroll view. It counts towards
  /// [optionsMaxHeight].
  final EdgeInsetsGeometry optionsPadding;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Builds the message that nothing matches; null closes the list.
  final WidgetBuilder? emptyBuilder;

  /// How long the user must stop typing before [search] runs; null searches at
  /// every change. Not used for [options].
  final Duration? debounceDuration;

  /// Builds the message that [search] is running. Null keeps the last options
  /// until the new ones arrive.
  final WidgetBuilder? loadingBuilder;

  /// Builds the message that [search] failed, with a button that calls
  /// [RawSearchError.retry]. Null closes the list and reports the error with
  /// [FlutterError.reportError].
  final RawSearchErrorBuilder? errorBuilder;

  /// How the list opens and closes; null shows and hides it at once.
  ///
  /// [surfaceBuilder] draws the movement, with [RawCombobox.animationOf]. The
  /// field has the focus and the chosen option as soon as the list begins to
  /// close, and what still shows of the list takes no press and no key.
  final RawMotion? motion;

  /// How the list closes; null uses [motion].
  final RawMotion? closeMotion;

  /// Whether the list round [context] is above or below its field, in a
  /// combobox or a tag input. Null outside a list, and with
  /// [OptionsViewOpenDirection.mostSpace].
  static RawPopoverSide? sideOf(BuildContext context) =>
      RawListSideScope.maybeOf(context);

  /// How far the list round [context] is open, from 0 to 1, in a combobox or a
  /// tag input with a [motion]. Always 1 without one.
  static Animation<double> animationOf(BuildContext context) =>
      RawListGoing.animationOf(context) ?? kAlwaysCompleteAnimation;

  @override
  State<RawCombobox<T>> createState() => _RawComboboxState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<RawComboboxFieldBuilder>.has(
          'fieldBuilder',
          fieldBuilder,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOptionBuilder<T>>.has(
          'optionBuilder',
          optionBuilder,
        ),
      )
      ..add(
        IterableProperty<T>('options', options, defaultValue: const <Never>[]),
      )
      ..add(ObjectFlagProperty<RawOptionSearch<T>>.has('search', search))
      ..add(
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOptionsSurfaceBuilder>.has(
          'surfaceBuilder',
          surfaceBuilder,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(
        ObjectFlagProperty<T? Function(String text)>.has('onCreate', onCreate),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifTrue: 'highlightFollowsPointer',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'focusedByKeysOnly',
          value: focusedByKeysOnly,
          ifTrue: 'focusedByKeysOnly',
          defaultValue: false,
        ),
      )
      ..add(
        EnumProperty<RawSelectOpenPlace>(
          'pointerOpenPlace',
          pointerOpenPlace,
          defaultValue: RawSelectOpenPlace.chosenNotHighlighted,
        ),
      )
      ..add(
        FlagProperty(
          'requireSelection',
          value: requireSelection,
          ifTrue: 'requireSelection',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<OptionsViewOpenDirection>(
          'optionsViewOpenDirection',
          optionsViewOpenDirection,
          defaultValue: OptionsViewOpenDirection.down,
        ),
      )
      ..add(
        DoubleProperty('optionsMaxHeight', optionsMaxHeight, defaultValue: 300),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'optionsPadding',
          optionsPadding,
          defaultValue: EdgeInsets.zero,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(ObjectFlagProperty<WidgetBuilder>.has('emptyBuilder', emptyBuilder))
      ..add(
        DiagnosticsProperty<Duration>(
          'debounceDuration',
          debounceDuration,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<WidgetBuilder>.has('loadingBuilder', loadingBuilder),
      )
      ..add(
        ObjectFlagProperty<RawSearchErrorBuilder>.has(
          'errorBuilder',
          errorBuilder,
        ),
      )
      ..add(
        DiagnosticsProperty<RawMotion>('motion', motion, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<RawMotion>(
          'closeMotion',
          closeMotion,
          defaultValue: null,
        ),
      );
  }
}

class _RawComboboxState<T extends Object> extends State<RawCombobox<T>> {
  TextEditingController? _ownController;
  FocusNode? _ownFocus;
  late final RawListKeys _keys = RawListKeys(keepsText: () => _keepsText);
  // The input, heard while it stands: focus given back to the field opens
  // no list.
  final RawFocusHearing _hearing = RawFocusVisible.hold();
  // The text of the option last taken from the list.
  String? _taken;
  // The query of the options the autocomplete was last asked for.
  String _query = '';
  // What a search finds for no query: every option, as it says.
  List<T>? _all;
  // The search's states, when the list shows them.
  final RawSearchRun<T> _run = RawSearchRun<T>();
  final FoundWords _words = FoundWords();
  // Whether the list opens on the other side from the one it asks for:
  // its own side can't hold it (RawListSide).
  bool _flipped = false;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'RawCombobox'));

  @override
  void initState() {
    super.initState();
    _focus.addListener(_focusChanged);
    _run.addListener(_searched);
    final value = widget.value;
    if (value != null) _controller.text = widget.displayStringForOption(value);
  }

  @override
  void didUpdateWidget(RawCombobox<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus)?.removeListener(_focusChanged);
      _focus.addListener(_focusChanged);
    }
    final value = widget.value;
    if (value != oldWidget.value) _taken = null;
    if (value != oldWidget.value && !_focus.hasFocus) {
      _controller.text = value == null
          ? ''
          : widget.displayStringForOption(value);
    }
  }

  @override
  void dispose() {
    _keys.dispose();
    _hearing.release();
    _leaving.dispose();
    _focus.removeListener(_focusChanged);
    _run.dispose();
    _ownController?.dispose();
    _ownFocus?.dispose();
    super.dispose();
  }

  late final RawFocusLeaving _leaving = RawFocusLeaving(
    hasFocus: () => !mounted || _focus.hasFocus,
    left: _leave,
  );

  void _focusChanged() {
    if (!_focus.hasFocus) _leaving.lost();
  }

  // Whether Enter is for what is typed, until an arrow key goes to an option.
  bool get _keepsText => widget.onCreate != null || widget.onSubmitted != null;

  // Enter, with no option highlighted.
  void _submitText() {
    // What a search still finds comes too late to open the list.
    _run.drop();
    _keys.close();
    widget.onCreate == null
        ? widget.onSubmitted?.call(_controller.text)
        : _create();
  }

  // Selects the option of that text, or the one the app makes of it.
  void _create() {
    final text = _controller.text.trim();
    if (!_edited) return;
    final options = widget.search == null ? widget.options : _run.found;
    T? option;
    for (final each in options) {
      if (widget.displayStringForOption(each).toLowerCase() ==
          text.toLowerCase()) {
        option = each;
        break;
      }
    }
    option ??= widget.onCreate?.call(text);
    if (option == null || !_enabled(option)) return;
    final taken = _taken = widget.displayStringForOption(option);
    _controller.value = TextEditingValue(
      text: taken,
      selection: TextSelection.collapsed(offset: taken.length),
    );
    widget.onSelected?.call(option);
  }

  void _leave() {
    if (widget.onCreate != null) _create();
    _settleWords();
  }

  void _settleWords() {
    if (!widget.requireSelection) return;
    final value = widget.value;
    final text = value == null ? '' : widget.displayStringForOption(value);
    if (_controller.text != text) _controller.text = text;
  }

  // Whether the user has edited the words: they are neither the value's nor
  // the option last taken's own. Until then the list shows every option.
  bool get _edited {
    final text = _controller.text;
    final value = widget.value;
    return text.trim().isNotEmpty &&
        text != _taken &&
        (value == null || text != widget.displayStringForOption(value));
  }

  Iterable<T> _filter(String text) {
    final query = text.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return widget.options.where(
      (o) => widget.displayStringForOption(o).toLowerCase().contains(query),
    );
  }

  // Whether the list shows the search's states itself: loading or failed.
  bool get _live =>
      widget.search != null &&
      (widget.loadingBuilder != null || widget.errorBuilder != null);

  Iterable<Object> _orNoMatch(String query, Iterable<T> found) {
    if (query.isEmpty && widget.search != null) _all = found.toList();
    return _saysNone(query, found) ? const [_noMatch] : found;
  }

  bool _saysNone(String query, Iterable<T> found) =>
      found.isEmpty && widget.emptyBuilder != null && query.trim().isNotEmpty;

  // Whether a row may be another than what was found.
  bool get _hasOtherRows => _live || widget.emptyBuilder != null;

  void _tell(String query, Iterable<T> found) {
    if (!mounted || !_hasOtherRows) return;
    _words.told(
      context,
      any: found.isNotEmpty,
      saysNone: _saysNone(query, found),
    );
  }

  void _searched() {
    if (_run.loading || _run.dropped) return;
    _run.error == null ? _tell(_run.query, _run.found) : _words.failed();
  }

  FutureOr<Iterable<Object>> _matches(TextEditingValue value) {
    final query = _edited ? value.text : '';
    _query = query;
    final search = widget.search;
    if (search == null) {
      final found = _filter(query);
      _tell(query, found);
      return _orNoMatch(query, found);
    }
    final debounce = widget.debounceDuration;
    if (_live) {
      // A failure the list cannot show is reported.
      unawaited(
        _run.run(
          query,
          search,
          debounce: debounce,
          report: widget.errorBuilder == null,
        ),
      );
      return const [_searching];
    }
    return _run
        .run(query, search, debounce: debounce, report: true)
        .then((found) => _orNoMatch(query, found ?? const []));
  }

  // What the open list shows: every option until the words are edited (the
  // autocomplete keeps the matches of the words last edited, past a choice),
  // then the matches.
  List<T> _shown(Iterable<Object> matches) {
    final found = matches.cast<T>().toList();
    if (_edited) return found;
    // The page's own as they are now: those found are from when it opened.
    if (widget.search == null) return widget.options.toList();
    return _query.trim().isEmpty ? found : (_all ?? found);
  }

  bool _enabled(T option) => widget.isOptionEnabled?.call(option) ?? true;

  // Where an opened list's highlight starts: on the value, while the words
  // are its own; else on the first option that can be taken, or on none when
  // Enter is for the text.
  int _start(List<T> shown) {
    final value = widget.value;
    if (value != null && !_edited) {
      final i = shown.indexOf(value);
      if (i >= 0 && _enabled(shown[i])) return i;
    }
    return _keepsText ? -1 : shown.indexWhere(_enabled);
  }

  void _take(T option, AutocompleteOnSelected<Object> select) {
    if (!_enabled(option)) return;
    _taken = widget.displayStringForOption(option);
    _keys.closed();
    select(RawPick(option));
  }

  RawOptionsSurfaceBuilder? get _surfaceBuilder =>
      rawListSurface(widget.surfaceBuilder, motion: widget.motion);

  @override
  Widget build(BuildContext context) {
    final field = FlutterPortal(
      // In a menu, its options are no items of the menu.
      child: MenuScope.none(
        child: ListWords(
          isQuiet: _hasOtherRows,
          child: RawAutocomplete<Object>(
            textEditingController: _controller,
            focusNode: _focus,
            optionsBuilder: _matches,
            // Enter on "no matches" leaves the words as they are and takes nothing.
            displayStringForOption: (option) => switch (option) {
              RawPick(:final option) => widget.displayStringForOption(
                option as T,
              ),
              _
                  when identical(option, _noMatch) ||
                      identical(option, _searching) =>
                _controller.text,
              _ => widget.displayStringForOption(option as T),
            },
            optionsViewOpenDirection: rawListDirection(
              widget.optionsViewOpenDirection,
              flipped: _flipped,
            ),
            onSelected: (option) {
              final taken = option is RawPick ? option.option : option;
              if (!identical(taken, _noMatch) &&
                  !identical(taken, _searching)) {
                widget.onSelected?.call(taken as T);
              }
            },
            // The field's nodes as the look builds them: RawAutocomplete's
            // OverlayPortal annotates its child, and without explicit child nodes
            // the field's node would merge into that annotation and stretch over
            // the whole field view (its label and helper with it).
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) =>
                ListWords.inside(
                  Semantics(
                    explicitChildNodes: true,
                    // ui_core's keys over the autocomplete's: they wrap, open a
                    // closed list without moving, and pass over disabled options.
                    child: _keys.pressed(
                      _keys.field(
                        controller,
                        ValueListenableBuilder<bool>(
                          valueListenable: _keys.opened,
                          builder: (context, open, _) => ListOpen(
                            open: open,
                            child: widget.fieldBuilder(
                              context,
                              RawComboboxField(
                                controller: controller,
                                focusNode: focusNode,
                                submit: () {
                                  if (_keys.submit()) return;
                                  _keepsText ? _submitText() : onSubmitted();
                                },
                                isOpen: open,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            optionsViewBuilder: (context, onSelected, options) {
              if (options.length == 1 &&
                  identical(options.single, _searching)) {
                return _onItsSide(
                  (_) => RawSearchScope(
                    run: _run,
                    child: ListenableBuilder(
                      listenable: _run,
                      builder: (context, _) {
                        final view = _searchView(context, onSelected);
                        return identical(view, _nothing)
                            ? view
                            : _keys.surface(view);
                      },
                    ),
                  ),
                );
              }
              return _onItsSide(
                (context) => _keys.surface(_list(context, onSelected, options)),
              );
            },
          ),
        ),
      ),
    );
    return rawListMoved(
      field,
      motion: widget.motion,
      closeMotion: widget.closeMotion,
      side: _side,
      surfaceBuilder: widget.surfaceBuilder,
    );
  }

  // The side of the field the list is on; null where it takes the one with the
  // most space.
  RawPopoverSide? get _side => switch (rawListDirection(
    widget.optionsViewOpenDirection,
    flipped: _flipped,
  )) {
    OptionsViewOpenDirection.up => RawPopoverSide.above,
    OptionsViewOpenDirection.down => RawPopoverSide.below,
    OptionsViewOpenDirection.mostSpace => null,
  };

  // The list, on the side it asks for unless that side can't hold it. A pick
  // in it is a press in a popover the field is in, which stays open.
  Widget _onItsSide(WidgetBuilder list) {
    final view = ListWords.inside(RawListPlace(child: Builder(builder: list)));
    final onSide = _side;
    if (onSide == null) {
      return OverlayOrder(child: RawPopoverTapRegion(child: view));
    }
    final side = RawListSide(
      field: context,
      asked: widget.optionsViewOpenDirection,
      opensUp: onSide == RawPopoverSide.above,
      onFlip: (flipped) {
        if (mounted && flipped != _flipped) {
          setState(() => _flipped = flipped);
        }
      },
      child: RawListSideScope(side: onSide, child: view),
    );
    return OverlayOrder(child: RawPopoverTapRegion(child: side));
  }

  // A search's states, as the list shows them.
  Widget _searchView(
    BuildContext context,
    AutocompleteOnSelected<Object> onSelected,
  ) {
    // A search the list's closing dropped runs again as it opens: pending.
    final pending = _run.loading || _run.dropped;
    final loading = widget.loadingBuilder;
    if (pending && loading != null) {
      return rawSearchLoading(context, loading, _surfaceBuilder);
    }
    final error = _run.error;
    final failed = widget.errorBuilder;
    if (error != null && failed != null && !pending) {
      return RawSearchFailure(
        keys: _keys,
        error: error,
        stackTrace: _run.stackTrace,
        retry: _run.retry,
        builder: failed,
        surfaceBuilder: _surfaceBuilder,
      );
    }
    final options = error != null && !pending
        ? const <Object>[]
        : _orNoMatch(_run.query, _run.found).toList();
    if (options.isEmpty) {
      // Nothing to show: the list closes, after this frame (a failure with
      // no errorBuilder was reported).
      if (!pending) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Unless a search started since.
          if (context.mounted && !_run.loading && !_run.dropped) {
            _keys.hide();
          }
        });
      }
      return _nothing;
    }
    return _list(context, onSelected, options);
  }

  // The list of [options] (or the words that none match).
  Widget _list(
    BuildContext context,
    AutocompleteOnSelected<Object> onSelected,
    Iterable<Object> options,
  ) {
    if (options.length == 1 && identical(options.single, _noMatch)) {
      final said = Semantics(
        container: true,
        liveRegion: true,
        child: widget.emptyBuilder!(context),
      );
      return _surfaceBuilder?.call(context, said) ?? said;
    }
    final shown = _shown(options);
    return RawOptionList<T>(
      keys: _keys,
      options: shown,
      foundFor: widget.search == null ? (_edited, _query) : _run.found,
      start: _start(shown),
      onSelected: (option) => _take(option, onSelected),
      value: widget.value,
      isOptionEnabled: widget.isOptionEnabled,
      highlightFollowsPointer: widget.highlightFollowsPointer,
      focusedByKeysOnly: widget.focusedByKeysOnly,
      opensHighlighted: widget.pointerOpenPlace == RawSelectOpenPlace.chosen,
      // It marks the value too then, which Enter takes.
      typed: _edited,
      displayStringForOption: widget.displayStringForOption,
      optionBuilder: widget.optionBuilder,
      surfaceBuilder: _surfaceBuilder,
      maxHeight: widget.optionsMaxHeight,
      padding: widget.optionsPadding,
      semanticLabel: widget.semanticLabel,
    );
  }
}
