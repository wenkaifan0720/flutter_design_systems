import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/button_face.dart';
import '../../parts/button_stretch.dart';
import '../../parts/glyph_slot.dart';
import '../../parts/style_slots.dart';
import '../../theme.dart';

enum _Kind { primary, secondary, start }

/// A button that says what happens next: a surface with slightly rounded
/// corners on a solid bottom edge of a deeper tone, which a press sinks
/// onto. The unnamed constructor is the page's one action (Continue, Send
/// application), solid in the action colour; [CivicButton.secondary] is an
/// action beside it, a surface of the action's tint with its text in the
/// action colour and no stroke round it; [CivicButton.start] begins a
/// service.
///
/// [isDestructiveAction] draws it in the error colour, for a button that
/// confirms or starts a loss: solid in a dialog, the error's tint
/// (secondary) on a page, never as a page's loudest thing. Below 600 wide it spans its
/// column, as a phone's action does; from 600 it keeps the width of its
/// words; [expand] says otherwise. A
/// pointer over it deepens its surface; a keyboard focus floods the surface
/// yellow and turns its edge to the text colour bar.
///
/// While its press is being sent, [busy]: its text cross to a turning
/// arc and [busyLabel] ("Sending"), which a screen reader hears, and it
/// takes no press, so nobody sends twice, while keeping its focus and its
/// width (give [busyLabel] up front and the surface is as wide as the wider of
/// the two words throughout).
///
/// Reads [CivicStyle]'s fill, foreground, iconColor, edge, side (a stroke
/// round the surface, none by default), depth (how tall its edge stands),
/// padding, minimumSize (a surface never stands lower than
/// [CivicThemeData.controlHeight]), fixedSize, maximumSize, alignment,
/// textStyle, iconSize, mouseCursor, tapTargetSize and corners (or shape):
/// its `style:` first, then its kind's theme
/// ([CivicThemeData.primaryButtonStyle], [CivicThemeData.secondaryButtonStyle],
/// [CivicThemeData.startButtonStyle], [CivicThemeData.destructiveButtonStyle]).
/// [styleFrom] builds one from plain values. The focus flood is the look's.
///
/// ```dart
/// CivicButton(
///   onPressed: () => Navigator.of(context).pushNamed('/check'),
///   child: const Text('Continue'),
/// )
/// ```
class CivicButton extends StatelessWidget {
  /// The page's action.
  const CivicButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : _kind = _Kind.primary;

  /// The page's action from its text alone: `CivicButton.label('Continue',
  /// onPressed: ...)` is `CivicButton(child: Text('Continue'), ...)`. What
  /// generated code writes, where the text is all it has.
  CivicButton.label(
    String label, {
    super.key,
    required this.onPressed,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : child = Text(label),
       _kind = _Kind.primary;

  /// An action beside the page's one: Save and come back later, Cancel.
  const CivicButton.secondary({
    super.key,
    required this.onPressed,
    required this.child,
    this.isDestructiveAction = false,
    this.icon,
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : _kind = _Kind.secondary;

  /// The start of a service, larger, with an arrow: Start now.
  const CivicButton.start({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon = const CivicGlyph(RawGlyph.forward),
    this.expand,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.busy = false,
    this.busyLabel,
  }) : isDestructiveAction = false,
       _kind = _Kind.start;

  final _Kind _kind;

  /// Called on a press; null disables the button.
  final VoidCallback? onPressed;

  /// The text: what happens next.
  final Widget child;

  /// Whether the button confirms a loss: drawn in the error colour.
  final bool isDestructiveAction;

  /// A glyph after the text; the start button's arrow turns with the
  /// reading direction.
  final Widget? icon;

  /// Whether the button spans its column; null spans it below 600 wide and
  /// keeps the width of its text from 600, even in a column that
  /// stretches its children.
  final bool? expand;

  /// Overrides for this button's look.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`
  /// and `tapTargetSize`.
  final CivicStyle? style;

  /// {@template civic.focusNode}
  /// The focus node, which the caller disposes; null makes one of its own.
  /// {@endtemplate}
  final FocusNode? focusNode;

  /// {@template civic.autofocus}
  /// Whether it takes the focus when it first appears.
  /// {@endtemplate}
  final bool autofocus;

  /// {@template civic.statesController}
  /// The states it is drawn in, as Flutter's buttons take them: add
  /// [WidgetState.focused] to show its focus without a keyboard (a
  /// specimen). The caller disposes it; null keeps its own.
  /// {@endtemplate}
  final WidgetStatesController? statesController;

  /// Whether its press is being sent: it shows [busyLabel] by a turning
  /// arc and takes no press.
  final bool busy;

  /// The text while [busy] ("Sending"); null: "Loading" in the reader's
  /// language.
  final String? busyLabel;

  /// A [CivicStyle] from plain values, each the same in every state: one
  /// button's own [fill], [foreground] (its text), [iconColor] (its glyph),
  /// [edge] (the colour of the edge it stands on) or [side] (a stroke round
  /// it), [depth] (how tall its edge stands), [shape], [padding],
  /// [minimumSize], [fixedSize], [maximumSize], [alignment] (of its text),
  /// [textStyle], [iconSize] and [tapTargetSize]. What is left null stays the
  /// theme's. For a value that changes with the state, build the [CivicStyle]
  /// with a `WidgetStateProperty`.
  ///
  /// ```dart
  /// CivicButton(
  ///   onPressed: save,
  ///   style: CivicButton.styleFrom(fill: const Color(0xFF00703C), depth: 2),
  ///   child: const Text('Save and continue'),
  /// )
  /// ```
  static CivicStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    BorderSide? side,
    double? depth,
    OutlinedBorder? shape,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? fixedSize,
    Size? maximumSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    Size? tapTargetSize,
  }) {
    WidgetStateProperty<T?>? all<T>(T? value) =>
        value == null ? null : WidgetStatePropertyAll<T?>(value);
    return CivicStyle(
      backgroundColor: all(fill),
      foregroundColor: all(foreground),
      iconColor: all(iconColor),
      sideColor: all(edge),
      side: all(side),
      depth: all(depth),
      shape: all(shape),
      padding: all(padding),
      minimumSize: all(minimumSize),
      fixedSize: all(fixedSize),
      maximumSize: all(maximumSize),
      alignment: alignment,
      textStyle: all(textStyle),
      iconSize: all(iconSize),
      tapTargetSize: tapTargetSize,
    );
  }

  static void _hold() {}

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    final stretch =
        expand ??
        CivicButtonStretch.maybeOf(context) ??
        width < CivicLayout.medium;
    final kind = switch (_kind) {
      _Kind.primary => CivicButtonKind.primary,
      _Kind.secondary => CivicButtonKind.secondary,
      _Kind.start => CivicButtonKind.start,
    };
    final kindStyle = civicButtonKindStyle(
      context.civicTheme,
      kind,
      destructive: isDestructiveAction,
    );
    final cursor = onPressed == null
        ? SystemMouseCursors.basic
        : busy
        ? SystemMouseCursors.progress
        : SystemMouseCursors.click;
    // Spans a bounded column without a LayoutBuilder, so a dialog or a row
    // can still measure the button by its words.
    return _Stretch(
      stretch: stretch,
      child: RawTapTargetPadding(
        minSize: civicTapTarget(
          context,
          RawStyleOf([style, kindStyle], const {}),
        ),
        child: RawButton(
          // Busy, it keeps its focus and its look: it takes the press and
          // does nothing with it.
          onPressed: busy && onPressed != null ? _hold : onPressed,
          focusNode: focusNode,
          autofocus: autofocus,
          statesController: statesController,
          mouseCursor:
              style?.mouseCursor == null && kindStyle?.mouseCursor == null
              ? cursor
              : WidgetStateMouseCursor.resolveWith(
                  (states) =>
                      RawStyleOf([style, kindStyle], states).mouseCursor ??
                      cursor,
                ),
          builder: (context, states, _) => CivicButtonSurface(
            states: states,
            kind: kind,
            destructive: isDestructiveAction,
            icon: icon,
            style: style,
            busy: busy,
            busyLabel: busyLabel,
            child: child,
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<_Kind>('kind', _kind))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('expand', expand, defaultValue: null))
      ..add(DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(StringProperty('busyLabel', busyLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<WidgetStatesController>(
          'statesController',
          statesController,
          defaultValue: null,
        ),
      );
  }
}

/// Gives its child the whole of a bounded width when [stretch]; otherwise
/// lets it keep its own width at the start of a column that would stretch
/// it. Every other constraint, and every measure, passes through.
class _Stretch extends SingleChildRenderObjectWidget {
  const _Stretch({required this.stretch, super.child});

  final bool stretch;

  @override
  _RenderStretch createRenderObject(BuildContext context) =>
      _RenderStretch(stretch, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderStretch renderObject) =>
      renderObject
        ..stretch = stretch
        ..direction = Directionality.of(context);
}

class _RenderStretch extends RenderShiftedBox {
  _RenderStretch(this._stretch, this._direction) : super(null);

  bool _stretch;
  set stretch(bool value) {
    if (value == _stretch) return;
    _stretch = value;
    markNeedsLayout();
  }

  TextDirection _direction;
  set direction(TextDirection value) {
    if (value == _direction) return;
    _direction = value;
    markNeedsLayout();
  }

  BoxConstraints _inner(BoxConstraints constraints) => _stretch
      ? (constraints.hasBoundedWidth
            ? constraints.tighten(width: constraints.maxWidth)
            : constraints)
      : constraints.copyWith(minWidth: 0);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => constraints
      .constrain(child?.getDryLayout(_inner(constraints)) ?? Size.zero);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_inner(constraints), baseline);

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_inner(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    final spare = size.width - child.size.width;
    (child.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.rtl ? spare : 0,
      0,
    );
  }
}
