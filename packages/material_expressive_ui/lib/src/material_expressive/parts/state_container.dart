/// The states of a component, and the frame of a field.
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

/// A background that shows hover, focus and press.
///
/// With the focus from the keyboard it has a focus ring.
class ExpressiveStateContainer extends StatelessWidget {
  /// A background for [states].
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

  /// A style for the background, such as its elevation and shadows.
  final ExpressiveComponentThemeData? componentStyle;

  /// The states ui_core reports.
  final Set<WidgetState> states;

  /// The shape. A change is animated.
  final OutlinedBorder shape;

  /// The background colour.
  final Color color;

  /// The colour of text and icons, and of hover and press.
  final Color contentColor;

  /// The content.
  final Widget child;

  /// The border.
  final BorderSide side;

  /// The padding.
  final EdgeInsetsGeometry? padding;

  /// How fast the [shape] changes.
  final ExpressiveMotionKey motion;

  /// Whether it shows hover, focus, press and drag.
  final bool layers;

  /// Whether the focus ring is inside the edge, as in a list.
  final bool focusInward;

  /// Whether the background changes with the focus too. A list sets false and
  /// shows only the ring.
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
        // The same widgets with the ring and without it, so that what is inside
        // keeps its state as the focus comes and goes.
        return CustomPaint(
          foregroundPainter: !ring
              ? null
              : _Ring(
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

  /// The height that is drawn, in the middle; all of it when null.
  final double? containerHeight;

  /// The colour of a second line in a ring inside the edge.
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

/// The border of a text field, for a component with several controls in it.
class ExpressiveFieldFrame extends StatelessWidget {
  /// A border for [states] around [child].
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

  /// Its style, over that of the outlined text field.
  ///
  /// Doesn't use `outline`, `overlayColor`, `textStyle`, `iconSize`,
  /// `iconColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final ExpressiveComponentThemeData? style;

  /// The states, such as hovered, focused, disabled and error.
  final Set<WidgetState> states;

  /// The text field and what is beside it.
  final Widget child;

  /// The space between the border and [child].
  final EdgeInsetsGeometry padding;

  /// The shape; the theme's for an outlined text field when null.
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
      Size(0, expressiveFieldHeight(context)),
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

/// A line of text to edit without a border, for a component that draws its own.
class ExpressiveBareField extends StatelessWidget {
  /// A line with the text of [controller].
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

  /// The controller for the text.
  final TextEditingController controller;

  /// The focus node.
  final FocusNode focusNode;

  /// Shown while it is empty.
  final String? hintText;

  /// Called with Enter; the field then loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called with Enter; the field keeps the focus. Don't set [onSubmitted] too.
  final VoidCallback? onEditingComplete;

  /// Called when the text changes.
  final ValueChanged<String>? onChanged;

  /// Whether it can be used.
  final bool enabled;

  /// Whether the text is hidden, as a password is.
  final bool obscureText;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The kind of keyboard.
  final TextInputType? keyboardType;

  /// What the Enter key of the on-screen keyboard does.
  final TextInputAction? textInputAction;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its list is open, for a screen reader; null when it has none.
  final bool? expanded;

  /// The least height.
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
      field = Semantics(
        label: label,
        hint: semanticLabel == null ? null : hint,
        textField: true,
        expanded: expanded,
        child: field,
      );
    }
    // Merged, so the name lands on the field's own node: an annotation above a
    // TextField names the node around it, not the field. The node is as high as
    // [minHeight], with a name or without.
    return MergeSemantics(child: field);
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

/// A focus ring around [child], for a component that is drawn elsewhere.
class ExpressiveFocusRingBox extends StatelessWidget {
  /// A ring around [child] while [focused].
  const ExpressiveFocusRingBox({
    required this.focused,
    required this.shape,
    required this.child,
    this.containerHeight,
    super.key,
  });

  /// The height that the ring goes around, when [child] has a larger area to
  /// press; null for all of it.
  final double? containerHeight;

  /// Whether it shows the ring.
  final bool focused;

  /// The shape.
  final OutlinedBorder shape;

  /// The content.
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

/// The height of a field with one line. It grows with the user's text size.
double expressiveFieldHeight(BuildContext context) {
  final t = context.expressiveTheme;
  final words = t.type.bodyLarge;
  final size = words.fontSize ?? 16;
  final more = MediaQuery.textScalerOf(context).scale(size) - size;
  return t.density.height(ExpressiveOutlinedTextFieldTokens.containerHeight) +
      math.max(0, more * (words.height ?? 1.5));
}
