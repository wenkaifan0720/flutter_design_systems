/// State layers, focus outlines and input frames for composite controls.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:flutter/services.dart' show TextInputAction, TextInputType;
import 'package:flutter/widgets.dart';

import '../elevation.dart';
import '../motion.dart';
import '../spacing.dart';
import '../states.dart' show ExpressiveFocusRing;
import '../theme.dart';
import 'cap_label.dart';
import 'focus_ring.dart';
import 'reach.dart';
import '../internal/tokens/behavior.g.dart';
import '../internal/tokens/outlined_text_field_tokens.g.dart';
import 'part_style.dart';
import '../component_themes.dart';

import 'package:ui_core/ui_core.dart';

import '../components/text_editing.dart';

/// [child] on [shape] filled with [color] and [states]' state layer of
/// [contentColor], ringed under keyboard focus.
class ExpressiveStateContainer extends StatelessWidget {
  /// A container for [states].
  const ExpressiveStateContainer({
    required this.states,
    required this.shape,
    required this.color,
    required this.contentColor,
    required this.child,
    this.side = BorderSide.none,
    this.padding,
    this.motion = ExpressiveMotionKey.fastSpatial,
    this.layers = true,
    this.focusInward = false,
    this.focusLayer = true,
    this.componentStyle,
    super.key,
  });

  /// Properties the container's surface reads under its own: a style's elevation and
  /// shadows, say.
  final ExpressiveComponentThemeData? componentStyle;

  /// The states ui_core reports.
  final Set<WidgetState> states;

  /// The part's outline; a change springs on [motion].
  final OutlinedBorder shape;

  /// The container colour (transparent for a part with none).
  final Color color;

  /// Text and icons inherit it; the state layer is drawn in it.
  final Color contentColor;

  /// What the part shows.
  final Widget child;

  /// The outline stroke, if any.
  final BorderSide side;

  /// The content's padding.
  final EdgeInsetsGeometry? padding;

  /// The spring a change of [shape] runs on.
  final ExpressiveMotionKey motion;

  /// Whether hover, focus, press and drag draw the state layer.
  final bool layers;

  /// Whether the ring stands inside the part (rows stacked flush).
  final bool focusInward;

  /// Whether keyboard focus also lays the focus state layer under the ring.
  /// A list's row shows the keys' place by the ring alone, as Material's web
  /// list and menu items do, so it never reads as the pointer's fill.
  final bool focusLayer;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final layer = layers
        ? t.stateLayers.layerOf(
            contentColor,
            focusLayer
                ? states
                : (<WidgetState>{...states}..remove(WidgetState.focused)),
          )
        : null;
    final fill = layer == null ? color : Color.alphaBlend(layer, color);
    final ring =
        states.contains(WidgetState.focused) &&
        !states.contains(WidgetState.disabled);
    return ExpressiveSpringShape(
      value: shape,
      motion: motion,
      builder: (context, value, _) {
        final outlined = value is OutlinedBorder ? value : shape;
        final surface = ExpressiveSurface(
          shape: outlined,
          color: fill,
          contentColor: contentColor,
          side: side,
          padding: padding,
          states: states,
          componentStyle: componentStyle,
          child: child,
        );
        if (!ring) return surface;
        return CustomPaint(
          foregroundPainter: _Ring(
            shape: outlined,
            color: t.colors.secondary,
            thickness: ExpressiveFocusRing.thickness,
            inward: focusInward,
            halo: focusInward ? t.colors.onSecondary : null,
            textDirection: Directionality.maybeOf(context),
          ),
          child: surface,
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape))
      ..add(ColorProperty('color', color))
      ..add(ColorProperty('contentColor', contentColor))
      ..add(
        DiagnosticsProperty<BorderSide>(
          'side',
          side,
          defaultValue: BorderSide.none,
        ),
      )
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<ExpressiveMotionKey>(
          'motion',
          motion,
          defaultValue: ExpressiveMotionKey.fastSpatial,
        ),
      )
      ..add(FlagProperty('layers', value: layers, ifFalse: 'no state layers'))
      ..add(
        FlagProperty('focusInward', value: focusInward, ifTrue: 'focus inward'),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'componentStyle',
          componentStyle,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'focusLayer',
          value: focusLayer,
          ifFalse: 'no focus layer',
        ),
      );
  }
}

class _Ring extends CustomPainter {
  const _Ring({
    required this.shape,
    required this.color,
    required this.thickness,
    required this.inward,
    required this.textDirection,
    this.halo,
    this.containerHeight,
  });

  final OutlinedBorder shape;
  final Color color;
  final double thickness;
  final bool inward;

  /// The container's height inside the painted box, centred; all of it if null.
  final double? containerHeight;

  /// An inward ring's halo, under its stroke.
  final Color? halo;
  final TextDirection? textDirection;

  @override
  void paint(Canvas canvas, Size size) => expressivePaintFocusRing(
    canvas,
    Rect.fromCenter(
      center: size.center(Offset.zero),
      width: size.width,
      height: math.min(size.height, containerHeight ?? size.height),
    ),
    shape,
    color: color,
    thickness: thickness,
    offset: ExpressiveFocusRing.offset,
    textDirection: textDirection,
    inward: inward,
    halo: halo,
  );

  @override
  bool shouldRepaint(_Ring old) =>
      old.shape != shape ||
      old.halo != halo ||
      old.color != color ||
      old.thickness != thickness ||
      old.inward != inward ||
      old.containerHeight != containerHeight ||
      old.textDirection != textDirection;
}

/// An outlined frame for an input group or a tag field.
class ExpressiveFieldFrame extends StatelessWidget {
  /// A frame for [states] around [child].
  const ExpressiveFieldFrame({
    required this.states,
    required this.child,
    this.shape,
    this.padding = const EdgeInsetsDirectional.symmetric(
      horizontal: ExpressiveSpacing.s4,
    ),
    this.style,
    super.key,
  });

  /// The frame's side, background, foreground and outline, resolved for
  /// [states]; the outlined text field's where it gives none.
  ///
  /// Reads only `backgroundColor`, `foregroundColor`, `outline`,
  /// `overlayColor`, `side`, `shape`, `corners`, `padding`, `minimumSize`,
  /// `textStyle`, `iconSize`, `iconColor`, `borderRadius`, `maximumSize`,
  /// `fixedSize`, `alignment`, `elevation`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`. A plain `side` (the same out
  /// of error) keeps the error colour in error, at its own width.
  final ExpressiveComponentThemeData? style;

  /// Focus-within, hovered, error, disabled.
  final Set<WidgetState> states;

  /// The field and its add-ons.
  final Widget child;

  /// Inside the outline.
  final EdgeInsetsGeometry padding;

  /// The field outline. Defaults to the theme's outlined text field shape.
  final OutlinedBorder? shape;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final error = states.contains(WidgetState.error);
    final focused = states.contains(WidgetState.focused);
    final hovered = states.contains(WidgetState.hovered);
    final given = style;
    final own = given == null ? null : ExpressivePartStyle(given, null, states);
    final Color color;
    if (states.contains(WidgetState.disabled)) {
      color = c
          .role(ExpressiveOutlinedTextFieldTokens.disabledOutlineColor)
          .withValues(
            alpha: ExpressiveOutlinedTextFieldTokens.disabledOutlineOpacity,
          );
    } else if (error) {
      color = c.role(
        focused
            ? ExpressiveOutlinedTextFieldTokens.errorFocusOutlineColor
            : hovered
            ? ExpressiveOutlinedTextFieldTokens.errorHoverOutlineColor
            : ExpressiveOutlinedTextFieldTokens.errorOutlineColor,
      );
    } else {
      color = c.role(
        focused
            ? ExpressiveOutlinedTextFieldTokens.focusOutlineColor
            : hovered
            ? ExpressiveOutlinedTextFieldTokens.hoverOutlineColor
            : ExpressiveOutlinedTextFieldTokens.outlineColor,
      );
    }
    final width = t.lineWidth(
      focused
          ? ExpressiveOutlinedTextFieldTokens.focusOutlineWidth
          : ExpressiveOutlinedTextFieldTokens.outlineWidth,
    );
    // A style's side sets the edge; a plain one (the same out of error)
    // keeps the error colour in error, at its own width.
    final edge = own?.side;
    final plain =
        edge != null &&
        error &&
        given!.side!.resolve(
              <WidgetState>{...states}..remove(WidgetState.error),
            ) ==
            edge;
    // As tall as the text field beside it at the theme's density (48dp
    // when compact), not a fixed 56dp that stood out among them; a style's
    // own or most size holds (an app's 40dp frame is 40dp).
    final bounds = expressiveStyleBounds(
      Size(
        0,
        t.density.height(ExpressiveOutlinedTextFieldTokens.containerHeight),
      ),
      minimum: own?.minimumSize,
      maximum: own?.maximumSize,
      fixed: own?.fixedSize,
    );
    return ConstrainedBox(
      constraints: bounds,
      child: ExpressiveSurface(
        shape:
            own?.shape ??
            shape ??
            t.shapes.of(ExpressiveOutlinedTextFieldTokens.containerShape),
        color: own?.background ?? const Color(0x00000000),
        contentColor: own?.foreground ?? c.onSurface,
        side: edge == null
            ? BorderSide(color: color, width: width)
            : plain
            ? edge.copyWith(color: color)
            : edge,
        padding: padding,
        // A style's radius, corners, padding, elevation and shadows.
        componentStyle: given == null
            ? null
            : ExpressiveComponentThemeData(
                borderRadius: given.borderRadius,
                corners: given.corners,
                padding: given.padding,
                elevation: given.elevation,
                shadows: given.shadows,
              ),
        states: states,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<WidgetState>('states', states))
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: const EdgeInsetsDirectional.symmetric(
            horizontal: ExpressiveSpacing.s4,
          ),
        ),
      )
      ..add(
        DiagnosticsProperty<OutlinedBorder>('shape', shape, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<ExpressiveComponentThemeData?>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// The text field's input with no container of its own: `bodyLarge` in
/// `onSurface`, the placeholder in `onSurfaceVariant`, the caret in
/// `primary`, at least 48dp tall (Compose's `minimumInteractiveComponentSize`;
/// a smaller type scale centres its line in it). For a field whose frame
/// ui_core's behaviour owns.
class ExpressiveBareField extends StatelessWidget {
  /// A bare input on [controller] and [focusNode].
  const ExpressiveBareField({
    required this.controller,
    required this.focusNode,
    this.hintText,
    this.onSubmitted,
    this.onEditingComplete,
    this.onChanged,
    this.enabled = true,
    this.obscureText = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.semanticLabel,
    this.expanded,
    this.minHeight = ExpressiveHostBehavior.minimumInteractiveComponentSize,
    super.key,
  });

  /// The text.
  final TextEditingController controller;

  /// The input's focus.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Enter, in a field that gives the focus up.
  final ValueChanged<String>? onSubmitted;

  /// Enter, in a field that keeps the focus (a multi-select's): never with
  /// [onSubmitted], whose restart of the text input a browser types into no
  /// more.
  final VoidCallback? onEditingComplete;

  /// Each edit.
  final ValueChanged<String>? onChanged;

  /// Whether it takes input.
  final bool enabled;

  /// Whether the text is hidden.
  final bool obscureText;

  /// Whether it takes focus when first built.
  final bool autofocus;

  /// The keyboard.
  final TextInputType? keyboardType;

  /// The keyboard's action.
  final TextInputAction? textInputAction;

  /// What a screen reader calls it, when no label around it does.
  final String? semanticLabel;

  /// Whether the list it opens stands open (a multi-select's); null for a
  /// field that opens none.
  final bool? expanded;

  /// The least height of its line: Compose's 48dp by default; a
  /// multi-select's, beside its tags, is the tags' touch target.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final style = t.type.bodyLarge.copyWith(
      color: enabled ? c.onSurface : c.onSurface.withValues(alpha: 0.38),
    );
    // The placeholder and editable share a centered line. The minimum height
    // keeps the whole field tappable while allowing larger text to increase
    // its height.
    final input = RawTextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      contextMenuBuilder: ExpressiveTextContextMenu.editable,
      obscureText: obscureText,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      onEditingComplete: onEditingComplete,
      onChanged: onChanged,
      style: style,
      cursorColor: c.role(ExpressiveOutlinedTextFieldTokens.caretColor),
      selectionControls: ExpressiveTextSelectionControls.of(
        RawPlatformScope.of(context),
      ),
      magnifierConfiguration: ExpressiveTextMagnifier.configuration,
      keyboardAppearance: ExpressiveTheme.of(context).brightness,
    );
    final hint = hintText;
    Widget field = ExpressiveLineReach(
      minHeight: minHeight,
      fillWidth: false,
      // The line by its capitals on the box's middle: the shift is the
      // entry's, so the hint, the typed text and the caret share it.
      child: expressiveCapLabel(
        hint == null
            ? input
            : Stack(
                alignment: AlignmentDirectional.centerStart,
                children: <Widget>[
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => Visibility.maintain(
                      visible: controller.text.isEmpty,
                      child: ExcludeSemantics(
                        child: Text(
                          hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: style.copyWith(color: c.onSurfaceVariant),
                        ),
                      ),
                    ),
                  ),
                  input,
                ],
              ),
      ),
    );
    // Named by its label, else by its placeholder (as a text field is): a
    // field a screen reader can only hint at has no name.
    final label = semanticLabel ?? hint;
    if (label != null || expanded != null) {
      // Merged, so the name lands on the field's own node: an annotation
      // above a TextField names the node around it, not the field.
      field = MergeSemantics(
        child: Semantics(
          label: label,
          hint: semanticLabel == null ? null : hint,
          textField: true,
          expanded: expanded,
          child: field,
        ),
      );
    }
    return field;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextEditingController>('controller', controller),
      )
      ..add(DiagnosticsProperty<FocusNode>('focusNode', focusNode))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'))
      ..add(FlagProperty('obscureText', value: obscureText, ifTrue: 'obscured'))
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<TextInputType>(
          'keyboardType',
          keyboardType,
          defaultValue: null,
        ),
      )
      ..add(
        EnumProperty<TextInputAction>(
          'textInputAction',
          textInputAction,
          defaultValue: null,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expanded', expanded, defaultValue: null))
      ..add(
        DoubleProperty(
          'minHeight',
          minHeight,
          defaultValue: ExpressiveHostBehavior.minimumInteractiveComponentSize,
        ),
      );
  }
}

/// The focus ring alone round [shape], drawn while [focused]: for a part
/// whose surface another widget draws (a chip ui_core gives focus to).
class ExpressiveFocusRingBox extends StatelessWidget {
  /// [child], ringed while [focused].
  const ExpressiveFocusRingBox({
    required this.focused,
    required this.shape,
    required this.child,
    this.containerHeight,
    super.key,
  });

  /// The part's visible height, centred in [child]'s box, when its box is
  /// taller (a chip's touch target round its 32dp container): the ring
  /// follows the container, not the target.
  final double? containerHeight;

  /// Whether the keyboard is on the part.
  final bool focused;

  /// The part's outline.
  final OutlinedBorder shape;

  /// The part.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return ExpressiveSpringColor(
      value: t.colors.secondary.withValues(alpha: focused ? 1 : 0),
      motion: ExpressiveMotionKey.fastEffects,
      child: child,
      builder: (context, color, child) => CustomPaint(
        foregroundPainter: _Ring(
          shape: shape,
          color: color,
          thickness: ExpressiveFocusRing.thickness,
          inward: false,
          textDirection: Directionality.maybeOf(context),
          containerHeight: containerHeight,
        ),
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DoubleProperty('containerHeight', containerHeight, defaultValue: null),
      )
      ..add(FlagProperty('focused', value: focused, ifTrue: 'focused'))
      ..add(DiagnosticsProperty<OutlinedBorder>('shape', shape));
  }
}
