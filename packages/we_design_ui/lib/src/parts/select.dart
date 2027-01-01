import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'ground.dart';
import 'opening.dart';
import 'row_face.dart';
import 'sheet.dart';
import 'text_field.dart';

/// An option of a [WeSelect].
///
/// {@category Inputs}
@immutable
class WeSelectItem<T> {
  /// An option with [value] and [label].
  const WeSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value.
  final T value;

  /// The label.
  final String label;

  /// Whether it can be selected.
  final bool enabled;
}

/// A field that opens a list of options and shows the selected one.
///
/// On a phone the list is a sheet at the bottom, otherwise a menu.
///
/// For a long list, use a [WeCombobox], where the user can type.
///
/// ```dart
/// WeSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       WeSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class WeSelect<T extends Object> extends StatelessWidget {
  /// A field with [items].
  const WeSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.required = false,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  }) : semanticLabel = null,
       _pill = false;

  /// A small button that shows the selected option and opens a menu, such as to
  /// sort a list.
  ///
  /// ```dart
  /// WeSelect<Shown>.pill(
  ///   semanticLabel: 'Show',
  ///   items: const [
  ///     WeSelectItem(value: Shown.all, label: 'All tasks'),
  ///     WeSelectItem(value: Shown.mine, label: 'My tasks'),
  ///   ],
  ///   value: shown,
  ///   onChanged: (next) => setState(() => shown = next),
  /// )
  /// ```
  const WeSelect.pill({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
    this.hintText,
    this.focusNode,
    this.statesController,
    this.style,
    this.menuStyle,
  }) : labelText = null,
       helperText = null,
       errorText = null,
       required = false,
       _pill = true;

  final bool _pill;

  /// The options, in order.
  final List<WeSelectItem<T>> items;

  /// The selected value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label.
  final String? labelText;

  /// The name of a [WeSelect.pill] for a screen reader.
  final String? semanticLabel;

  /// Shown while nothing is selected.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text, shown instead of [helperText]; null when there is no
  /// error.
  final String? errorText;

  /// Whether it must be filled in. The label then has a mark.
  final bool required;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// The style of the field, over [WeThemeData.selectStyle].
  final WeStyle? style;

  /// The style of the menu, over [WeThemeData.menuStyle].
  final WeStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final sheet = !_pill && weInSheet(context);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText ?? semanticLabel,
      displayStringForOption: _label,
      // Opened with a press the keys go on from the choice made.
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      presentation: sheet
          ? RawSelectRoute<T>(
              (context, menu) => weSheetRoute<T>(
                context,
                title: labelText == null ? null : Text(labelText!),
                semanticLabel: labelText ?? semanticLabel,
                flush: true,
                builder: menu.buildList,
              ),
            )
          : RawSelectPopover<T>(
              motion: weOpeningMotion,
              placement: RawPopoverPlacement(gap: 4, matchAnchorWidth: !_pill),
              surfaceBuilder: (context, info, menu) => WeMenuPanel(
                animation: info.animation,
                style: menuStyle,
                child: _pill
                    ? ConstrainedBox(
                        constraints: BoxConstraints.loose(info.maxSize)
                            .copyWith(minWidth: 160),
                        child: IntrinsicWidth(child: menu.buildList(context)),
                      )
                    : menu.buildList(context),
              ),
            ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: WePart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => _pill
            ? _button(
                context,
                WePart(context, layers, states),
                field.label ?? hintText ?? '',
              )
            : weChoiceField(
                context,
                layers,
                states,
                shown: field.label,
                hintText: hintText,
              ),
      ),
      optionBuilder: (context, option, states) => WeMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        lined: option != items.first.value,
        style: menuStyle,
      ),
    );
    if (_pill) return select;
    return weField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      inside: true,
      child: select,
    );
  }

  Widget _button(BuildContext context, WePart part, String shown) {
    final c = part.colors;
    final least = part.look.minimumSize;
    return WePressable(
      child: part.surface(
        WeFace(fill: c.fill, veil: part.veil, radius: part.corners.small),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? part.smallHeight,
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsetsDirectional.fromSTEB(
                12,
                part.smallRoom,
                8,
                part.smallRoom,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Flexible(
                  child: Text(
                    shown,
                    style: part.text(part.type.smallLabel, part.ink(c.ink)),
                  ),
                ),
                WeIcon(
                  WeIcons.chevronDown,
                  size: 16,
                  color: part.iconInk(c.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(IntProperty('items', items.length))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The box of a menu.
class WeMenuPanel extends StatelessWidget {
  /// A box for [child].
  const WeMenuPanel({
    super.key,
    this.animation,
    this.style,
    this.linedAlike = false,
    required this.child,
  });

  /// How visible it is, from 0 to 1.
  final Animation<double>? animation;

  /// Its style, over [WeThemeData.menuStyle].
  final WeStyle? style;

  /// Whether every row has a line above it; the box then hides the first one.
  final bool linedAlike;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) => WeOverPage(builder: _panel);

  Widget _panel(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).menuStyle,
    ], const {});
    final face = part.face(
      WeFace(
        fill: part.colors.raised,
        // White over a white card: the shadow alone gives no edge.
        line: part.colors.line,
        lineWidth: weLine,
        radius: part.corners.menu,
        lift: 1,
      ),
    );
    return WeOpening(
      face: face,
      animation: animation,
      child: RawClipRRect(
        borderRadius: face.corners ?? BorderRadius.circular(part.corners.menu),
        child: WeGround.raised(
          child: linedAlike
              ? Stack(
                  children: [
                    child,
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: weLine,
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: Color.alphaBlend(
                            face.line ?? const Color(0x00000000),
                            face.fill,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : child,
        ),
      ),
    );
  }
}

/// The box for a [list] of options that are found by typing.
Widget weOptions(Widget list, {Animation<double>? animation, WeStyle? style}) =>
    WeMenuPanel(
      animation: animation,
      style: style,
      linedAlike: true,
      child: list,
    );

// The greys of a row under a pointer, and of one that is held or that the arrow
// keys are at. In the dark WeUI's two greys are one: a step to either side of it.
({Color over, Color held}) _greysOf(WeColors c) => c.fill == c.line
    ? (
        over: c.fill.withValues(alpha: c.fill.a * 2 / 3),
        held: c.line.withValues(alpha: c.line.a * 4 / 3),
      )
    : (over: c.fill, held: c.line);

/// A row of a menu.
class WeMenuRow extends StatelessWidget {
  /// A row in [states].
  const WeMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen,
    this.lined = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// The states of the row.
  final Set<WidgetState> states;

  /// Whether it has a check mark; null for an action.
  final bool? chosen;

  /// Whether there is a line above it.
  final bool lined;

  /// An icon before the label.
  final Widget? leading;

  /// A text or an icon after the label.
  final Widget? trailing;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// Its style, over [WeThemeData.menuStyle].
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(
      context,
      [
        for (final layer in [style, WeTheme.of(context).menuStyle])
          weItemStyle(layer),
      ],
      {...states, if (chosen ?? false) WidgetState.selected},
    );
    final c = part.colors;
    final greys = _greysOf(c);
    final ink = part.ink(isDestructiveAction ? c.danger : c.ink);
    final row = WeSurface(
      // The row the arrow keys are at is as grey as one that is held.
      face: WeFace(
        veil: part.isDisabled
            ? null
            : part.isPressed || part.isFocused
            ? greys.held
            : part.isHovered
            ? greys.over
            : null,
        radius: 0,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: part.menuHeight),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: weSide,
            vertical: part.rowRoom,
          ),
          child: weWords(
            Row(
              children: [
                if (leading case final glyph?) ...[
                  glyph,
                  const SizedBox(width: 12),
                ],
                Expanded(child: label),
                if (trailing case final end?) ...[
                  const SizedBox(width: weSide),
                  DefaultTextStyle.merge(
                    style: part.type.secondary.copyWith(
                      color: part.isDisabled ? c.inkOff : c.inkMuted,
                    ),
                    child: end,
                  ),
                ],
                if (chosen ?? false) ...[
                  const SizedBox(width: weSide),
                  WeIcon(WeIcons.done, size: 20, color: c.accent),
                ],
              ],
            ),
            style: part.text(part.type.body, ink),
            icon: part.iconInk(isDestructiveAction ? c.danger : c.ink),
            iconSize: part.look.iconSize ?? 20,
          ),
        ),
      ),
    );
    return WePressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: lined
          ? Stack(
              children: [
                row,
                const PositionedDirectional(
                  start: weSide,
                  end: 0,
                  top: 0,
                  child: WeHairline(),
                ),
              ],
            )
          : row,
    );
  }
}

/// An action in a [WeMenu], or a line between actions.
///
/// {@category Actions}
typedef WeMenuEntry = RawMenuEntry;

/// A menu of actions that opens from a button.
///
/// [builder] builds the button and opens the menu with `anchor.toggle`.
///
/// ```dart
/// WeMenu(
///   entries: [
///     WeMenuEntry(label: 'Rename', onPressed: rename),
///     const WeMenuEntry.divider(),
///     WeMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => WeIconButton(
///     icon: const WeIcon(WeIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class WeMenu extends StatelessWidget {
  /// A menu with [entries].
  const WeMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.alignEnd = false,
    this.style,
  });

  /// The rows, in order.
  final List<WeMenuEntry> entries;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether its end is at the end of the button instead of its start at the
  /// start.
  final bool alignEnd;

  /// Its style, over [WeThemeData.menuStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A WeMenu opens no menu from a menu.',
    );
    return RawPopover(
      motion: weOpeningMotion,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
        gap: 4,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => weMenuList(info, [
        for (final (i, entry) in entries.indexed)
          if (entry.divider)
            const WeMenuLine()
          else
            _row(context, entry, info, lined: i > 0 && !entries[i - 1].divider),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    WeMenuEntry entry,
    RawPopoverInfo info, {
    required bool lined,
  }) {
    final run = entry.onPressed;
    // The row under the pointer and the row the arrow keys are at are one.
    return RawMenuRow(
      onPressed: run == null
          ? null
          : () {
              info.closeFor(RawOpenChangeReason.itemPress);
              run();
            },
      checked: entry.checked,
      semanticLabel: entry.label,
      builder: (context, states) =>
          weMenuEntryRow(entry, states, lined: lined, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'alignEnd',
          value: alignEnd,
          ifTrue: 'ends with its button',
        ),
      )
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// The row of [entry] in a menu.
Widget weMenuEntryRow(
  WeMenuEntry entry,
  Set<WidgetState> states, {
  bool lined = false,
  WeStyle? style,
}) => WeMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked,
  lined: lined,
  leading: entry.leading,
  trailing: entry.isSubmenu
      ? const WeRowArrow()
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The entries with a line above them.
Set<WeMenuEntry> weLinedEntries(List<WeMenuEntry> entries) => {
  for (final (i, entry) in entries.indexed) ...{
    if (i > 0 && !entry.divider && !entries[i - 1].divider) entry,
    if (entry.children case final inside?) ...weLinedEntries(inside),
  },
};

/// The box with the [rows] of a menu.
Widget weMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  WeStyle? style,
  double? width,
}) => WeMenuPanel(
  animation: info.animation,
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: width ?? 200,
      maxWidth: width ?? 320,
      maxHeight: info.maxSize.height,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    ),
  ),
);

/// The line between two groups of actions in a menu.
class WeMenuLine extends StatelessWidget {
  /// A line.
  const WeMenuLine({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 8,
    child: ColoredBox(color: WeTheme.of(context).colors.fill),
  );
}

/// The closed field of a select or a date, with the text [shown] or [hintText],
/// and [icon] or an arrow.
Widget weChoiceField(
  BuildContext context,
  List<WeStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  WeIconData? icon,
}) {
  final part = WePart(context, layers, states);
  final c = part.colors;
  final least = part.look.minimumSize;
  final under = weNameIsOver(context);
  final ink = part.iconInk(
    part.isDisabled
        ? c.inkOff
        : icon == null
        ? c.inkFaint
        : c.inkMuted,
  );
  return WePressable(
    child: WeSurface(
      face: weWellFace(context, part, veil: part.veil, line: part.isFocused),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.rowHeight,
        ),
        child: Padding(
          padding: part.padding(const EdgeInsets.symmetric(horizontal: weSide)),
          child: Row(
            children: [
              Expanded(
                child: weNamed(
                  context,
                  whole: shown != null,
                  tuck: 12,
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: under ? 4 : part.fieldRoom,
                      bottom: part.fieldRoom,
                    ),
                    child: Text(
                      shown ?? hintText ?? '',
                      // What is chosen is read whole.
                      maxLines: shown == null ? 1 : null,
                      overflow: shown == null ? TextOverflow.ellipsis : null,
                      style: part.text(
                        part.type.body,
                        part.look.foregroundColor ??
                            (shown == null
                                ? c.inkFaint
                                : part.isDisabled
                                ? c.inkMuted
                                : part.isError
                                ? c.danger
                                : c.ink),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (icon == null)
                WeRowArrow(color: ink)
              else
                WeIcon(icon, size: 20, color: ink),
            ],
          ),
        ),
      ),
    ),
  );
}
