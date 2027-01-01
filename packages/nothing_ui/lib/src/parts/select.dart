import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'opening.dart';
import 'text_field.dart';

/// An option of a [NothingSelect].
///
/// {@category Inputs}
@immutable
class NothingSelectItem<T> {
  /// An option for [value], called [label].
  const NothingSelectItem({
    required this.value,
    required this.label,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its label.
  final String label;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a menu for choosing one option. Use [NothingSelect.pill]
/// for a button that does the same, such as above a list.
///
/// ```dart
/// NothingSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       NothingSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class NothingSelect<T extends Object> extends StatelessWidget {
  /// A field with [items], of which that of [value] is chosen.
  const NothingSelect({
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

  /// A round button that shows [value] and opens the options.
  ///
  /// ```dart
  /// NothingSelect<Shown>.pill(
  ///   semanticLabel: 'Show',
  ///   items: const [
  ///     NothingSelectItem(value: Shown.all, label: 'All tasks'),
  ///     NothingSelectItem(value: Shown.mine, label: 'My tasks'),
  ///   ],
  ///   value: shown,
  ///   onChanged: (next) => setState(() => shown = next),
  /// )
  /// ```
  const NothingSelect.pill({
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

  /// The options in their order.
  final List<NothingSelectItem<T>> items;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// The name of a [NothingSelect.pill] for a screen reader.
  final String? semanticLabel;

  /// Shown while nothing is chosen.
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it, in place of [helperText].
  final String? errorText;

  /// Whether it has to be filled in.
  final bool required;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// The style of the field, over [NothingThemeData.selectStyle]: the
  /// background, the outline, the text, the arrow, the corners, the space
  /// inside, the smallest size and the mouse cursor.
  final NothingStyle? style;

  /// The style of the menu, over [NothingThemeData.menuStyle].
  final NothingStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText ?? semanticLabel,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      presentation: RawSelectPopover<T>(
        motion: nothingOpeningMotion,
        placement: RawPopoverPlacement(
          gap: _pill ? 4 : 8,
          matchAnchorWidth: !_pill,
        ),
        surfaceBuilder: (context, info, menu) {
          final list = menu.buildList(
            context,
            padding: _pill
                ? const EdgeInsets.all(8)
                : const EdgeInsets.symmetric(vertical: 6),
          );
          final panel = NothingMenuPanel(
            animation: info.animation,
            alignment: _pill
                ? info.side == RawPopoverSide.above
                      ? AlignmentDirectional.bottomStart
                      : AlignmentDirectional.topStart
                : nothingOpensFrom(info),
            isFilter: _pill,
            style: menuStyle,
            child: _pill
                ? ConstrainedBox(
                    constraints: BoxConstraints.loose(info.maxSize),
                    child: IntrinsicWidth(child: list),
                  )
                : list,
          );
          return _pill
              ? panel
              : NothingClearOfWords(side: info.side, child: panel);
        },
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        // A field's name is over it; a pill brings its own.
        semanticLabel: _pill ? semanticLabel : null,
        semanticValue: field.label,
        excludeSemantics: _pill && semanticLabel != null,
        isError: error != null,
        mouseCursor: NothingPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => _pill
            ? _button(
                context,
                NothingPart(context, layers, states),
                field.label ?? hintText ?? '',
                isOpen: field.isOpen,
              )
            : nothingChoiceField(
                context,
                layers,
                states,
                shown: field.label,
                hintText: hintText,
                isOpen: field.isOpen,
              ),
      ),
      optionBuilder: (context, option, states) => _pill
          ? NothingChoiceRow(
              label: Text(_label(option)),
              states: states,
              chosen: option == value,
              small: true,
              style: menuStyle,
            )
          : NothingMenuRow(
              label: Text(_label(option)),
              states: states,
              // While nothing is chosen the words need no room for a tick.
              chosen: value == null ? null : option == value,
              style: menuStyle,
            ),
    );
    if (_pill) return select;
    return nothingField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: select,
    );
  }

  Widget _button(
    BuildContext context,
    NothingPart part,
    String shown, {
    required bool isOpen,
  }) {
    final c = part.colors;
    final least = part.look.minimumSize;
    return NothingPressable(
      child: part.surface(
        NothingFace(fill: part.overSolid(c.disc), radius: part.corners.control),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: least?.width ?? 0,
            minHeight: least?.height ?? (part.isCompact ? 36 : 48),
          ),
          child: Padding(
            padding: part.padding(
              EdgeInsetsDirectional.only(
                start: part.isCompact ? 16 : 22,
                end: part.isCompact ? 12 : 21,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    shown,
                    style: part.text(
                      part.type.secondary.copyWith(color: c.ink),
                      part.ink(c.ink),
                    ),
                  ),
                ),
                SizedBox(width: part.isCompact ? 8 : 12),
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: rawReduceMotionOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  curve: nothingEase,
                  child: NothingIcon(
                    NothingIcons.chevronDown,
                    size: 20,
                    weight: 2.2,
                    color: part.iconInk(c.ink),
                  ),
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
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel of a menu.
class NothingMenuPanel extends StatelessWidget {
  /// A panel that opens with [animation].
  const NothingMenuPanel({
    super.key,
    this.animation,
    this.alignment = Alignment.topCenter,
    this.isFilter = false,
    this.style,
    required this.child,
  });

  /// How far it is open.
  final Animation<double>? animation;

  /// The side toward what opened it, which stays in its place while it grows.
  final AlignmentGeometry alignment;

  /// Whether it is the short list of a [NothingSelect.pill], which is as grey
  /// as the page in light mode.
  final bool isFilter;

  /// Its style, over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) => NothingOverPage(builder: _panel);

  Widget _panel(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).menuStyle,
    ], const {});
    return NothingOpening(
      part: part,
      animation: animation,
      alignment: alignment,
      face: NothingFace(
        fill: isFilter && !part.colors.isDark
            ? part.colors.page
            : part.colors.menu,
        line: part.openEdge,
        radius: part.corners.menu,
        lift: 6,
      ),
      child: child,
    );
  }
}

/// A row of a menu.
class NothingMenuRow extends StatelessWidget {
  /// A row in [states].
  const NothingMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.inset = 6,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it is chosen, which shows a check mark. If the row has an icon,
  /// the mark is at the end. Null is for a list of actions.
  final bool? chosen;

  /// The icon before the label.
  final Widget? leading;

  /// What is after the label, such as a shortcut.
  final Widget? trailing;

  /// Whether it deletes something: its label is red.
  final bool isDestructiveAction;

  /// The space between the row's background and the sides of the menu.
  final double inset;

  /// Its style, over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, NothingTheme.of(context).menuStyle];
    final part = NothingPart(context, layers, {
      ...states,
      if (chosen ?? false) WidgetState.selected,
    });
    const tick = NothingIcon(NothingIcons.tick, size: 24);
    final lead =
        leading ??
        switch (chosen) {
          null => null,
          true => tick,
          false => const SizedBox(width: 24),
        };
    final c = part.colors;
    final own = isDestructiveAction ? part.dangerText : c.ink;
    final ink = part.ink(own);
    // A ground that the style has for a state is the pill's; the one it has for
    // every state is the panel's.
    final given = part.look.backgroundColor;
    final rest = NothingPart(context, layers, const {}).look.backgroundColor;
    final mark = given == rest ? null : given;
    final edge = part.isCompact ? 16.0 : 22.0;
    final room = part.padding(
      EdgeInsets.symmetric(
        // With a tick before it a row is the same in every list.
        horizontal: chosen == null
            ? NothingFieldRows.insetOf(
                context,
                menu: edge,
                field: part.isCompact ? 14 : 16,
              )
            : edge,
        vertical: 8,
      ),
    );
    final aside = EdgeInsets.only(
      left: math.min(inset, room.left),
      right: math.min(inset, room.right),
    );
    return NothingPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: Padding(
        padding: aside,
        child: NothingSurface(
          face: NothingFace(
            fill: mark ?? part.rowMark,
            radius: math.min(12, part.corners.menu),
            focus: part.isFocused && !part.isDisabled ? 1 : 0,
            focusGap: -2,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: part.menuRowHeight),
            child: Padding(
              padding: room - aside,
              child: NothingOnFill(
                fill: mark,
                ink: ink,
                child: nothingWords(
                  Row(
                    children: [
                      if (lead case final glyph?) ...[
                        glyph,
                        SizedBox(
                          width:
                              (part.isCompact ? 11 : 15) -
                              (leading == null ? 2 : 0),
                        ),
                      ],
                      Expanded(child: label),
                      if (trailing case final end?) ...[
                        const SizedBox(width: 20),
                        DefaultTextStyle.merge(
                          style: TextStyle(
                            color: mark == null
                                ? c.inkMuted.withValues(
                                    alpha: part.isDisabled ? 0.38 : 1,
                                  )
                                : ink.withValues(alpha: 0.76 * ink.a),
                          ),
                          child: end,
                        ),
                      ],
                      if (leading != null && (chosen ?? false)) ...[
                        const SizedBox(width: 20),
                        tick,
                      ],
                    ],
                  ),
                  style: part.text(part.type.body, ink),
                  icon: part.iconInk(own),
                  iconSize: part.look.iconSize ?? 22,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An option in the list of a [NothingSelect.pill].
class NothingChoiceRow extends StatelessWidget {
  /// A row in [states].
  const NothingChoiceRow({
    super.key,
    required this.label,
    this.states = const {},
    required this.chosen,
    this.small = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// The states of the row.
  final Set<WidgetState> states;

  /// Whether it is the chosen one.
  final bool chosen;

  /// Whether its text is as small as that of a button.
  final bool small;

  /// Its style, over [NothingThemeData.menuStyle].
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(
      context,
      [
        nothingItemStyle(style),
        nothingItemStyle(NothingTheme.of(context).menuStyle),
      ],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(chosen ? c.onPlate : c.ink);
    final face = part.face(
      NothingFace(
        fill: chosen ? part.overSolid(c.plate) : part.rowMark,
        radius: math.min(21, part.corners.control),
        // On the dark one it would not be seen.
        focusGap: chosen ? 2 : -2,
      ),
    );
    return NothingPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: NothingSurface(
        face: face,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.isCompact ? 38 : 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: nothingWords(
              Row(
                children: [
                  if (chosen) ...[
                    NothingIcon(
                      NothingIcons.tick,
                      size: small ? 18 : 20,
                      weight: 2.2,
                    ),
                    SizedBox(width: small ? 11 : 10),
                  ],
                  Expanded(child: label),
                ],
              ),
              style: part.text(
                small ? part.type.secondary : part.type.body,
                ink,
              ),
              icon: part.iconInk(ink),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of a [NothingMenu]: an action, or a line between actions.
///
/// {@category Actions}
typedef NothingMenuEntry = RawMenuEntry;

/// A menu that a button opens.
///
/// ```dart
/// NothingMenu(
///   entries: [
///     NothingMenuEntry(label: 'Rename', onPressed: rename),
///     const NothingMenuEntry.divider(),
///     NothingMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => NothingIconButton.plain(
///     icon: const NothingIcon(NothingIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class NothingMenu extends StatelessWidget {
  /// A menu with [entries].
  const NothingMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.align = RawPopoverAlign.start,
    this.semanticLabel,
    this.style,
  });

  /// The entries in their order.
  final List<NothingMenuEntry> entries;

  /// Builds the button. Open the menu with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Whether it lines up with the start, the middle or the end of the button.
  final RawPopoverAlign align;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.menuStyle]: the panel, the text, the
  /// icons and the space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A NothingMenu opens no menu from a menu.',
    );
    final kept = nothingRowsWithRoom(entries);
    return RawPopover(
      motion: nothingOpeningMotion,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: align,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => nothingMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const NothingMenuLine()
          else
            _row(context, entry, info, kept: kept.contains(entry)),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    NothingMenuEntry entry,
    RawPopoverInfo info, {
    required bool kept,
  }) {
    final run = entry.onPressed;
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
          nothingMenuEntryRow(entry, states, keepsRoom: kept, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row of [entry] in a menu. With [keepsRoom], a row without an icon or a
/// check mark leaves space for one, so that the labels line up.
Widget nothingMenuEntryRow(
  NothingMenuEntry entry,
  Set<WidgetState> states, {
  required bool keepsRoom,
  NothingStyle? style,
}) => NothingMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? (keepsRoom ? false : null),
  leading: entry.leading,
  trailing: entry.isSubmenu
      ? const NothingIcon(NothingIcons.chevronEnd, size: 20)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The rows of [entries] and of their submenus that are in a menu with an icon
/// or a check mark.
Set<NothingMenuEntry> nothingRowsWithRoom(List<NothingMenuEntry> entries) => {
  if (entries.any((entry) => entry.leading != null || entry.checked != null))
    ...entries,
  for (final entry in entries)
    if (entry.children case final inner?) ...nothingRowsWithRoom(inner),
};

/// The rows of a menu.
Widget nothingMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  NothingStyle? style,
}) => NothingMenuPanel(
  animation: info.animation,
  alignment: nothingOpensFrom(info),
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 236,
      maxWidth: 320,
      maxHeight: info.maxSize.height,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    ),
  ),
);

/// The line between two groups of entries.
class NothingMenuLine extends StatelessWidget {
  /// A line.
  const NothingMenuLine({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = NothingTheme.of(context).colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: SizedBox(
        height: 1,
        child: ColoredBox(
          color: colors.ink.withValues(alpha: colors.isDark ? 0.055 : 0.11),
        ),
      ),
    );
  }
}

/// The arrow at the end of a field that opens a list.
class NothingOpenArrow extends StatelessWidget {
  /// The arrow of a list that [isOpen] or not.
  const NothingOpenArrow({super.key, required this.isOpen});

  /// Whether the list is open.
  final bool isOpen;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: isOpen ? 0.5 : 0,
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 200),
    curve: nothingEase,
    child: IconTheme.merge(
      data: const IconThemeData(size: 20),
      child: NothingTheme.glyph(context, RawGlyph.expand),
    ),
  );
}

/// The closed field of a select or a date, with what is chosen and [icon] or an
/// arrow.
Widget nothingChoiceField(
  BuildContext context,
  List<NothingStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  NothingIconData? icon,
  bool isOpen = false,
}) {
  // While what it opened stands there, it is in use.
  final part = NothingPart(context, layers, {
    ...states,
    if (isOpen) WidgetState.focused,
  });
  final c = part.colors;
  final least = part.look.minimumSize;
  return NothingPressable(
    child: NothingSurface(
      face: nothingWellFace(context, part),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? nothingWellHeight(context, part),
        ),
        child: Padding(
          padding: part.padding(
            nothingWellRoom(
              context,
              part,
              EdgeInsetsDirectional.fromSTEB(
                part.isCompact ? 14 : 16,
                8,
                part.isCompact ? 14 : 16,
                8,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  shown ?? hintText ?? '',
                  // What is chosen is read whole.
                  maxLines: shown == null ? 1 : null,
                  overflow: shown == null ? TextOverflow.ellipsis : null,
                  style: part.text(
                    part.type.body,
                    part.ink(shown == null ? c.inkMuted : c.ink),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconTheme.merge(
                data: IconThemeData(color: part.iconInk(c.inkMuted)),
                child: icon == null
                    ? NothingOpenArrow(isOpen: isOpen)
                    : NothingIcon(icon, size: 20),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
