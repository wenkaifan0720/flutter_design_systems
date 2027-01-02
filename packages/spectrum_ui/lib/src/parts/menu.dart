import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/marks.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'choices.dart' show spectrumCheckFace;
import 'common.dart';
import 'opening.dart';

/// A row of a [SpectrumMenu]: an action, a submenu, a title or a line.
///
/// {@category Actions}
@immutable
class SpectrumMenuEntry extends RawMenuEntry {
  /// An action with [label], or a submenu with [children].
  const SpectrumMenuEntry({
    required super.label,
    this.description,
    super.leading,
    super.shortcut,
    super.checked,
    super.children,
    super.isDestructiveAction,
    super.onPressed,
    this.closesMenu = true,
  }) : isHeader = false,
       _divider = false;

  /// A title above some actions.
  const SpectrumMenuEntry.header(String label)
    : description = null,
      closesMenu = true,
      isHeader = true,
      _divider = false,
      super(label: label);

  /// A line between two groups of actions.
  const SpectrumMenuEntry.divider()
    : description = null,
      closesMenu = true,
      isHeader = false,
      _divider = true,
      super(label: '');

  /// A second line below the label.
  final String? description;

  /// Whether the menu closes when it is pressed. Set it to false when several
  /// can be checked.
  final bool closesMenu;

  /// Whether it is a title.
  final bool isHeader;

  final bool _divider;

  @override
  bool get divider => _divider;
}

/// A menu of actions that opens from a button.
///
/// [builder] builds the button and opens the menu with `anchor.toggle`.
///
/// ```dart
/// SpectrumMenu(
///   entries: [
///     SpectrumMenuEntry(
///       label: 'Rename',
///       leading: const SpectrumIcon(SpectrumIcons.edit),
///       onPressed: rename,
///     ),
///     const SpectrumMenuEntry.divider(),
///     SpectrumMenuEntry(
///       label: 'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
///   builder: (context, anchor) => SpectrumActionButton.icon(
///     icon: const SpectrumIcon(SpectrumIcons.more),
///     semanticLabel: 'More',
///     onPressed: anchor.toggle,
///   ),
/// )
/// ```
///
/// {@category Actions}
class SpectrumMenu extends StatelessWidget {
  /// A menu with [entries].
  const SpectrumMenu({
    super.key,
    required this.entries,
    required this.builder,
    this.size = SpectrumSize.m,
    this.alignEnd = false,
    this.semanticLabel,
    this.style,
  });

  /// The rows, in order.
  final List<SpectrumMenuEntry> entries;

  /// Builds the button. Call `toggle` of the anchor when it is pressed.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// The size of the rows.
  final SpectrumSize size;

  /// Whether it is aligned with the end of the button instead of the start.
  final bool alignEnd;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Its style, over [SpectrumThemeData.menuStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) => RawPopover(
    motion: spectrumOpeningMotion,
    arrowKeyNavigation: true,
    semanticLabel: semanticLabel,
    placement: RawPopoverPlacement(
      align: alignEnd ? RawPopoverAlign.end : RawPopoverAlign.start,
      gap: 8,
      margin: 12,
      matchAnchorWidth: false,
      maxWidth: spectrumMenuWidth,
    ),
    anchorBuilder: (context, anchor) =>
        SpectrumOpener(isOpen: anchor.isOpen, child: builder(context, anchor)),
    overlayBuilder: (context, info) => SpectrumMenuList(
      entries: entries,
      info: info,
      close: info.closeFor,
      size: size,
      style: style,
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('entries', entries.length))
      ..add(EnumProperty<SpectrumSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// The space at the sides of a row.
double spectrumMenuEdge(SpectrumSize size) => size.height * 3 / 8;

/// The greatest width of a menu.
const double spectrumMenuWidth = 320;

/// The rows of an open menu.
class SpectrumMenuList extends StatelessWidget {
  /// The rows for [entries].
  const SpectrumMenuList({
    super.key,
    required this.entries,
    required this.info,
    required this.close,
    required this.size,
    required this.style,
  });

  /// The rows.
  final List<RawMenuEntry> entries;

  /// Where the menu is.
  final RawPopoverInfo info;

  /// Closes the menu and those that it was opened from.
  final ValueChanged<RawOpenChangeReason> close;

  /// The size of the rows.
  final SpectrumSize size;

  /// The style of the menu.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final columns = SpectrumMenuColumns.of(entries);
    final here = entries
        .where((entry) => (entry.checked ?? false) && entry.onPressed != null)
        .firstOrNull;
    return SpectrumMenuPiece(
      info: info,
      style: style,
      rows: [
        for (final entry in entries)
          if (entry.divider)
            SpectrumMenuLine(size: size)
          else if (entry is SpectrumMenuEntry && entry.isHeader)
            SpectrumMenuHeader(entry.label, size: size)
          else if (entry.isSubmenu)
            _submenu(context, entry, columns)
          else
            _MenuAction(
              entry: entry,
              columns: columns,
              size: size,
              style: style,
              opensHere: entry == here,
              onPressed: entry.onPressed == null
                  ? null
                  : () {
                      if (entry is! SpectrumMenuEntry || entry.closesMenu) {
                        close(RawOpenChangeReason.itemPress);
                      }
                      entry.onPressed!();
                    },
            ),
      ],
    );
  }

  Widget _submenu(
    BuildContext context,
    RawMenuEntry entry,
    SpectrumMenuColumns columns,
  ) => _Submenu(
    entry: entry,
    columns: columns,
    size: size,
    style: style,
    close: close,
  );
}

/// The background of a menu, with its [rows].
class SpectrumMenuPiece extends StatelessWidget {
  /// A background for [rows].
  const SpectrumMenuPiece({
    super.key,
    required this.info,
    required this.style,
    this.minWidth = 0,
    this.maxWidth = spectrumMenuWidth,
    required this.rows,
  });

  /// Where the menu is.
  final RawPopoverInfo info;

  /// The style of the menu.
  final SpectrumStyle? style;

  /// The least and the greatest width.
  final double minWidth, maxWidth;

  /// The rows.
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => SpectrumFloating(
    info: info,
    layers: [style, SpectrumTheme.of(context).menuStyle],
    clip: true,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth,
        maxWidth: maxWidth,
        maxHeight: info.maxSize.height,
      ),
      child: IntrinsicWidth(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    ),
  );
}

// An action's row.
class _MenuAction extends StatefulWidget {
  const _MenuAction({
    required this.entry,
    required this.columns,
    required this.size,
    required this.style,
    required this.opensHere,
    required this.onPressed,
  });

  final RawMenuEntry entry;
  final bool opensHere;
  final SpectrumMenuColumns columns;
  final SpectrumSize size;
  final SpectrumStyle? style;
  final VoidCallback? onPressed;

  @override
  State<_MenuAction> createState() => _MenuActionState();
}

class _MenuActionState extends State<_MenuAction> {
  final FocusNode _focus = FocusNode(debugLabel: 'SpectrumMenuEntry');

  @override
  void initState() {
    super.initState();
    // A menu opens at what is ticked.
    if (widget.opensHere) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    return RawMenuRow(
      focusNode: _focus,
      onPressed: widget.onPressed,
      checked: entry.checked,
      semanticLabel: entry.label,
      semanticHint: entry is SpectrumMenuEntry ? entry.description : null,
      mouseCursor: SystemMouseCursors.basic,
      builder: (context, states) => SpectrumMenuRow.entry(
        entry,
        states: states,
        columns: widget.columns,
        size: widget.size,
        style: widget.style,
      ),
    );
  }
}

// A row that opens its own rows beside it, under a pointer that rests on it or
// with the arrow that points there.
class _Submenu extends StatefulWidget {
  const _Submenu({
    required this.entry,
    required this.columns,
    required this.size,
    required this.style,
    required this.close,
  });

  final RawMenuEntry entry;
  final SpectrumMenuColumns columns;
  final SpectrumSize size;
  final SpectrumStyle? style;
  final ValueChanged<RawOpenChangeReason> close;

  @override
  State<_Submenu> createState() => _SubmenuState();
}

class _SubmenuState extends State<_Submenu> {
  final MenuController _menu = MenuController();
  final FocusNode _focus = FocusNode(debugLabel: 'SpectrumMenuEntry');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _key(KeyEvent event, {required bool inside}) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final toward = ltr
        ? LogicalKeyboardKey.arrowRight
        : LogicalKeyboardKey.arrowLeft;
    final back = ltr
        ? LogicalKeyboardKey.arrowLeft
        : LogicalKeyboardKey.arrowRight;
    if (!inside && event.logicalKey == toward) {
      _menu.open();
      return KeyEventResult.handled;
    }
    if (inside && event.logicalKey == back) {
      _menu.close();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) => RawPopover(
    controller: _menu,
    motion: spectrumOpeningMotion,
    arrowKeyNavigation: true,
    semanticLabel: widget.entry.label,
    placement: const RawPopoverPlacement(
      side: RawPopoverSide.end,
      gap: 0,
      margin: 12,
      matchAnchorWidth: false,
      maxWidth: spectrumMenuWidth,
      fit: RawPopoverFit.whole,
    ),
    anchorBuilder: (context, anchor) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onKeyEvent: (_, event) => _key(event, inside: false),
      child: RawMenuRow(
        focusNode: _focus,
        onPressed: anchor.open,
        onPointerOver: anchor.open,
        expanded: anchor.isOpen,
        semanticLabel: widget.entry.label,
        mouseCursor: SystemMouseCursors.basic,
        builder: (context, states) => SpectrumMenuRow.entry(
          widget.entry,
          states: {...states, if (anchor.isOpen) WidgetState.hovered},
          columns: widget.columns,
          size: widget.size,
          style: widget.style,
        ),
      ),
    ),
    overlayBuilder: (context, info) => Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, event) => _key(event, inside: true),
      child: SpectrumMenuList(
        entries: widget.entry.children!,
        info: info,
        close: (reason) {
          _menu.close();
          widget.close(reason);
        },
        size: widget.size,
        style: widget.style,
      ),
    ),
  );
}

/// Whether the rows of a menu keep space for a check mark and an icon, so that
/// their labels are aligned.
@immutable
class SpectrumMenuColumns {
  /// Space for check marks and icons.
  const SpectrumMenuColumns({this.ticks = false, this.icons = false});

  /// The space that [entries] need.
  SpectrumMenuColumns.of(Iterable<RawMenuEntry> entries)
    : ticks = entries.any((entry) => entry.checked != null),
      icons = entries.any((entry) => entry.leading != null);

  /// Whether a row can be checked.
  final bool ticks;

  /// Whether a row has an icon.
  final bool icons;
}

/// A row of a menu or a list, without the pressing.
class SpectrumMenuRow extends StatelessWidget {
  /// A row with [label].
  const SpectrumMenuRow({
    super.key,
    required this.label,
    this.description,
    this.leading,
    this.trailing,
    this.chosen = false,
    this.hasCheckbox = false,
    this.isDestructiveAction = false,
    required this.states,
    this.columns = const SpectrumMenuColumns(),
    required this.size,
    this.style,
    this.isRingInside = false,
  });

  /// The row for [entry].
  SpectrumMenuRow.entry(
    RawMenuEntry entry, {
    super.key,
    required this.states,
    required this.columns,
    required this.size,
    this.style,
  }) : label = entry.labelWidget ?? Text(entry.label),
       description = entry is SpectrumMenuEntry ? entry.description : null,
       leading = entry.leading,
       isRingInside = false,
       trailing = entry.isSubmenu
           ? const SpectrumMenuBeside()
           : entry.shortcut == null
           ? null
           : Text(entry.shortcut!),
       chosen = entry.checked ?? false,
       hasCheckbox = false,
       isDestructiveAction = entry.isDestructiveAction;

  /// The label.
  final Widget label;

  /// A second line below the label.
  final String? description;

  /// An icon before the label.
  final Widget? leading;

  /// Something at the end, such as a keyboard shortcut.
  final Widget? trailing;

  /// Whether it has a check mark.
  final bool chosen;

  /// Whether the check mark is in a checkbox, for a list where several can be
  /// chosen.
  final bool hasCheckbox;

  /// Whether the action is destructive, such as deleting. It is then red.
  final bool isDestructiveAction;

  /// The states to show.
  final Set<WidgetState> states;

  /// What the rows of the menu keep space for.
  final SpectrumMenuColumns columns;

  /// The size.
  final SpectrumSize size;

  /// Its style, over [SpectrumThemeData.menuStyle].
  ///
  /// Uses only `foregroundColor`, `textStyle`, `iconColor` and `iconSize`.
  final SpectrumStyle? style;

  /// Whether the focus ring is inside the row, for a list that is clipped.
  final bool isRingInside;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(
      context,
      [
        spectrumItemStyle(style),
        spectrumItemStyle(SpectrumTheme.of(context).menuStyle),
      ],
      {...states, if (chosen) WidgetState.selected},
      size: size,
    );
    final c = part.colors;
    final ink = part.ink(
      isDestructiveAction && !part.isDisabled
          ? part.step(c.negative, 900)
          : part.inkOwn,
    );
    final more = description;
    final sign = MediaQuery.textScalerOf(context)
        .scale(part.look.iconSize ?? part.line);
    final room = (part.height - part.line) / 2;
    final tick = part.px(switch (size) {
      SpectrumSize.xl => 14,
      SpectrumSize.l => 12,
      _ => 10,
    });
    // An icon and a tick stand on the first line's letters.
    Widget first(Widget child) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(part.line),
      child: Center(widthFactor: 1, child: child),
    );
    return SpectrumPressable(
      minSize: Size(0, RawTapTargets.of(context).sizeOn().height),
      child: part.surface(
        SpectrumFace(
          fill: c.gray[200].withValues(alpha: part.isActive ? null : 0),
          radius: part.radius,
          focusGap: isRingInside ? -2 : 2,
        ),
        fades: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spectrumMenuEdge(size),
            vertical: room,
          ),
          child: SpectrumWords(
            style: part.text(spectrumWeight(part.words, 500), ink),
            icon: part.iconInk(ink),
            iconSize: sign,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasCheckbox) ...[
                  first(
                    spectrumCheckFace(
                      SpectrumPart(
                        context,
                        [SpectrumTheme.of(context).checkboxStyle],
                        {
                          ...states.difference(const {WidgetState.focused}),
                        },
                        size: size,
                      ),
                      value: chosen,
                      emphasized: false,
                    ),
                  ),
                  SizedBox(width: part.boxGap),
                ] else if (columns.ticks) ...[
                  SizedBox(
                    width: tick,
                    child: chosen
                        ? first(
                            SpectrumMark(
                              switch (size) {
                                SpectrumSize.xs ||
                                SpectrumSize.s => SpectrumMarks.checkmark75,
                                SpectrumSize.m => SpectrumMarks.checkmark100,
                                SpectrumSize.l => SpectrumMarks.checkmark200,
                                SpectrumSize.xl => SpectrumMarks.checkmark300,
                              },
                              width: tick,
                              color: part.iconInk(
                                // A row the pointer is on may only be where
                                // the menu begins.
                                part.isDisabled
                                    ? c.disabled
                                    : part.isFocused || part.isPressed
                                    ? c.accent.after(900)
                                    : c.accent[900],
                              ),
                            ),
                          )
                        : null,
                  ),
                  SizedBox(width: part.boxGap),
                ],
                if (columns.icons) ...[
                  SizedBox(
                    width: sign,
                    // A larger face is as large as an icon here.
                    child: leading == null
                        ? null
                        : first(
                            FittedBox(fit: BoxFit.scaleDown, child: leading),
                          ),
                  ),
                  SizedBox(width: part.gap),
                ],
                Expanded(
                  child: more == null
                      ? label
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 1,
                          children: [
                            label,
                            Text(
                              more,
                              style: part.type.ui
                                  .of(size.smaller)
                                  .copyWith(
                                    color: part.isDisabled
                                        ? c.disabled
                                        : part.isActive
                                        ? c.gray[800]
                                        : c.subdued,
                                  ),
                            ),
                          ],
                        ),
                ),
                if (trailing case final end?) ...[
                  const SizedBox(width: 8),
                  DefaultTextStyle.merge(
                    style: part.words.copyWith(
                      color: part.isDisabled ? c.disabled : c.detail,
                    ),
                    child: end,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// The arrow of a row that opens a menu beside it.
/// The arrow of a row with a submenu.
class SpectrumMenuBeside extends StatelessWidget {
  /// The arrow.
  const SpectrumMenuBeside({super.key});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: IconTheme.of(context).size,
    child: Center(
      child: Transform.flip(
        flipX: Directionality.of(context) == TextDirection.rtl,
        child: SpectrumMark(
          SpectrumMarks.chevron100,
          width: SpectrumMarks.chevron100.width,
          color: IconTheme.of(context).color!,
        ),
      ),
    ),
  );
}

/// A title above some rows.
class SpectrumMenuHeader extends StatelessWidget {
  /// The title [text].
  const SpectrumMenuHeader(this.text, {super.key, required this.size});

  /// The title.
  final String text;

  /// The size of the rows.
  final SpectrumSize size;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {}, size: size);
    return Semantics(
      header: true,
      child: Padding(
        // A line of its own lies under it: one more than under a row's words.
        padding: EdgeInsets.fromLTRB(
          spectrumMenuEdge(size),
          (part.height - part.line) / 2 + 1,
          spectrumMenuEdge(size),
          (part.height - part.line) / 2 + 2,
        ),
        child: Text(
          text,
          style: spectrumWeight(
            part.words,
            700,
          ).copyWith(color: part.colors.body),
        ),
      ),
    );
  }
}

/// A line between two groups of rows.
class SpectrumMenuLine extends StatelessWidget {
  /// A line.
  const SpectrumMenuLine({super.key, required this.size});

  /// The size of the rows.
  final SpectrumSize size;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {}, size: size);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: spectrumMenuEdge(size),
        vertical: part.px(5),
      ),
      child: SizedBox(
        height: 2,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            color: part.colors.gray[200],
          ),
        ),
      ),
    );
  }
}
