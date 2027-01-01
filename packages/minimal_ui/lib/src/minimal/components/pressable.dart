import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../helpers/kit_paint.dart';
import '../helpers/press_feedback.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';

/// Makes your own widget work as a control: it can be pressed, has the focus
/// and is read by a screen reader.
///
/// Give it a [child], or a [builder] that draws the control for its states. Set
/// [enabled] to false to disable it; with only [onPressed] null it isn't a
/// control at all. It is a button unless [link], [toggled] or [checked] say
/// otherwise.
///
/// ```dart
/// MinimalPressable(onPressed: open, shape: t.shapes.medium, child: tile)
/// ```
class MinimalPressable extends StatefulWidget {
  /// Makes [child], or what [builder] returns, a control.
  const MinimalPressable({
    super.key,
    this.child,
    this.builder,
    this.onPressed,
    this.enabled = true,
    this.behavior = HitTestBehavior.opaque,
    this.radius,
    this.shape,
    this.style,
    this.semanticLabel,
    this.selected,
    this.toggled,
    this.checked,
    this.mixed = false,
    this.inMutuallyExclusiveGroup = false,
    this.link = false,
    this.focusable = true,
    this.focusInside,
    this.focusNode,
    this.autofocus = false,
    this.backgroundColor,
    this.foregroundColor,
    this.outset,
    this.tapTarget = true,
    this.tapAlignment,
    this.invalid = false,
    this.hovers = true,
  }) : assert(
         (child == null) != (builder == null),
         'a pressable takes a child or a builder, one of them',
       );

  /// What it shows, the same in every state.
  final Widget? child;

  /// Builds what it shows for its states, in place of [child].
  final Widget Function(BuildContext context, Set<WidgetState> states)? builder;

  /// Called when pressed. When null, and [enabled] is true, it is no control
  /// and only shows its child.
  final VoidCallback? onPressed;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the empty places of [child] can be pressed too, as in a
  /// [GestureDetector].
  final HitTestBehavior behavior;

  /// The corner radius of the highlight and the focus ring; when null, [shape].
  final double? radius;

  /// The shape of the highlight and the focus ring. It wins over [radius]; when
  /// both are null it is that of a button.
  final OutlinedBorder? shape;

  /// The style of the highlight: only `overlayColor`, `shape`, `borderRadius`,
  /// `corners` and `tapTargetSize` are used. Its shape wins over [shape].
  final MinimalStyle? style;

  /// The name for a screen reader, when the child has no text.
  final String? semanticLabel;

  /// Whether it is the current one of several, such as a tab; null when it
  /// isn't one of several.
  final bool? selected;

  /// Whether a switch is on; null when it isn't a switch.
  final bool? toggled;

  /// Whether a checkbox or a radio is checked; null when it isn't one.
  final bool? checked;

  /// Whether a checkbox is partly checked, as for "Select all" with some
  /// selected. Leave [checked] false.
  final bool mixed;

  /// Whether [checked] belongs to a radio, where only one can be checked.
  final bool inMutuallyExclusiveGroup;

  /// Whether it is a link, not a button.
  final bool link;

  /// Whether the Tab key reaches it. False for one tab or segment of several,
  /// where the whole row is one stop.
  final bool focusable;

  /// Whether the focus ring is drawn inside the edge, for something that
  /// reaches the edge of the screen or is cut off there. When null, only with a
  /// [radius] of 0.
  final bool? focusInside;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// The control's own background, from which [minimalPressColor] chooses the
  /// colour of the highlight; the page's when null.
  final Color? backgroundColor;

  /// The colour of the text on [backgroundColor]; the page's when null.
  final Color? foregroundColor;

  /// Whether its value is wrong: a screen reader says so and the focus ring is
  /// red. Draw the red border yourself, for [WidgetState.error].
  final bool invalid;

  /// Whether it is highlighted under the pointer.
  final bool hovers;

  /// Whether it takes at least the minimum tap target. Set it to false for
  /// something inside a larger control.
  final bool tapTarget;

  /// Where it stands in its tap target when that is larger; in the middle when
  /// null.
  final AlignmentGeometry? tapAlignment;

  /// How far the highlight and the focus ring reach past the child. It doesn't
  /// change the layout or the tap target.
  final EdgeInsetsGeometry? outset;

  @override
  State<MinimalPressable> createState() => _MinimalPressableState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<
          Widget Function(BuildContext context, Set<WidgetState> states)
        >.has('builder', builder),
      )
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(
        EnumProperty<HitTestBehavior>(
          'behavior',
          behavior,
          defaultValue: HitTestBehavior.opaque,
        ),
      )
      ..add(DoubleProperty('radius', radius, defaultValue: null))
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('selected', selected, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('toggled', toggled, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('checked', checked, defaultValue: null))
      ..add(FlagProperty('mixed', value: mixed, ifTrue: 'mixed'))
      ..add(
        FlagProperty(
          'inMutuallyExclusiveGroup',
          value: inMutuallyExclusiveGroup,
          ifTrue: 'inMutuallyExclusiveGroup',
        ),
      )
      ..add(FlagProperty('link', value: link, ifTrue: 'link'))
      ..add(
        FlagProperty(
          'focusable',
          value: focusable,
          ifFalse: 'focusable: false',
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'focusInside',
          focusInside,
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
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        ColorProperty('backgroundColor', backgroundColor, defaultValue: null),
      )
      ..add(
        ColorProperty('foregroundColor', foregroundColor, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'tapTarget',
          value: tapTarget,
          ifFalse: 'tapTarget: false',
        ),
      )
      ..add(FlagProperty('invalid', value: invalid, ifTrue: 'invalid'))
      ..add(FlagProperty('hovers', value: hovers, ifFalse: 'hovers: false'))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'tapAlignment',
          tapAlignment,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'outset',
          outset,
          defaultValue: null,
        ),
      );
  }
}

class _MinimalPressableState extends State<MinimalPressable> {
  // Focus shows as ui_core's parts show it: after a key, not after a
  // click (on the web, a click that focuses through semantics too).
  late final RawFocusShown _shown = RawFocusShown((shown) {
    if (mounted) setState(() => _focus = shown);
  });

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  bool _down = false;
  bool _hover = false;
  bool _focus = false;

  void _press() => widget.onPressed?.call();

  void _setDown(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    // Nothing wired and nothing disabled: not a control, so no wash, no
    // focus stop and no tap target.
    final enabled = widget.enabled && widget.onPressed != null;
    final states = minimalStates(
      enabled: enabled,
      pressed: enabled && _down,
      hovered: enabled && _hover,
      focused: enabled && _focus,
      selected:
          (widget.selected ?? false) ||
          (widget.toggled ?? false) ||
          (widget.checked ?? false) ||
          widget.mixed,
      error: widget.invalid,
    );
    final opener = context.dependOnInheritedWidgetOfExactType<RawOpener>();
    var child = widget.child ?? widget.builder!(context, states);
    if (opener != null) child = RawOpener(isOpen: null, child: child);
    final open = enabled
        ? RawOpener.maybeOf(context, onPressed: widget.onPressed)
        : null;
    if (widget.enabled && widget.onPressed == null) return child;
    // A destination of a navigation is a tab, and says its place after its
    // name.
    final tab = RawNavigationItem.maybeOf(context);
    if (tab != null) {
      child = Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Semantics(label: tab.label(context)),
        ],
      );
    }
    // In a menu in a browser, an item of it.
    final itemChecked = widget.checked ?? widget.toggled ?? widget.selected;
    final item = tab != null
        ? null
        : RawMenuSemantics.itemRoleOf(
            context,
            checked: itemChecked,
            isRadio:
                widget.inMutuallyExclusiveGroup ||
                widget.checked == null && widget.toggled == null,
          );
    final isItem = item != null;
    // The tap target is the outermost layer: laid out at the floor, so the
    // area a tap reaches is the box a screen reader outlines (the node
    // below spans it).
    final control = Semantics(
      container: true,
      // A switch, a checkbox or a radio is that control alone, as Flutter's
      // are; the rest are buttons, or links.
      role: item ?? (tab == null ? null : SemanticsRole.tab),
      button:
          !isItem &&
              tab == null &&
              !widget.link &&
              widget.checked == null &&
              widget.toggled == null &&
              !widget.inMutuallyExclusiveGroup
          ? true
          : null,
      link: widget.link && !isItem,
      enabled: enabled,
      // A button that looks selected while what it opens is open says that it
      // is open, and not both.
      selected: isItem || open != null && widget.selected == open
          ? null
          : widget.selected ?? tab?.selected,
      toggled: isItem ? null : widget.toggled,
      checked: isItem ? itemChecked : widget.checked,
      mixed: widget.mixed ? true : null,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup && !isItem
          ? true
          : null,
      validationResult: widget.invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      // For VoiceOver on a Mac Flutter has no mixed box: it is in the name.
      label:
          widget.mixed &&
              !kIsWeb &&
              defaultTargetPlatform == TargetPlatform.macOS
          ? [
              ?widget.semanticLabel,
              RawWidgetsLocalizations.of(context).mixedLabel,
            ].join('\n')
          : widget.semanticLabel,
      expanded: open,
      onExpand: open == false ? widget.onPressed : null,
      onCollapse: open == true ? widget.onPressed : null,
      // In a row with swipe actions, this node offers them.
      child: RawSwipeActionsSemantics(
        child: _interactionScope(
          FocusableActionDetector(
            focusNode: widget.focusNode ?? tab?.focusNode,
            autofocus: widget.autofocus,
            enabled: enabled,
            includeFocusSemantics: widget.focusable,
            // The arrow, as shadcn/ui's buttons keep it; the hand is a
            // link's.
            mouseCursor: enabled && widget.link
                ? SystemMouseCursors.click
                : SystemMouseCursors.basic,
            onFocusChange: _shown.onFocusChange,
            actions: <Type, Action<Intent>>{
              ActivateIntent: RawPressAction<ActivateIntent>(_press),
              // In a browser Enter is a button's press alone
              // (ButtonActivateIntent), as on the web: a button, a toggle
              // button or a link takes it; a checkbox or a radio keeps to
              // Space.
              if (widget.checked == null)
                ButtonActivateIntent: RawPressAction<ButtonActivateIntent>(
                  _press,
                ),
            },
            child: GestureDetector(
              behavior: widget.behavior,
              onTap: enabled ? widget.onPressed : null,
              onTapDown: enabled ? (_) => _setDown(true) : null,
              onTapUp: enabled ? (_) => _setDown(false) : null,
              onTapCancel: enabled ? () => _setDown(false) : null,
              child: MinimalPressFeedback(
                // A link stays untinted under the pointer: its underline
                // answers.
                states: widget.link || !widget.hovers
                    ? states.difference(const {WidgetState.hovered})
                    : states,
                enabled: enabled,
                pressed: enabled && _down,
                focused: _focus && enabled,
                radius: widget.radius,
                shape: widget.shape,
                style: widget.style,
                focusInside: widget.focusInside,
                backgroundColor: widget.backgroundColor,
                foregroundColor: widget.foregroundColor,
                outset: widget.outset,
                invalid: widget.invalid,
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    if (!widget.tapTarget) return control;
    return minimalInlineNode(
      context,
      RawTapTargetPadding(
        minSize: _target(context),
        alignment:
            widget.tapAlignment ??
            MinimalTapAlignment.maybeOf(context) ??
            AlignmentDirectional.center,
        // The target's own node says whether the control is enabled, not
        // only the node it merges: Flutter's contrast guideline reads a
        // node's own flags, and would hold a disabled control's dimmed words
        // to the contrast of live ones.
        child: Semantics(enabled: enabled, child: control),
      ),
    );
  }

  // A style's `tapTargetSize` raises the target past the floor, never
  // under it; null keeps the floor.
  Size? _target(BuildContext context) =>
      minimalRaisedTarget(context, widget.style?.tapTargetSize);

  Widget _interactionScope(Widget child) => MouseRegion(
    // A pointer can hover even when touch was the last input. Keyboard
    // highlight mode only controls the focus outline.
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: widget.focusable ? child : ExcludeFocus(child: child),
  );
}
