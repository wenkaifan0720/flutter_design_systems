/// Brutal's buttons: [BrutalButton] (a framed button with its hard shadow,
/// `.filled` for a screen's main action, `.text` for a quiet one),
/// [BrutalIconButton] and [BrutalSplitButton].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'feedback.dart' show BrutalSpinner;
import 'localizations.dart';
import 'menu.dart';
import 'options.dart';
import 'shared/state_rule.dart';
import 'shared/keyed_row.dart';
import 'shared/pointer_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

enum _ButtonKind { framed, filled, text }

/// A button. Its surface is square, in the look's one rule, and casts the hard
/// shadow; a press slides the surface into the shadow until it is gone.
///
/// The unnamed constructor is the ordinary button (a white surface);
/// [BrutalButton.filled] is a screen's one main action, in the signal
/// colour; [BrutalButton.text] has no frame, only its text on a rule that
/// thickens under a press. [isDestructiveAction] draws any of them in the
/// danger colour.
///
/// A null [onPressed] disables it: the rule and words go grey and the shadow
/// goes. It takes the width it is given when that is tight (a column that
/// stretches its children), and its content's otherwise.
///
/// Reads [style]'s `fill`, `foreground`, `iconColor`, `edge`, `side`,
/// `shape`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
/// `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `tapTargetSize`,
/// `shadows`, `depth`, `motion`, the builders and [brutalShadowSlot], then
/// its kind's theme slot ([BrutalThemeData.framedButtonStyle],
/// [BrutalThemeData.filledButtonStyle] or [BrutalThemeData.textButtonStyle]),
/// with [BrutalThemeData.destructiveButtonStyle] between them for a
/// destructive one. [BrutalButton.styleFrom] builds a style from single
/// values.
///
/// ```dart
/// BrutalButton.filled(onPressed: checkout, icon: const Icon(LucideIcons.ticket), child: const Text('Buy tickets'))
/// ```
class BrutalButton extends StatelessWidget {
  /// An ordinary button: a white surface in the rule, with its shadow.
  const BrutalButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.framed;

  /// A screen's one main action: a surface in the signal colour.
  const BrutalButton.filled({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.filled;

  /// A quiet action: its text on a 2 px rule, no frame and no shadow; a
  /// press thickens the rule. Its text stands on the line its neighbours
  /// start on, as it has no padding of its own.
  const BrutalButton.text({
    super.key,
    required this.onPressed,
    required this.child,
    this.icon,
    this.isDestructiveAction = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.busy = false,
  }) : _kind = _ButtonKind.text;

  /// A style from single values, as `ButtonStyle.styleFrom` builds one: each
  /// colour as given in every enabled state (a press sinks the surface, focus
  /// marks it; neither tints it, [BrutalStateTones]), [disabledFill] and
  /// [disabledForeground] when disabled (else the colours at 38 %), and
  /// [shadow] for this button's own hard shadow ([brutalShadowSlot]). Every
  /// other value holds for every state; a value left null falls through to
  /// the button's theme slot and then to Brutal's own.
  ///
  /// ```dart
  /// BrutalButton.filled(style: BrutalButton.styleFrom(fill: const Color(0xFF0A7D4F), foreground: const Color(0xFFFFFFFF), shadow: const BrutalShadow(offset: Offset(6, 6))), onPressed: save, child: const Text('Save'))
  /// ```
  static BrutalStyle styleFrom({
    Color? fill,
    Color? foreground,
    Color? iconColor,
    Color? edge,
    Color? disabledFill,
    Color? disabledForeground,
    BorderSide? side,
    OutlinedBorder? shape,
    BorderRadiusGeometry? borderRadius,
    BrutalShadow? shadow,
    List<BoxShadow>? shadows,
    double? depth,
    EdgeInsetsGeometry? padding,
    Size? minimumSize,
    Size? maximumSize,
    Size? fixedSize,
    AlignmentGeometry? alignment,
    TextStyle? textStyle,
    double? iconSize,
    MouseCursor? enabledMouseCursor,
    MouseCursor? disabledMouseCursor,
    Size? tapTargetSize,
    RawMotion? motion,
  }) {
    final style = RawStyle.from(
      backgroundColor: fill,
      foregroundColor: foreground,
      iconColor: iconColor,
      sideColor: edge,
      disabledBackgroundColor: disabledFill,
      disabledForegroundColor: disabledForeground,
      tones: const BrutalStateTones(),
      side: side,
      shape: shape,
      borderRadius: borderRadius,
      padding: padding,
      minimumSize: minimumSize,
      maximumSize: maximumSize,
      fixedSize: fixedSize,
      alignment: alignment,
      textStyle: textStyle,
      iconSize: iconSize,
      enabledMouseCursor: enabledMouseCursor,
      disabledMouseCursor: disabledMouseCursor,
      depth: depth,
      shadows: shadows,
      tapTargetSize: tapTargetSize,
      motion: motion,
    );
    if (shadow == null) return style;
    return style.copyWith(
      slots: {
        ...style.slots,
        brutalShadowSlot: WidgetStatePropertyAll<BrutalShadow>(shadow),
      },
    );
  }

  /// What a press does; null disables the button.
  final VoidCallback? onPressed;

  /// What a long press does, when anything.
  final VoidCallback? onLongPress;

  /// What it shows, usually a [Text]: one line, cut short with an ellipsis
  /// when the button is narrower than it is. A [Text] stands with its
  /// capitals on the surface's middle; any other widget is laid out as given,
  /// in the surface's words style.
  final Widget child;

  /// A glyph before the text, 20 px.
  final Widget? icon;

  /// Whether the action destroys something (cancels a ticket, deletes an
  /// account): drawn in the danger colour, as `CupertinoDialogAction` names
  /// it.
  final bool isDestructiveAction;

  /// This button's style, over its kind's theme slot.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `alignment`, `textStyle`, `iconSize`, `mouseCursor`, `depth`,
  /// `shadows`, `tapTargetSize`, `motion`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final BrutalStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Whether its action is under way: the text give way to a spinner in
  /// their colour (the button keeps its size) and a press does nothing.
  final bool busy;

  final _ButtonKind _kind;

  BrutalSurfaceDecoration _face(
    BrutalThemeData theme,
    Set<WidgetState> states,
  ) => _buttonFace(
    theme,
    states,
    kind: _kind,
    destructive: isDestructiveAction,
    style: style,
  );

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawButton(
      mouseCursor: brutalCursor(
        _buttonLayers(theme, _kind, isDestructiveAction, style),
      ),
      onPressed: busy && onPressed != null ? _stay : onPressed,
      onLongPress: busy ? null : onLongPress,
      focusNode: focusNode,
      autofocus: autofocus,
      semanticValue: busy ? BrutalLocalizations.of(context).busyLabel : null,
      builder: (context, states, _) {
        final layered = RawStyleOf(
          _buttonLayers(theme, _kind, isDestructiveAction, style),
          states,
        );
        final face = _face(theme, states);
        final text = _kind == _ButtonKind.text;
        // Held down, a text button turns over: its rule rises behind its
        // words, which take the other ink.
        final held =
            text &&
            states.contains(WidgetState.pressed) &&
            !states.contains(WidgetState.disabled);
        final padding =
            layered.padding(Directionality.of(context)) ??
            (text
                ? EdgeInsets.zero
                : EdgeInsets.symmetric(
                    horizontal: 20 + theme.density.paddingDelta,
                  ));
        final least = layered.minimumSize ?? Size(0, theme.controlHeight);
        final minimum = Size(
          least.width,
          brutalGrownHeight(context, least.height),
        );
        final words = DefaultTextStyle.merge(
          // The face's words: the label's own colour is ink, which on
          // signal by night would be light words on orange.
          style: theme.textTheme.label
              .copyWith(
                color: held
                    ? theme.colors.onColor(face.foreground)
                    : face.foreground,
              )
              .merge(layered.textStyle),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          child: child is Text
              ? RawCapCenter(
                  capHeightFactor: BrutalTheme.of(context).capHeightFactor,
                  child: child,
                )
              : child,
        );
        final row = Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              IconTheme.merge(
                // The glyph grows with the words beside it.
                data: IconThemeData(
                  size: MediaQuery.textScalerOf(context)
                      .scale(layered.iconSize ?? 20),
                ),
                child: icon!,
              ),
              const SizedBox(width: BrutalSpacing.small),
            ],
            Flexible(
              child: text
                  ? _Underlined(
                      color: face.foreground,
                      width: theme.borderWidth,
                      press: brutalTravel(states),
                      child: words,
                    )
                  : words,
            ),
          ],
        );
        final Widget content = busy
            ? Stack(
                alignment: Alignment.center,
                children: [
                  // The words hold its size and still name it.
                  Opacity(opacity: 0, alwaysIncludeSemantics: true, child: row),
                  BrutalSpinner(size: 20, color: face.foreground),
                ],
              )
            : row;
        final align = layered.alignment ?? Alignment.center;
        return brutalTapTarget(
          context,
          layered,
          child: ConstrainedBox(
            constraints: brutalBox(layered, minimum),
            child: text
                ? BrutalSurface(
                    decoration: face.copyWith(travel: 0),
                    child: Padding(
                      padding: padding,
                      child: Align(
                        alignment: align,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: content,
                      ),
                    ),
                  )
                : AnimatedBrutalSurface(
                    decoration: face,
                    child: Padding(
                      padding: padding,
                      child: Align(
                        alignment: align,
                        widthFactor: 1,
                        heightFactor: 1,
                        child: content,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(EnumProperty<_ButtonKind>('kind', _kind))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(FlagProperty('busy', value: busy, ifTrue: 'busy'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
        ),
      )
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A button's style layers, nearest first: its own, the destructive slot
/// for a destructive one, then its kind's slot.
List<BrutalStyle?> _buttonLayers(
  BrutalThemeData theme,
  _ButtonKind kind,
  bool destructive,
  BrutalStyle? style,
) => [
  style,
  if (destructive) theme.destructiveButtonStyle,
  switch (kind) {
    _ButtonKind.framed => theme.framedButtonStyle,
    _ButtonKind.filled => theme.filledButtonStyle,
    _ButtonKind.text => theme.textButtonStyle,
  },
];

/// A button's surface in [states]: what [BrutalButton] and each half of
/// [BrutalSplitButton] draw.
BrutalSurfaceDecoration _buttonFace(
  BrutalThemeData theme,
  Set<WidgetState> states, {
  required _ButtonKind kind,
  required bool destructive,
  BrutalStyle? style,
  List<BrutalStyle?>? layers,
}) {
  final c = theme.colors;
  final layered = RawStyleOf(
    layers ?? _buttonLayers(theme, kind, destructive, style),
    states,
  );
  final disabled = states.contains(WidgetState.disabled);
  final pressed = states.contains(WidgetState.pressed);
  final focus = states.contains(WidgetState.focused)
      ? theme.focusColorOn(kind == _ButtonKind.text ? c.surface : c.foreground)
      : c.foreground.withValues(alpha: 0);
  const clear = Color(0x00000000);
  if (kind == _ButtonKind.text) {
    final words = disabled
        ? c.disabled
        : destructive
        ? c.danger
        : c.foreground;
    return layered.form(
      BrutalSurfaceDecoration(
        fill: clear,
        border: clear,
        foreground: layered.foregroundColor ?? words,
        focus: focus,
        borderWidth: 0,
        travel: pressed ? 1 : 0,
      ),
    );
  }
  if (disabled) {
    return layered.form(
      BrutalSurfaceDecoration(
        fill: layered.backgroundColor ?? c.surface,
        border: layered.ruleColor(c) ?? c.disabled,
        foreground: layered.foregroundColor ?? c.disabled,
        shadow: theme.shadowColor.withValues(alpha: 0),
      ),
    );
  }
  final fill = switch (kind) {
    _ButtonKind.filled => destructive ? c.danger : c.signal,
    _ => c.surface,
  };
  final words = switch (kind) {
    _ButtonKind.filled => destructive ? c.onDanger : c.onSignal,
    _ => destructive ? c.danger : c.foreground,
  };
  // A fill of the caller's own takes black or white words by contrast.
  final given = layered.backgroundColor;
  return layered.form(
    BrutalSurfaceDecoration(
      fill: given ?? fill,
      border: layered.side?.color ?? layered.sideColor ?? theme.ruleColor,
      foreground:
          layered.foregroundColor ?? (given == null ? words : c.onColor(given)),
      shadow: theme.shadowColor,
      // Half way into its shadow under a pointer; a press takes it home.
      travel: brutalTravel(states),
      focus: focus,
    ),
  );
}

/// A text button's words over its rule: 2 px at rest and 4 px under a
/// pointer; under a press it rises behind the words, a plate a little wider
/// than they are. It moves on the look's press spring.
class _Underlined extends StatefulWidget {
  const _Underlined({
    required this.color,
    required this.width,
    required this.press,
    required this.child,
  });

  final Color color;
  final double width;

  // How far into a press: 0 at rest, a half under a pointer, 1 held.
  final double press;
  final Widget child;

  @override
  State<_Underlined> createState() => _UnderlinedState();
}

class _UnderlinedState extends State<_Underlined>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press = AnimationController(vsync: this)
    ..value = widget.press;

  @override
  void didUpdateWidget(_Underlined old) {
    super.didUpdateWidget(old);
    if (old.press != widget.press) {
      BrutalTheme.of(context).motion.press
          .drive(_press, widget.press, mode: RawMotionScope.of(context));
    }
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _RulePainter(_press, widget.color, widget.width),
    child: Padding(
      padding: const EdgeInsets.only(bottom: BrutalSpacing.tight),
      child: widget.child,
    ),
  );
}

class _RulePainter extends CustomPainter {
  _RulePainter(this.press, this.color, this.width) : super(repaint: press);

  final Animation<double> press;
  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    // To half way the rule doubles; from there it rises to the words' top
    // and reaches past them at each side.
    final rise = ((press.value - 0.5) * 2).clamp(0.0, 1.0);
    final height = rise > 0
        ? 2 * width + (size.height - 2 * width) * rise
        : width + width * 2 * press.value.clamp(0.0, 0.5);
    final reach = BrutalSpacing.tight * rise;
    canvas.drawRect(
      Rect.fromLTRB(
        -reach,
        size.height - height,
        size.width + reach,
        size.height,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.color != color || old.width != width;
}

enum _IconButtonKind { framed, plain }

/// A square button holding one glyph. The unnamed constructor frames it in
/// the rule with its hard shadow, as [BrutalButton]; [BrutalIconButton.plain]
/// has no frame of its own, for a bar or a cell that frames it (the app bar's
/// actions), and inverts under a press.
///
/// [tooltip] names it for a screen reader. A null [onPressed] disables it.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `minimumSize` (its height
/// is the square's side), `fixedSize`, `alignment`, `iconSize`,
/// `mouseCursor`, `tapTargetSize` and the surface's fields (`side`, `shape`,
/// `shadows`, `depth`, `motion`, the builders, [brutalShadowSlot]), then
/// [BrutalThemeData.iconButtonStyle]'s.
///
/// ```dart
/// BrutalIconButton(onPressed: () => share(), tooltip: 'Share', icon: const Icon(LucideIcons.share2))
/// ```
class BrutalIconButton extends StatelessWidget {
  /// A framed glyph button with its shadow.
  const BrutalIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.framed;

  /// A glyph button with no frame, which inverts under a press.
  const BrutalIconButton.plain({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.isSelected,
    this.style,
    this.focusNode,
    this.autofocus = false,
  }) : _kind = _IconButtonKind.plain;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// The glyph, usually an [Icon].
  final Widget icon;

  /// What a screen reader calls it.
  final String tooltip;

  /// Whether it is on: a text-coloured typeface with paper glyph. Null (the default)
  /// makes it a plain button; true or false, a toggle a screen reader
  /// reads as on or off.
  final bool? isSelected;

  /// This button's style, over [BrutalThemeData.iconButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `alignment`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  final _IconButtonKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return RawButton(
      mouseCursor: brutalCursor([style, theme.iconButtonStyle]),
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      selected: isSelected ?? false,
      semanticSelected: isSelected,
      semanticLabel: tooltip,
      builder: (context, states, _) {
        final layered = RawStyleOf([style, theme.iconButtonStyle], states);
        final disabled = states.contains(WidgetState.disabled);
        final pressed = states.contains(WidgetState.pressed);
        final on = states.contains(WidgetState.selected);
        final plain = _kind == _IconButtonKind.plain;
        final inverted = on || (plain && pressed);
        final focus = states.contains(WidgetState.focused)
            ? theme.focusColorOn(
                plain && !inverted
                    ? (layered.backgroundColor ?? c.surface)
                    : c.foreground,
              )
            : c.foreground.withValues(alpha: 0);
        final face = layered.form(
          BrutalSurfaceDecoration(
            fill:
                layered.backgroundColor ??
                (inverted
                    ? c.foreground
                    : (plain ? c.foreground.withValues(alpha: 0) : c.surface)),
            border: plain
                ? c.foreground.withValues(alpha: 0)
                : disabled
                ? layered.ruleColor(c) ?? c.disabled
                : layered.sideColor ?? c.foreground,
            foreground:
                layered.foregroundColor ??
                (layered.backgroundColor != null
                    ? c.onColor(layered.backgroundColor!)
                    : disabled
                    ? c.disabled
                    : (inverted ? c.paper : c.foreground)),
            shadow: plain || disabled
                ? theme.shadowColor.withValues(alpha: 0)
                : theme.shadowColor,
            travel: plain ? 0 : brutalTravel(states),
            focus: focus,
            borderWidth: plain ? 0 : null,
          ),
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        return brutalTapTarget(
          context,
          layered,
          child: SizedBox.fromSize(
            size: layered.sizeOf(Size.square(side)),
            child: AnimatedBrutalSurface(
              decoration: face,
              // A plain key has no shadow to slide into: under a pointer
              // it takes a cell's rule.
              child: CustomPaint(
                foregroundPainter:
                    plain &&
                        brutalPointed(states) &&
                        !states.contains(WidgetState.focused)
                    ? BrutalKeyedRowPainter(face.foreground)
                    : null,
                child: Align(
                  alignment: layered.alignment ?? Alignment.center,
                  child: IconTheme.merge(
                    data: IconThemeData(size: layered.iconSize ?? 20),
                    child: icon,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      )
      ..add(
        DiagnosticsProperty<bool>('isSelected', isSelected, defaultValue: null),
      );
  }
}

/// A main action with a menu of other ways to do it beside it: two framed
/// surfaces 4 px apart, each with its hard shadow and its own press, the second
/// holding a triangle that turns over while the menu is open. [filled]
/// draws them in the signal colour, as a screen's main action.
///
/// A null [onPressed] disables the main half; the menu half stays. An
/// action whose `onPressed` is null shows disabled in the menu.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `padding`, `minimumSize`
/// (its height) and `textStyle` on both halves, then
/// [BrutalThemeData.filledButtonStyle]'s or
/// [BrutalThemeData.framedButtonStyle]'s.
///
/// ```dart
/// BrutalSplitButton(onPressed: save, actions: [BrutalMenuItem(label: Text('Save a copy'), onPressed: saveCopy), BrutalMenuItem(label: Text('Save as template'), onPressed: saveTemplate)], child: Text('Save'))
/// ```
class BrutalSplitButton extends StatelessWidget {
  /// A split button whose main action is [onPressed].
  const BrutalSplitButton({
    super.key,
    required this.onPressed,
    required this.actions,
    required this.child,
    this.filled = false,
    this.menuLabel,
    this.style,
  });

  /// What the main half shows, usually a [Text] (its text also name the
  /// main half to a screen reader); any other widget is laid out as given.
  final Widget child;

  /// The main action; null disables the main half.
  final VoidCallback? onPressed;

  /// The menu's actions.
  final List<BrutalMenuItem> actions;

  /// Whether the halves are a screen's main action, in the signal colour.
  final bool filled;

  /// What a screen reader calls the menu half; null: "More options".
  final String? menuLabel;

  /// Both halves' style, over the kind's theme slot. Its sizes hold both
  /// halves' height and the menu half's side; the main half is as long as
  /// its text. Its `tapTargetSize` raises each half's target, never under
  /// the base.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final kind = filled ? _ButtonKind.filled : _ButtonKind.framed;
    final layers = _buttonLayers(theme, kind, false, style);
    return RawSplitButton(
      label: brutalTextOf(child) ?? '',
      labelWidget: child,
      onPressed: onPressed,
      actions: [
        for (final item in actions)
          RawSplitAction(
            label: brutalTextOf(item.label) ?? '',
            labelWidget: item.label,
            onPressed: item.onPressed,
            data: item,
          ),
      ],
      menuLabel: menuLabel,
      minimumSize: Size.zero,
      // The main half gives way where the two are wider than the row
      // (large text on a phone): its label ends in an ellipsis.
      layoutBuilder: (context, main, toggle) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: main),
          const SizedBox(width: BrutalSpacing.tight),
          toggle,
        ],
      ),
      buttonBuilder: (context, details) {
        final RawSplitButtonDetails(:part, :states, :isOpen) = details;
        // The menu half stays pressed home while its menu is open.
        final now = {
          ...states,
          if (isOpen && part == RawSplitPart.toggle) WidgetState.pressed,
        };
        final layered = RawStyleOf(layers, now);
        final face = _buttonFace(
          theme,
          now,
          kind: kind,
          destructive: false,
          layers: layers,
        );
        final side = layered.minimumSize?.height ?? theme.controlHeight;
        final height = layered
            .sizeOf(Size.square(brutalGrownHeight(context, side)))
            .height;
        return brutalTapTarget(
          context,
          layered,
          child: SizedBox(
            height: height,
            width: part == RawSplitPart.toggle
                ? layered.sizeOf(Size.square(side)).width
                : null,
            child: AnimatedBrutalSurface(
              decoration: face,
              child: part == RawSplitPart.main
                  ? Padding(
                      padding:
                          layered.padding(Directionality.of(context)) ??
                          EdgeInsets.symmetric(
                            horizontal: 20 + theme.density.paddingDelta,
                          ),
                      child: Center(
                        widthFactor: 1,
                        child: brutalSlot(
                          child,
                          layered.text(
                            theme.textTheme.label.copyWith(
                              color: face.foreground,
                            ),
                          ),
                          (w, s) => RawCapCenter(
                            capHeightFactor: BrutalTheme.of(context)
                                .capHeightFactor,
                            child: Text(
                              w,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: s,
                            ),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  : Center(
                      child: _Turned(
                        open: isOpen,
                        child: CustomPaint(
                          size: const Size(12, 8),
                          painter: _TrianglePainter(face.foreground),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
      surfaceBuilder: (context, info, items) => FadeTransition(
        opacity: info.animation,
        child: BrutalMenuPanel(
          maxHeight: info.maxSize.height - theme.shadowReach,
          children: items,
        ),
      ),
      itemBuilder: (context, action, states) {
        final item = action.data! as BrutalMenuItem;
        return BrutalMenuRow(
          label: item.label,
          icon: item.icon,
          states: states,
          isDestructiveAction: item.isDestructiveAction,
          trailing: switch (item.shortcutLabel(context)) {
            final keys? => Text(keys),
            null => null,
          },
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('child', child))
      ..add(IntProperty('actions', actions.length))
      ..add(FlagProperty('filled', value: filled, ifTrue: 'filled'));
  }
}

/// [child] turned over (a half turn) while [open], on the look's quick
/// tween; still under Reduce Motion.
class _Turned extends StatelessWidget {
  const _Turned({required this.open, required this.child});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: open ? 0.5 : 0),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 140),
    builder: (context, turns, child) =>
        Transform.rotate(angle: turns * 6.283185307179586, child: child),
    child: child,
  );
}

class _TrianglePainter extends CustomPainter {
  _TrianglePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close(),
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}

/// A screen's one main action held over its content at the bottom end: a
/// 64 px signal square on its hard shadow, or, given a [label], a wider
/// slab with its text. Stand it in a Stack's bottom end, the page's
/// margin in from the edges, clear of the bottom bar.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `padding`, `minimumSize`
/// (its height, and its width without a label), `fixedSize`, `textStyle`,
/// `iconSize`, `mouseCursor` and the surface's fields (`side`, `shape`,
/// `shadows`, `depth`, `motion`, the builders, [brutalShadowSlot]), then
/// [BrutalThemeData.floatingButtonStyle]'s.
///
/// ```dart
/// BrutalFloatingButton(icon: Icon(LucideIcons.plus), tooltip: 'New event', onPressed: create)
/// ```
class BrutalFloatingButton extends StatelessWidget {
  /// A floating button reading [tooltip] to a screen reader.
  const BrutalFloatingButton({
    super.key,
    required this.onPressed,
    required this.icon,
    required this.tooltip,
    this.label,
    this.style,
  });

  /// What it does; null disables it.
  final VoidCallback? onPressed;

  /// Its icon.
  final Widget icon;

  /// What a screen reader calls it (and the label, when there is none).
  final String tooltip;

  /// Words beside the icon (usually a [Text]), making it the wide slab.
  final Widget? label;

  /// Its style, over [BrutalThemeData.floatingButtonStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    return RawToasterKeepClear(
      child: RawButton(
        mouseCursor: brutalCursor([style, theme.floatingButtonStyle]),
        onPressed: onPressed,
        semanticLabel: brutalTextOf(label) ?? tooltip,
        excludeSemantics: label == null || brutalTextOf(label) != null,
        builder: (context, states, _) {
          final layers = [style, theme.floatingButtonStyle];
          final layered = RawStyleOf(layers, states);
          final face = _buttonFace(
            theme,
            states,
            kind: _ButtonKind.filled,
            destructive: false,
            layers: layers,
          );
          final side = layered.minimumSize?.height ?? 64;
          // A round key is its square; with a label, as long as its words, and
          // as the style's sizes hold it.
          return ConstrainedBox(
            constraints: label == null
                ? BoxConstraints.tight(layered.sizeOf(Size.square(side)))
                : layered.boxOf(BoxConstraints.tightFor(height: side)),
            child: AnimatedBrutalSurface(
              decoration: face,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: label == null ? 0 : BrutalSpacing.large,
                    ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconTheme.merge(
                      data: IconThemeData(
                        size: layered.iconSize ?? 28,
                        color: face.foreground,
                      ),
                      child: icon,
                    ),
                    if (label != null) ...[
                      const SizedBox(width: BrutalSpacing.medium),
                      brutalSlot(
                        label!,
                        layered.text(
                          theme.textTheme.label.copyWith(
                            color: face.foreground,
                          ),
                        ),
                        (w, s) => RawCapCenter(
                          capHeightFactor: BrutalTheme.of(context)
                              .capHeightFactor,
                          child: Text(w, maxLines: 1, style: s),
                        ),
                        maxLines: 1,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('tooltip', tooltip))
      ..add(DiagnosticsProperty<Widget>('label', label, defaultValue: null));
  }
}

void _stay() {}

/// Brutal's state tones, for [BrutalButton.styleFrom]: a surface and its text
/// are their colours in every enabled state (a pointer slides the surface
/// half way into its shadow, a press sinks it home and focus marks it, so
/// none of them tints it); disabled, both fade to 38 %.
///
/// ```dart
/// RawStyle.from(backgroundColor: const Color(0xFFFFD23F), tones: const BrutalStateTones())
/// ```
class BrutalStateTones extends RawStateTones {
  /// Brutal's tones.
  const BrutalStateTones();

  static Color _faded(Color color, Set<WidgetState> states) =>
      states.contains(WidgetState.disabled)
      ? color.withValues(alpha: color.a * 0.38)
      : color;

  @override
  Color fill(Color base, Set<WidgetState> states) => _faded(base, states);

  @override
  Color foreground(Color base, Set<WidgetState> states) => _faded(base, states);

  @override
  Color? overlay(Color foreground, Set<WidgetState> states) => null;
}
