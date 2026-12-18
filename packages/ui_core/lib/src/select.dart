/// A select, headless: a field that opens a list of fixed choices, one of them
/// the value. The design system paints the field, each option and where the
/// list appears (a popover under the field, a sheet, a dialog, a wheel); the
/// select moves the keyboard focus, takes a choice and gives the focus back.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'anchored_overlay.dart';
import 'combobox.dart' show RawOptionBuilder;
import 'form_field.dart' show RawForm, RawFormField;
import 'internal/menu_items.dart';
import 'internal/route_requests.dart';
import 'internal/surface_focus.dart';
import 'motion.dart' show RawMotion, RawMotionPolicy;
import 'open_request.dart';
import 'pressable.dart' show RawButton;

/// A [RawSelect]'s field, as [RawSelect.fieldBuilder] gets it.
///
/// The design system paints a pressable (a [RawButton]) that [toggle] presses
/// and that takes [focusNode], says the choice ([label]) and, to a screen
/// reader, that it is expanded ([isOpen]) and its value ([label]).
///
/// {@category Forms & fields}
@immutable
class RawSelectField<T extends Object> {
  /// The field's state; the select makes it.
  const RawSelectField({
    required this.value,
    required this.label,
    required this.isOpen,
    required this.focusNode,
    required this.toggle,
  });

  /// The chosen option; null when none is.
  final T? value;

  /// The chosen option's label ([RawSelect.displayStringForOption]); null when
  /// none is chosen, where the design system shows its placeholder.
  final String? label;

  /// Whether the list is open: the field's expanded state, a chevron's
  /// turn.
  final bool isOpen;

  /// The field's focus: give it to the pressable. The list gives the focus
  /// back here as it closes, and a failed [RawForm] submit moves it here.
  final FocusNode focusNode;

  /// Opens the list, or closes it when it is open: the field's press. Null
  /// while the select is disabled ([RawSelect.onChanged] null or no
  /// [RawSelect.options]), which a [RawButton] shows as disabled.
  final VoidCallback? toggle;

  /// Whether the select takes a choice.
  bool get enabled => toggle != null;
}

/// Paints a [RawSelect]'s field.
///
/// {@category Forms & fields}
typedef RawSelectFieldBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawSelectField<T> field,
);

/// A [RawSelect]'s list, as a presentation gets it: the options, the value, a
/// ready list of them ([buildList]) and [choose] for a control of the design
/// system's own (a wheel's settle, a grid of swatches).
///
/// {@category Forms & fields}
@immutable
class RawSelectMenu<T extends Object> {
  /// The list's state; the select makes it.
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

  /// The choices, in order.
  final List<T> options;

  /// The chosen option; null when none is.
  final T? value;

  /// Takes `option` as the choice: closes the list (asking
  /// [RawSelect.onOpenChangeRequested] or the route's own, with
  /// [RawOpenChangeReason.itemPress]) and tells [RawSelect.onChanged].
  final ValueChanged<T> choose;

  /// Closes the list unchanged.
  final VoidCallback close;

  /// The options' rows, each painted by [RawSelect.optionBuilder], in a column
  /// that scrolls, `spacing` between them and `padding` round them inside the
  /// scroll (a card's room that scrolls with its rows). Opened from the
  /// keyboard or by a screen reader, the chosen option (else the first enabled
  /// one) takes the focus as it mounts; opened by a pointer, the list holds the
  /// keyboard focus with none highlighted, and the first Down or Up goes to the
  /// chosen option (else the first or last enabled one). Up and Down move it
  /// round the ends past disabled options, Home and End go to the first and
  /// last, typed letters go to the option they start, and Enter, Space or a
  /// press chooses.
  final Widget Function(
    BuildContext context, {
    EdgeInsetsGeometry padding,
    double spacing,
  })
  buildList;

  /// Whether an option can be chosen ([RawSelect.isOptionEnabled]).
  final bool Function(T option) isOptionEnabled;

  /// An option's label ([RawSelect.displayStringForOption]).
  final String Function(T option) displayStringForOption;

  /// What a screen reader calls the list ([RawSelect.semanticLabel]): a
  /// route's `semanticLabel`.
  final String? semanticLabel;

  /// [RawSelect.onOpenChangeRequested], for a route of ui_core's
  /// (`RawBottomSheetRoute`, `RawModalRoute`) to ask before a person
  /// closes it: pass it as the route's `onOpenChangeRequested`.
  final RawOpenChangeRequestCallback? onOpenChangeRequested;
}

/// Paints a [RawSelect]'s popover round its list: a surface round
/// `menu.buildList(context)`, sized within [RawPopoverInfo.maxSize].
///
/// {@category Forms & fields}
typedef RawSelectSurfaceBuilder<T extends Object> = Widget Function(
  BuildContext context,
  RawPopoverInfo info,
  RawSelectMenu<T> menu,
);

/// Builds the route a [RawSelect]'s list shows in: a sheet, a dialog, a
/// wheel's panel.
///
/// {@category Forms & fields}
typedef RawSelectRouteBuilder<T extends Object> = Route<Object?> Function(
  BuildContext context,
  RawSelectMenu<T> menu,
);

/// Where a [RawSelect]'s list appears: the design system's choice.
///
/// [RawSelectPresentation.popover] shows it in a [RawPopover] under the field,
/// as a desktop's select and Material's `DropdownMenu` do;
/// [RawSelectPresentation.route] in a route the design system builds (a bottom
/// sheet, as a phone's select; a dialog; a wheel), as Material's
/// `DropdownButton` shows its menu in a route.
///
/// {@category Forms & fields}
sealed class RawSelectPresentation<T extends Object> {
  const RawSelectPresentation._();

  /// The list in a [RawPopover] under the field, [surfaceBuilder] painting
  /// the surface round it; [placement], [positionDelegate], [motion],
  /// [useRootOverlay] and [consumeOutsideTaps] are the popover's.
  const factory RawSelectPresentation.popover({
    RawSelectSurfaceBuilder<T>? surfaceBuilder,
    RawPopoverPlacement placement,
    RawPopoverPositionDelegate? positionDelegate,
    RawMotion? motion,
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

  /// The list in the route [builder] returns, pushed on the field's
  /// navigator, or with [useRootNavigator] on the root one; it holds
  /// `menu.buildList(context)` or a control of its own that calls
  /// `menu.choose`.
  const factory RawSelectPresentation.route(
    RawSelectRouteBuilder<T> builder, {
    bool useRootNavigator,
  }) = RawSelectRoute<T>;
}

/// Where the place (the option the arrow keys go on from, which the design
/// system highlights) starts in a [RawSelect]'s list the pointer opened:
/// [RawSelect.pointerOpenPlace]. Opened from the keyboard or by a screen
/// reader, the chosen option (else the first enabled one) has the focus
/// whatever this says.
///
/// {@category Forms & fields}
enum RawSelectOpenPlace {
  /// None: no option highlighted, the list holding the keyboard focus; the
  /// first Down or Up lands on the chosen option (else the first or last
  /// enabled one).
  none,

  /// The chosen option, not highlighted (a design that shows the chosen
  /// option as chosen, not as the place): the first Down or Up steps on from
  /// it.
  chosenNotHighlighted,

  /// The chosen option, highlighted as the pointer's place
  /// ([WidgetState.hovered]) until the pointer or the keyboard focus moves, as
  /// a native select's list opens on it, and as the pointer leaves the list;
  /// the arrows step on from it. A list a screen reader or the app opened (no
  /// key) highlights it so too, the focus on it.
  chosen;

  /// The old name of [chosenNotHighlighted].
  @Deprecated('Use chosenNotHighlighted. This was renamed in ui_core 3.1.0.')
  static const RawSelectOpenPlace unlitChosen = chosenNotHighlighted;
}

/// [RawSelectPresentation.popover]: the list in a popover under the field.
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

  /// Paints the surface round the list; null shows the bare list.
  final RawSelectSurfaceBuilder<T>? surfaceBuilder;

  /// Where it goes: under the field, as wide as it, by default
  /// ([RawPopover.placement]).
  final RawPopoverPlacement placement;

  /// Places it where the design system says ([RawPopover.positionDelegate]):
  /// over the field, the chosen option on it, as a classic desktop's pop-up
  /// does.
  final RawPopoverPositionDelegate? positionDelegate;

  /// How the popover comes and goes ([RawPopover.motion]): a spring
  /// ([RawMotion.spring]); a timed token or [RawMotion.none] runs as
  /// [RawMotionPolicy.springOf] gives it. Null: `RawMotion.spring(dampingRatio:
  /// 1, stiffness: 1400)`, or the deprecated [dampingRatio] and [stiffness]
  /// when given.
  final RawMotion? motion;

  /// The presence spring's damping ratio ([RawPopover.dampingRatio]).
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double dampingRatio;

  /// The presence spring's stiffness ([RawPopover.stiffness]).
  /// Deprecated: [motion] holds it.
  @Deprecated(
    'Use motion: RawMotion.spring(dampingRatio: ..., stiffness: ...). This was deprecated in ui_core 3.1.0.',
  )
  final double stiffness;

  RawMotion get _token =>
      motion ??
      RawMotion.spring(dampingRatio: dampingRatio, stiffness: stiffness);

  /// Whether it shows in the root overlay ([RawPopover.useRootOverlay]).
  final bool useRootOverlay;

  /// Whether a tap outside that closes it goes no further
  /// ([RawPopover.consumeOutsideTaps]), as a menu on a route's barrier.
  final bool consumeOutsideTaps;
}

/// [RawSelectPresentation.route]: the list in a route the design system builds.
///
/// {@category Forms & fields}
final class RawSelectRoute<T extends Object> extends RawSelectPresentation<T> {
  /// The list in the route [builder] returns.
  const RawSelectRoute(this.builder, {this.useRootNavigator = false})
    : super._();

  /// Whether the route goes on the root navigator, over a nested one's
  /// shell (a tab's navigator), as `showModalBottomSheet`'s
  /// `useRootNavigator` puts it; the field's own navigator by default.
  final bool useRootNavigator;

  /// Builds the route.
  final RawSelectRouteBuilder<T> builder;
}

/// A select, headless: a field that opens a list of fixed [options], one
/// of them the [value], which [onChanged] is told a new choice of.
/// Material's `DropdownMenu` and `DropdownButton`, with no paint.
///
/// ## Anatomy
///
/// The field, which [fieldBuilder] paints from a [RawSelectField]: a pressable
/// that toggles the list, says the choice and takes the focus. The list, whose
/// rows [optionBuilder] paints, shown where [presentation] says: under the
/// field in a popover (the default), or in a route the design system builds (a
/// sheet, a dialog, a wheel).
///
/// ## States
///
/// Each row is painted with [WidgetState.selected] when it is the value,
/// [WidgetState.disabled] when [isOptionEnabled] refuses it, and the
/// highlighted row [WidgetState.focused] (from the keyboard) or
/// [WidgetState.hovered] (under the pointer, with [highlightFollowsPointer]).
/// The field is disabled while [onChanged] is null or there are no options.
///
/// ## Keyboard
///
/// On the field, Enter or Space opens the list (the pressable's press), and in
/// a popover Down or Up opens it too. In the list, the chosen option has the
/// focus as it opens from the keyboard or a screen reader; a list the pointer
/// opened starts at [pointerOpenPlace]: by default none highlighted, the first
/// Down or Up going to the chosen option. Down and Up move the focus, round the
/// ends, past disabled options; Home and End go to the first and last; typed
/// letters go to the next option they start, the same letter stepping on, a run
/// of letters spelling the start (a run that spells nothing starts over from
/// its last letter); Enter or Space chooses and closes; Escape closes
/// unchanged. The focus comes back to the field.
///
/// ## Screen reader
///
/// The design system gives its field `expanded: field.isOpen` and
/// `semanticValue: field.label` (a [RawButton] does), so it is heard as a
/// button, collapsed or expanded, with the choice as its value. Each row is
/// heard as a button with its label ([displayStringForOption]), selected or
/// not; the popover's surface is named [semanticLabel].
///
/// In a form, wrap it in a [RawFormField] and give the field's
/// [focusNode] to both: a failed submit focuses it, and an error the
/// server sent comes through `RawFormField.forceErrorText`.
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
  /// A select of [options], [value] chosen.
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

  /// The choices, in order.
  final List<T> options;

  /// The chosen option, one of [options]; null when none is.
  final T? value;

  /// Told the option a person chose; null disables the select.
  final ValueChanged<T>? onChanged;

  /// Paints the field.
  final RawSelectFieldBuilder<T> fieldBuilder;

  /// Paints an option's row for its states.
  final RawOptionBuilder<T> optionBuilder;

  /// An option's label: what the field says, what a screen reader hears and
  /// what typed letters match. By default its `toString()`.
  final String Function(T option) displayStringForOption;

  /// Whether an option can be chosen; null: every one.
  final bool Function(T option)? isOptionEnabled;

  /// Where the list appears; null: a popover under the field
  /// ([RawSelectPresentation.popover]).
  final RawSelectPresentation<T>? presentation;

  /// What a screen reader calls the list.
  final String? semanticLabel;

  /// The field's focus; null: its own.
  final FocusNode? focusNode;

  /// Whether the pointer over a row moves the keyboard focus there, so one row
  /// is highlighted, in a popover.
  final bool highlightFollowsPointer;

  /// Where the place (the option the arrow keys go on from, which the design
  /// system highlights) starts in a list the pointer opened: none, the first
  /// Down or Up landing on the chosen option (the default); the chosen option
  /// not highlighted, the first Down or Up stepping on from it; or the chosen
  /// option, highlighted as the pointer's place, as a native select's list
  /// opens. See [RawSelectOpenPlace].
  final RawSelectOpenPlace pointerOpenPlace;

  /// The cursor over an option's row; null: [RawButton]'s.
  final MouseCursor? mouseCursor;

  /// Asked before a person opens the list ([RawOpenChangeReason.anchor])
  /// or closes the popover (with what asked, as [RawPopover]'s); false
  /// refuses. A route's close asks the route's own: pass
  /// [RawSelectMenu.onOpenChangeRequested] to it. Null, the default:
  /// nothing is asked.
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
        }) => _RawSelectList<T>(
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
        ),
  );

  // The look's field; with [arrowsOpen], Down and Up on it open the list.
  Widget _field(
    BuildContext context, {
    required bool isOpen,
    required VoidCallback? toggle,
    bool arrowsOpen = false,
  }) {
    final value = widget.value;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (node, event) {
        if (!arrowsOpen || toggle == null || isOpen || event is! KeyDownEvent) {
          return KeyEventResult.ignored;
        }
        final key = event.logicalKey;
        if (key != LogicalKeyboardKey.arrowDown &&
            key != LogicalKeyboardKey.arrowUp) {
          return KeyEventResult.ignored;
        }
        toggle();
        return KeyEventResult.handled;
      },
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
    useRootOverlay: p.useRootOverlay,
    consumeOutsideTaps: p.consumeOutsideTaps,
    semanticLabel: widget.semanticLabel,
    onOpenChangeRequested: widget.onOpenChangeRequested,
    anchorBuilder: (context, anchor) => _field(
      context,
      arrowsOpen: true,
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

// Typed letters go to the next option an option's words start with, round
// past the end, so the same letter steps through the options it starts;
// letters typed in a run (each within [_run] of the last) spell the start.
class _RawSelectListState<T extends Object> extends State<_RawSelectList<T>> {
  final List<FocusNode> _nodes = [];
  String _typed = '';
  Timer? _pause;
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

  static const Duration _run = Duration(milliseconds: 700);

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
    _pause?.cancel();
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

  // The letter a key types, lower case; null for a key that types none (a
  // space presses the option) or one held with Ctrl, Alt or Cmd.
  static String? _letter(KeyEvent event) {
    final c = event.character;
    if (c == null || c.trim().isEmpty || c.codeUnitAt(0) < 0x20) return null;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isAltPressed || keys.isMetaPressed) {
      return null;
    }
    return c.toLowerCase();
  }

  // The option [typed] goes to from [from]: the next one it starts, the same
  // letter again stepping on rather than spelling.
  int? _typedTo(String typed, int from) {
    final options = widget.options;
    final n = options.length;
    final letter = typed[typed.length - 1];
    final query = typed.split('').every((c) => c == letter) ? letter : typed;
    final start = from < 0 ? 0 : from + (query.length == 1 ? 1 : 0);
    for (var k = 0; k < n; k++) {
      final i = (start + k) % n;
      final option = options[i];
      if (widget.isEnabled(option) &&
          widget.labelOf(option).toLowerCase().startsWith(query)) {
        return i;
      }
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
    } else if (key == LogicalKeyboardKey.home) {
      to = _next(-1, 1);
    } else if (key == LogicalKeyboardKey.end) {
      to = _next(n, -1);
    } else {
      final letter = _letter(event);
      if (letter == null) return KeyEventResult.ignored;
      _typed += letter;
      _pause?.cancel();
      _pause = Timer(_run, () => _typed = '');
      to = _typedTo(_typed, from);
      // A run that spells nothing starts over from this letter.
      if (to == null && _typed.length > 1) {
        _typed = letter;
        to = _typedTo(letter, from);
      }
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
    if (!_own) return list;
    void pointer(PointerEvent _) => _ownByPointer.value = true;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerHover: pointer,
      onPointerMove: pointer,
      onPointerDown: pointer,
      child: RawSurfaceFocus(
        focusSurface: _surface.requestFocus,
        byPointer: _ownByPointer,
        onKey: _ownOnKey,
        openedBy: widget.openedBy,
        child: list,
      ),
    );
  }
}
