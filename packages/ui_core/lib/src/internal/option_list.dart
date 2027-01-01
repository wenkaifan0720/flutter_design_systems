/// The list of options under a combobox or a tag input. Not exported.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart'
    show PointerDeviceKind, computeHitSlop, kLongPressTimeout, kPrimaryButton;
import 'package:flutter/rendering.dart'
    show
        HitTestBehavior,
        HitTestEntry,
        RenderAbstractViewport,
        RenderProxyBoxWithHitTestBehavior;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../combobox.dart';
import '../localizations.dart';
import '../pressable.dart';
import 'announce.dart';
import 'back.dart';
import 'focus_visible.dart';
import 'own_place.dart';
import 'page_of_rows.dart';

/// A selected option as a new object, because [RawAutocomplete] skips an option
/// that it has just selected.
class RawPick {
  /// A pick of [option].
  RawPick(this.option);

  /// The selected option.
  final Object option;
}

/// The keyboard for a list of options, in place of [RawAutocomplete]'s own.
///
/// Up and Down go round at the ends, Page Up and Page Down move by four, and
/// Ctrl or Cmd with an arrow goes to the first or last. All pass over disabled
/// options. On a closed list they only open it.
class RawListKeys {
  /// Handles the keyboard for a list of options.
  RawListKeys({this.keepsText});

  /// Whether Enter is for the text of the field, unless the user has moved to an
  /// option.
  final bool Function()? keepsText;

  _KeyedRows? _list;
  bool _shown = false;
  BuildContext? _field;
  ModalRoute<Object?>? _route;

  /// Whether the list is open.
  bool get isOpen => _list != null && _shown;

  // Whether an arrow key opened the list that is about to show: its highlight is
  // the keys' from the start.
  bool _openedByKey = false;

  // The views marked as the options under the field ([surface]).
  int _surfaces = 0;
  final ValueNotifier<bool> _opened = ValueNotifier(false);
  bool _publishing = false;
  bool _disposed = false;

  /// Whether the list or one of its messages shows; updated after the frame.
  ValueListenable<bool> get opened => _opened;

  /// Marks [child] as the list under the field.
  Widget surface(Widget child) => _Surface(keys: this, child: child);

  void _surfaceShown() {
    _surfaces++;
    _shown = true;
    _syncBack();
    _publish();
  }

  void _surfaceGone() {
    _surfaces--;
    if (_surfaces == 0) _openedByKey = false;
    _syncBack();
    _publish();
  }

  // Shown and hidden in the frame's build: the field hears it after.
  void _publish() {
    if (_disposed) return;
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      _opened.value = _surfaces > 0;
      return;
    }
    if (_publishing) return;
    _publishing = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _publishing = false;
      if (!_disposed) _opened.value = _surfaces > 0;
    });
  }

  /// Releases what it holds.
  void dispose() {
    _disposed = true;
    _notPressed();
    _opened.dispose();
  }

  /// Wraps the text field, so that the arrow keys move the highlight and Enter
  /// selects. Enter is left alone while an input method is composing.
  Widget field(TextEditingController controller, Widget child) => Builder(
    builder: (context) {
      _field = context;
      final route = ModalRoute.of(context);
      if (!identical(route, _route)) {
        _route = route;
        _syncBack();
      }
      return Focus(
        canRequestFocus: false,
        skipTraversal: true,
        includeSemantics: false,
        onFocusChange: _focusChanged,
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent ||
              (event.logicalKey != LogicalKeyboardKey.enter &&
                  event.logicalKey != LogicalKeyboardKey.numpadEnter) ||
              !controller.value.composing.isCollapsed ||
              HardwareKeyboard.instance.isControlPressed ||
              HardwareKeyboard.instance.isMetaPressed ||
              HardwareKeyboard.instance.isAltPressed ||
              HardwareKeyboard.instance.isShiftPressed) {
            return KeyEventResult.ignored;
          }
          return submit() ? KeyEventResult.handled : KeyEventResult.ignored;
        },
        child: TapRegion(
          groupId: this,
          onTapOutside: _back.pressedBeside,
          child: Actions(actions: _actions, child: child),
        ),
      );
    },
  );

  /// Opens the list again at a press on [child], the field with all in it, while
  /// the field has the focus.
  ///
  /// It hears each press in its box, also where a MouseRegion with
  /// `opaque: false` in [child] says that nothing was hit.
  Widget pressed(Widget child) => _PressHeard(
    onDown: _pressed,
    onUp: _released,
    onCancel: _notPressed,
    child: child,
  );

  /// Leaves the list as it is at a press on [child], a tag in the field.
  Widget notPressed(Widget child) =>
      _PressHeard(onDown: (event) => _onTag = event.pointer, child: child);

  // The last press on a tag, which hears it before the field does.
  int? _onTag;
  // A press on the field that began with the focus in it and its list closed.
  PointerDownEvent? _press;
  // Until it is a finger's long press, which selects a word.
  Timer? _longPress;

  void _pressed(PointerDownEvent event) {
    _notPressed();
    if (event.pointer == _onTag ||
        event.buttons != kPrimaryButton ||
        _surfaces > 0 ||
        !_canOpen) {
      return;
    }
    _press = event;
    if (event.kind != PointerDeviceKind.mouse) {
      _longPress = Timer(kLongPressTimeout, _notPressed);
    }
  }

  void _notPressed() {
    _longPress?.cancel();
    _press = null;
  }

  // The autocomplete opens its list only as the focus comes. A press on the
  // field that has it already opens the list again, as Down does.
  void _released(PointerUpEvent event) {
    final press = _press;
    _notPressed();
    if (press == null || press.pointer != event.pointer || !_canOpen) return;
    final slop = computeHitSlop(event.kind, null);
    if ((event.position - press.position).distance > slop) return;
    _open(const AutocompleteNextOptionIntent());
  }

  // Whether the field has the focus and options to show: the autocomplete's
  // arrow keys do something then.
  bool get _canOpen {
    const shows = AutocompleteNextOptionIntent();
    return _autocomplete(shows)?.isEnabled(shows) ?? false;
  }

  // Opens the closed list by the autocomplete's action for an arrow key, which
  // also moves a highlight of its own that no list reads. The list's highlight
  // starts where it should.
  void _open(Intent arrow) {
    final list = _list;
    Actions.maybeInvoke<Intent>(_field!, arrow);
    if (list == null) return;
    // Hidden and shown again within a frame: it stayed built.
    _shown = true;
    _syncBack();
    list._restart();
  }

  // The autocomplete opens its list as the field gains focus. Focus given
  // back (a closed popover's or dialog's, ui_core's or Flutter's) is not
  // the user's: the list closes again before it is built, and Down, a press
  // or typing opens it.
  void _focusChanged(bool focused) {
    if (!focused || RawFocusVisible.arrival != RawFocusArrival.restore) {
      return;
    }
    // After the autocomplete has heard the focus too.
    scheduleMicrotask(() {
      final field = _field;
      if (field == null || !field.mounted) return;
      if (!_canOpen) return;
      _shown = false;
      _syncBack();
      Actions.maybeInvoke<Intent>(field, const DismissIntent());
    });
  }

  // While the list is open, or what stands in its place (the words that
  // nothing fits, a search under way), the field's route holds this: a system
  // back (Android's button or gesture) closes it as Escape does, focus
  // staying in the field, and the page stays; the next back pops the page.
  late final RawBackHold _back = RawBackHold(() {
    const intent = DismissIntent();
    final field = _field;
    if (!_shown || field == null || !field.mounted) return;
    if (!(_autocomplete(intent)?.isEnabled(intent) ?? false)) return;
    _shown = false;
    _syncBack();
    Actions.maybeInvoke<Intent>(field, intent);
  });

  void _syncBack() =>
      _surfaces > 0 && _shown ? _back.hold(_route) : _back.release();

  /// Selects the highlighted option; returns whether a list was open. With
  /// [keepsText] it returns false when nothing is highlighted.
  bool submit() {
    final list = _list;
    if (list == null || !_shown) return false;
    if (!list._isHighlighted && (keepsText?.call() ?? false)) return false;
    list._takeHighlighted();
    return true;
  }

  /// Moves the highlight by [by] options, round at the ends.
  void step(int by) => _list?._step(by);

  /// Moves the highlight a page forward ([by] 1) or back (-1).
  void page(int by) => _list?._page(by);

  /// Moves the highlight to the first or the [last] option.
  void edge({required bool last}) => _list?._edge(last: last);

  /// Notes that the list has closed.
  void closed() {
    _shown = false;
    _syncBack();
  }

  /// Closes the list from inside it, when a search found nothing. Call it only
  /// while the list is built.
  void hide() {
    final field = _field;
    if (field == null || !field.mounted) return;
    _shown = false;
    _syncBack();
    Actions.maybeInvoke<Intent>(field, const DismissIntent());
  }

  /// Closes the list if it is open. Otherwise [hide] would close a dialog round
  /// the field.
  void close() {
    if (_shown && _surfaces > 0) hide();
  }

  late final Map<Type, Action<Intent>> _actions = {
    AutocompleteNextOptionIntent: _ListKeyAction<AutocompleteNextOptionIntent>(
      this,
      (l) => l._step(1),
    ),
    AutocompletePreviousOptionIntent:
        _ListKeyAction<AutocompletePreviousOptionIntent>(
          this,
          (l) => l._step(-1),
        ),
    AutocompleteFirstOptionIntent:
        _ListKeyAction<AutocompleteFirstOptionIntent>(
          this,
          (l) => l._edge(last: false),
        ),
    AutocompleteLastOptionIntent: _ListKeyAction<AutocompleteLastOptionIntent>(
      this,
      (l) => l._edge(last: true),
    ),
    AutocompleteNextPageOptionIntent:
        _ListKeyAction<AutocompleteNextPageOptionIntent>(
          this,
          (l) => l._page(1),
        ),
    AutocompletePreviousPageOptionIntent:
        _ListKeyAction<AutocompletePreviousPageOptionIntent>(
          this,
          (l) => l._page(-1),
        ),
    DismissIntent: _DismissAction(this),
  };

  // The autocomplete's own action for [intent], under which these keys sit.
  Action<Intent>? _autocomplete(Intent intent) {
    final field = _field;
    if (field == null || !field.mounted) return null;
    return Actions.maybeFind<Intent>(field, intent: intent);
  }

  void _attach(_KeyedRows list) {
    _list = list;
    _openedByKey = false;
    _shown = true;
    _syncBack();
  }

  void _detach(_KeyedRows list) {
    if (identical(_list, list)) _list = null;
    _syncBack();
  }
}

// Hears each press in its box, whatever takes it. Not a Listener: a test of the
// tap targets, as in ui_core_test, reads one as a control that a press acts on.
class _PressHeard extends SingleChildRenderObjectWidget {
  const _PressHeard({
    required this.onDown,
    this.onUp,
    this.onCancel,
    required super.child,
  });

  final ValueChanged<PointerDownEvent> onDown;
  final ValueChanged<PointerUpEvent>? onUp;
  final VoidCallback? onCancel;

  @override
  _RenderPressHeard createRenderObject(BuildContext context) =>
      _RenderPressHeard(onDown, onUp, onCancel);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPressHeard renderObject,
  ) => renderObject
    ..onDown = onDown
    ..onUp = onUp
    ..onCancel = onCancel;
}

class _RenderPressHeard extends RenderProxyBoxWithHitTestBehavior {
  _RenderPressHeard(this.onDown, this.onUp, this.onCancel)
    : super(behavior: HitTestBehavior.translucent);

  ValueChanged<PointerDownEvent> onDown;
  ValueChanged<PointerUpEvent>? onUp;
  VoidCallback? onCancel;

  @override
  void handleEvent(PointerEvent event, HitTestEntry entry) {
    switch (event) {
      case PointerDownEvent():
        onDown(event);
      case PointerUpEvent():
        onUp?.call(event);
      case PointerCancelEvent():
        onCancel?.call();
    }
  }
}

class _Surface extends StatefulWidget {
  const _Surface({required this.keys, required this.child});

  final RawListKeys keys;
  final Widget child;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  @override
  void initState() {
    super.initState();
    widget.keys._surfaceShown();
  }

  @override
  void didUpdateWidget(_Surface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._surfaceGone();
      widget.keys._surfaceShown();
    }
  }

  @override
  void dispose() {
    widget.keys._surfaceGone();
    super.dispose();
  }

  // One region with the field: a press in it is none beside the list.
  @override
  Widget build(BuildContext context) =>
      TapRegion(groupId: widget.keys, child: widget.child);
}

class _ListKeyAction<I extends Intent> extends ContextAction<I> {
  _ListKeyAction(this.keys, this.move);

  final RawListKeys keys;
  final void Function(_KeyedRows list) move;

  // Open: these keys move it. Closed: as the autocomplete's, which opens it
  // when it has options.
  @override
  bool isEnabled(I intent, [BuildContext? context]) =>
      keys.isOpen || (keys._autocomplete(intent)?.isEnabled(intent) ?? false);

  @override
  bool consumesKey(I intent) => isEnabled(intent);

  @override
  Object? invoke(I intent, [BuildContext? context]) {
    final list = keys._list;
    if (list != null && keys._shown) {
      move(list);
      return null;
    }
    final field = keys._field;
    if (field == null || !field.mounted) return null;
    keys._openedByKey = true;
    // Nothing opened, not even a search's loading view: nothing to tell.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (keys._surfaces == 0) keys._openedByKey = false;
    });
    keys._open(intent);
    return null;
  }
}

// Escape: the autocomplete's, which hides the list (or passes it on when none
// shows); the keys note that the list closes.
class _DismissAction extends ContextAction<DismissIntent> {
  _DismissAction(this.keys);

  final RawListKeys keys;

  @override
  bool isEnabled(DismissIntent intent, [BuildContext? context]) =>
      keys._autocomplete(intent)?.isEnabled(intent) ?? false;

  @override
  Object? invoke(DismissIntent intent, [BuildContext? context]) {
    keys._shown = false;
    keys._syncBack();
    final field = keys._field;
    return field == null || !field.mounted
        ? null
        : Actions.maybeInvoke<Intent>(field, intent);
  }
}

/// A scrolling list of options with a highlight that [keys] move.
class RawOptionList<T extends Object> extends StatefulWidget {
  /// A list of [options]; selecting one calls [onSelected].
  const RawOptionList({
    super.key,
    required this.keys,
    required this.options,
    required this.foundFor,
    required this.start,
    required this.onSelected,
    required this.value,
    required this.isOptionEnabled,
    required this.highlightFollowsPointer,
    required this.focusedByKeysOnly,
    this.opensHighlighted = false,
    required this.typed,
    required this.displayStringForOption,
    required this.optionBuilder,
    required this.surfaceBuilder,
    required this.maxHeight,
    required this.padding,
    required this.semanticLabel,
  });

  /// The keyboard that moves the highlight.
  final RawListKeys keys;

  /// The options.
  final List<T> options;

  /// What the [options] were found for, such as the text of the field. While it
  /// is equal, the app may change them, and the highlight stays on its option.
  final Object? foundFor;

  /// The index where the highlight starts, or -1 for none.
  final int start;

  /// Called with the selected option.
  final ValueChanged<T> onSelected;

  /// The option that is already selected.
  final T? value;

  /// Whether an option can be selected; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Whether the pointer moves the highlight.
  final bool highlightFollowsPointer;

  /// See [RawCombobox.focusedByKeysOnly].
  final bool focusedByKeysOnly;

  /// With [focusedByKeysOnly], whether the selected option is highlighted when
  /// the list opens.
  final bool opensHighlighted;

  /// Whether the [options] are for a text that was typed, of which Enter takes
  /// the highlighted one.
  final bool typed;

  /// The text of an option, which is announced.
  final String Function(T option) displayStringForOption;

  /// Builds an option.
  final RawOptionBuilder<T> optionBuilder;

  /// Builds the surface round the list.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  /// The greatest height, with [padding].
  final double maxHeight;

  /// The space round the options, inside the scroll view.
  final EdgeInsetsGeometry padding;

  /// The name for a screen reader.
  final String? semanticLabel;

  @override
  State<RawOptionList<T>> createState() => _OptionListState<T>();
}

// What the keys move through: a list's options, or a failed search's one
// row ("Try again").
abstract class _KeyedRows {
  bool get _isHighlighted;
  void _step(int by);
  void _edge({required bool last});
  void _page(int by);
  void _takeHighlighted();
  void _restart();
}

// What put the highlight where it is.
enum _HighlightedBy { opening, typing, pointer, key }

class _OptionListState<T extends Object> extends State<RawOptionList<T>>
    implements _KeyedRows {
  late int _highlighted = widget.start;
  _HighlightedBy _by = _HighlightedBy.opening;
  // The option last announced; null makes the next one heard in any case.
  String? _announced;

  final RawRowReveal _reveal = RawRowReveal();
  // The row last brought into view for the highlight.
  late int _shownRow = _highlighted;

  @override
  void initState() {
    super.initState();
    if (widget.typed) _by = _HighlightedBy.typing;
    if (widget.keys._openedByKey) _by = _HighlightedBy.key;
    widget.keys._attach(this);
    // Opened: the chosen option in view, else the highlighted one.
    final value = widget.value;
    final chosen = value == null ? -1 : widget.options.indexOf(value);
    _reveal.reveal(chosen >= 0 ? chosen : _highlighted);
  }

  @override
  void didUpdateWidget(RawOptionList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._detach(this);
      widget.keys._attach(this);
    }
    if (widget.typed && _by == _HighlightedBy.opening) {
      _by = _HighlightedBy.typing;
    }
    final isForSame = oldWidget.foundFor == widget.foundFor;
    // Where no option is highlighted at first, none is after more typing, also
    // when it finds the same options.
    if (!_same(oldWidget) || (!isForSame && widget.start < 0)) {
      final kept = isForSame ? _placeOf(oldWidget) : -1;
      if (kept >= 0) {
        _highlighted = kept;
      } else {
        _highlighted = widget.start;
        _by = _HighlightedBy.typing;
      }
      _reveal.forget();
    }
  }

  @override
  void dispose() {
    widget.keys._detach(this);
    _reveal.dispose();
    super.dispose();
  }

  // Whether the options are those of [old]: the same ones, or a page's own built
  // anew, which say the same.
  bool _same(RawOptionList<T> old) {
    if (identical(old.options, widget.options)) return true;
    if (old.options.length != _count) return false;
    for (final (i, before) in old.options.indexed) {
      final now = widget.options[i];
      if (before != now &&
          old.displayStringForOption(before) !=
              widget.displayStringForOption(now)) {
        return false;
      }
    }
    return true;
  }

  // Where the option highlighted in [old] is now; -1 if it is gone.
  int _placeOf(RawOptionList<T> old) {
    if (_highlighted < 0 || _highlighted >= old.options.length) return -1;
    final option = old.options[_highlighted];
    final i = widget.options.indexOf(option);
    if (i >= 0) return i;
    final text = old.displayStringForOption(option);
    return widget.options.indexWhere(
      (option) => widget.displayStringForOption(option) == text,
    );
  }

  int get _count => widget.options.length;

  bool _enabled(int i) =>
      widget.isOptionEnabled?.call(widget.options[i]) ?? true;

  void _moveTo(int index, [_HighlightedBy by = _HighlightedBy.key]) {
    if (index == _highlighted && by == _by) return;
    if (index != _highlighted) _announced = null;
    setState(() {
      _highlighted = index;
      _by = by;
    });
  }

  @override
  void _restart() {
    widget.keys._openedByKey = false;
    _moveTo(widget.start);
  }

  // The highlighted [option]'s state.
  WidgetState? _lit(T option) => switch (_by) {
    _ when !widget.focusedByKeysOnly => WidgetState.focused,
    _HighlightedBy.key => WidgetState.focused,
    // It is selected, and that says it.
    _HighlightedBy.opening
        when option == widget.value && !widget.opensHighlighted =>
      null,
    _ => WidgetState.hovered,
  };

  // Up and Down: the next enabled option that way, round past the ends.
  @override
  void _step(int by) {
    var i = _highlighted;
    for (var k = 0; k < _count; k++) {
      i = i < 0 || i >= _count ? (by > 0 ? 0 : _count - 1) : (i + by) % _count;
      if (_enabled(i)) return _moveTo(i);
    }
  }

  // Ctrl or Cmd with an arrow: the first or the last enabled option.
  @override
  void _edge({required bool last}) {
    for (var k = 0; k < _count; k++) {
      final i = last ? _count - 1 - k : k;
      if (_enabled(i)) return _moveTo(i);
    }
  }

  // Page Up ([by] -1) and Page Down (1), stopping at the ends.
  @override
  void _page(int by) {
    if (_highlighted < 0) return _edge(last: false);
    final to = rowAPageOn(
      _highlighted,
      by * _reveal.page,
      count: _count,
      isEnabled: _enabled,
    );
    if (to != null) _moveTo(to);
  }

  @override
  bool get _isHighlighted =>
      _highlighted >= 0 && _highlighted < _count && _enabled(_highlighted);

  @override
  void _takeHighlighted() {
    if (_isHighlighted) widget.onSelected(widget.options[_highlighted]);
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = _highlighted < _count ? _highlighted : -1;
    // A press that opens the list says none: nobody went to an option yet.
    if (highlighted >= 0 && _by != _HighlightedBy.opening) {
      final message = widget.displayStringForOption(
        widget.options[highlighted],
      );
      if (_announced != message) {
        _announced = message;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) rawAnnounce(context, message);
        });
      }
    }
    // Every move of the highlight keeps its row in view.
    if (highlighted != _shownRow) {
      _shownRow = highlighted;
      _reveal.reveal(highlighted);
    }
    final list = ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.maxHeight),
      child: ListView.builder(
        controller: _reveal.controller,
        padding: _reveal.room = widget.padding.resolve(
          Directionality.of(context),
        ),
        shrinkWrap: true,
        itemCount: _count,
        itemBuilder: (context, index) {
          final option = widget.options[index];
          final lit = index == highlighted;
          final enabled = _enabled(index);
          final follows = widget.highlightFollowsPointer;
          Widget item = RawButton(
            onPressed: enabled ? () => widget.onSelected(option) : null,
            // A finger's press takes the highlight, as a mouse's hover has.
            onStatesChanged: follows
                ? (states) {
                    if (states.contains(WidgetState.pressed)) {
                      _moveTo(index, _HighlightedBy.pointer);
                    }
                  }
                : null,
            selected: option == widget.value,
            semanticSelected: option == widget.value,
            builder: (context, states, _) =>
                widget.optionBuilder(context, option, {
                  ...follows
                      ? states.difference(const {WidgetState.hovered})
                      : states,
                  if (lit) ?_lit(option),
                }),
          );
          // The pointer's moves, not a row scrolled under a resting
          // pointer (the keys scroll the list), move the highlight; leaving
          // the list leaves it where it is.
          if (follows && enabled) {
            item = MouseRegion(
              // Not a finger's hover: the web sends one as a finger lifts, and no
              // exit follows it.
              onHover: (event) {
                if (event.kind != PointerDeviceKind.touch) {
                  _moveTo(index, _HighlightedBy.pointer);
                }
              },
              child: item,
            );
          }
          return _reveal.row(index, item);
        },
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: widget.surfaceBuilder?.call(context, list) ?? list,
    );
  }
}

/// Keeps the highlighted row of a lazy list in view, also when that row isn't
/// built yet. Lay each row out with [row] and call [reveal].
class RawRowReveal {
  /// Reveals the rows of a list. With [keepsPlace] the list opens where it was
  /// left.
  RawRowReveal({bool keepsPlace = false})
    : controller = keepsPlace
          ? OwnPlaceController()
          : ScrollController(keepScrollOffset: false);

  /// The controller the list must have.
  final ScrollController controller;

  /// The list's padding, kept in view round the row.
  EdgeInsets room = EdgeInsets.zero;

  final Map<int, _RevealRowState> _rows = {};
  final Map<int, double> _extents = {};
  int _ticket = 0;

  /// Disposes [controller].
  void dispose() => controller.dispose();

  /// How many rows Page Up and Page Down go on by.
  int get page => pageOfRows([
    for (final row in _rows.values)
      if (row.mounted) row.context.findRenderObject(),
  ]);

  /// The row at [index].
  Widget row(int index, Widget child) =>
      _RevealRow(reveal: this, index: index, child: child);

  /// Forgets the heights of the rows, after they have changed.
  void forget() => _extents.clear();

  /// Brings the row at [index] into view after this frame.
  void reveal(int index) {
    if (index < 0) return;
    final ticket = ++_ticket;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _bring(index, ticket, 8))
      ..ensureVisualUpdate();
  }

  void _bring(int index, int ticket, int tries) {
    if (ticket != _ticket || !controller.hasClients) return;
    final position = controller.position;
    for (final MapEntry(:key, :value) in _rows.entries) {
      final box = value.context.findRenderObject();
      if (box is RenderBox && box.hasSize) _extents[key] = box.size.height;
    }
    final row = _rows[index]?.context.findRenderObject();
    if (row is RenderBox && row.attached && row.hasSize) {
      final viewport = RenderAbstractViewport.of(row);
      final rect = room.inflateRect(Offset.zero & row.size);
      double at(double alignment) =>
          viewport.getOffsetToReveal(row, alignment, rect: rect).offset;
      // No further than the row needs; one taller than the list shows its top.
      final to = math
          .min(math.max(position.pixels, at(1)), at(0))
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (to != position.pixels) position.jumpTo(to);
      return;
    }
    if (tries == 0) return;
    final to = _offsetOf(index)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (to != position.pixels) position.jumpTo(to);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _bring(index, ticket, tries - 1))
      ..ensureVisualUpdate();
  }

  // Where row [index] starts: the rows before it, at their measured heights,
  // the rows not yet built at the mean of those measured.
  double _offsetOf(int index) {
    final mean = _extents.isEmpty
        ? 0.0
        : _extents.values.reduce((a, b) => a + b) / _extents.length;
    var offset = room.top;
    for (var i = 0; i < index; i++) {
      offset += _extents[i] ?? mean;
    }
    return offset;
  }
}

class _RevealRow extends StatefulWidget {
  const _RevealRow({
    required this.reveal,
    required this.index,
    required this.child,
  });

  final RawRowReveal reveal;
  final int index;
  final Widget child;

  @override
  State<_RevealRow> createState() => _RevealRowState();
}

class _RevealRowState extends State<_RevealRow> {
  @override
  void initState() {
    super.initState();
    widget.reveal._rows[widget.index] = this;
  }

  @override
  void didUpdateWidget(_RevealRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index ||
        !identical(oldWidget.reveal, widget.reveal)) {
      _leave(oldWidget);
      widget.reveal._rows[widget.index] = this;
    }
  }

  @override
  void dispose() {
    _leave(widget);
    super.dispose();
  }

  void _leave(_RevealRow row) {
    if (identical(row.reveal._rows[row.index], this)) {
      row.reveal._rows.remove(row.index);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// A search's states (debounced, loading, failed).

/// Runs a search: waits until the user stops typing, keeps only the result of
/// the latest one, and keeps an error for the list to show.
class RawSearchRun<T extends Object> extends ChangeNotifier {
  String _query = '';
  bool _loading = false;
  List<T> _found = const [];
  Object? _error;
  StackTrace? _stackTrace;
  int _ticket = 0;
  int _retries = 0;
  Timer? _wait;
  Completer<void>? _waiting;
  RawOptionSearch<T>? _search;
  bool _dropped = false;
  bool _disposed = false;
  // The latest search, for the same words asked for again.
  Future<List<T>?>? _latest;

  /// The text of the latest search.
  String get query => _query;

  /// Whether a search is waiting or running.
  bool get loading => _loading;

  /// What the last finished search found, also while the next one runs.
  List<T> get found => _found;

  /// The error of the latest search, if it failed.
  Object? get error => _error;

  /// The stack trace of [error].
  StackTrace? get stackTrace => _stackTrace;

  /// How often [retry] has searched again.
  int get retries => _retries;

  /// Whether [drop] has stopped a search that [resume] will start again.
  bool get dropped => _dropped;

  /// Searches for [query] with [search], after waiting [debounce]. Returns null
  /// when it failed or a later search replaced it. With [report], an error also
  /// goes to [FlutterError.reportError].
  ///
  /// The same [query] again returns the running or finished search.
  Future<List<T>?> run(
    String query,
    RawOptionSearch<T> search, {
    Duration? debounce,
    bool report = false,
  }) {
    final latest = _latest;
    if (latest != null && query == _query && !_dropped && _error == null) {
      return latest;
    }
    return _latest = _start(query, search, debounce: debounce, report: report);
  }

  Future<List<T>?> _start(
    String query,
    RawOptionSearch<T> search, {
    Duration? debounce,
    bool report = false,
  }) async {
    final ticket = ++_ticket;
    _search = search;
    _dropped = false;
    _cancelWait();
    _query = query;
    _loading = true;
    _error = null;
    _stackTrace = null;
    _notify();
    if (debounce != null && debounce > Duration.zero) {
      final waiting = _waiting = Completer<void>();
      _wait = Timer(debounce, () {
        if (!waiting.isCompleted) waiting.complete();
      });
      await waiting.future;
      if (ticket != _ticket) return null;
    }
    try {
      final found = (await search(query)).toList();
      if (ticket != _ticket) return null;
      _found = found;
      _loading = false;
      _notify();
      return found;
    } catch (error, stackTrace) {
      if (ticket != _ticket) return null;
      _error = error;
      _stackTrace = stackTrace;
      _loading = false;
      _notify();
      if (report) _report(error, stackTrace);
      return null;
    }
  }

  /// Searches for the same text again, at once.
  void retry() {
    final search = _search;
    if (search == null || _disposed) return;
    _retries++;
    _latest = null;
    unawaited(run(_query, search));
  }

  /// Stops a running search, when the list closes.
  void drop() {
    _ticket++;
    _cancelWait();
    if (_loading) _dropped = true;
    _loading = false;
  }

  /// Starts a stopped search again, when the list opens.
  void resume() {
    final search = _search;
    if (!_dropped || search == null || _disposed) return;
    unawaited(run(_query, search));
  }

  void _cancelWait() {
    _wait?.cancel();
    _wait = null;
    final waiting = _waiting;
    _waiting = null;
    // A dropped wait ends, so its run returns.
    if (waiting != null && !waiting.isCompleted) waiting.complete();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    drop();
    super.dispose();
  }
}

/// Reports [error] to [FlutterError.reportError].
void _report(Object error, StackTrace stackTrace) => FlutterError.reportError(
  FlutterErrorDetails(
    exception: error,
    stack: stackTrace,
    library: 'ui_core',
    context: ErrorDescription('while searching for options'),
  ),
);

/// Shows [builder]'s message while a search runs; a screen reader hears
/// [RawWidgetsLocalizations.loadingLabel].
Widget rawSearchLoading(
  BuildContext context,
  WidgetBuilder builder,
  RawOptionsSurfaceBuilder? surfaceBuilder,
) {
  final painted = builder(context);
  return Semantics(
    container: true,
    liveRegion: true,
    label: RawWidgetsLocalizations.of(context).loadingLabel,
    child: ExcludeSemantics(
      child: surfaceBuilder?.call(context, painted) ?? painted,
    ),
  );
}

/// Shows the message of a failed search, with "Try again" as the only row the
/// keyboard reaches. A screen reader hears
/// [RawWidgetsLocalizations.searchFailedMessage].
class RawSearchFailure extends StatefulWidget {
  /// The message for [error], with [retry].
  const RawSearchFailure({
    super.key,
    required this.keys,
    required this.error,
    required this.stackTrace,
    required this.retry,
    required this.builder,
    required this.surfaceBuilder,
  });

  /// The keyboard for the list.
  final RawListKeys keys;

  /// What the search threw.
  final Object error;

  /// The stack trace of [error].
  final StackTrace? stackTrace;

  /// Searches again.
  final VoidCallback retry;

  /// Builds the message.
  final RawSearchErrorBuilder builder;

  /// Builds the surface round it.
  final RawOptionsSurfaceBuilder? surfaceBuilder;

  @override
  State<RawSearchFailure> createState() => _SearchFailureState();
}

class _SearchFailureState extends State<RawSearchFailure>
    implements _KeyedRows {
  bool _lit = false;

  @override
  void initState() {
    super.initState();
    widget.keys._attach(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        rawAnnounce(
          context,
          RawWidgetsLocalizations.of(context).searchFailedMessage,
          ownRegion: true,
        );
      }
    });
  }

  @override
  void didUpdateWidget(RawSearchFailure oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.keys, widget.keys)) {
      oldWidget.keys._detach(this);
      widget.keys._attach(this);
    }
    if (!identical(oldWidget.error, widget.error)) _lit = false;
  }

  @override
  void dispose() {
    widget.keys._detach(this);
    super.dispose();
  }

  // One row: every move lights it.
  void _light() {
    if (_lit) return;
    setState(() => _lit = true);
    rawAnnounce(context, RawWidgetsLocalizations.of(context).retryButtonLabel);
  }

  @override
  void _step(int by) => _light();

  @override
  void _edge({required bool last}) => _light();

  @override
  void _page(int by) => _light();

  @override
  void _restart() {
    if (_lit) setState(() => _lit = false);
  }

  @override
  bool get _isHighlighted => _lit;

  @override
  void _takeHighlighted() {
    if (_lit) widget.retry();
  }

  @override
  Widget build(BuildContext context) {
    final painted = widget.builder(
      context,
      RawSearchError(
        error: widget.error,
        stackTrace: widget.stackTrace,
        retry: widget.retry,
        focused: _lit,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      liveRegion: true,
      label: RawWidgetsLocalizations.of(context).searchFailedMessage,
      child: widget.surfaceBuilder?.call(context, painted) ?? painted,
    );
  }
}

/// Starts a stopped search when the list opens and stops it when the list
/// closes.
class RawSearchScope extends StatefulWidget {
  /// Keeps [run] going while [child] is built.
  const RawSearchScope({super.key, required this.run, required this.child});

  /// The search.
  final RawSearchRun<Object> run;

  /// The list.
  final Widget child;

  @override
  State<RawSearchScope> createState() => _SearchScopeState();
}

class _SearchScopeState extends State<RawSearchScope> {
  @override
  void initState() {
    super.initState();
    // After the frame that builds the list: a search notifies as it starts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.run.resume();
    });
  }

  @override
  void dispose() {
    widget.run.drop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
