import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../glyphs.dart';
import '../../parts/chosen_plate.dart';
import '../../parts/dim.dart';
import '../../parts/face.dart';
import '../../parts/field_text.dart';
import '../../parts/menu_wake.dart';
import '../../parts/own_pointer.dart';
import '../../parts/row_height.dart';
import '../../parts/styled.dart';
import '../../parts/words.dart';
import '../../parts/soft_routes.dart' show frostedForming;
import '../../theme.dart';
import '../host.dart';
import '../pressable/pressable.dart';

/// An option in a sheet with its [label], before it the dot of a [hue] or a
/// [lead] mark, at the end a text, and a check mark when it is [selected]. With
/// null as [onPressed] it is disabled.
///
/// ```dart
/// FrostedOption(label: Text('Dining out'), hue: t.hue(2).a, selected: true, onPressed: () => Navigator.of(context).pop('dining'))
/// ```
class FrostedOption extends StatelessWidget {
  /// An option with a [label].
  const FrostedOption({
    required this.label,
    required this.onPressed,
    this.hue,
    this.lead,
    this.trailing,
    this.selected = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The label.
  final Widget label;

  /// Called when it is pressed; null disables it.
  final VoidCallback? onPressed;

  /// {@macro frosted.focusNode}
  final FocusNode? focusNode;

  /// {@macro frosted.autofocus}
  final bool autofocus;

  /// The colour of the dot before the label.
  final Color? hue;

  /// The mark before the label, instead of the dot.
  final Widget? lead;

  /// What is at the end, such as an amount.
  final Widget? trailing;

  /// Whether it is selected.
  final bool selected;

  /// Its style, over [FrostedComponentThemes.option], also in the state
  /// `selected`.
  ///
  /// `backgroundColor`, `foregroundColor` and `sideColor` are those of the
  /// check mark's circle, and `textStyle` and `padding` those of the row.
  ///
  /// ```dart
  /// FrostedOption(
  ///   label: Text('Weekly'),
  ///   selected: true,
  ///   onPressed: pick,
  ///   style: const FrostedStyle(
  ///     backgroundColor: WidgetStatePropertyAll(Color(0xFF2F7D5B)),
  ///   ),
  /// )
  /// ```
  ///
  /// Doesn't use `iconColor`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    // A row, not a face: the chosen one answers the pointer as the others.
    final option = FrostedOwnPointer(own: false, child: _option(context));
    return FrostedDim(off: onPressed == null, child: option);
  }

  Widget _option(BuildContext context) {
    final t = context.frostedTheme;
    final swatch = hue;
    const check = FrostedChromeMetrics.optionCheck;
    final s = FrostedStyleLayers(style, t.components.option, {
      if (selected) WidgetState.selected,
      if (onPressed == null) WidgetState.disabled,
    }, t);
    final fill = s.fill;
    return FrostedPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      semanticLabel: frostedPlainText(label),
      selected: selected,
      radius: t.corner(RawCorner.small, FrostedCorners.r10),
      // An app's corners for the row's plate (its press and its focus), and
      // for the check.
      shape: s.given(
        FrostedCorners.small,
        own: t.corner(RawCorner.small, FrostedCorners.r10),
      ),
      child: ConstrainedBox(
        constraints: s.constraintsOr(
          frostedRowHeight(context, FrostedChromeMetrics.option),
        ),
        child: Padding(
          padding:
              s.padding ??
              const EdgeInsetsDirectional.fromSTEB(
                0,
                FrostedChromeMetrics.optionInset,
                FrostedChromeMetrics.optionInsetEnd,
                FrostedChromeMetrics.optionInset,
              ),
          child: Row(
            spacing: FrostedChromeMetrics.optionGap,
            children: [
              if (lead != null)
                lead!
              else if (swatch != null)
                FrostedHueDot(swatch),
              Expanded(
                child: frostedText(
                  context,
                  label,
                  s.resolveTextStyle(
                    selected
                        ? t.textTheme.titleMedium.semibold
                        : t.textTheme.titleMedium,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  cap: true,
                ),
              ),
              if (trailing != null)
                DefaultTextStyle.merge(
                  style: TextStyle(
                    color: FrostedTheme.pageOf(context)
                        .colorScheme
                        .textSecondary,
                  ),
                  child: trailing!,
                ),
              SizedBox.square(
                dimension: check,
                // The check is a small bead of glass in a field's language: a
                // well a step deeper than the menu's glass, its rim the lit
                // hairline in light mode and the dark glass's rim in dark mode,
                // never a dark line. Chosen, it takes a little more frost and
                // its tick is printed in the ink, never a fill of ink.
                child: FrostedGlass(
                  material: fill == null
                      ? FrostedMaterial.well
                      : FrostedMaterial.paint,
                  radius: BorderRadius.circular(check / 2),
                  shape: s.given(FrostedCorners.full, own: check / 2),
                  color: fill,
                  overlayColor: selected ? t.glass.tint : null,
                  ring: s.side != null
                      ? null
                      : s.edge ?? frostedLitEdge(t, t.controlEdge),
                  edge: s.side?.color,
                  edges: s.side == null
                      ? const EdgeInsets.all(FrostedChromeMetrics.outline)
                      : EdgeInsets.all(s.side!.width),
                  shadows: s.lift(const <BoxShadow>[]),
                  child: selected
                      ? Center(
                          child: FrostedGlyph(
                            RawGlyph.check,
                            size:
                                s.iconSize ??
                                FrostedChromeMetrics.optionCheckGlyph,
                            color: s.foreground ?? t.colorScheme.textPrimary,
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ColorProperty('hue', hue, defaultValue: null))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}

/// The dot of a colour, as before an option.
///
/// ```dart
/// FrostedHueDot(t.hue(0).a)
/// ```
class FrostedHueDot extends StatelessWidget {
  /// A dot of a [color].
  const FrostedHueDot(this.color, {this.style, super.key});

  /// The colour.
  final Color color;

  /// Its style, over [FrostedComponentThemes.mark], for the surface round it,
  /// its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.mark],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: FrostedChromeMetrics.swatch,
      child: DecoratedBox(
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties.add(ColorProperty('color', color));
  }
}

/// An item of a [FrostedMenu].
@immutable
class FrostedMenuItem<T> {
  /// An item with a [label] for a [value].
  const FrostedMenuItem(
    this.value,
    this.label, {
    this.leading,
    this.hue,
    this.semanticLabel,
    this.trailing,
    this.checked = false,
    this.enabled = true,
    this.isDestructiveAction = false,
    this.key,
  });

  /// The value that it stands for.
  final T value;

  /// The label, usually a [Text].
  final Widget label;

  /// What is before the label, such as an icon.
  final Widget? leading;

  /// Its name for a screen reader and for typing; null uses the text of
  /// [label]. It is needed when the label isn't a [Text].
  final String? semanticLabel;

  /// The colour of a dot before the label.
  final Color? hue;

  /// What is at the end.
  final Widget? trailing;

  /// Whether it has the check mark.
  final bool checked;

  /// Whether it can be selected.
  final bool enabled;

  /// Whether it loses something, as "Delete", which makes it red.
  final bool isDestructiveAction;

  /// The key of its row.
  final Key? key;

  String? get _said => semanticLabel ?? frostedPlainText(label);
}

/// A menu below the button that opens it, with an optional [title] above its
/// [items]. One can be [FrostedMenuItem.checked].
///
/// [show] opens it and completes with the selected value, or null when it is
/// dismissed.
///
/// ```dart
/// Builder(builder: (anchor) => FrostedButton.glass(onPressed: () async { final month = await FrostedMenu.show<String>(anchor, title: 'Spent each month', items: months); }, child: Text('October 2026')))
/// ```
class FrostedMenu<T> extends StatelessWidget {
  /// A menu with [items].
  const FrostedMenu({
    required this.items,
    required this.onSelected,
    this.title,
    this.semanticLabel,
    this.width,
    this.style,
    super.key,
  }) : _rows = null,
       _place = null,
       _focused = null;

  // A menu [show] raises: its rows take these focus nodes, which its keys
  // move between (_MenuKeys).
  const FrostedMenu._keyed(
    this._rows,
    this._place,
    this._focused, {
    required this.items,
    required this.onSelected,
    this.title,
    this.semanticLabel,
    this.width,
    this.style,
  });

  final List<FocusNode>? _rows;

  // The row that takes the focus as it mounts: the chosen one, when keys
  // opened the menu (_MenuKeys).
  final int? _focused;

  // The one row a menu [show] raises lights: where the keys or the pointer
  // last went (_MenuKeys).
  final _MenuPlace? _place;

  /// The items.
  final List<FrostedMenuItem<T>> items;

  /// The width; null uses 288. A menu from [show] with only labels, without a
  /// title, is as wide as its labels need, from 180 to 288.
  final double? width;

  /// Called with the value of the selected item.
  final ValueChanged<T> onSelected;

  /// The title above the items.
  final Widget? title;

  /// Its name for a screen reader; null uses the [title].
  final String? semanticLabel;

  /// Opens a menu below the control at [context], which has to be the context
  /// of a [Builder] round that control, not that of the page. [anchor] is the
  /// context of a larger area, such as the row of the control. With [fitAnchor]
  /// the menu is at least as wide as that area and starts at its edge.
  ///
  /// Opened with a key, the checked item has the focus, or the first. The arrow
  /// keys, Home, End and a typed letter move between the items, Enter or Space
  /// selects, and Escape closes the menu.
  ///
  /// A [RawOpener] round the control tells a screen reader if the menu is open.
  static Future<T?> show<T>(
    BuildContext context, {
    required List<FrostedMenuItem<T>> items,
    String? title,
    String? semanticLabel,
    BuildContext? anchor,
    bool fitAnchor = false,
  }) {
    final navigator = FrostedHost.navigatorOf(context);
    final box = (anchor ?? context).findRenderObject()! as RenderBox;
    final overlay = navigator.overlay!.context.findRenderObject()! as RenderBox;
    // Where the control is now; null once it has gone.
    Rect? place() => box.attached && box.hasSize && overlay.attached
        ? MatrixUtils.transformRect(
            box.getTransformTo(overlay),
            Offset.zero & box.size,
          )
        : null;
    final rect = place()!;
    assert(
      rect.height < overlay.size.height / 2,
      'FrostedMenu.show takes the context of the control that opens it (a '
      "Builder round it), not the page's.",
    );
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final wide = FrostedBreakpoints.isWide(context);
    // A key held as the control fires opened it; a pointer's press holds
    // none.
    final keyed = HardwareKeyboard.instance.logicalKeysPressed.any(
      _openingKeys.contains,
    );
    final opener = keyed ? FocusManager.instance.primaryFocus : null;
    final motion = FrostedMotion.of(context);
    // From a control in a popover (a select in a filter popover), the popover
    // stays open under it.
    final picked = RawPopover.stayOpenWhile(
      context,
      navigator.push(
        _MenuRoute<T>(
          duration: motion.base,
          reverseDuration: motion.fast,
          anchor: rect,
          place: place,
          wide: wide,
          start: fitAnchor,
          label: RawWidgetsLocalizations.of(context).modalBarrierDismissLabel,
          builder: (menuContext, anchor) => themes.wrap(
            _MenuKeys<T>(
              items: items,
              title: title == null ? null : Text(title),
              label: semanticLabel,
              keyed: keyed,
              width: fitAnchor
                  ? math.max(FrostedChromeMetrics.menuWidth, anchor.width)
                  : null,
              onSelected: (value) => Navigator.of(menuContext).pop(value),
            ),
          ),
        ),
      ),
    );
    if (opener == null) return picked;
    return picked.whenComplete(() {
      if (opener.context != null && opener.canRequestFocus) {
        opener.requestFocus();
      }
    });
  }

  static final _openingKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowUp,
  };

  /// Makes [base] wider for large text, as far as the window allows, so that
  /// long labels fit beside their amounts.
  static double _grown(BuildContext context, double base) {
    final grow = MediaQuery.textScalerOf(context).scale(16) / 16;
    if (grow <= 1) return base;
    final room =
        MediaQuery.sizeOf(context).width - 2 * FrostedChromeMetrics.gutter;
    return math.max(base, math.min(base * grow, room));
  }

  /// Its style, over [FrostedComponentThemes.menuList], for the surface round
  /// it, its text and its icons.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) => FrostedStyled(
    layers: [style, FrostedTheme.of(context).components.menuList],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.frostedTheme;
    final head = title;
    // The theme's menu style: its fill, edge colour, shape (the corner
    // scale's medium step) and padding.
    final s = FrostedStyleLayers(
      null,
      t.components.menu,
      const <WidgetState>{},
      t,
    );
    final (cut, corner) = s.surface(
      FrostedCorners.medium,
      FrostedStyleLayers.stockMedium,
      t.corner(RawCorner.large, FrostedChromeMetrics.menuRadius),
    );
    final pad =
        s.padding?.resolve(Directionality.of(context)) ??
        const EdgeInsets.all(FrostedChromeMetrics.menuInset);
    // An app's outline for the menu: every row's runs concentric inside it,
    // the menu's inset less. Its corners: the first and last rows take them
    // concentric; the rows between keep their own.
    final shaped = s.outline != null;
    OutlinedBorder? rowCut(int i) => s.within(
      FrostedCorners.medium,
      own: t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
      by: math.min(pad.left, pad.top),
      tops: shaped || (i == 0 && head == null),
      bottoms: shaped || i == items.length - 1,
    );
    // A column for the checks and the dots where there is one, and one for the
    // signs: the words of all rows start at one edge.
    final choosing = items.any((item) => item.checked);
    final marks = choosing || items.any((item) => item.hue != null);
    final signs = items.any((item) => item.leading != null);
    final rows = [
      for (final (i, item) in items.indexed)
        _MenuRow(
          key: item.key,
          index: i,
          place: _place,
          focusNode: _rows?[i],
          autofocus: i == _focused,
          label: item.label,
          semanticLabel: item._said,
          outline: rowCut(i),
          marks: marks,
          leading: item.leading ?? (signs ? const Icon(null) : null),
          hue: item.hue,
          end: item.trailing,
          // Only a menu with a choice says which it is.
          chosen: choosing ? item.checked : null,
          checked: item.checked,
          destructive: item.isDestructiveAction,
          onTap: item.enabled ? () => onSelected(item.value) : null,
        ),
    ];
    final most = _grown(context, width ?? FrostedChromeMetrics.menuWidth);
    final words =
        _place != null &&
        width == null &&
        head == null &&
        items.every(
          (item) =>
              item.trailing == null && frostedPlainText(item.label) != null,
        );
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: semanticLabel ?? frostedPlainText(head),
      child: RawMenuSemantics(
        child: DefaultTextStyle(
          // What an app puts here reads Frosted's typeface.
          style: frostedMaterialBodyStyle(context.frostedTheme),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: words ? FrostedChromeMetrics.menuLeast : most,
              maxWidth: most,
            ),
            child: FrostedGlass(
              material: FrostedMaterial.slab,
              radius: BorderRadius.circular(corner),
              shape: cut,
              color: s.fill,
              // `.menu { box-shadow: 0 0 0 1px ..., 0 22px 44px -18px ... }`:
              // the edge is a ring round the face, taking no room of its own
              // (a face's edge would stand every row 1 lower and 2 narrower).
              shadows: [
                ...t.shadows.menu,
                BoxShadow(
                  color: s.edge ?? t.glass.menuEdge,
                  spreadRadius: FrostedStrokes.regular,
                ),
              ],
              padding: pad,
              // A long menu scrolls within the screen under its own one bar; a
              // menu standing in a page that gives it all the height it wants
              // lays every row out.
              child: words
                  ? IntrinsicWidth(child: _MenuScroll(rows: rows))
                  : LayoutBuilder(
                      builder: (context, box) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: FrostedChromeMetrics.menuItemsGap,
                          children: [
                            if (head != null)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  FrostedChromeMetrics.menuHeadSide,
                                  FrostedChromeMetrics.menuHeadTop,
                                  FrostedChromeMetrics.menuHeadSide,
                                  FrostedChromeMetrics.menuHeadBottom,
                                ),
                                // `.cap.menu-h`: 12 on .cap's 15.6 line (12px/1.3).
                                child: frostedText(
                                  context,
                                  head,
                                  t.textTheme.labelMedium.line(15.6),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if (box.hasBoundedHeight)
                              Flexible(child: _MenuScroll(rows: rows))
                            else
                              ...rows,
                          ],
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<FrostedMenuItem<T>>('items', items))
      ..add(DoubleProperty('width', width, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onSelected', onSelected))
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}

/// A row of a menu: the check mark, the label, and what is at the end. The row
/// under the pointer or with the focus is lighter, only one at a time. A label
/// that is too long wraps.
// The rows of a menu with less height than they need: they scroll under the
// one bar the app's scroll behaviour draws (Frosted's thin bar on a desktop).
class _MenuScroll extends StatelessWidget {
  const _MenuScroll({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: FrostedChromeMetrics.menuItemsGap,
      children: rows,
    ),
  );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.onTap,
    required this.checked,
    this.chosen,
    this.semanticLabel,
    this.leading,
    this.marks = true,
    this.destructive = false,
    this.index = 0,
    this.outline,
    this.place,
    this.hue,
    this.end,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  final bool destructive;

  // Whether the row takes the focus as it mounts.
  final bool autofocus;
  final int index;
  // The row's corners where an app's corners for the menu reach it.
  final OutlinedBorder? outline;
  final _MenuPlace? place;
  final FocusNode? focusNode;
  final Widget label;
  final String? semanticLabel;
  final Widget? leading;
  // Whether the menu keeps a column for the check and the dot.
  final bool marks;
  final VoidCallback? onTap;
  final bool checked;
  // Whether a screen reader calls it selected; null says nothing.
  final bool? chosen;
  final Color? hue;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final swatch = hue;
    final corner = BorderRadius.circular(
      t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
    );
    // Room above and below for a name that wraps at large text; a line's
    // row stands at its least height.
    const inset = EdgeInsets.symmetric(
      horizontal: FrostedChromeMetrics.menuItemInset,
      vertical: FrostedChromeMetrics.optionInset,
    );
    // Lit: under a pointer or held by the keyboard (law 7), its words in the
    // ink as a panel row's are.
    Widget row(bool lit) {
      final look = (checked ? t.textTheme.link.semibold : t.textTheme.link).c(
        destructive
            ? t.colorScheme.over
            : checked || lit
            ? t.colorScheme.textPrimary
            : t.colorScheme.textSecondary,
      );
      return Row(
        spacing: FrostedChromeMetrics.menuItemGap,
        children: [
          if (marks)
            SizedBox(
              width: FrostedChromeMetrics.menuItemGlyph,
              child: checked
                  ? FrostedGlyph(
                      RawGlyph.check,
                      size: FrostedChromeMetrics.menuItemGlyph,
                      color: t.colorScheme.textPrimary,
                    )
                  : swatch == null
                  ? null
                  : Center(child: FrostedHueDot(swatch)),
            ),
          if (leading case final leading?)
            IconTheme.merge(
              data: IconThemeData(
                size: FrostedChromeMetrics.menuItemGlyph,
                color: look.color,
              ),
              child: leading,
            ),
          Expanded(
            // A long name wraps rather than losing its end beside an
            // amount that stays whole ("Augu…" at 200%).
            child: frostedText(
              context,
              label,
              look,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              cap: true,
            ),
          ),
          if (end != null)
            DefaultTextStyle.merge(
              style: t.textTheme.amountSmall.c(t.colorScheme.textPrimary),
              child: end!,
            ),
        ],
      );
    }

    // The row clears the frost under it, within its edge: the menu's inset
    // clear all round it, its corner concentric with the menu's. It draws
    // its own clearing (lit by its place as well as by focus), so the
    // pressable's stands down.
    Widget pressable() => FrostedClearingHeld(
      child: FrostedPressable(
        onPressed: onTap,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        selected: chosen,
        radius: t.corner(RawCorner.large, FrostedChromeMetrics.menuItemRadius),
        shape: outline,
        ringInside: true,
        builder: (context, states, _) {
          final at = place;
          // In a menu [FrostedMenu.show] raises, the one place the keys or
          // the pointer last went; a menu standing in a page, the pointer's
          // row or the keyboard's.
          final pressed = states.contains(WidgetState.pressed);
          final level = at == null
              ? states.contains(WidgetState.focused)
                    ? 1.0
                    : states.contains(WidgetState.hovered)
                    ? FrostedClearing.hover
                    : 0.0
              : at.current.value == index
              ? 1.0
              : 0.0;
          // Its words take the strong ink while lit; pressed, its plate lights.
          final lit = pressed || level > 0;
          return FrostedDim(
            off: onTap == null,
            // At least a finger's target tall, as a panel row is, and taller
            // as a long name wraps.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: math.max(
                  t.controlHeights.atDensity(t.density).medium,
                  FrostedBreakpoints.hitTargetOf(context),
                ),
              ),
              // Chosen is the brighter glass (law 6), the plate every chosen
              // chip, segment and link stands on, not a quieter wash under it
              // (a darker plate reads as the opposite).
              // The keyboard's row catches the light along its rim; the
              // pointer's only clears.
              child: FrostedCleared(
                level: level,
                lit: level == 1 && (at == null || FrostedLastInput.keyed)
                    ? 1
                    : 0,
                outline:
                    outline ?? RoundedRectangleBorder(borderRadius: corner),
                inside: true,
                child: checked
                    ? FrostedChosenPlate(
                        radius: corner,
                        shape: outline,
                        padding: inset,
                        child: row(lit),
                      )
                    : FrostedGlass(
                        material: FrostedMaterial.paint,
                        radius: corner,
                        shape: outline,
                        color: pressed ? t.glass.tint : null,
                        padding: inset,
                        child: row(lit),
                      ),
              ),
            ),
          );
        },
      ),
    );
    final at = place;
    if (at == null) return pressable();
    return MouseRegion(
      // A pointer moving over a row moves the place there (not one resting
      // under a menu as it opens).
      // Not a finger's hover: the web sends one as a finger lifts, and no
      // exit follows it.
      onHover: (e) {
        if (e.kind != PointerDeviceKind.touch) at.point(index);
      },
      child: ValueListenableBuilder<int?>(
        valueListenable: at.current,
        builder: (context, _, _) => pressable(),
      ),
    );
  }
}

/// Which row is highlighted, and how the pointer moves it.
class _MenuPlace {
  _MenuPlace(this.point);

  final ValueNotifier<int?> current = ValueNotifier(null);
  final void Function(int index) point;
}

/// Handles the keys of an open menu. When a key opened it ([keyed]) the checked
/// row gets the focus, or else the first; when a pointer did, the menu itself.
/// It gets the keys before the shortcuts of the app.
class _MenuKeys<T> extends StatefulWidget {
  const _MenuKeys({
    required this.items,
    required this.onSelected,
    required this.keyed,
    this.title,
    this.label,
    this.width,
  });

  final List<FrostedMenuItem<T>> items;
  final ValueChanged<T> onSelected;
  final bool keyed;
  final Widget? title;
  final String? label;
  final double? width;

  @override
  State<_MenuKeys<T>> createState() => _MenuKeysState<T>();
}

class _MenuKeysState<T> extends State<_MenuKeys<T>> {
  final _menu = FocusNode(debugLabel: 'FrostedMenu', skipTraversal: true);
  late List<FocusNode> _rows = _nodes();
  late final _place = _MenuPlace(_point);

  // What was typed for the type-ahead, and when its last letter came.
  String _typed = '';
  DateTime? _typedAt;

  // Each row's node; the row the keys move to becomes the place.
  List<FocusNode> _nodes() => [
    for (final (i, item) in widget.items.indexed)
      FocusNode(debugLabel: item._said)..addListener(() => _focused(i)),
  ];

  void _focused(int i) {
    if (i < _rows.length && _rows[i].hasPrimaryFocus) {
      _place.current.value = i;
      _reveal(i);
    }
  }

  // A pointer moving over a row that can be chosen makes it the place, and
  // the menu takes the focus back from a row the keys held, so one row is
  // lit and the keys go on from it.
  void _point(int i) {
    if (!_on(i) || _place.current.value == i) return;
    _place.current.value = i;
    _menu.requestFocus();
  }

  // Opened by a key, the chosen row (else the first) takes the focus as it
  // mounts; opened by a pointer, the menu holds it.
  late final int? _start = widget.keyed ? (_chosen ?? _step(-1, 1)) : null;

  @override
  void didUpdateWidget(_MenuKeys<T> old) {
    super.didUpdateWidget(old);
    if (old.items.length != widget.items.length) {
      for (final node in _rows) {
        node.dispose();
      }
      _rows = _nodes();
    }
  }

  @override
  void dispose() {
    _menu.dispose();
    for (final node in _rows) {
      node.dispose();
    }
    _place.current.dispose();
    super.dispose();
  }

  bool _on(int i) => widget.items[i].enabled;

  int? get _chosen {
    final i = widget.items.indexWhere((item) => item.checked && item.enabled);
    return i < 0 ? null : i;
  }

  int? get _held {
    final i = _rows.indexWhere((node) => node.hasPrimaryFocus);
    return i < 0 ? null : i;
  }

  /// The next item from [from] that can be selected, in steps of [by], going
  /// round the ends; null when there is none.
  int? _step(int from, int by) {
    final n = widget.items.length;
    for (var k = 1; k <= n; k++) {
      final i = ((from + by * k) % n + n) % n;
      if (_on(i)) return i;
    }
    return null;
  }

  void _hold(int? i) {
    if (i != null) _rows[i].requestFocus();
  }

  // Brings row [i] into sight in a menu that scrolls, once it is laid out.
  void _reveal(int i) => WidgetsBinding.instance.addPostFrameCallback((_) {
    final row = _rows[i].context;
    if (!mounted || row == null || !row.mounted) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(row, alignmentPolicy: policy);
    }
  });

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final n = widget.items.length;
    final from = _held ?? _place.current.value ?? _chosen;
    final key = event.logicalKey;
    // The pointer's row, with the focus on the menu: Return or Space takes
    // it, as on a row the keys hold.
    final at = _place.current.value;
    if (_held == null && at != null && _choosingKeys.contains(key)) {
      if (_on(at)) widget.onSelected(widget.items[at].value);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _hold(_step(from ?? -1, 1));
    } else if (key == LogicalKeyboardKey.arrowUp) {
      _hold(_step(from ?? n, -1));
    } else if (key == LogicalKeyboardKey.home) {
      _hold(_step(-1, 1));
    } else if (key == LogicalKeyboardKey.end) {
      _hold(_step(n, -1));
    } else if (_letter(event) case final letter?) {
      _jump(letter, from ?? -1);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  static final _choosingKeys = <LogicalKeyboardKey>{
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
    LogicalKeyboardKey.space,
    LogicalKeyboardKey.select,
  };

  // A printable letter or digit typed with no command key; Space chooses.
  static String? _letter(KeyEvent event) {
    final c = event.character;
    if (c == null || c.trim().isEmpty || c.runes.length != 1) return null;
    // Escape, Backspace and their kind say a control character: no letter.
    final rune = c.runes.first;
    if (rune < 0x20 || rune == 0x7f) return null;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return null;
    }
    return c.toLowerCase();
  }

  /// Moves to the item that begins with the typed letters. After a second a new
  /// search begins.
  void _jump(String letter, int from) {
    final now = DateTime.now();
    final last = _typedAt;
    final more =
        last != null && now.difference(last) < const Duration(seconds: 1);
    _typedAt = now;
    int? find(String typed, int start) {
      final n = widget.items.length;
      for (var k = 0; k < n; k++) {
        final i = ((start + k) % n + n) % n;
        if (_on(i) &&
            (widget.items[i]._said ?? '').toLowerCase().startsWith(typed)) {
          return i;
        }
      }
      return null;
    }

    if (more) {
      final spelt = find('$_typed$letter', math.max(from, 0));
      if (spelt != null) {
        _typed = '$_typed$letter';
        _hold(spelt);
        return;
      }
    }
    _typed = letter;
    _hold(find(letter, from + 1));
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _menu,
    autofocus: _start == null,
    includeSemantics: false,
    onKeyEvent: _key,
    child: FrostedMenu<T>._keyed(
      _rows,
      _place,
      _start,
      items: widget.items,
      title: widget.title,
      semanticLabel: widget.label,
      width: widget.width,
      onSelected: widget.onSelected,
    ),
  );
}

/// The route of a menu, which a press outside or Escape closes. It doesn't
/// cover the page with a colour.
class _MenuRoute<T> extends PopupRoute<T> with RawMenuRoute<T> {
  _MenuRoute({
    required this.duration,
    required this.reverseDuration,
    required this.anchor,
    required this.place,
    required this.wide,
    required this.label,
    required this.builder,
    this.start = false,
  });

  final Duration duration;
  final Duration reverseDuration;

  /// Where the control was when the menu opened, and where it is now.
  final Rect anchor;
  final ValueGetter<Rect?> place;
  final bool wide;
  final bool start;
  final String label;
  final Widget Function(BuildContext context, Rect anchor) builder;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => true;

  @override
  String? get barrierLabel => label;

  @override
  Duration get transitionDuration => duration;

  @override
  Duration get reverseTransitionDuration => reverseDuration;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _Following(
    from: anchor,
    place: place,
    builder: (context, anchor) => CustomSingleChildLayout(
      delegate: _Below(anchor, wide, Directionality.of(context), start: start),
      // The menu grows out of its anchor as its frost forms (FrostedPresence:
      // the blur, tint and words together, never an Opacity over the blur),
      // and melts as it closes.
      child: AnimatedBuilder(
        animation: animation,
        child: frostedForming(
          animation,
          curve: Curves.easeOutCubic,
          builder(context, anchor),
        ),
        builder: (context, child) => animation.value <= 0
            ? const SizedBox.shrink()
            : Transform.scale(
                scale:
                    .94 + .06 * Curves.easeOutCubic.transform(animation.value),
                alignment: Alignment.topCenter,
                child: child,
              ),
      ),
    ),
  );
}

// Builds a menu at the control that opened it, wherever that goes while the menu
// is open: on a page that still slides in, in a window that gets another size.
class _Following extends StatefulWidget {
  const _Following({
    required this.from,
    required this.place,
    required this.builder,
  });

  final Rect from;
  final ValueGetter<Rect?> place;
  final Widget Function(BuildContext context, Rect anchor) builder;

  @override
  State<_Following> createState() => _FollowingState();
}

class _FollowingState extends State<_Following> {
  late Rect _at = widget.from;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  // Looks after each frame there is, and asks for none: a control that moves
  // brings its own.
  void _follow() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final now = widget.place();
    if (now != null && now != _at) setState(() => _at = now);
    _follow();
  });

  @override
  Widget build(BuildContext context) => widget.builder(context, _at);
}

class _Below extends SingleChildLayoutDelegate {
  const _Below(this.anchor, this.wide, this.direction, {this.start = false});

  final Rect anchor;
  final bool wide;
  final TextDirection direction;

  /// Whether the menu starts at the edge of the control, as the list of a
  /// select.
  final bool start;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen().deflate(
        const EdgeInsets.all(FrostedChromeMetrics.gutter),
      );

  @override
  Offset getPositionForChild(Size size, Size child) {
    const edge = FrostedChromeMetrics.gutter;
    // Centred under the control on a phone; its end on the control's end
    // at desktop width.
    final x = start
        ? (direction == TextDirection.rtl
              ? anchor.right - child.width
              : anchor.left)
        : !wide
        ? anchor.center.dx - child.width / 2
        : direction == TextDirection.rtl
        ? anchor.left
        : anchor.right - child.width;
    final gap = start
        ? FrostedChromeMetrics.listGap
        : FrostedChromeMetrics.menuGap;
    final below = anchor.bottom + gap;
    // Opened near the foot, it rises instead.
    final y = below + child.height > size.height - edge
        ? anchor.top - gap - child.height
        : below;
    return Offset(
      x.clamp(edge, size.width - edge - child.width),
      y.clamp(edge, size.height - edge - child.height),
    );
  }

  @override
  bool shouldRelayout(_Below old) =>
      old.anchor != anchor ||
      old.wide != wide ||
      old.direction != direction ||
      old.start != start;
}
