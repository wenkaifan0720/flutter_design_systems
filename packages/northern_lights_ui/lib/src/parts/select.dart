import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'field_rows.dart';
import 'opening.dart';
import 'text_field.dart';

export 'package:ui_core/ui_core.dart' show RawPopoverAlign;

/// How a menu, a dialog or a toast opens and closes.
const RawMotion auroraOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 190),
  reverseDuration: Duration(milliseconds: 120),
  curve: Curves.easeOut,
  reverseCurve: Curves.easeIn,
);

/// An option of an [AuroraSelect].
///
/// {@category Inputs}
@immutable
class AuroraSelectItem<T> {
  /// An option for [value], called [label].
  const AuroraSelectItem({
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

/// A field that opens a menu for choosing one option.
///
/// ```dart
/// AuroraSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       AuroraSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class AuroraSelect<T extends Object> extends StatelessWidget {
  /// A field with [items], of which that of [value] is chosen.
  const AuroraSelect({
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
  });

  /// The options in their order.
  final List<AuroraSelectItem<T>> items;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the new value; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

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

  /// The style of the field, over [AuroraThemeData.selectStyle]: the light, the
  /// background, the text, the arrow, the corners, the space inside, the
  /// smallest size and the mouse cursor.
  final AuroraStyle? style;

  /// The style of the menu, over [AuroraThemeData.menuStyle].
  final AuroraStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText,
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      displayStringForOption: _label,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      presentation: RawSelectPopover<T>(
        motion: auroraOpeningMotion,
        placement: const RawPopoverPlacement(gap: 8),
        surfaceBuilder: (context, info, menu) => AuroraMenuPanel(
          animation: info.animation,
          above: info.side == RawPopoverSide.above,
          style: menuStyle,
          child: AuroraFieldRows(
            child: menu.buildList(context, padding: const EdgeInsets.all(5)),
          ),
        ),
      ),
      fieldBuilder: (context, field) => RawButton(
        focusNode: field.focusNode,
        statesController: statesController,
        onPressed: onChanged == null ? null : field.toggle,
        expanded: field.isOpen,
        semanticValue: field.label,
        isError: error != null,
        mouseCursor: AuroraPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => auroraChoiceField(
          context,
          layers,
          states,
          shown: field.label,
          hintText: hintText,
          icon: field.isOpen ? AuroraIcons.chevronUp : AuroraIcons.chevronDown,
        ),
      ),
      optionBuilder: (context, option, states) => AuroraMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        style: menuStyle,
      ),
    );
    return auroraField(
      labelText: labelText,
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: onChanged != null,
      focusNode: focusNode,
      child: select,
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel of a menu.
class AuroraMenuPanel extends StatelessWidget {
  /// A panel that opens with [animation].
  const AuroraMenuPanel({
    super.key,
    this.animation,
    this.above = false,
    this.lit = true,
    this.style,
    required this.child,
  });

  /// How far it is open.
  final Animation<double>? animation;

  /// Whether it is above what opened it.
  final bool above;

  /// Whether the edge next to what opened it is lit.
  final bool lit;

  /// Its style, over [AuroraThemeData.menuStyle].
  final AuroraStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(context, [
      style,
      AuroraTheme.of(context).menuStyle,
    ], const {});
    return AuroraOpening(
      part: part,
      animation: animation,
      face: AuroraFace(
        fill: part.colors.float,
        hairline: 0.09,
        radius: 17,
        reach: 0,
        lift: 22,
        flare: !lit || part.isPlain
            ? null
            : AuroraFlare(
                strength: 0.5,
                width: 0.5,
                height: 16,
                fromTop: !above,
              ),
      ),
      child: child,
    );
  }
}

/// A row of a menu.
class AuroraMenuRow extends StatelessWidget {
  /// A row in [states].
  const AuroraMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.style,
  });

  /// The label.
  final Widget label;

  /// Its states.
  final Set<WidgetState> states;

  /// Whether it is the chosen one, which has a check mark.
  final bool chosen;

  /// The icon before the label.
  final Widget? leading;

  /// What is after the label, such as a shortcut.
  final Widget? trailing;

  /// Whether it deletes something: its label is red.
  final bool isDestructiveAction;

  /// Its style, over [AuroraThemeData.menuStyle].
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).menuStyle],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(isDestructiveAction ? part.danger : c.ink);
    final here = (part.isOver || part.isFocused) && !part.isDisabled;
    return AuroraPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        AuroraFace(
          fill: part.raisedOver,
          hairline: 0.05,
          radius: 12,
          opacity: here ? 1 : 0,
          line: part.isFocused ? 1 : 0,
        ),
        rim: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height),
          child: Padding(
            padding: part.padding(
              EdgeInsets.symmetric(
                horizontal: AuroraFieldRows.insetOf(
                  context,
                  menu: 12,
                  field: 9,
                ),
                vertical: 8,
              ),
            ),
            child: auroraWords(
              Row(
                children: [
                  if (leading case final glyph?) ...[
                    glyph,
                    const SizedBox(width: 10),
                  ],
                  Expanded(child: label),
                  if (trailing case final end?) ...[
                    const SizedBox(width: 20),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                      ),
                      child: end,
                    ),
                  ],
                  if (chosen) ...[
                    const SizedBox(width: 20),
                    const AuroraIcon(AuroraIcons.check, size: 15, weight: 2),
                  ],
                ],
              ),
              style: part.text(part.theme.textTheme.body, ink),
              icon: part.iconInk(
                isDestructiveAction ? part.danger : c.inkMuted,
              ),
              iconSize: 17,
            ),
          ),
        ),
      ),
    );
  }
}

/// An entry of a menu: an action, a menu of its own, or a line between entries.
///
/// {@category Actions}
typedef AuroraMenuEntry = RawMenuEntry;

/// A menu that a button opens.
///
/// ```dart
/// AuroraMenu(
///   entries: [
///     AuroraMenuEntry(label: 'Rename', onPressed: rename),
///     const AuroraMenuEntry.divider(),
///     AuroraMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => AuroraIconButton.plain(
///     icon: const AuroraIcon(AuroraIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class AuroraMenu extends StatelessWidget {
  /// A menu with [entries].
  const AuroraMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.semanticLabel,
    this.align = RawPopoverAlign.start,
    this.style,
  });

  /// The entries in their order.
  final List<AuroraMenuEntry> entries;

  /// Builds the button. Open the menu with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Whether it lines up with the start, the middle or the end of the button.
  final RawPopoverAlign align;

  /// Its style, over [AuroraThemeData.menuStyle]: the light, the panel, the
  /// text, the icons and the space inside.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'An AuroraMenu opens no menu from a menu.',
    );
    // An icon on one row gives every row its room: the words line up.
    final icons = entries.any((entry) => entry.leading != null);
    return RawPopover(
      motion: auroraOpeningMotion,
      arrowKeyNavigation: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        align: align,
        gap: 8,
        matchAnchorWidth: false,
        maxWidth: 320,
      ),
      anchorBuilder: builder,
      overlayBuilder: (context, info) => auroraMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const AuroraMenuLine()
          else
            _row(context, entry, info, icons: icons),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    AuroraMenuEntry entry,
    RawPopoverInfo info, {
    required bool icons,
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
          auroraMenuEntryRow(entry, states, icons: icons, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row of [entry] in a menu. With [icons], a row without an icon leaves
/// space for one, so that the labels line up.
Widget auroraMenuEntryRow(
  AuroraMenuEntry entry,
  Set<WidgetState> states, {
  required bool icons,
  AuroraStyle? style,
}) => AuroraMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? false,
  leading: entry.leading ?? (icons ? const SizedBox(width: 17) : null),
  trailing: entry.isSubmenu
      ? const AuroraIcon(AuroraIcons.chevronEnd, size: 16)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The rows of a menu.
Widget auroraMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  AuroraStyle? style,
  bool lit = true,
}) => AuroraMenuPanel(
  animation: info.animation,
  above: info.side == RawPopoverSide.above,
  lit: lit,
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 190,
      maxWidth: 320,
      maxHeight: info.maxSize.height,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(5),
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
class AuroraMenuLine extends StatelessWidget {
  /// A line.
  const AuroraMenuLine({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    child: SizedBox(
      height: 1,
      child: ColoredBox(color: AuroraTheme.of(context).colors.rule),
    ),
  );
}

/// The closed field of a select or a date picker, with what is chosen and
/// [icon].
Widget auroraChoiceField(
  BuildContext context,
  List<AuroraStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  AuroraIconData icon = AuroraIcons.chevronDown,
}) {
  final part = AuroraPart(context, layers, states);
  final c = part.colors;
  final least = part.look.minimumSize;
  // A select has no caret for its light to stand under: keyboard focus is
  // the white line, as a button's.
  final face = part.isError || part.isPlain || part.isDisabled
      ? auroraWellFace(part)
      : part.face(
          AuroraFace(
            fill: c.well,
            hairline: 0.11,
            radius: 13,
            line: part.isFocused ? 1 : 0,
          ),
        );
  return AuroraPressable(
    child: part.surface(
      face,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height + (part.isTouch ? 2 : 4),
        ),
        child: Padding(
          padding: part.padding(
            const EdgeInsetsDirectional.fromSTEB(14, 11, 12, 11),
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
                    part.theme.textTheme.body,
                    part.ink(shown == null ? c.inkFaint : c.ink),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AuroraIcon(icon, size: 18, color: part.iconInk(c.inkMuted)),
            ],
          ),
        ),
      ),
    ),
  );
}
