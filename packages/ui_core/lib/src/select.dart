/// A field that opens a list of options to choose from.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'combobox.dart' show RawOptionBuilder;
import 'form_field.dart' show RawFormField;
import 'internal/key_owner.dart';
import 'internal/menu_scope.dart';
import 'internal/page_of_rows.dart';
import 'internal/route_requests.dart';
import 'internal/surface_focus.dart';
import 'internal/web_semantics.dart';
import 'menu_row.dart';
import 'menu_semantics.dart';
import 'motion.dart' show RawMotion;
import 'open_request.dart';
import 'pressable.dart' show RawButton;
import 'select_keys.dart';
import 'type_to_find.dart' show RawTypedLetters;

/// What [RawSelect.fieldBuilder] gets to draw the field.
///
/// Draw a [RawButton] that calls [toggle], has the [focusNode] and shows
/// [label]. For a screen reader, give it [isOpen] as `expanded` and [label] as
/// its value.
///
/// {@category Forms & fields}
@immutable
class RawSelectField<T extends Object> {
  /// Made by the select.
  const RawSelectField({
    required this.value,
    required this.label,
    required this.isOpen,
    required this.focusNode,
    required this.toggle,
  });

  /// The selected option; null when none is.
  final T? value;

  /// The label of the selected option; null when none is, for a placeholder.
  final String? label;

  /// Whether the list is open.
  final bool isOpen;

  /// The field's focus node, which the button must have. The focus returns here
  /// when the list closes.
  final FocusNode focusNode;

  /// Opens or closes the list. Null when the select is disabled, because it has
  /// no [RawSelect.onChanged] or no options.
  final VoidCallback? toggle;

  /// Whether it can be used.
  bool get enabled => toggle != null;
}

/// Builds the field of a [RawSelect].
///
/// {@category Forms & fields}
typedef RawSelectFieldBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawSelectField<T> field,
);

/// What a popover or a page gets to show the list of a [RawSelect]: a ready
/// list with [buildList], or the [options] and [choose] for one of your own.
///
/// {@category Forms & fields}
@immutable
class RawSelectMenu<T extends Object> {
  /// Made by the select.
  const RawSelectMenu({
    required this.options,
    required this.value,
    required this.choose,
    required this.close,
    required this.buildList,
    required this.isOptionEnabled,
    required this.displayStringForOption,
    this.semanticLabel,
    this.onOpenChangeRequested,
  });

  /// The options, in order.
  final List<T> options;

  /// The selected option; null when none is.
  final T? value;

  /// Selects an option: closes the list and calls [RawSelect.onChanged].
  final ValueChanged<T> choose;

  /// Closes the list and selects nothing.
  final VoidCallback close;

  /// Builds the list of options in a scroll view, each drawn by
  /// [RawSelect.optionBuilder], with `spacing` between them and `padding` round
  /// them.
  ///
  /// The keyboard works in it: the arrow keys, Page Up and Page Down, Home and
  /// End, typed letters, Enter and Space.
  final Widget Function(
    BuildContext context, {
    EdgeInsetsGeometry padding,
    double spacing,
  })
  buildList;

  /// Whether an option can be selected.
  final bool Function(T option) isOptionEnabled;

  /// The label of an option.
  final String Function(T option) displayStringForOption;

  /// The list's name for a screen reader ([RawSelect.semanticLabel]). Pass it
  /// to the route.
  final String? semanticLabel;

  /// The select's [RawSelect.onOpenChangeRequested]. Pass it to your
  /// `RawBottomSheetRoute` or `RawModalRoute`.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;
}

/// Builds the surface of a [RawSelect]'s popover round
/// `menu.buildList(context)`. Keep it within [RawPopoverInfo.maxSize].
///
/// {@category Forms & fields}
typedef RawSelectSurfaceBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawPopoverInfo info,
  RawSelectMenu<T> menu,
);

/// Builds the page, sheet or dialog that shows a [RawSelect]'s list.
///
/// {@category Forms & fields}
typedef RawSelectRouteBuilder<T extends Object> = Route<Object?> Function(
  BuildContext context,
  RawSelectMenu<T> menu,
);

/// Where a [RawSelect] shows its list: in a popover beside the field
/// ([RawSelectPresentation.popover]) or in a sheet, dialog or page of yours
/// ([RawSelectPresentation.route]).
///
/// {@category Forms & fields}
sealed class RawSelectPresentation<T extends Object> {
  const RawSelectPresentation._();

  /// The list in a [RawPopover] beside the field, on the surface that
  /// [surfaceBuilder] builds. The other parameters are the popover's.
  const factory RawSelectPresentation.popover({
    RawSelectSurfaceBuilder<T>? surfaceBuilder,
    RawPopoverPlacement placement,
    RawPopoverPositionDelegate? positionDelegate,
    RawMotion? motion,
    RawMotion? closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double dampingRatio,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    double stiffness,
    bool useRootOverlay,
    bool consumeOutsideTaps,
  }) = RawSelectPopover<T>;

  /// The list in the route that [builder] returns. Show
  /// `menu.buildList(context)` in it, or a control of your own that calls
  /// `menu.choose`.
  const factory RawSelectPresentation.route(
    RawSelectRouteBuilder<T> builder, {
    bool useRootNavigator,
  }) = RawSelectRoute<T>;
}

/// What a [RawSelect]'s list highlights when it was opened with a pointer.
/// Opened with the keyboard, it always starts on the selected option.
///
/// {@category Forms & fields}
enum RawSelectOpenPlace {
  /// Nothing. The first Up or Down goes to the selected option.
  none,

  /// Nothing, but the first Up or Down goes on from the selected option.
  chosenNotHighlighted,

  /// The selected option, as if the pointer were over it
  /// ([WidgetState.hovered]), as in a native select.
  chosen;

  /// The old name of [chosenNotHighlighted].
  @Deprecated('Use chosenNotHighlighted. This was renamed in ui_core 3.1.0.')
  static const RawSelectOpenPlace unlitChosen = chosenNotHighlighted;
}

/// The list in a popover ([RawSelectPresentation.popover]).
///
/// {@category Forms & fields}
final class RawSelectPopover<T extends Object>
    extends RawSelectPresentation<T> {
  /// The list in a popover.
  const RawSelectPopover({
    this.surfaceBuilder,
    this.placement = const RawPopoverPlacement(),
    this.positionDelegate,
    this.motion,
    this.closeMotion,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.dampingRatio = 1,
    @Deprecated(
      'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
    )
    this.stiffness = 1400,
    this.useRootOverlay = false,
    this.consumeOutsideTaps = false,
  }) : super._();

  /// Builds the surface round the list; null draws none.
  final RawSelectSurfaceBuilder<T>? surfaceBuilder;

  /// Where it opens; below the field and as wide as it by default
  /// ([RawPopover.placement]).
  final RawPopoverPlacement placement;

  /// Places the popover yourself ([RawPopover.positionDelegate]), such as over
  /// the field.
  final RawPopoverPositionDelegate? positionDelegate;

  /// How the popover opens and closes ([RawPopover.motion]). Null is
  /// `RawMotion.spring(dampingRatio: 1, stiffness: 1400)`, or the old
  /// [dampingRatio] and [stiffness].
  final RawMotion? motion;

  /// How the popover closes; null uses [motion] ([RawPopover.closeMotion]).
  final RawMotion? closeMotion;

  /// The spring's damping ratio. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The spring's stiffness. Use [motion].
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  /// Whether it opens in the root overlay ([RawPopover.useRootOverlay]).
  final bool useRootOverlay;

  /// Whether a tap outside only closes it and doesn't reach the page
  /// ([RawPopover.consumeOutsideTaps]).
  final bool consumeOutsideTaps;
}

/// The list in a route of your own ([RawSelectPresentation.route]).
///
/// {@category Forms & fields}
final class RawSelectRoute<T extends Object> extends RawSelectPresentation<T> {
  /// The list in the route that [builder] returns.
  const RawSelectRoute(this.builder, {this.useRootNavigator = false})
    : super._();

  /// Whether to push the route on the root navigator, above a tab's own one.
  final bool useRootNavigator;

  /// Builds the route.
  final RawSelectRouteBuilder<T> builder;
}

/// A select: a field that opens a list of [options], one of which is the
/// [value].
///
/// Draw the field in [fieldBuilder] and each option in [optionBuilder]. An
/// option's states are [WidgetState.selected] for the value,
/// [WidgetState.disabled], and [WidgetState.focused] or [WidgetState.hovered]
/// for the highlighted one. [presentation] says where the list opens.
///
/// On the closed select Down, Up, Alt with Down and a letter open the list
/// ([RawSelectKeys]), and in the open one Alt with Up takes the highlighted
/// option.
///
/// In a form, wrap it in a [RawFormField] and give both the same [focusNode].
///
/// ```dart
/// RawSelect<String>(
///   options: const ['Small', 'Medium', 'Large'],
///   value: 'Medium',
///   onChanged: (size) {},
///   fieldBuilder: (context, field) => RawButton(
///     focusNode: field.focusNode,
///     onPressed: field.toggle,
///     expanded: field.isOpen,
///     semanticValue: field.label,
///     builder: (context, states, _) => Text(field.label ?? 'Size'),
///   ),
///   optionBuilder: (context, option, states) => Text(option),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Forms & fields}
class RawSelect<T extends Object> extends StatefulWidget {
  /// A select with [options].
  const RawSelect({
    super.key,
    required this.options,
    required this.fieldBuilder,
    required this.optionBuilder,
    this.value,
    this.onChanged,
    this.displayStringForOption = RawAutocomplete.defaultStringForOption,
    this.isOptionEnabled,
    this.presentation,
    this.semanticLabel,
    this.focusNode,
    this.highlightFollowsPointer = true,
    this.pointerOpenPlace = RawSelectOpenPlace.none,
    this.mouseCursor,
    this.onOpenChangeRequested,
  });

  /// The options, in order.
  final List<T> options;

  /// The selected option, one of [options]; null for none.
  final T? value;

  /// Called with the option the user selects; null disables the select.
  final ValueChanged<T>? onChanged;

  /// Builds the field.
  final RawSelectFieldBuilder<T> fieldBuilder;

  /// Builds an option for its states.
  final RawOptionBuilder<T> optionBuilder;

  /// The label of an option, for the field, a screen reader and typed letters.
  /// `toString()` by default.
  final String Function(T option) displayStringForOption;

  /// Whether an option can be selected; null allows all.
  final bool Function(T option)? isOptionEnabled;

  /// Where the list opens; null uses a popover below the field.
  final RawSelectPresentation<T>? presentation;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node, which you dispose; null creates one.
  final FocusNode? focusNode;

  /// Whether the option under the pointer takes the keyboard focus, so that
  /// only one is highlighted.
  final bool highlightFollowsPointer;

  /// What the list highlights when it was opened with a pointer.
  final RawSelectOpenPlace pointerOpenPlace;

  /// The mouse cursor over an option; null uses [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// Asked before the user opens the list or closes the popover; return false
  /// to refuse. Null allows everything. A route of your own has to ask when it
  /// closes: pass it [RawSelectMenu.onOpenChangeRequested].
  final RawOpenChangeRequestCallback? onOpenChangeRequested;

  @override
  State<RawSelect<T>> createState() => _RawSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('options', options))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(
        ObjectFlagProperty<RawSelectFieldBuilder<T>>.has(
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
        ObjectFlagProperty<String Function(T option)>.has(
          'displayStringForOption',
          displayStringForOption,
        ),
      )
      ..add(
        ObjectFlagProperty<bool Function(T option)>.has(
          'isOptionEnabled',
          isOptionEnabled,
        ),
      )
      ..add(
        DiagnosticsProperty<RawSelectPresentation<T>>(
          'presentation',
          presentation,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'highlightFollowsPointer',
          value: highlightFollowsPointer,
          ifFalse: 'highlight stays with the keys',
        ),
      )
      ..add(
        EnumProperty<RawSelectOpenPlace>(
          'pointerOpenPlace',
          pointerOpenPlace,
          defaultValue: RawSelectOpenPlace.none,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<RawOpenChangeRequestCallback>.has(
          'onOpenChangeRequested',
          onOpenChangeRequested,
        ),
      );
  }
}

class _RawSelectState<T extends Object> extends State<RawSelect<T>> {
  FocusNode? _own;
  final MenuController _popover = MenuController();
  // The route the list shows in, while it does.
  Route<Object?>? _route;
  // A pointer pressed on the field (until the frame its press ends in) or
  // resting on it: what opened a route's list. A pointer's lights no option;
  // the keys' or a screen reader's starts on the chosen one.
  bool _fieldPressed = false;
  bool _fieldHovered = false;
  RawOpenedBy _openedBy = RawOpenedBy.other;

  void _fieldReleased() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _fieldPressed = false)
      ..ensureVisualUpdate();
  }

  FocusNode get _node =>
      widget.focusNode ?? (_own ??= FocusNode(debugLabel: 'RawSelect'));

  bool get _enabled => widget.onChanged != null && widget.options.isNotEmpty;

  bool _isEnabled(T option) => widget.isOptionEnabled?.call(option) ?? true;

  @override
  void dispose() {
    _own?.dispose();
    super.dispose();
  }

  // The field takes the focus as the list opens, so the list gives it back
  // there, however it was opened.
  void _takeFocus() {
    final node = _node;
    if (node.hasPrimaryFocus || node.context == null) return;
    node.requestFocus();
    FocusManager.instance.applyFocusChangesIfNeeded();
  }

  void _chosen(T option) => widget.onChanged?.call(option);

  RawSelectMenu<T> _menu({
    required ValueChanged<T> choose,
    required VoidCallback close,
  }) => RawSelectMenu<T>(
    options: widget.options,
    value: widget.value,
    choose: choose,
    close: close,
    isOptionEnabled: _isEnabled,
    displayStringForOption: widget.displayStringForOption,
    semanticLabel: widget.semanticLabel,
    onOpenChangeRequested: widget.onOpenChangeRequested,
    buildList:
        (
          context, {
          EdgeInsetsGeometry padding = EdgeInsets.zero,
          double spacing = 0,
        }) {
          final list = _RawSelectList<T>(
            padding: padding,
            spacing: spacing,
            openedBy: _openedBy,
            options: widget.options,
            value: widget.value,
            isEnabled: _isEnabled,
            labelOf: widget.displayStringForOption,
            optionBuilder: widget.optionBuilder,
            highlightFollowsPointer: widget.highlightFollowsPointer,
            openPlace: widget.pointerOpenPlace,
            mouseCursor: widget.mouseCursor,
            onChosen: choose,
          );
          // The popover is the menu; in a route the list is.
          return !RawWebSemantics.inBrowser || MenuScope.isRound(context)
              ? list
              : RawMenuSemantics(
                  semanticLabel: widget.semanticLabel,
                  child: list,
                );
        },
  );

  // The look's field, with the keys that open the list.
  Widget _field(
    BuildContext context, {
    required bool isOpen,
    required VoidCallback? toggle,
  }) {
    final value = widget.value;
    return RawSelectKeys(
      isOpen: isOpen,
      onOpen: toggle,
      child: widget.fieldBuilder(
        context,
        RawSelectField<T>(
          value: value,
          label: value == null ? null : widget.displayStringForOption(value),
          isOpen: isOpen,
          focusNode: _node,
          toggle: toggle,
        ),
      ),
    );
  }

  Widget _inPopover(BuildContext context, RawSelectPopover<T> p) => RawPopover(
    controller: _popover,
    placement: p.placement,
    positionDelegate: p.positionDelegate,
    motion: p._token,
    closeMotion: p.closeMotion,
    useRootOverlay: p.useRootOverlay,
    consumeOutsideTaps: p.consumeOutsideTaps,
    semanticLabel: widget.semanticLabel,
    tabCloses: true,
    onOpenChangeRequested: widget.onOpenChangeRequested,
    anchorBuilder: (context, anchor) => _field(
      context,
      isOpen: anchor.isOpen,
      toggle: !_enabled
          ? null
          : () {
              if (anchor.isOpen) {
                anchor.close();
              } else {
                _takeFocus();
                anchor.open();
              }
            },
    ),
    overlayBuilder: (context, info) {
      final menu = _menu(
        choose: (option) {
          info.closeFor(RawOpenChangeReason.itemPress);
          _chosen(option);
        },
        close: info.close,
      );
      return p.surfaceBuilder?.call(context, info, menu) ??
          menu.buildList(context);
    },
  );

  Future<void> _push(RawSelectRoute<T> p) async {
    if (_route != null) return;
    final asked = widget.onOpenChangeRequested?.call(
      const RawOpenChangeRequest(
        open: true,
        reason: RawOpenChangeReason.anchor,
      ),
    );
    if (asked == false) return;
    _openedBy = rawOpenedBy(pressed: _fieldPressed, hovered: _fieldHovered);
    _takeFocus();
    final navigator = Navigator.of(context, rootNavigator: p.useRootNavigator);
    late final Route<Object?> route;
    route = p.builder(
      context,
      _menu(
        choose: (option) {
          _close(route, RawOpenChangeReason.itemPress);
          _chosen(option);
        },
        close: () => _close(route, RawOpenChangeReason.close),
      ),
    );
    setState(() => _route = route);
    // In a popover (a filter popover's select), the popover stays open under
    // the route.
    await RawPopover.stayOpenWhile(context, navigator.push(route));
    if (!mounted) return;
    // The navigator gives the focus back to the field, which had it as the
    // route went up.
    if (identical(_route, route)) setState(() => _route = null);
  }

  // Closes [route], asking a route of ui_core's with [reason].
  void _close(Route<Object?> route, RawOpenChangeReason reason) {
    if (!route.isActive) return;
    final navigator = route.navigator;
    if (navigator == null) return;
    if (!route.isCurrent) {
      navigator.removeRoute(route);
    } else if (route is RawRouteCloseRequests) {
      unawaited(route.requestClose(reason));
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.value == null || widget.options.contains(widget.value),
      'value is one of options',
    );
    return switch (widget.presentation ?? RawSelectPopover<T>()) {
      final RawSelectPopover<T> p => _inPopover(context, p),
      final RawSelectRoute<T> p => _watchPointer(
        _field(
          context,
          isOpen: _route != null,
          toggle: !_enabled
              ? null
              : () {
                  final route = _route;
                  route == null
                      ? unawaited(_push(p))
                      : _close(route, RawOpenChangeReason.anchor);
                },
        ),
      ),
    };
  }

  // [field], noting a pointer pressed on it or resting on it. The region is
  // opaque: one that isn't tells what holds the field that a press on it
  // missed, and a popover's surface took it for a press outside.
  Widget _watchPointer(Widget field) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: (_) => _fieldPressed = true,
    onPointerUp: (_) => _fieldReleased(),
    onPointerCancel: (_) => _fieldReleased(),
    child: MouseRegion(
      onEnter: (_) => _fieldHovered = true,
      onExit: (_) => _fieldHovered = false,
      child: field,
    ),
  );
}

// The options' rows: the keys among them and typed letters.
class _RawSelectList<T extends Object> extends StatefulWidget {
  const _RawSelectList({
    required this.padding,
    required this.spacing,
    required this.openedBy,
    required this.options,
    required this.value,
    required this.isEnabled,
    required this.labelOf,
    required this.optionBuilder,
    required this.highlightFollowsPointer,
    required this.openPlace,
    required this.mouseCursor,
    required this.onChosen,
  });

  final EdgeInsetsGeometry padding;
  final double spacing;
  // How a route's list was opened (under a popover, the popover says).
  final RawOpenedBy openedBy;
  final List<T> options;
  final T? value;
  final bool Function(T option) isEnabled;
  final String Function(T option) labelOf;
  final RawOptionBuilder<T> optionBuilder;
  final bool highlightFollowsPointer;
  final RawSelectOpenPlace openPlace;
  final MouseCursor? mouseCursor;
  final ValueChanged<T> onChosen;

  @override
  State<_RawSelectList<T>> createState() => _RawSelectListState<T>();
}

class _RawSelectListState<T extends Object> extends State<_RawSelectList<T>> {
  final List<FocusNode> _nodes = [];
  final RawTypedLetters _letters = RawTypedLetters();
  // The option that takes the focus as the list mounts: in a list the
  // pointer opened, none (its surface keeps the keys, no option lit) or, as
  // its open place, the chosen one (lit as the pointer's).
  late final int _first = _byPointer
      ? widget.openPlace == RawSelectOpenPlace.chosen
            ? _chosen
            : -1
      : _start(1) ?? -1;

  // The chosen option, when it is enabled; else -1.
  int get _chosen {
    final value = widget.value;
    final i = value == null ? -1 : widget.options.indexOf(value);
    return i >= 0 && widget.isEnabled(widget.options[i]) ? i : -1;
  }

  late final bool _byPointer =
      RawSurfaceFocus.maybeOf(context)?.byPointer.value ??
      widget.openedBy == RawOpenedBy.pointer;
  // The chosen option, the open place, lit as the pointer's though no key
  // opened the list (a screen reader's tap, the app): it has the focus.
  late final bool _litPlace =
      widget.openPlace == RawSelectOpenPlace.chosen &&
      (RawSurfaceFocus.maybeOf(context)?.openedBy ?? widget.openedBy) !=
          RawOpenedBy.keys &&
      _chosen >= 0;
  // A route's list is its own surface, as a popover is: the keys' place while
  // no option has them, and whether the pointer or the keys moved last.
  late final bool _own = RawSurfaceFocus.maybeOf(context) == null;
  final FocusNode _surface = FocusNode(
    debugLabel: 'select list',
    skipTraversal: true,
  );
  late final ValueNotifier<bool> _ownByPointer = ValueNotifier(
    _byPointer || _litPlace,
  );
  final ValueNotifier<FocusOnKeyEventCallback?> _ownOnKey = ValueNotifier(null);
  // Where the popover's own keys go (no row lit), while this list holds
  // them.
  ValueNotifier<FocusOnKeyEventCallback?>? _onKey;

  // Where the keys start: the chosen option, else the first enabled one
  // going down ([step] 1), the last going up.
  int? _start(int step) {
    final options = widget.options;
    final value = widget.value;
    final chosen = value == null ? -1 : options.indexOf(value);
    if (chosen >= 0 && widget.isEnabled(options[chosen])) return chosen;
    return _next(step > 0 ? -1 : options.length, step);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A route's list the pointer opened holds the keys itself.
      if (mounted && _own && _first < 0) _surface.requestFocus();
      if (!mounted || _first < 0 || _first >= _nodes.length) return;
      // A route holding the list shows the chosen option.
      _reveal(_first, forward: true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shared = RawSurfaceFocus.maybeOf(context);
    if (_onKey == null && shared != null) {
      // Opened by the pointer: the surface takes the keys, no option lit.
      if (_byPointer && _first < 0) shared.focusSurface();
      if (_litPlace) shared.byPointer.value = true;
    }
    final onKey = shared?.onKey;
    if (!identical(onKey, _onKey)) {
      _release();
      _onKey = onKey;
      onKey?.value = _key;
    }
  }

  void _release() {
    final onKey = _onKey;
    if (onKey != null && onKey.value == _key) onKey.value = null;
  }

  @override
  void dispose() {
    _release();
    _letters.dispose();
    for (final n in _nodes) {
      n.dispose();
    }
    _surface.dispose();
    _ownByPointer.dispose();
    _ownOnKey.dispose();
    super.dispose();
  }

  void _sync() {
    while (_nodes.length < widget.options.length) {
      _nodes.add(FocusNode());
    }
    while (_nodes.length > widget.options.length) {
      _nodes.removeLast().dispose();
    }
    // Each named by its option's words, for a reader of the focus tree.
    for (final (i, option) in widget.options.indexed) {
      _nodes[i].debugLabel = widget.labelOf(option);
    }
  }

  void _reveal(int i, {required bool forward}) {
    final context = _nodes[i].context;
    if (context == null) return;
    unawaited(
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: forward
            ? ScrollPositionAlignmentPolicy.keepVisibleAtEnd
            : ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ),
    );
  }

  void _focus(int i, int from) {
    _nodes[i].requestFocus();
    _reveal(i, forward: i > from);
  }

  // The next enabled option from [from] by [step], round the ends.
  int? _next(int from, int step) {
    final options = widget.options;
    final n = options.length;
    for (var k = 1; k <= n; k++) {
      final i = (from + step * k) % n;
      if (widget.isEnabled(options[i])) return i;
    }
    return null;
  }

  // The pointer left the list, with the chosen option as the open place:
  // the place goes back to it, lit as the pointer's (the keys, moved last,
  // keep theirs).
  void _pointerLeft(PointerExitEvent _) {
    final byPointer = _own
        ? _ownByPointer
        : RawSurfaceFocus.maybeOf(context)?.byPointer;
    final chosen = _chosen;
    if (!mounted || byPointer?.value != true || chosen < 0) return;
    if (chosen < _nodes.length) _nodes[chosen].requestFocus();
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    if (isShortcutHeld) return KeyEventResult.ignored;
    final options = widget.options;
    final n = options.length;
    if (n == 0) return KeyEventResult.ignored;
    final from = _nodes.indexWhere((n) => n.hasPrimaryFocus);
    final key = event.logicalKey;
    int? to;
    // None lit: on from the chosen option, when it is the unlit place.
    final chosen = widget.value == null ? -1 : options.indexOf(widget.value!);
    final at = from >= 0
        ? from
        : widget.openPlace == RawSelectOpenPlace.chosenNotHighlighted
        ? chosen
        : -1;
    if (key == LogicalKeyboardKey.arrowDown) {
      to = at < 0 ? _start(1) : _next(at, 1);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      to = at < 0 ? _start(-1) : _next(at, -1);
    } else if (key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.pageUp) {
      final by = key == LogicalKeyboardKey.pageDown ? 1 : -1;
      final page = pageOfRows([
        for (final node in _nodes) node.context?.findRenderObject(),
      ]);
      to = at < 0
          ? _start(by)
          : rowAPageOn(
              at,
              by * page,
              count: n,
              isEnabled: (i) => widget.isEnabled(options[i]),
            );
    } else if (key == LogicalKeyboardKey.home) {
      to = _next(-1, 1);
    } else if (key == LogicalKeyboardKey.end) {
      to = _next(n, -1);
    } else {
      final letter = RawTypedLetters.letterOf(event);
      if (letter == null) return KeyEventResult.ignored;
      to = _letters.next(letter, [
        for (final option in options)
          widget.isEnabled(option) ? widget.labelOf(option) : null,
      ], from);
    }
    if (to != null && to != from) _focus(to, from);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    _sync();
    final value = widget.value;
    Widget list = Focus(
      focusNode: _surface,
      canRequestFocus: _own,
      skipTraversal: true,
      includeSemantics: false,
      // The keys moved: the place they hold is lit as theirs.
      onKeyEvent: (node, event) {
        if (event is! KeyUpEvent) {
          (_own ? _ownByPointer : RawSurfaceFocus.maybeOf(context)?.byPointer)
                  ?.value =
              false;
        }
        return _key(node, event);
      },
      child: SingleChildScrollView(
        padding: widget.padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: widget.spacing,
          children: [
            for (final (i, option) in widget.options.indexed)
              RawMenuRow(
                focusNode: _nodes[i],
                autofocus: i == _first,
                highlightFollowsPointer: widget.highlightFollowsPointer,
                mouseCursor: widget.mouseCursor,
                onPressed: widget.isEnabled(option)
                    ? () => widget.onChosen(option)
                    : null,
                selected: option == value,
                semanticSelected: option == value,
                semanticLabel: widget.labelOf(option),
                builder: (context, states) =>
                    widget.optionBuilder(context, option, states),
              ),
          ],
        ),
      ),
    );
    if (widget.openPlace == RawSelectOpenPlace.chosen) {
      list = MouseRegion(opaque: false, onExit: _pointerLeft, child: list);
    }
    // The pointer moved: the place is lit as its own again, not the keys'.
    void pointer(PointerEvent _) =>
        (_own ? _ownByPointer : RawSurfaceFocus.maybeOf(context)?.byPointer)
                ?.value =
            true;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: pointer,
      onPointerMove: pointer,
      onPointerDown: pointer,
      child: _own
          ? RawSurfaceFocus(
              focusSurface: _surface.requestFocus,
              byPointer: _ownByPointer,
              onKey: _ownOnKey,
              openedBy: widget.openedBy,
              child: list,
            )
          : list,
    );
  }
}
