/// How a control answers a pointer, a finger and the keyboard.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'internal/flutter/ink.dart'
    show
        InkLayer,
        InkResponse,
        InkRipple,
        InkSparkle,
        InteractiveInkFeatureFactory,
        NoSplash,
        RectCallback;
import 'internal/tokens/behavior.g.dart' show ExpressiveHostBehavior;
import 'elevation.dart';
import 'parts/focus_ring.dart';
import 'parts/group_tap_target.dart';
import 'parts/style_side.dart';
import 'parts/squeeze_limit.dart';
import 'parts/width_probe.dart';
import 'parts/corners.dart';
import 'parts/part_style.dart';
import 'motion.dart';
import 'shape.dart';
import 'theme.dart';
import 'parts/style_layers.dart';

/// The shapes of a control in each state. Pressed counts most, then selected,
/// focused and hovered.
@immutable
class ExpressivePressShapes with Diagnosticable {
  /// The shape [shape], with others for some of the states.
  const ExpressivePressShapes({
    required this.shape,
    this.pressed,
    this.selected,
    this.focused,
    this.hovered,
  });

  /// The same shape in every state.
  const ExpressivePressShapes.all(this.shape)
    : pressed = null,
      selected = null,
      focused = null,
      hovered = null;

  /// The usual shape.
  final OutlinedBorder shape;

  /// The shape while pressed; [shape] when null.
  final OutlinedBorder? pressed;

  /// The shape while selected; [shape] when null.
  final OutlinedBorder? selected;

  /// The shape while it has the keyboard's focus; [shape] when null.
  final OutlinedBorder? focused;

  /// The shape while hovered; [shape] when null.
  final OutlinedBorder? hovered;

  /// The shape for these states.
  OutlinedBorder resolve({
    required bool pressed,
    bool selected = false,
    bool focused = false,
    bool hovered = false,
  }) {
    if (pressed && this.pressed != null) return this.pressed!;
    if (selected && this.selected != null) return this.selected!;
    if (focused && this.focused != null) return this.focused!;
    if (hovered && this.hovered != null) return this.hovered!;
    return shape;
  }

  @override
  bool operator ==(Object other) =>
      other is ExpressivePressShapes &&
      other.shape == shape &&
      other.pressed == pressed &&
      other.selected == selected &&
      other.focused == focused &&
      other.hovered == hovered;

  @override
  int get hashCode => Object.hash(shape, pressed, selected, focused, hovered);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(
        DiagnosticsProperty<OutlinedBorder?>(
          'pressed',
          pressed,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder?>(
          'selected',
          selected,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder?>(
          'focused',
          focused,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder?>(
          'hovered',
          hovered,
          defaultValue: null,
        ),
      );
  }
}

/// What a control is for a screen reader.
enum ExpressivePressRole {
  /// A button.
  button,

  /// A button that is on or off.
  toggle,

  /// A tab.
  tab,

  /// A checkbox.
  checkbox,

  /// A radio button.
  radio,

  /// A link.
  link,

  /// Nothing: the component says itself what it is.
  none,
}

/// A surface that can be pressed, for making a control of your own.
///
/// It changes its shape and colour in each state, takes the focus, works with
/// the keyboard and has a tap target that is large enough. It is disabled when
/// [onPressed] and [onLongPress] are both null.
class ExpressivePressable extends StatefulWidget {
  /// A surface around [child] that can be pressed.
  const ExpressivePressable({
    required this.shapes,
    required this.motion,
    required this.color,
    required this.contentColor,
    required this.child,
    this.style,
    this.componentStyle,
    this.onPressed,
    this.onLongPress,
    this.onPressedChanged,
    this.busy = false,
    this.selected = false,
    this.dragged = false,
    this.error = false,
    this.role = ExpressivePressRole.button,
    this.semanticsRole,
    this.expanded,
    this.semanticLabel,
    this.tooltip,
    this.side = BorderSide.none,
    this.elevation = ExpressiveStateElevation.none,
    this.elevationMotion = ExpressiveMotionKey.defaultEffects,
    this.tonalElevation = ExpressiveElevationLevel.level0,
    this.colorMotion = ExpressiveMotionKey.fastEffects,
    this.bounded = true,
    this.rippleRadius,
    this.rippleRect,
    this.minimumInteractiveSize = true,
    this.tapTargetAlignment = AlignmentDirectional.center,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.mouseCursor,
    this.stateLayers = true,
    this.focusRect,
    this.focusShape,
    this.focusInward = false,
    this.focusRing = true,
    this.focusTarget,
    this.outerCorners = ExpressiveOuterCorners.all,
    super.key,
  }) : assert(
         focusTarget == null || (focusNode == null && !autofocus),
         'The focus target takes the focus: give it the node.',
       );

  /// Its style, over [componentStyle].
  ///
  /// Doesn't use `padding` and `textStyle`. Also uses `mouseCursor` and
  /// `tapTargetSize`.
  final ExpressiveComponentThemeData? style;

  /// The style from the theme.
  final ExpressiveComponentThemeData? componentStyle;

  /// The shape in each state.
  final ExpressivePressShapes shapes;

  /// The corners that a style's `corners` change.
  final ExpressiveOuterCorners outerCorners;

  /// How the shape moves.
  final ExpressiveMotionKey motion;

  /// The background colour.
  final Color color;

  /// The colour of the text and icons, and of the effect on a press.
  final Color contentColor;

  /// The content.
  final Widget child;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Called on a long press.
  final VoidCallback? onLongPress;

  /// Called when a press starts and when it ends.
  final ValueChanged<bool>? onPressedChanged;

  /// Whether it is waiting. It then can't be pressed, but keeps its focus and
  /// looks as before.
  final bool busy;

  /// Whether it is selected.
  final bool selected;

  /// Whether it is being dragged.
  final bool dragged;

  /// Whether its value is wrong, for a style that depends on it.
  final bool error;

  /// What it is for a screen reader.
  final ExpressivePressRole role;

  /// A role for a screen reader besides [role], such as [SemanticsRole.tab].
  final SemanticsRole? semanticsRole;

  /// Whether what it opens is open; null when it opens nothing.
  final bool? expanded;

  /// The name for a screen reader, in place of the text in it.
  final String? semanticLabel;

  /// The text of its tooltip. A screen reader takes it as the name when there
  /// is no [semanticLabel].
  final String? tooltip;

  /// The border.
  final BorderSide side;

  /// The height of the shadow in each state.
  final ExpressiveStateElevation elevation;

  /// How the shadow moves.
  final ExpressiveMotionKey elevationMotion;

  /// How strongly it is tinted. It counts only for the `surface` colour.
  final ExpressiveElevationLevel tonalElevation;

  /// How a change of colour is animated; null changes it at once.
  final ExpressiveMotionKey? colorMotion;

  /// Whether the effect of a press stays within the shape. When false, it is a
  /// circle of [rippleRadius] around the middle, as around a checkbox.
  final bool bounded;

  /// The radius of that circle, when not [bounded].
  final double? rippleRadius;

  /// The area that the circle is around, when not [bounded]; all of it when
  /// null.
  final Rect Function(Size size)? rippleRect;

  /// Whether it keeps a tap target that is large enough when it is smaller than
  /// that.
  final bool minimumInteractiveSize;

  /// Where it is within its tap target.
  final AlignmentGeometry tapTargetAlignment;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The controller of its states.
  final WidgetStatesController? statesController;

  /// The mouse cursor; a hand when null, while it can be pressed.
  final MouseCursor? mouseCursor;

  /// Whether hover, focus, drag and press show on it. The focus ring always
  /// does.
  final bool stateLayers;

  /// The area that the focus ring is around; all of it when null.
  final Rect Function(Size size)? focusRect;

  /// The shape of the focus ring; its own when null.
  final OutlinedBorder? focusShape;

  /// Whether the focus ring is inside it, for rows without space between them.
  final bool focusInward;

  /// Whether to show the focus ring.
  final bool focusRing;

  /// A widget that takes the focus in its place, such as a `RawRadio`. It
  /// should draw nothing. [focusNode] and [autofocus] are then not used.
  final Widget? focusTarget;

  @override
  State<ExpressivePressable> createState() => _ExpressivePressableState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'componentStyle',
          componentStyle,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<ExpressivePressShapes>('shapes', shapes))
      ..add(
        DiagnosticsProperty<ExpressiveOuterCorners>(
          'outerCorners',
          outerCorners,
          defaultValue: ExpressiveOuterCorners.all,
        ),
      )
      ..add(EnumProperty<ExpressiveMotionKey>('motion', motion))
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('contentColor', contentColor))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onLongPress', onLongPress))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>?>.has(
          'onPressedChanged',
          onPressedChanged,
        ),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('dragged', value: dragged, ifTrue: 'dragged'))
      ..add(FlagProperty('error', value: error, ifTrue: 'error'))
      ..add(
        EnumProperty<ExpressivePressRole>(
          'role',
          role,
          defaultValue: ExpressivePressRole.button,
        ),
      )
      ..add(
        DiagnosticsProperty<SemanticsRole?>(
          'semanticsRole',
          semanticsRole,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<bool?>('expanded', expanded, defaultValue: null),
      )
      ..add(StringProperty('tooltip', tooltip, defaultValue: null))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'side',
          side,
          defaultValue: BorderSide.none,
        ),
      )
      ..add(
        DiagnosticsProperty<ExpressiveStateElevation>(
          'elevation',
          elevation,
          defaultValue: ExpressiveStateElevation.none,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMotionKey>(
          'elevationMotion',
          elevationMotion,
          defaultValue: ExpressiveMotionKey.defaultEffects,
        ),
      )
      ..add(
        EnumProperty<ExpressiveElevationLevel>(
          'tonalElevation',
          tonalElevation,
          defaultValue: ExpressiveElevationLevel.level0,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMotionKey>(
          'colorMotion',
          colorMotion,
          defaultValue: ExpressiveMotionKey.fastEffects,
        ),
      )
      ..add(DiagnosticsProperty<bool>('bounded', bounded, defaultValue: true))
      ..add(DoubleProperty('rippleRadius', rippleRadius, defaultValue: null))
      ..add(
        ObjectFlagProperty<Rect Function(Size size)?>.has(
          'rippleRect',
          rippleRect,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'minimumInteractiveSize',
          minimumInteractiveSize,
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'tapTargetAlignment',
          tapTargetAlignment,
          defaultValue: AlignmentDirectional.center,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode?>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<WidgetStatesController?>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<MouseCursor?>(
          'mouseCursor',
          mouseCursor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>(
          'stateLayers',
          stateLayers,
          defaultValue: true,
        ),
      )
      ..add(
        ObjectFlagProperty<Rect Function(Size size)?>.has(
          'focusRect',
          focusRect,
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder?>(
          'focusShape',
          focusShape,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty('focusInward', value: focusInward, ifTrue: 'focusInward'),
      )
      ..add(
        FlagProperty('focusRing', value: focusRing, ifFalse: 'no focus ring'),
      )
      ..add(
        DiagnosticsProperty<Widget?>(
          'focusTarget',
          focusTarget,
          defaultValue: null,
        ),
      );
  }
}

class _ExpressivePressableState extends State<ExpressivePressable> {
  WidgetStatesController? _ownController;
  bool _pressed = false;

  // Whether the focus shows, as ui_core's own parts decide it: after a key,
  // not after a pointer's press.
  late final RawFocusShown _focusShown = RawFocusShown((_) {
    if (mounted) setState(() {});
  });

  bool get _keyboard => _focusShown.value;

  WidgetStatesController get _controller =>
      widget.statesController ?? (_ownController ??= WidgetStatesController());

  bool get _enabled =>
      widget.busy || widget.onPressed != null || widget.onLongPress != null;

  static void _wait() {}

  @override
  void initState() {
    super.initState();
    _controller.addListener(_statesChanged);
    _controller.update(WidgetState.disabled, !_enabled);
  }

  @override
  void didUpdateWidget(ExpressivePressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.statesController != widget.statesController) {
      (oldWidget.statesController ?? _ownController)?.removeListener(
        _statesChanged,
      );
      if (widget.statesController != null) {
        _ownController?.dispose();
        _ownController = null;
      }
      _controller.addListener(_statesChanged);
    }
    _controller.update(WidgetState.disabled, !_enabled);
    if (!_enabled) _controller.update(WidgetState.pressed, false);
  }

  @override
  void dispose() {
    _focusShown.dispose();
    _controller.removeListener(_statesChanged);
    _ownController?.dispose();
    super.dispose();
  }

  void _statesChanged() {
    _focusShown.onFocusChange(_controller.value.contains(WidgetState.focused));
    final pressed = _controller.value.contains(WidgetState.pressed);
    if (pressed != _pressed) {
      _pressed = pressed;
      widget.onPressedChanged?.call(pressed);
    }
    if (mounted) setState(() {});
  }

  Set<WidgetState> get _states => <WidgetState>{
    // Focused only while it shows.
    ..._controller.value.difference({if (!_keyboard) WidgetState.focused}),
    if (!_enabled) WidgetState.disabled,
    if (widget.selected) WidgetState.selected,
    if (widget.dragged) WidgetState.dragged,
    if (widget.error) WidgetState.error,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.expressiveTheme;
    final layers = theme.stateLayers;
    final states = _states;
    final enabled = _enabled;
    final resolved =
        (widget.componentStyle ?? const ExpressiveComponentThemeData())
            .layeredUnder(widget.style);
    final target = expressiveOutline(
      theme,
      resolved,
      states,
      widget.shapes.resolve(
        pressed: _pressed,
        selected: widget.selected,
        focused: _keyboard && states.contains(WidgetState.focused),
        hovered: states.contains(WidgetState.hovered),
      ),
      reach: widget.outerCorners,
    );

    // The focus ring fades in and out on the fast effects spring (ringT,
    // 0 to 1) rather than appearing at once.
    final ringOn =
        widget.focusRing &&
        _keyboard &&
        enabled &&
        states.contains(WidgetState.focused);

    // A style's cursor over the part's own, state by state.
    final styleCursor = resolved.mouseCursor;
    final ownCursor = widget.mouseCursor;
    final MouseCursor? cursor = styleCursor == null
        ? ownCursor
        : WidgetStateMouseCursor.resolveWith(
            (cursorStates) =>
                styleCursor.resolve(cursorStates) ??
                WidgetStateProperty.resolveAs<MouseCursor>(
                  ownCursor ?? WidgetStateMouseCursor.clickable,
                  cursorStates,
                ),
          );
    // The elevation and shadows a style gives, for the surface to draw.
    final shadowStyle =
        resolved.elevation == null &&
            resolved.shadows == null &&
            resolved.motion == null
        ? null
        : ExpressiveComponentThemeData(
            elevation: resolved.elevation,
            shadows: resolved.shadows,
            motion: resolved.motion,
          );
    final glyphs = resolved.iconColor?.resolve(states);
    final glyphSize = resolved.iconSize?.resolve(states);
    final front = resolved.foregroundBuilder;
    final behind = resolved.backgroundBuilder;
    // A style's least size holds the container too (the content under it takes
    // the same least, so a part's own drawing is unchanged).
    final sizing = expressiveSizeConstraints(
      resolved.minimumSize?.resolve(states),
      resolved.maximumSize?.resolve(states),
      resolved.fixedSize?.resolve(states),
    );
    // Centred in a style's own or most size; a least size alone leaves the
    // container as the part lays it out.
    final alignment =
        resolved.alignment ??
        (resolved.maximumSize == null && resolved.fixedSize == null
            ? null
            : Alignment.center);
    Widget face(BuildContext context) {
      Widget out = widget.child;
      if (front != null) out = front(context, states, out);
      if (glyphs != null || glyphSize != null) {
        out = IconTheme.merge(
          data: IconThemeData(color: glyphs, size: glyphSize),
          child: out,
        );
      }
      if (alignment != null) {
        out = Align(
          alignment: alignment,
          widthFactor: 1,
          heightFactor: 1,
          child: out,
        );
      }
      return out;
    }

    final outline = expressiveStyleOutline(resolved.outline, states);
    final side =
        expressiveStyleSide(resolved.side, states) ??
        widget.side.copyWith(
          color: outline,
          style: outline == null ? null : BorderStyle.solid,
        );
    Widget paint(Color color, Color content, double ringT) =>
        ExpressiveSpringShape(
          value: target,
          motion: widget.motion,
          token: resolved.motion,
          builder: (context, shape, _) {
            final outlined = shape is OutlinedBorder ? shape : target;
            final ink = _ink(
              layers,
              content,
              outlined,
              enabled,
              resolved.overlayColor,
              cursor,
            );
            final dragLayer = widget.dragged && enabled && widget.stateLayers
                ? layers.layerOf(content, const <WidgetState>{
                    WidgetState.dragged,
                  })
                : null;
            Widget surface = ExpressiveSurface(
              shape: outlined,
              side: side,
              color: color,
              contentColor: content,
              tonalElevation: widget.tonalElevation,
              shadowElevation: widget.elevation.resolve(states),
              elevationMotion: widget.elevationMotion,
              componentStyle: shadowStyle,
              states: states,
              clipBehavior: widget.bounded ? Clip.antiAlias : Clip.none,
              child: _PressableLayers(
                enabled: enabled,
                children: <Widget>[
                  if (behind != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ClipPath(
                          clipper: ShapeBorderClipper(
                            shape: outlined,
                            textDirection: Directionality.maybeOf(context),
                          ),
                          child: behind(context, states, null),
                        ),
                      ),
                    ),
                  ExpressiveStyleScope(
                    style: resolved,
                    states: states,
                    inset:
                        (resolved.outlineIn(theme, states) != null ||
                            resolved.side?.resolve(states) != null ||
                            outline != null)
                        ? outlined.copyWith(side: side).dimensions
                        : EdgeInsets.zero,
                    child: Builder(builder: face),
                  ),
                  if (dragLayer != null)
                    Positioned.fill(
                      child: IgnorePointer(child: ColoredBox(color: dragLayer)),
                    ),
                  _inkLayer(ink),
                ],
              ),
            );
            if (sizing != null) {
              surface = ConstrainedBox(constraints: sizing, child: surface);
            }
            // Always the one CustomPaint, so the ring coming and going never
            // remounts the surface (and the focus node inside it).
            return CustomPaint(
              foregroundPainter: ringT > 0
                  ? _FocusRingPainter(
                      shape: widget.focusShape ?? outlined,
                      rect: widget.focusRect,
                      inward: widget.focusInward,
                      // An inward ring is Compose's inset ring: secondary
                      // over an onSecondary halo (expressivePaintFocusRing).
                      halo: widget.focusInward
                          ? theme.colors.onSecondary.withValues(
                              alpha: theme.colors.onSecondary.a * ringT,
                            )
                          : null,
                      color: theme.colors.secondary.withValues(
                        alpha: theme.colors.secondary.a * ringT,
                      ),
                      textDirection: Directionality.maybeOf(context),
                      thickness: ExpressiveFocusRing.thickness,
                    )
                  : null,
              child: surface,
            );
          },
        );

    Widget pressable = ExpressiveSpringTween<double>(
      value: ringOn ? 1 : 0,
      motion: ExpressiveMotionKey.fastEffects,
      lerp: (a, b, t) => a + (b - a) * t,
      builder: (context, ringT, _) => widget.colorMotion == null
          ? paint(
              resolved.backgroundColor?.resolve(states) ?? widget.color,
              resolved.foregroundColor?.resolve(states) ?? widget.contentColor,
              ringT,
            )
          : ExpressiveSpringColor(
              value: resolved.backgroundColor?.resolve(states) ?? widget.color,
              motion: widget.colorMotion!,
              token: resolved.motion,
              builder: (context, color, _) => ExpressiveSpringColor(
                value:
                    resolved.foregroundColor?.resolve(states) ??
                    widget.contentColor,
                motion: widget.colorMotion!,
                token: resolved.motion,
                builder: (context, content, _) => paint(color, content, ringT),
              ),
            ),
    );

    if (widget.minimumInteractiveSize) {
      pressable = ExpressiveMinimumInteractiveSize._inGroup(
        alignment: widget.tapTargetAlignment,
        target: resolved.tapTargetSize,
        child: pressable,
      );
    }
    // Whether the parent fixed the width (a button group squishing its
    // members): content under a [ExpressiveFillProbedWidth] then fills it and centres.
    pressable = ExpressiveWidthProbe(child: pressable);
    // How far a group may squeeze an icon-only button: under the semantics,
    // so the control's own render object still owns its node.
    final squeezeLimit = ExpressiveSqueezeLimitScope.maybeOf(context);
    if (squeezeLimit != null) {
      pressable = ExpressiveSqueezeLimit(
        minWidth: squeezeLimit,
        child: pressable,
      );
    }
    final opens = enabled && !widget.busy;
    final expanded =
        widget.expanded ??
        (opens
            ? RawOpener.maybeOf(context, onPressed: widget.onPressed)
            : null);
    // A control in the content opens nothing.
    if (expanded != null) {
      pressable = RawOpener(isOpen: null, child: pressable);
    }
    final role = widget.role;
    // In a menu in a browser, an item of it.
    final checked = switch (role) {
      ExpressivePressRole.checkbox ||
      ExpressivePressRole.radio ||
      ExpressivePressRole.toggle => widget.selected,
      _ => null,
    };
    final item =
        widget.semanticsRole != null ||
            role == ExpressivePressRole.none ||
            role == ExpressivePressRole.tab
        ? null
        : RawMenuSemantics.itemRoleOf(
            context,
            checked: checked,
            isRadio: role == ExpressivePressRole.radio,
          );
    final isItem = item != null;
    return ExpressiveSemanticsGroup(
      interactive: enabled,
      child: Semantics(
        enabled: enabled,
        role: item ?? widget.semanticsRole,
        expanded: expanded,
        // TalkBack says whether it is open only where it can also change that.
        onExpand: opens && expanded == false ? widget.onPressed : null,
        onCollapse: opens && expanded == true ? widget.onPressed : null,
        button:
            !isItem &&
            (role == ExpressivePressRole.button ||
                role == ExpressivePressRole.toggle),
        selected:
            !isItem &&
                (role == ExpressivePressRole.tab ||
                    role == ExpressivePressRole.toggle)
            ? widget.selected
            : null,
        checked: isItem || role != ExpressivePressRole.toggle ? checked : null,
        inMutuallyExclusiveGroup: !isItem && role == ExpressivePressRole.radio
            ? true
            : null,
        link: !isItem && role == ExpressivePressRole.link ? true : null,
        // A tab's node holds its tap, as Flutter's tab does (an InkWell
        // round its label): the ripple's InkResponse here is a layer over
        // the content, not round it, so the tab node is what a reader takes
        // as the control, label and all.
        onTap: widget.role == ExpressivePressRole.tab && enabled
            ? (widget.busy ? _wait : widget.onPressed)
            : null,
        label: widget.semanticLabel,
        // A semanticLabel names the control alone: its tooltip, often the
        // shorter word ("Delete" by "Delete Dune"), is not said after it.
        tooltip: widget.semanticLabel == null ? widget.tooltip : null,
        child: pressable,
      ),
    );
  }

  /// Puts [ink] over the content, and past its edge when not bounded.
  Widget _inkLayer(Widget ink) {
    final overhang = _inkOverhang;
    if (overhang == 0) return Positioned.fill(child: ink);
    return Positioned(
      left: -overhang,
      top: -overhang,
      right: -overhang,
      bottom: -overhang,
      child: ink,
    );
  }

  /// How far the circle goes past the edge.
  double get _inkOverhang => widget.bounded ? 0 : widget.rippleRadius ?? 0;

  /// The shape of the circle when it isn't one; null for a circle.
  OutlinedBorder? _haloShape(OutlinedBorder? shape) {
    if (widget.bounded || shape == null || widget.rippleRadius == null) {
      return null;
    }
    final d = widget.rippleRadius! * 2;
    final square = Offset.zero & Size.square(d);
    // A round shape leaves its corner out; a square one keeps it.
    return shape
            .getOuterPath(
              square,
              textDirection: Directionality.maybeOf(context),
            )
            .contains(const Offset(1, 1))
        ? shape
        : null;
  }

  /// The effects of hover, focus and press, over the content.
  Widget _ink(
    ExpressiveStateLayers layers,
    Color content,
    OutlinedBorder shape,
    bool enabled,
    WidgetStateProperty<Color?>? customOverlay,
    MouseCursor? cursor,
  ) {
    if (!widget.stateLayers) {
      // No layer and no ripple: an explicit transparent overlay, since a
      // null one falls back to the host theme's hover and focus colours.
      final none = content.withValues(alpha: 0);
      return InkLayer(
        child: InkResponse(
          onTap: widget.busy ? _wait : widget.onPressed,
          onLongPress: widget.busy ? null : widget.onLongPress,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: enabled && widget.focusTarget == null,
          statesController: _controller,
          mouseCursor: cursor,
          containedInkWell: true,
          splashColor: none,
          splashFactory: NoSplash.splashFactory,
          highlightColor: none,
          overlayColor: WidgetStatePropertyAll<Color>(none),
          child: _focusTarget,
        ),
      );
    }
    final ripple =
        customOverlay?.resolve({..._states, WidgetState.pressed}) ??
        content.withValues(alpha: layers.pressedOpacity);
    final splash = _splashFactory(RawPlatformScope.of(context));
    // The pressed layer is the ripple itself, held while the press lasts
    // (Compose's ripple draws no separate pressed state layer). Flutter's
    // ripple holds; its sparkle (Android) fades on its own 617 ms in, so
    // there the pressed layer stays under it while the finger is down.
    final sparkles = identical(splash, InkSparkle.splashFactory);
    final overlay = WidgetStateProperty.resolveWith<Color?>(
      (states) =>
          customOverlay?.resolve(states) ??
          (states.contains(WidgetState.pressed)
              ? (sparkles ? layers.layerOf(content, states) : null)
              : layers.layerOf(content, states)),
    );
    final overhang = _inkOverhang;
    final rippleRect = widget.rippleRect;
    final halo = _haloShape(shape);
    if (overhang > 0 && (rippleRect != null || halo != null)) {
      // An unbounded ripple about a part of the pressable ([rippleRect]), or about
      // its centre in a halo of the part's own corner-family shape.
      final radius = widget.rippleRadius!;
      return InkLayer(
        child: _CentredInkResponse(
          rect: (box) {
            final own = (Offset.zero & box).deflate(overhang);
            if (rippleRect != null) {
              return rippleRect(own.size).shift(own.topLeft);
            }
            return Rect.fromCircle(center: own.center, radius: radius);
          },
          onTap: widget.busy ? _wait : widget.onPressed,
          onLongPress: widget.busy ? null : widget.onLongPress,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          canRequestFocus: enabled && widget.focusTarget == null,
          statesController: _controller,
          mouseCursor: cursor,
          highlightShape: halo == null ? BoxShape.circle : BoxShape.rectangle,
          containedInkWell: halo != null,
          customBorder: halo,
          radius: radius,
          splashColor: widget.busy ? ripple.withValues(alpha: 0) : ripple,
          splashFactory: splash,
          highlightColor: content.withValues(alpha: 0),
          overlayColor: overlay,
          showsFocus: _keyboard,
          child: _focusTarget,
        ),
      );
    }
    return InkLayer(
      child: InkResponse(
        onTap: widget.busy ? _wait : widget.onPressed,
        onLongPress: widget.busy ? null : widget.onLongPress,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        canRequestFocus: enabled && widget.focusTarget == null,
        statesController: _controller,
        mouseCursor: cursor,
        customBorder: widget.bounded ? shape : null,
        containedInkWell: widget.bounded,
        highlightShape: widget.bounded ? BoxShape.rectangle : BoxShape.circle,
        radius: widget.bounded ? null : widget.rippleRadius,
        splashColor: widget.busy ? ripple.withValues(alpha: 0) : ripple,
        splashFactory: splash,
        highlightColor: content.withValues(alpha: 0),
        overlayColor: overlay,
        showsFocus: _keyboard,
        child: _focusTarget,
      ),
    );
  }

  /// The widget that takes the focus, or null.
  Widget? get _focusTarget {
    final target = widget.focusTarget;
    return target == null ? null : _InkFocusTarget(child: target);
  }
}

/// Holds the widget that takes the focus. Enter on it presses the control.
class _InkFocusTarget extends StatelessWidget {
  const _InkFocusTarget({required this.child});

  final Widget child;

  static const _keys = <ShortcutActivator, Intent>{
    SingleActivator(LogicalKeyboardKey.enter): _InkActivateIntent(),
    SingleActivator(LogicalKeyboardKey.numpadEnter): _InkActivateIntent(),
  };

  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: _keys,
    child: Actions(
      actions: <Type, Action<Intent>>{
        // This widget's context is under the ripple layer's own actions.
        _InkActivateIntent: CallbackAction<_InkActivateIntent>(
          onInvoke: (_) => Actions.maybeInvoke(context, const ActivateIntent()),
        ),
      },
      child: child,
    ),
  );
}

class _InkActivateIntent extends Intent {
  const _InkActivateIntent();
}

/// The sizes of the focus ring.
abstract final class ExpressiveFocusRing {
  /// The width of the ring.
  static const double thickness = 3;

  /// The space between a control and its ring.
  static const double offset = 2;
}

/// Draws the focus ring around [shape].
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter({
    required this.shape,
    required this.color,
    required this.textDirection,
    this.rect,
    this.thickness = ExpressiveFocusRing.thickness,
    this.inward = false,
    this.halo,
  });

  final double thickness;
  final OutlinedBorder shape;

  /// The colour of a second line, for a ring inside.
  final Color? halo;

  /// Whether the ring is inside.
  final bool inward;

  /// The area the ring is around; all of it when null.
  final Rect Function(Size size)? rect;
  final Color color;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    rect?.call(size) ?? Offset.zero & size,
    shape,
    color: color,
    thickness: thickness,
    offset: ExpressiveFocusRing.offset,
    textDirection: textDirection,
    inward: inward,
    halo: halo,
  );

  @override
  bool shouldRepaint(_FocusRingPainter old) =>
      old.inward != inward ||
      old.halo != halo ||
      old.thickness != thickness ||
      old.shape != shape ||
      old.rect != rect ||
      old.color != color ||
      old.textDirection != textDirection;
}

/// The effect of a press on [platform].
InteractiveInkFeatureFactory _splashFactory(TargetPlatform platform) =>
    platform == TargetPlatform.android && !kIsWeb
    ? InkSparkle.splashFactory
    : InkRipple.splashFactory;

/// An [InkResponse] with its circle around [rect].
class _CentredInkResponse extends InkResponse {
  const _CentredInkResponse({
    required this.rect,
    super.onTap,
    super.onLongPress,
    super.focusNode,
    super.autofocus,
    super.canRequestFocus,
    super.statesController,
    super.mouseCursor,
    super.highlightShape,
    super.containedInkWell,
    super.customBorder,
    super.radius,
    super.splashColor,
    super.splashFactory,
    super.highlightColor,
    super.overlayColor,
    super.showsFocus,
    super.child,
  });

  final Rect Function(Size box) rect;

  @override
  RectCallback? getRectCallback(RenderBox referenceBox) =>
      () => rect(referenceBox.size);
}

/// The layers of a control. A control inside it takes its own taps, and this
/// one then shows no press.
class _PressableLayers extends Stack {
  const _PressableLayers({required this.enabled, required super.children})
    : super(clipBehavior: Clip.none);

  /// Whether it can be pressed.
  final bool enabled;

  @override
  RenderStack createRenderObject(BuildContext context) =>
      _RenderPressableLayers(
        enabled: enabled,
        alignment: alignment,
        textDirection: textDirection ?? Directionality.maybeOf(context),
        fit: fit,
        clipBehavior: clipBehavior,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPressableLayers renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.enabled = enabled;
  }
}

class _RenderPressableLayers extends RenderStack {
  _RenderPressableLayers({
    required this.enabled,
    super.alignment,
    super.textDirection,
    super.fit,
    super.clipBehavior,
  });

  /// Whether it can be pressed.
  bool enabled;

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    bool hit(RenderBox child) => result.addWithPaintOffset(
      offset: (child.parentData! as StackParentData).offset,
      position: position,
      hitTest: (result, transformed) =>
          child.hitTest(result, position: transformed),
    );

    final ink = lastChild;
    if (ink == null) return false;
    final before = result.path.length;
    var content = false;
    for (var child = firstChild!; child != ink; child = childAfter(child)!) {
      content = hit(child) || content;
    }
    final owned = result.path.skip(before).any((entry) {
      final target = entry.target;
      return target is _RenderPressableLayers && target.enabled;
    });
    if (owned) return true;
    return hit(ink) || content;
  }
}

/// Makes one item of [child] for a screen reader. A control inside it stays an
/// item of its own.
class ExpressiveSemanticsGroup extends SingleChildRenderObjectWidget {
  /// Makes one item of [child].
  const ExpressiveSemanticsGroup({
    required super.child,
    this.interactive = false,
    super.key,
  });

  /// Whether it can be pressed. Inside another group, it is then an item of its
  /// own.
  final bool interactive;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMergeSemantics(interactive);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderMergeSemantics).interactive = interactive;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('interactive', value: interactive, ifTrue: 'interactive'),
    );
  }
}

// A [RenderMergeSemantics]: what reads a field's controls (ui_core's
// decorator) sees each one as a node of its own.
class _RenderMergeSemantics extends RenderMergeSemantics {
  _RenderMergeSemantics(this._interactive);

  bool _interactive;
  set interactive(bool value) {
    if (value == _interactive) return;
    _interactive = value;
    if (!attached) return;
    if (value) {
      _MergeSemanticsRegistry.instance.add(this);
    } else {
      _MergeSemanticsRegistry.instance.remove(this);
    }
  }

  /// The group around this one.
  _RenderMergeSemantics? _enclosing;
  bool _joined = false;

  /// How many controls are directly in this group.
  int _interactiveInside = 0;

  bool get _merges => _interactiveInside == 0;

  /// Whether it was one item when a screen reader last read it.
  bool? _describedMerges;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (_interactive) _MergeSemanticsRegistry.instance.add(this);
  }

  @override
  void detach() {
    if (_interactive) _MergeSemanticsRegistry.instance.remove(this);
    super.detach();
  }

  void _join() {
    if (_joined) return;
    _joined = true;
    var above = parent;
    while (above != null && above is! _RenderMergeSemantics) {
      above = above.parent;
    }
    _enclosing = above as _RenderMergeSemantics?;
    _enclosing?._interactiveInsideChanged(1);
  }

  void _leave() {
    if (!_joined) return;
    _joined = false;
    _enclosing?._interactiveInsideChanged(-1);
    _enclosing = null;
  }

  void _interactiveInsideChanged(int by) {
    _interactiveInside += by;
    // Only a change from what the semantics hold asks for an update. A
    // subtree a GlobalKey moves detaches and re-attaches the controls
    // inside, which leaves this node as it was: an update asked from
    // there would rebuild it under the semantics parent it is leaving.
    if (_describedMerges != null && _merges != _describedMerges) {
      markNeedsSemanticsUpdate();
    }
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    // Always the node, merging or not: a control inside that gains or
    // loses input leaves this node (and assistive focus on it) in place.
    _describedMerges = _merges;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = _merges;
  }

  /// What is kept out of this item's area.
  final Set<_RenderOutsideOutline> _outside = <_RenderOutsideOutline>{};

  /// The area of this item, without what is kept out of it.
  @override
  Rect get semanticBounds {
    var bounds = Offset.zero & size;
    for (final part in _outside) {
      if (!part.attached || !part.hasSize) continue;
      final box = MatrixUtils.transformRect(
        part.getTransformTo(this),
        Offset.zero & part.size,
      );
      bounds = box.left - bounds.left <= bounds.right - box.right
          ? Rect.fromLTRB(
              math.min(math.max(bounds.left, box.right), bounds.right),
              bounds.top,
              bounds.right,
              bounds.bottom,
            )
          : Rect.fromLTRB(
              bounds.left,
              bounds.top,
              math.max(math.min(bounds.right, box.left), bounds.left),
              bounds.bottom,
            );
    }
    return bounds;
  }
}

/// Keeps [child] out of the area that a screen reader outlines for the control
/// around it, such as the buttons in a search bar.
class ExpressiveOutsideOutline extends SingleChildRenderObjectWidget {
  /// Keeps [child] out of that area.
  const ExpressiveOutsideOutline({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutsideOutline();
}

class _RenderOutsideOutline extends RenderProxyBox {
  _RenderMergeSemantics? _group;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderMergeSemantics) {
      above = above.parent;
    }
    _group = (above as _RenderMergeSemantics?)?.._outside.add(this);
  }

  @override
  void detach() {
    _group
      ?.._outside.remove(this)
      ..markNeedsSemanticsUpdate();
    _group = null;
    super.detach();
  }

  @override
  void performLayout() {
    super.performLayout();
    _group?.markNeedsSemanticsUpdate();
  }
}

// Flutter collects semantics only when the platform or a caller requests it.
// Keep the same lifetime for our nested-control bookkeeping: ordinary layout
// need not walk every control's render ancestors. Activation joins every
// attached interactive node before the next semantics pass; deactivation
// clears the counts. A single listener serves the currently attached nodes.
class _MergeSemanticsRegistry {
  static final instance = _MergeSemanticsRegistry();
  final _nodes = <_RenderMergeSemantics>{};

  void add(_RenderMergeSemantics node) {
    if (!_nodes.add(node)) return;
    final binding = SemanticsBinding.instance;
    if (_nodes.length == 1) {
      binding.addSemanticsEnabledListener(_enabledChanged);
    }
    if (binding.semanticsEnabled) node._join();
  }

  void remove(_RenderMergeSemantics node) {
    if (!_nodes.remove(node)) return;
    node._leave();
    if (_nodes.isEmpty) {
      SemanticsBinding.instance.removeSemanticsEnabledListener(_enabledChanged);
    }
  }

  void _enabledChanged() {
    final enabled = SemanticsBinding.instance.semanticsEnabled;
    for (final node in _nodes) {
      if (enabled) {
        node._join();
      } else {
        node._leave();
      }
    }
  }
}

/// Gives one control a tap target of at least 48 by 48, without making the
/// control larger.
///
/// Use it for a single control, not for a group.
class ExpressiveMinimumInteractiveSize extends StatelessWidget {
  /// Gives [child] a tap target of at least [size]; the usual size when null.
  const ExpressiveMinimumInteractiveSize({
    this.child,
    this.size,
    this.alignment = AlignmentDirectional.center,
    super.key,
  }) : assert(
         size == null || size >= 0,
         'a tap target is never negative: $size',
       ),
       _target = null,
       _node = true;

  /// As the usual constructor, for a control that is already one item for a
  /// screen reader.
  const ExpressiveMinimumInteractiveSize._inGroup({
    required Widget this.child,
    required this.alignment,
    Size? target,
  }) : size = null,
       // ignore: prefer_initializing_formals, a private field's named argument.
       _target = target,
       _node = false;

  final bool _node;

  // A style's own target (`tapTargetSize`), drawn as given.
  final Size? _target;

  /// The control.
  final Widget? child;

  /// Where [child] is within the tap target.
  final AlignmentGeometry alignment;

  /// The least width and height; null takes the usual one at this place.
  final double? size;

  /// The usual size: 48 by 48. A [RawTapTargetScope] sets another one.
  static const RawTapTargets targets = RawTapTargets(
    touch: Size.square(ExpressiveHostBehavior.minimumInteractiveComponentSize),
    pointer: Size.square(
      ExpressiveHostBehavior.minimumInteractiveComponentSize,
    ),
  );

  /// Whether controls at [context] keep a large tap target; not in an
  /// [ExpressiveShrinkTapTargets].
  static bool enforcedAt(BuildContext context) =>
      !(context
              .dependOnInheritedWidgetOfExactType<_ShrunkTapTargets>()
              ?.shrink ??
          false);

  /// The least size of a tap target at [context].
  static Size minimumSizeAt(BuildContext context) =>
      enforcedAt(context) ? RawTapTargets.of(context).sizeOn() : Size.zero;

  @override
  Widget build(BuildContext context) {
    final size = this.size;
    final minSize =
        _target ??
        (size == null
            ? minimumSizeAt(context)
            : Size.square(enforcedAt(context) ? size : 0));
    final child = this.child ?? const SizedBox.shrink();
    if (_node) {
      return RawTapTargetPadding(
        minSize: minSize,
        alignment: alignment,
        child: child,
      );
    }
    return ExpressiveGroupTapTarget(
      minSize: minSize,
      alignment: alignment,
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('size', size, defaultValue: null));
    properties.add(
      DiagnosticsProperty<AlignmentGeometry>(
        'alignment',
        alignment,
        defaultValue: AlignmentDirectional.center,
      ),
    );
  }
}

/// Lets the controls in [child] have tap targets as small as they are drawn,
/// for a dense layout.
class ExpressiveShrinkTapTargets extends StatelessWidget {
  /// Lets the controls in [child] have small tap targets.
  const ExpressiveShrinkTapTargets({required this.child, super.key})
    : shrink = true;

  /// Gives the controls in [child] their usual tap targets again.
  const ExpressiveShrinkTapTargets.restore({required this.child, super.key})
    : shrink = false;

  /// The widgets with the controls.
  final Widget child;

  /// Whether tap targets are as small as the controls.
  final bool shrink;

  @override
  Widget build(BuildContext context) =>
      _ShrunkTapTargets(shrink: shrink, child: child);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<bool>('shrink', shrink));
  }
}

class _ShrunkTapTargets extends InheritedWidget {
  const _ShrunkTapTargets({required this.shrink, required super.child});

  final bool shrink;

  @override
  bool updateShouldNotify(_ShrunkTapTargets oldWidget) =>
      oldWidget.shrink != shrink;
}

/// The style and the states of a control, for the widgets in it.
///
/// ```dart
/// final resolved = ExpressiveStyleScope.maybeOf(context);
/// final padding = resolved?.style.padding?.resolve(resolved.states);
/// ```
class ExpressiveStyleScope extends InheritedWidget {
  /// Gives these values to [child].
  const ExpressiveStyleScope({
    required this.style,
    required this.states,
    required this.inset,
    required super.child,
    super.key,
  });

  /// The style.
  final ExpressiveComponentThemeData style;

  /// The states.
  final Set<WidgetState> states;

  /// The space that the shape needs inside its border.
  final EdgeInsetsGeometry inset;

  /// The nearest one, or null.
  static ExpressiveStyleScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ExpressiveStyleScope>();

  @override
  bool updateShouldNotify(ExpressiveStyleScope oldWidget) =>
      style != oldWidget.style ||
      !setEquals(states, oldWidget.states) ||
      inset != oldWidget.inset;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ExpressiveComponentThemeData>('style', style))
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<EdgeInsetsGeometry>('inset', inset));
  }
}
