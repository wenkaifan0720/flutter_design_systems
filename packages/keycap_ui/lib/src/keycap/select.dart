/// A button that opens a list to choose one option from.
library;

import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/backlight.dart';
import 'parts/keep_in_view.dart';
import 'parts/spring_value.dart';
import 'parts/type_ahead.dart';
import 'fields.dart' show KeycapField;
import 'theme.dart';

/// An option of a [KeycapSelect].
///
/// ```dart
/// const KeycapSelectItem(value: 'md', label: Text('Markdown'))
/// ```
@immutable
class KeycapSelectItem<T> {
  /// An option for [value] with [label].
  const KeycapSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.semanticLabel,
  });

  /// The value that choosing it gives.
  final T value;

  /// The label.
  final Widget label;

  /// The name for a screen reader, which is also what typing in the open list
  /// looks for; null uses the text of [label].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;

  /// The name for a screen reader, which is also what typing in the open list
  /// looks for.
  String get labelText => semanticLabel ?? keycapTextOf(label) ?? '';
}

/// A button that shows the chosen option and opens a list to choose another
/// one. The arrow keys move through the list, Enter chooses and Escape closes
/// it. In a form with text fields, set [well].
///
/// ```dart
/// KeycapSelect<String>(labelText: 'Format', value: format, items: formats, onChanged: setFormat)
/// ```
class KeycapSelect<T> extends StatefulWidget {
  /// A select with [items], of which [value] is chosen.
  const KeycapSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.label,
    this.helper,
    this.error,
    this.semanticLabel,
    this.hintText,
    this.hint,
    this.helperText,
    this.errorText,
    this.focusNode,
    this.well = false,
    this.style,
  });

  /// The options, in order.
  final List<KeycapSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with the value the user chose; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// A widget in place of [labelText].
  final Widget? label;

  /// A widget in place of [helperText].
  final Widget? helper;

  /// A widget in place of [errorText].
  final Widget? error;

  /// The name for a screen reader, if there is no [labelText].
  final String? semanticLabel;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// A widget in place of [hintText].
  final Widget? hint;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it looks like a text field and not like a button, for a form with
  /// text fields.
  final bool well;

  /// The style; it overrides [KeycapThemeData.selectStyle]. It is for the
  /// button.
  ///
  /// Also uses `iconSize`, `mouseCursor`, `tapTargetSize` and `motion`.
  final KeycapStyle? style;

  @override
  State<KeycapSelect<T>> createState() => _KeycapSelectState<T>();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty('enabled', value: onChanged != null, ifFalse: 'disabled'),
      );
  }
}

class _KeycapSelectState<T> extends State<KeycapSelect<T>> {
  FocusNode? _ownFocus;

  FocusNode get _focus =>
      widget.focusNode ?? (_ownFocus ??= FocusNode(debugLabel: 'KeycapSelect'));

  // Whether the last thing to reach the key was a pointer (the list opens
  // with no row lit) or a key (the chosen row lit).
  bool _byPointer = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final KeycapSelect(
      :items,
      :value,
      :onChanged,
      :labelText,
      :hintText,
      :helperText,
      :errorText,
      :style,
    ) = widget;
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final chosen = items.where((i) => i.value == value).firstOrNull;
    final sized = RawStyleOf([style, theme.selectStyle], const {});
    final height = keycapControlSize(
      sized,
      Size(
        0,
        KeycapMetrics.grown(
          context,
          sized.minimumSize?.height ?? theme.controlHeight,
          theme.textTheme.body,
        ),
      ),
    ).height;
    final strength = keycapStrengthOf(theme, sized);
    final walls = keycapWalls(theme, theme.controlHeight, strength);
    // The error of a field round it, as its own.
    final wrongField = RawInputDecorator.isErrorOf(context);

    Widget key(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return Listener(
        onPointerDown: (_) => _byPointer = true,
        child: RawSelectKeys(
          isOpen: open,
          onOpen: anchor?.open,
          child: RawButton(
            mouseCursor: keycapCursor([style, theme.selectStyle]),
            onPressed: anchor == null
                ? null
                : () {
                    if (anchor.isOpen || _focus.hasPrimaryFocus) {
                      anchor.toggle();
                      return;
                    }
                    // A press focuses the key first, as a click does a native
                    // select, and opens the list once the focus has landed, so
                    // the list gives the keyboard back here when it closes.
                    _focus.requestFocus();
                    scheduleMicrotask(anchor.open);
                  },
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent) _byPointer = false;
              return KeyEventResult.ignored;
            },
            focusNode: _focus,
            expanded: anchor?.isOpen,
            // KeycapField names the key with its label.
            semanticLabel: widget.semanticLabel,
            semanticValue: chosen?.labelText,
            excludeSemantics: true,
            isError: errorText != null || widget.error != null || wrongField,
            builder: (context, states, _) {
              if (widget.well) {
                return KeycapChoiceWell(
                  states: states,
                  open: open,
                  enabled: enabled,
                  wrong:
                      errorText != null || widget.error != null || wrongField,
                  empty: chosen == null,
                  style: style,
                  icon: RawGlyph.dropdown,
                  child: chosen?.label ?? widget.hint ?? Text(hintText ?? ''),
                );
              }
              final layered = RawStyleOf(
                [style, theme.selectStyle],
                {
                  ...states,
                  if (errorText != null || widget.error != null || wrongField)
                    WidgetState.error,
                },
              );
              var face = keycapKeyDecoration(
                theme,
                KeycapKind.alpha,
                {...states, if (open) WidgetState.focused},
                strength: strength,
                ground: KeycapGroundScope.of(context),
              );
              if (open && !states.contains(WidgetState.pressed)) {
                // Held down while its list is open, in its own plastic.
                face = face.copyWith(travel: keycapLatchTravel);
              }
              if (!states.contains(WidgetState.focused) || open) {
                face = face.copyWith(
                  focus: keycapFocusLight(c).withValues(alpha: 0),
                );
              }
              // Wrong: the key's own plastic takes the danger tint; the
              // message and its lamp say why.
              if ((errorText != null || wrongField) && enabled) {
                face = keycapWrongFace(face, c);
              }
              face = layered.on(face, theme.shapeScheme.corners);
              final words = !enabled
                  ? c.textDisabled
                  : chosen == null
                  ? c.textMuted
                  : face.legend;
              return RawTapTargetPadding(
                minSize: layered.tapTargetSize,
                child: keycapSized(
                  layered,
                  SizedBox(
                    height: height,
                    child: AnimatedKeycapCap(
                      motion: layered.motion,
                      decoration: face,
                      walls: walls,
                      child: Padding(
                        padding:
                            layered.padding(Directionality.of(context)) ??
                            EdgeInsetsDirectional.only(
                              start:
                                  KeycapSpacing.medium +
                                  theme.density.paddingDelta / 2,
                              end: KeycapSpacing.small + 2,
                            ).add(keycapLegendPadding(theme, 0, strength)),
                        child: keycapLegendPlaced(
                          theme,
                          Row(
                            children: [
                              Expanded(
                                child: RawCapCenter(
                                  child: keycapText(
                                    chosen?.label ??
                                        widget.hint ??
                                        Text(hintText ?? ''),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.body
                                        .merge(layered.textStyle)
                                        .copyWith(color: words),
                                  ),
                                ),
                              ),
                              const SizedBox(width: KeycapSpacing.small),
                              KeycapListArrow(
                                open: open,
                                child: keycapGlyph(
                                  context,
                                  RawGlyph.dropdown,
                                  size: layered.iconSize ?? 18,
                                  color: enabled ? c.textMuted : c.textDisabled,
                                ),
                              ),
                            ],
                          ),
                          strength,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    }

    final Widget box = !enabled
        ? key(null)
        : RawPopover(
            motion: RawMotion.spring(
              dampingRatio: KeycapTheme.of(context)
                  .motion
                  .panelSpring
                  .dampingRatio,
              stiffness: KeycapTheme.of(context).motion.panelSpring.stiffness,
            ),
            closeMotion: keycapListCloses(context),
            arrowKeyNavigation: true,
            semanticLabel:
                widget.semanticLabel ?? labelText ?? keycapTextOf(widget.label),
            placement: const RawPopoverPlacement(
              gap: KeycapSpacing.tight + 2,
              margin: KeycapSpacing.small,
            ),
            anchorBuilder: (context, anchor) => key(anchor),
            overlayBuilder: (context, info) => KeycapMenuReveal(
              animation: info.animation,
              below: info.side != RawPopoverSide.above,
              child: _SelectList<T>(
                items: items,
                value: value,
                rowHeight: height,
                // The top of a key is inside its walls, a well has none.
                inset: keycapListInset(theme) + (widget.well ? 0 : walls.side),
                lightChosen: !_byPointer,
                maxHeight: info.maxSize.height,
                onChosen: (v) {
                  info.close();
                  onChanged(v);
                },
              ),
            ),
          );
    final field = KeycapField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      label: widget.label,
      helper: widget.helper,
      error: widget.error,
      enabled: enabled,
      focusNode: _focus,
      child: box,
    );
    return field;
  }
}

/// The recessed surface of a field that opens a list, a calendar or a time,
/// with its value and an icon at the end.
class KeycapChoiceWell extends StatelessWidget {
  /// A surface with [child].
  const KeycapChoiceWell({
    super.key,
    required this.states,
    required this.open,
    required this.enabled,
    required this.wrong,
    required this.empty,
    required this.style,
    required this.icon,
    this.iconSize = 18,
    this.lines = 1,
    required this.child,
  });

  /// Its states, such as hovered or focused.
  final Set<WidgetState> states;

  /// Whether what it opens is open.
  final bool open;

  /// Whether it can be used.
  final bool enabled;

  /// Whether it shows an error.
  final bool wrong;

  /// Whether [child] is a hint and not a value.
  final bool empty;

  /// The style; it overrides [KeycapThemeData.selectStyle].
  final KeycapStyle? style;

  /// The icon at the end.
  final RawGlyph icon;

  /// The size of the icon.
  final double iconSize;

  /// The most lines [child] can take.
  final int lines;

  /// The value, or the hint.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.selectStyle, theme.textFieldStyle],
      {...states, if (wrong) WidgetState.error},
    );
    final height = KeycapMetrics.grown(
      context,
      layered.minimumSize?.height ?? theme.controlHeight,
      theme.textTheme.body,
    );
    return RawTapTargetPadding(
      minSize: layered.tapTargetSize,
      child: keycapSized(
        layered,
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: height,
            maxHeight: lines == 1 ? height : double.infinity,
          ),
          child: KeycapWell(
            outlineStyle: layered,
            radius: BorderRadius.circular(theme.radius(RawCorner.small)),
            backgroundColor:
                layered.backgroundColor ??
                (enabled ? null : Color.lerp(c.well, c.background, 0.6)),
            borderColor:
                enabled && (open || states.contains(WidgetState.focused))
                ? keycapFocusLight(c)
                : null,
            clip: false,
            child: Padding(
              padding:
                  layered.padding(Directionality.of(context)) ??
                  EdgeInsets.symmetric(
                    horizontal:
                        KeycapSpacing.medium + theme.density.paddingDelta / 2,
                    vertical: lines == 1 ? 0 : KeycapSpacing.tight,
                  ),
              child: Row(
                children: [
                  Expanded(
                    child: RawCapCenter(
                      child: keycapText(
                        child,
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.body
                            .merge(layered.textStyle)
                            .copyWith(
                              color: !enabled
                                  ? c.textDisabled
                                  : empty
                                  ? c.textMuted
                                  : layered.foregroundColor ?? c.text,
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(width: KeycapSpacing.small),
                  // The sign of a calendar or a clock stays as it is.
                  KeycapListArrow(
                    open: open && icon == RawGlyph.dropdown,
                    child: keycapGlyph(
                      context,
                      icon,
                      size: layered.iconSize ?? iconSize,
                      color: enabled ? c.textMuted : c.textDisabled,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The arrow of a field that opens a list. It points up while the list is open.
class KeycapListArrow extends StatelessWidget {
  /// An arrow made from [child].
  const KeycapListArrow({super.key, required this.open, required this.child});

  /// Whether the list is open.
  final bool open;

  /// The arrow for a closed list, which points down.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final turns = open ? .5 : 0.0;
    Widget turned(double turns) =>
        Transform.rotate(angle: turns * 2 * math.pi, child: child);
    if (rawReduceMotionOf(context)) return turned(turns);
    return KeycapSpringValue(
      value: turns,
      spring: KeycapTheme.of(context).motion.panel,
      builder: (context, turns, _) => turned(turns),
    );
  }
}

/// How a list, a menu or a popover closes: in half the time it opens in. As a
/// key isn't see-through it doesn't fade; once it has moved it has to go.
RawMotion keycapListCloses(BuildContext context) => RawMotion.spring(
  dampingRatio: 1,
  stiffness: 4 * KeycapTheme.of(context).motion.panelSpring.stiffness,
);

/// Shows the open list of a menu: it moves a little from its button. For a menu
/// of your own.
///
/// ```dart
/// KeycapMenuReveal(animation: info.animation, child: list)
/// ```
class KeycapMenuReveal extends StatelessWidget {
  /// Shows [child] as [animation] says.
  const KeycapMenuReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// From 0, closed, to 1, open.
  final Animation<double> animation;

  /// Whether the list opens below its button.
  final bool below;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) {
      final t = animation.value;
      return Transform.translate(
        offset: Offset(0, (1 - t) * (below ? -6 : 6)),
        child: child,
      );
    },
  );
}

/// The panel of an open list, such as that of a select or a menu. For a list of
/// your own.
///
/// ```dart
/// KeycapMenuPanel(child: Column(children: rows))
/// ```
class KeycapMenuPanel extends StatelessWidget {
  /// A panel with [child].
  const KeycapMenuPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.scroll = true,
  });

  /// The rows.
  final Widget child;

  /// The largest height; more rows than fit scroll.
  final double? maxHeight;

  /// Whether the rows scroll.
  final bool scroll;

  /// No component uses it; use [radiusOf].
  @Deprecated('Use radiusOf, the corner of the theme\'s cards.')
  static const double radius = 12;

  /// No component uses it; use [rowRadiusOf].
  @Deprecated('Use rowRadiusOf.')
  static const double rowRadius = 8;

  /// The corner radius of the panel in [theme].
  static double radiusOf(KeycapThemeData theme) =>
      theme.radius(RawCorner.medium);

  /// The corner radius of a row in [theme], which fits that of the panel.
  static double rowRadiusOf(KeycapThemeData theme) =>
      math.max(0, radiusOf(theme) - KeycapSpacing.tight);

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final style = RawStyleOf([
      KeycapMenuLayer.of(context),
      theme.menuStyle,
    ], const {});
    final pad =
        style.padding(Directionality.of(context)) ??
        const EdgeInsets.all(KeycapSpacing.tight);
    return Padding(
      // Room under the panel for its shadow.
      padding: const EdgeInsets.only(bottom: KeycapSpacing.small),
      child: KeycapPanel(
        color: style.backgroundColor,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxHeight ?? double.infinity),
          child: scroll
              ? SingleChildScrollView(padding: pad, child: child)
              : Padding(padding: pad, child: child),
        ),
      ),
    );
  }
}

/// The space at the sides of a row in the list of a field. The text of the row
/// is then in line with that of the field.
double keycapListInset(KeycapThemeData theme) =>
    KeycapSpacing.medium + theme.density.paddingDelta / 2 - KeycapSpacing.tight;

/// A row of an open list. It only draws the row; your list handles the presses.
///
/// ```dart
/// KeycapMenuRow(label: const Text('Markdown'), height: 40, chosen: true)
/// ```
class KeycapMenuRow extends StatelessWidget {
  /// A row with [label].
  const KeycapMenuRow({
    super.key,
    required this.label,
    required this.height,
    this.note,
    this.chosen = false,
    this.highlighted = false,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.inset = KeycapSpacing.medium,
  });

  /// The label.
  final Widget label;

  /// A less important text below the [label].
  final Widget? note;

  /// The space at the sides.
  final double inset;

  /// The height.
  final double height;

  /// Whether it is the chosen row.
  final bool chosen;

  /// Whether the pointer or the keyboard is on it.
  final bool highlighted;

  /// Whether it can be chosen.
  final bool enabled;

  /// An icon before the label.
  final Widget? leading;

  /// A widget at the end, such as a shortcut.
  final Widget? trailing;

  /// Whether it destroys something. Its label is then red.
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final style = RawStyleOf(
      [KeycapMenuLayer.of(context), theme.menuStyle],
      {
        if (highlighted) WidgetState.hovered,
        if (chosen) WidgetState.selected,
        if (!enabled) WidgetState.disabled,
      },
    );
    final plate =
        (highlighted ? style.overlayColor?.resolve(style.states) : null) ??
        _menuPlate(c);
    final words =
        style.foregroundColor ??
        (!enabled
            ? c.textDisabled
            : isDestructiveAction
            ? c.dangerText
            : c.text);
    return SizedBox(
      height: KeycapMetrics.grown(context, height, theme.textTheme.body),
      child: KeycapSpringColor(
        color: highlighted && enabled ? plate : plate.withValues(alpha: 0),
        darken: KeycapTheme.of(context).motion.press,
        lighten: KeycapTheme.of(context).motion.colour,
        builder: (context, color, child) => DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(
              KeycapMenuPanel.rowRadiusOf(theme),
            ),
          ),
          child: child,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: inset),
          child: trailing == null
              ? Row(children: _children(theme, style, words, null))
              // The words come first: where they and the row's end don't
              // fit side by side (large text on a phone), the end prints
              // smaller rather than cut the words.
              : LayoutBuilder(
                  builder: (context, box) =>
                      Row(children: _children(theme, style, words, box)),
                ),
        ),
      ),
    );
  }

  List<Widget> _children(
    KeycapThemeData theme,
    RawStyleOf style,
    Color words,
    BoxConstraints? box,
  ) {
    final c = theme.colors;
    final name = keycapText(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.body
          .merge(style.textStyle)
          .copyWith(
            color: words,
            fontWeight: chosen ? FontWeight.w500 : FontWeight.w400,
          ),
    );
    final text = switch (note) {
      null => RawCapCenter(child: name),
      // Two lines stand on the row's middle together.
      final note => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          name,
          keycapText(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.secondary.copyWith(
              color: enabled ? c.textMuted : c.textDisabled,
            ),
          ),
        ],
      ),
    };
    const glyph = 18 + KeycapSpacing.medium;
    // On the dark plate a row's end takes a key's hint, which reads on alpha
    // plastic; in light mode the two are the same.
    final muted = highlighted && enabled ? c.hintOnKey : c.textMuted;
    return [
      if (leading != null) ...[
        IconTheme.merge(
          data: IconThemeData(size: 18, color: words),
          child: leading!,
        ),
        const SizedBox(width: KeycapSpacing.medium),
      ],
      if (box == null)
        Expanded(child: text)
      else
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: math.max(
              0,
              box.maxWidth -
                  (leading == null ? 0 : glyph) -
                  (chosen ? glyph : 0) -
                  KeycapSpacing.medium,
            ),
          ),
          child: text,
        ),
      if (trailing != null)
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: KeycapSpacing.medium,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: DefaultTextStyle(
                  style: theme.textTheme.figure.copyWith(
                    color: enabled ? muted : c.textDisabled,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(size: 16, color: muted),
                    child: trailing!,
                  ),
                ),
              ),
            ),
          ),
        ),
      if (chosen) ...[
        const SizedBox(width: KeycapSpacing.medium),
        Builder(
          builder: (context) =>
              keycapGlyph(context, RawGlyph.check, size: 18, color: words),
        ),
      ],
    ];
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'))
      ..add(FlagProperty('highlighted', value: highlighted, ifTrue: 'lit'));
  }
}

/// The colour of the highlighted row in a list.
Color _menuPlate(KeycapColors c) => c.brightness == Brightness.light
    ? Color.lerp(c.panel, c.modifier.top, 0.42)!
    : Color.lerp(c.panel, c.alpha.top, 0.9)!;

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.rowHeight,
    required this.inset,
    required this.lightChosen,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<KeycapSelectItem<T>> items;
  final T? value;
  final double rowHeight;
  final double inset;
  final bool lightChosen;
  final double maxHeight;
  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  late final List<FocusNode> _nodes = [
    for (final item in widget.items) FocusNode(debugLabel: item.labelText),
  ];

  // The row the keyboard starts on: the chosen one, else the first that
  // can be chosen; -1 when none can. It asks for the focus as the list
  // mounts, and the popover keeps it there, in view.
  late final int _first = () {
    final items = widget.items;
    final at = items.indexWhere((i) => i.enabled && i.value == widget.value);
    return at >= 0 ? at : items.indexWhere((i) => i.enabled);
  }();

  // The one lit row: where the pointer or the keyboard last went. The row
  // the keyboard starts on is lit only when the keyboard opened the list.
  late int? _lit = widget.lightChosen && _first >= 0 ? _first : null;

  // Until the keyboard first lands, on the row it starts on: that landing
  // lights nothing.
  late bool _quiet = _first >= 0;

  @override
  void initState() {
    super.initState();
    keycapKeepInView(_nodes);
    for (final (i, node) in _nodes.indexed) {
      node.addListener(() {
        if (!node.hasPrimaryFocus) return;
        if (_quiet) {
          _quiet = false;
          if (i == _first) return;
        }
        if (_lit != i) setState(() => _lit = i);
      });
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final rowHeight = widget.rowHeight - KeycapSpacing.tight;
    return KeycapMenuPanel(
      maxHeight: widget.maxHeight,
      child: KeycapTypeAhead(
        labels: [for (final item in items) item.labelText],
        nodes: [
          for (final (i, item) in items.indexed)
            item.enabled ? _nodes[i] : null,
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, item) in items.indexed)
              MouseRegion(
                // The lit row follows the pointer; the keys go on from it.
                onEnter: item.enabled
                    ? (_) {
                        if (_lit != i) setState(() => _lit = i);
                        _nodes[i].requestFocus();
                      }
                    : null,
                child: RawButton(
                  onPressed: item.enabled
                      ? () => widget.onChosen(item.value)
                      : null,
                  focusNode: _nodes[i],
                  autofocus: i == _first,
                  selected: item.value == widget.value,
                  semanticSelected: item.value == widget.value,
                  semanticLabel: item.labelText,
                  excludeSemantics: true,
                  builder: (context, states, _) => KeycapMenuRow(
                    label: item.label,
                    height: rowHeight,
                    inset: widget.inset,
                    enabled: item.enabled,
                    chosen: item.value == widget.value,
                    highlighted:
                        item.enabled &&
                        (_lit == i || states.contains(WidgetState.pressed)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Gives the panel and the rows of a menu the [style] of that menu.
class KeycapMenuLayer extends InheritedWidget {
  /// Gives [style] to the menu in it.
  const KeycapMenuLayer({super.key, required this.style, required super.child});

  /// The style; it overrides [KeycapThemeData.menuStyle]. Uses only
  /// `backgroundColor`, `foregroundColor`, `overlayColor`, `padding` and
  /// `textStyle`.
  final KeycapStyle? style;

  /// The style of the menu round [context], or null.
  static KeycapStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapMenuLayer>()?.style;

  @override
  bool updateShouldNotify(KeycapMenuLayer oldWidget) =>
      style != oldWidget.style;
}
