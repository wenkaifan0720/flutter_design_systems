/// Keycap's select: an alpha key that shows its value and, pressed, lays a
/// panel of the choices over the keyboard. Its list is every open list's:
/// the one highlighted row a plate inset in the panel, the chosen row ticked.
library;

import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'cap.dart';
import 'parts/keep_in_view.dart';
import 'parts/spring_value.dart';
import 'parts/type_ahead.dart';
import 'fields.dart' show KeycapField;
import 'theme.dart';

/// One choice in a [KeycapSelect].
///
/// ```dart
/// const KeycapSelectItem(value: 'md', label: Text('Markdown'))
/// ```
@immutable
class KeycapSelectItem<T> {
  /// A choice.
  const KeycapSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
    this.semanticLabel,
  });

  /// What choosing it gives.
  final T value;

  /// Its text.
  final Widget label;

  /// What a screen reader and typing ahead read it as: [label]'s text when
  /// it is a [Text].
  final String? semanticLabel;

  /// Whether it can be chosen.
  final bool enabled;

  /// What a screen reader and typing ahead read it as.
  String get labelText => semanticLabel ?? keycapTextOf(label) ?? '';
}

/// A select: an alpha key showing the chosen [value]'s text, a chevron at
/// its end. Pressed (or Down, Up, Space or Enter on it) it lays the
/// [items] over the keyboard, opened on the chosen one; from the keyboard
/// that row is highlighted, from a pointer none is until the pointer goes over one.
/// It takes its column's width at every width, as a text field does, so
/// the fields of a form stand on one edge.
///
/// ```dart
/// KeycapSelect<String>(labelText: 'Format', value: format, items: formats, onChanged: setFormat)
/// ```
class KeycapSelect<T> extends StatefulWidget {
  /// A select over [items].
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
    this.style,
  });

  /// The choices.
  final List<KeycapSelectItem<T>> items;

  /// The chosen value; null shows [hintText].
  final T? value;

  /// Called with a new choice; null turns the select off.
  final ValueChanged<T>? onChanged;

  /// The text over the select.
  final String? labelText;

  /// The label as a widget, in place of [labelText]'s text.
  final Widget? label;

  /// Help as a widget, in place of [helperText]'s.
  final Widget? helper;

  /// What is wrong as a widget, in place of [errorText]'s.
  final Widget? error;

  /// The select's name for a screen reader, when there is no [labelText].
  final String? semanticLabel;

  /// The text shown while nothing is chosen.
  final String? hintText;

  /// The hint as a widget, in place of [hintText]'s text.
  final Widget? hint;

  /// Help under the select.
  final String? helperText;

  /// What is wrong, under the select.
  final String? errorText;

  /// The key's focus node.
  final FocusNode? focusNode;

  /// Overrides for the key, over [KeycapThemeData.selectStyle].
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize` and `motion`.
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
    final walls = theme.profile.walls(theme.controlHeight);
    // The error of a field round it, as its own.
    final wrongField = RawInputDecorator.isErrorOf(context);

    Widget key(RawOverlayAnchor? anchor) {
      final open = anchor?.isOpen ?? false;
      return Listener(
        onPointerDown: (_) => _byPointer = true,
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
          onKeyEvent: anchor == null
              ? null
              : (node, event) {
                  if (event is KeyDownEvent) _byPointer = false;
                  final arrow =
                      event.logicalKey == LogicalKeyboardKey.arrowDown ||
                      event.logicalKey == LogicalKeyboardKey.arrowUp;
                  if (event is! KeyDownEvent || !arrow || anchor.isOpen) {
                    return KeyEventResult.ignored;
                  }
                  anchor.open();
                  return KeyEventResult.handled;
                },
          focusNode: _focus,
          expanded: anchor?.isOpen,
          // KeycapField names the key with its label.
          semanticLabel: widget.semanticLabel,
          semanticValue: chosen?.labelText,
          excludeSemantics: true,
          isError: errorText != null || widget.error != null || wrongField,
          builder: (context, states, _) {
            final layered = RawStyleOf(
              [style, theme.selectStyle],
              {
                ...states,
                if (errorText != null || widget.error != null || wrongField)
                  WidgetState.error,
              },
            );
            var face = keycapKeyDecoration(theme, KeycapKind.alpha, {
              ...states,
              if (open) WidgetState.focused,
            });
            if (open && !states.contains(WidgetState.pressed)) {
              // Held down while its list is open, in its own plastic.
              face = face.copyWith(travel: keycapLatchTravel);
            }
            if (!states.contains(WidgetState.focused) || open) {
              face = face.copyWith(focus: c.focus.withValues(alpha: 0));
            }
            if (((errorText != null || wrongField) && enabled) ||
                (layered.states.contains(WidgetState.error) &&
                    (layered.side != null || layered.sideColor != null))) {
              face = face.copyWith(
                edge: c.dangerText,
                focus: states.contains(WidgetState.focused) && !open
                    ? c.dangerText
                    : null,
              );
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
                          ),
                      child: Row(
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
                          keycapGlyph(
                            context,
                            RawGlyph.dropdown,
                            size: layered.iconSize ?? 18,
                            color: enabled ? c.textMuted : c.textDisabled,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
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

/// How an open list arrives over the keyboard: it settles the last few
/// pixels toward its key, opaque from its first frame, as plastic is: the
/// keys under it never show through its rows while it moves. It leaves the
/// same way.
///
/// ```dart
/// KeycapMenuReveal(animation: info.animation, child: list)
/// ```
class KeycapMenuReveal extends StatelessWidget {
  /// Reveals [child] as [animation] runs.
  const KeycapMenuReveal({
    super.key,
    required this.animation,
    required this.child,
    this.below = true,
  });

  /// From 0 (gone) to 1 (laid down).
  final Animation<double> animation;

  /// Whether the list opens below its key (it settles upward to it).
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

/// The panel every open list stands on (a select's, a menu's): keycap
/// plastic over the keyboard, its rows inset by [KeycapSpacing.tight] so
/// the highlighted row's plate sits concentric with its corners.
///
/// ```dart
/// KeycapMenuPanel(child: Column(children: rows))
/// ```
class KeycapMenuPanel extends StatelessWidget {
  /// A panel round [child].
  const KeycapMenuPanel({
    super.key,
    required this.child,
    this.maxHeight,
    this.scroll = true,
  });

  /// The rows.
  final Widget child;

  /// The tallest the panel stands before its rows scroll.
  final double? maxHeight;

  /// Whether the rows scroll inside it.
  final bool scroll;

  /// The panel's corner.
  static const double radius = 12;

  /// A row's plate's corner: concentric with the panel's.
  static const double rowRadius = radius - KeycapSpacing.tight;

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
        radius: BorderRadius.circular(radius),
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

/// One row of an open list: its text on the panel, the [highlighted] row on a
/// plate inset in it (modifier plastic by day; by night, when the panel is as
/// dark as a modifier key, alpha plastic, a step lighter than the panel), the
/// [chosen] row in medium weight with a tick at its end.
///
/// ```dart
/// KeycapMenuRow(label: const Text('Markdown'), height: 40, chosen: true)
/// ```
class KeycapMenuRow extends StatelessWidget {
  /// A row reading [label].
  const KeycapMenuRow({
    super.key,
    required this.label,
    required this.height,
    this.chosen = false,
    this.highlighted = false,
    this.enabled = true,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.inset = KeycapSpacing.medium,
  });

  /// The row's text.
  final Widget label;

  /// The space at each end of the row, inside the panel's own inset: text
  /// in a list a field opens stand on the field's text, so a well's list
  /// (its text 12 in) takes less than a key's (whose text stands inside
  /// its walls).
  final double inset;

  /// The row's height.
  final double height;

  /// Whether it is the chosen one.
  final bool chosen;

  /// Whether it is the one highlighted row.
  final bool highlighted;

  /// Whether it can be chosen.
  final bool enabled;

  /// A glyph before the text.
  final Widget? leading;

  /// Something at the row's end, before the tick: a shortcut, a chevron to
  /// a submenu.
  final Widget? trailing;

  /// Whether choosing it destroys something.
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
            borderRadius: BorderRadius.circular(KeycapMenuPanel.rowRadius),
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
    final text = RawCapCenter(
      child: keycapText(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.body
            .merge(style.textStyle)
            .copyWith(
              color: words,
              fontWeight: chosen ? FontWeight.w500 : FontWeight.w400,
            ),
      ),
    );
    const glyph = 18 + KeycapSpacing.medium;
    // On the night plate a row's end takes a key's hint, which reads on alpha
    // plastic; by day the two are the same.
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
      ..add(FlagProperty('chosen', value: chosen, ifTrue: 'chosen'))
      ..add(FlagProperty('highlighted', value: highlighted, ifTrue: 'lit'));
  }
}

/// The plate under an open list's highlighted row: modifier plastic by day
/// (darker than the panel); by night alpha plastic, a step lighter than the
/// panel, since there the panel is already as light as a modifier key.
Color _menuPlate(KeycapColors c) => c.brightness == Brightness.light
    ? Color.lerp(c.panel, c.modifier.top, 0.42)!
    : Color.lerp(c.panel, c.alpha.top, 0.9)!;

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.rowHeight,
    required this.lightChosen,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<KeycapSelectItem<T>> items;
  final T? value;
  final double rowHeight;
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

/// A menu's own style, laid over [KeycapThemeData.menuStyle] for the panel
/// and the rows under it: a menu's `style` reaches the rows its panel holds
/// through this.
class KeycapMenuLayer extends InheritedWidget {
  /// [style] for the menu under it.
  const KeycapMenuLayer({super.key, required this.style, required super.child});

  /// The menu's style; null leaves the theme's.
  ///
  /// Reads only `fill`, `foreground`, `overlay`, `padding` and `textStyle`.
  final KeycapStyle? style;

  /// The nearest menu's style.
  static KeycapStyle? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<KeycapMenuLayer>()?.style;

  @override
  bool updateShouldNotify(KeycapMenuLayer oldWidget) =>
      style != oldWidget.style;
}
