import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../icons/icons.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';
import 'growing.dart';
import 'kit.dart';
import 'opening.dart';

/// How a menu, a popover and a toast open.
const RawMotion hyperOpeningMotion = HyperMotion.pop;

/// An option of a [HyperSelect].
///
/// {@category Inputs}
@immutable
class HyperSelectItem<T> {
  /// An option for [value], called [label].
  const HyperSelectItem({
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
/// HyperSelect<Role>(
///   labelText: 'Role',
///   items: [
///     for (final role in Role.values)
///       HyperSelectItem(value: role, label: role.name),
///   ],
///   value: role,
///   onChanged: (value) => setState(() => role = value),
/// )
/// ```
///
/// {@category Inputs}
class HyperSelect<T extends Object> extends StatelessWidget {
  /// A field with [items], of which that of [value] is chosen.
  const HyperSelect({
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
  final List<HyperSelectItem<T>> items;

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

  /// The style of the field, over [HyperThemeData.selectStyle]: the background,
  /// the outline, the text, the arrow, the corners, the space inside, the
  /// smallest size and the mouse cursor.
  final HyperStyle? style;

  /// The style of the menu, over [HyperThemeData.menuStyle].
  final HyperStyle? menuStyle;

  String _label(T option) {
    for (final item in items) {
      if (item.value == option) return item.label;
    }
    return '$option';
  }

  @override
  Widget build(BuildContext context) {
    final layers = [style, HyperTheme.of(context).selectStyle];
    final error =
        errorText ?? (RawInputDecorator.isErrorOf(context) ? '' : null);
    final select = RawSelect<T>(
      options: [for (final item in items) item.value],
      value: value,
      onChanged: onChanged,
      focusNode: focusNode,
      semanticLabel: labelText,
      displayStringForOption: _label,
      // Opened with a press the keys go on from the choice made.
      pointerOpenPlace: RawSelectOpenPlace.chosenNotHighlighted,
      isOptionEnabled: (option) =>
          items.firstWhere((item) => item.value == option).enabled,
      presentation: RawSelectPopover<T>(
        motion: HyperMotion.menu,
        closeMotion: HyperMotion.menuOut,
        consumeOutsideTaps: true,
        placement: const RawPopoverPlacement(gap: 8),
        surfaceBuilder: (context, info, menu) => HyperMenuPanel(
          info: info,
          style: menuStyle,
          child: menu.buildList(
            context,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
        mouseCursor: HyperPart.cursor(layers, enabled: onChanged != null),
        builder: (context, states, _) => hyperChoiceField(
          context,
          layers,
          states,
          shown: field.label,
          hintText: hintText,
        ),
      ),
      optionBuilder: (context, option, states) => HyperMenuRow(
        label: Text(_label(option)),
        states: states,
        chosen: option == value,
        underField: true,
        style: menuStyle,
      ),
    );
    return hyperField(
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The panel of a menu.
class HyperMenuPanel extends StatelessWidget {
  /// A panel that opens with [info] or [animation]; without both it is always
  /// open.
  const HyperMenuPanel({
    super.key,
    this.info,
    this.animation,
    this.style,
    required this.child,
  });

  /// How far it is open, and what opened it.
  final RawPopoverInfo? info;

  /// How far it is open, for a list at a line of text.
  final Animation<double>? animation;

  /// Its style, over [HyperThemeData.menuStyle].
  final HyperStyle? style;

  /// The rows.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).menuStyle,
    ], const {});
    final face = HyperFace(
      fill: part.colors.menu,
      edge: part.floatEdge,
      edgeWidth: part.floatEdge == null ? 0 : 1,
      material: HyperMaterial.glass,
      radius: 22,
      smooth: HyperFace.soft,
      lift: HyperLift.high,
    );
    return switch (info) {
      final info? => HyperGrowing(
        part: part,
        face: face,
        info: info,
        child: child,
      ),
      null => HyperOpening(
        part: part,
        animation: animation,
        from: Alignment(
          part.direction == TextDirection.ltr ? -1 : 1,
          (RawMentions.placeOf(context)?.side ?? RawCombobox.sideOf(context)) ==
                  RawPopoverSide.above
              ? 1
              : -1,
        ),
        least: 0.86,
        face: face,
        child: child,
      ),
    };
  }
}

/// A row of a menu.
class HyperMenuRow extends StatelessWidget {
  /// A row in [states].
  const HyperMenuRow({
    super.key,
    required this.label,
    this.states = const {},
    this.chosen = false,
    this.leading,
    this.trailing,
    this.isDestructiveAction = false,
    this.underField = false,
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

  /// Whether its list opens from a field, so that its text lines up with the
  /// field's.
  final bool underField;

  /// Its style, over [HyperThemeData.menuStyle].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(
      context,
      [
        for (final layer in [style, HyperTheme.of(context).menuStyle])
          hyperItemStyle(layer),
      ],
      {...states, if (chosen) WidgetState.selected},
    );
    final c = part.colors;
    final ink = part.ink(
      isDestructiveAction
          ? c.danger
          : chosen
          ? part.accent
          : c.ink,
    );
    return HyperPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        HyperFace(
          fill: c.menu.withValues(alpha: 0),
          radius: 14,
          smooth: HyperFace.soft,
          lineGap: -2.5,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: part.height(44)),
          child: Padding(
            padding: underField
                ? EdgeInsetsDirectional.fromSTEB(
                    10,
                    part.room(9),
                    8,
                    part.room(9),
                  )
                : EdgeInsets.symmetric(horizontal: 14, vertical: part.room(9)),
            child: hyperWords(
              Row(
                children: [
                  if (leading case final glyph?) ...[
                    glyph,
                    const SizedBox(width: 14),
                  ],
                  Expanded(child: label),
                  if (trailing case final end?) ...[
                    const SizedBox(width: 14),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        color: part.isDisabled ? c.inkOff : c.inkMuted,
                      ),
                      child: end,
                    ),
                  ],
                  if (chosen) ...[
                    const SizedBox(width: 14),
                    SizedBox(
                      width: 20,
                      child: Center(
                        child: HyperIcon(
                          HyperIcons.check,
                          size: 15,
                          weight: 3,
                          color: ink,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              style: part
                  .text(
                    part.theme.textTheme.bodyStrong.copyWith(
                      fontSize: 16.3,
                      height: 22 / 16.3,
                    ),
                    ink,
                  )
                  .copyWith(color: ink),
              icon: part.look.iconColor ?? ink,
              iconSize: part.look.iconSize ?? 20,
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
typedef HyperMenuEntry = RawMenuEntry;

/// A menu that a button opens.
///
/// ```dart
/// HyperMenu(
///   entries: [
///     HyperMenuEntry(label: 'Rename', onPressed: rename),
///     const HyperMenuEntry.divider(),
///     HyperMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => HyperIconButton.plain(
///     icon: const HyperIcon(HyperIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class HyperMenu extends StatelessWidget {
  /// A menu with [entries].
  const HyperMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.align = RawPopoverAlign.end,
    this.semanticLabel,
    this.style,
  });

  /// The entries in their order.
  final List<HyperMenuEntry> entries;

  /// Builds the button. Open the menu with `anchor.toggle`.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Whether it lines up with the start, the middle or the end of the button.
  final RawPopoverAlign align;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [HyperThemeData.menuStyle]: the panel, the text, the icons
  /// and the space inside.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    assert(
      entries.every((entry) => !entry.isSubmenu),
      'A HyperMenu opens no menu from a menu.',
    );
    // An icon on one row gives every row its room: the words line up.
    final icons = entries.any((entry) => entry.leading != null);
    // Over a bar of tools it stands next to it; else over its button.
    final beside = HyperToolbarScope.of(context);
    return RawPopover(
      motion: HyperMotion.menu,
      closeMotion: HyperMotion.menuOut,
      arrowKeyNavigation: true,
      // A tap beside it closes it and does nothing else.
      consumeOutsideTaps: true,
      semanticLabel: semanticLabel,
      placement: RawPopoverPlacement(
        margin: 12,
        align: align,
        matchAnchorWidth: false,
        maxWidth: 288,
      ),
      positionDelegate: (at) =>
          hyperMenuPlace(at, align: align, beside: beside),
      anchorBuilder: (context, anchor) => HyperMenuOpener(
        isOpen: anchor.isOpen,
        goes: !beside,
        child: Builder(builder: (context) => builder(context, anchor)),
      ),
      overlayBuilder: (context, info) => hyperMenuList(info, [
        for (final entry in entries)
          if (entry.divider)
            const HyperMenuLine()
          else
            _row(context, entry, info, icons: icons),
      ], style: style),
    );
  }

  Widget _row(
    BuildContext context,
    HyperMenuEntry entry,
    RawPopoverInfo info, {
    required bool icons,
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
          hyperMenuEntryRow(entry, states, icons: icons, style: style),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(
        EnumProperty<RawPopoverAlign>(
          'align',
          align,
          defaultValue: RawPopoverAlign.end,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

/// The row of [entry] in a menu. With [icons], a row without an icon leaves
/// space for one, so that the labels line up.
Widget hyperMenuEntryRow(
  HyperMenuEntry entry,
  Set<WidgetState> states, {
  required bool icons,
  HyperStyle? style,
}) => HyperMenuRow(
  label: entry.labelWidget ?? Text(entry.label),
  states: states,
  chosen: entry.checked ?? false,
  leading: entry.leading ?? (icons ? const SizedBox(width: 20) : null),
  trailing: entry.isSubmenu
      ? const HyperIcon(HyperIcons.chevronEnd, size: 16)
      : entry.shortcut == null
      ? null
      : Text(entry.shortcut!),
  isDestructiveAction: entry.isDestructiveAction,
  style: style,
);

/// The rows of a menu.
Widget hyperMenuList(
  RawPopoverInfo info,
  List<Widget> rows, {
  HyperStyle? style,
}) => HyperMenuPanel(
  info: info,
  style: style,
  child: ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: 200,
      maxWidth: 288,
      maxHeight: info.maxSize.height,
    ),
    child: IntrinsicWidth(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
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
class HyperMenuLine extends StatelessWidget {
  /// A line.
  const HyperMenuLine({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 7),
    child: HyperDivider(indent: 14),
  );
}

/// The closed field of a select or a date picker, with what is chosen and
/// [icon].
Widget hyperChoiceField(
  BuildContext context,
  List<HyperStyle?> layers,
  Set<WidgetState> states, {
  required String? shown,
  required String? hintText,
  HyperIconData icon = HyperIcons.updown,
}) {
  final part = HyperPart(context, layers, states);
  final c = part.colors;
  final least = part.look.minimumSize;
  final words = part.text(
    shown == null
        ? hyperFirm(part.theme.textTheme.body, part)
        : part.theme.textTheme.body,
    part.ink(shown == null ? c.hint : c.ink),
  );
  return HyperPressable(
    child: part.surface(
      part.rimmedField(
        HyperFace(
          fill: part.ground.fillColor(c),
          radius: 16,
          smooth: HyperFace.soft,
          edge: part.isError ? c.danger : null,
          edgeWidth: part.isError ? 2 : 0,
        ),
        says: part.isError ? c.danger : null,
      ),
      rim: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: least?.width ?? 0,
          minHeight: least?.height ?? part.height(54),
        ),
        child: Padding(
          padding: part.padding(
            EdgeInsetsDirectional.fromSTEB(
              16,
              part.room(15),
              14,
              part.room(15),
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
                  style: words,
                ),
              ),
              const SizedBox(width: 10),
              HyperIcon(
                icon,
                size: icon == HyperIcons.updown ? 17 : 20,
                weight: icon == HyperIcons.updown ? 1.5 : 1.75,
                color: part.iconInk(c.mark),
                applyTextScaling: false,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
