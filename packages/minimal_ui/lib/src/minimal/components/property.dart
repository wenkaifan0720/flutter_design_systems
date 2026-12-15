import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/menu_keys.dart';
import '../helpers/styled.dart';
import '../localizations.dart';
import '../shapes.dart';
import '../helpers/slots.dart';
import '../theme.dart';
import 'menu.dart';
import 'pressable.dart';
import 'tag.dart';

/// The property register's measure: the glyph column, the label column
/// (scaled with the text so a label never wraps under its value), the space
/// between them, the status dot, the row's type, and the create-form
/// pill's corners, side padding and type.
abstract final class _PropertyMetrics {
  static const double valueType = 13.5;
  static const double monoType = 13;
  static const double glyphColumn = 22;
  static const double labelColumn = 92;
  static const double columnGap = 6;
  static const double dot = 8;
  static const double pillPad = 9;
  static const double pillType = 12.5;
}

/// An issue-style list of a record's properties — `Status  ● Active`,
/// `Reminder  07:00` — one [MinimalProperty] per 36 px row, each over a
/// hairline, with a hairline above the first. It holds the page's measure
/// (it is not full-bleed): stand it in the screen's padding.
///
/// ```dart
/// MinimalDescriptionList(properties: [MinimalProperty(icon: Icon(LucideIcons.bell), label: 'Reminder', value: '07:00', mono: true)])
/// ```
class MinimalDescriptionList extends StatelessWidget {
  /// Rows of [properties].
  const MinimalDescriptionList({
    super.key,
    required this.properties,
    this.style,
  });

  /// The rows, top to bottom.
  final List<MinimalProperty> properties;

  /// The list's style, over `components.descriptionList`: `side` (or
  /// `edge`) the rule over the first row and `padding` the space round the
  /// rows (none unless given). `fill`, `shape`, `borderRadius` or
  /// `corners` frame the rows as one group instead, clipped to the outline,
  /// with `side` (or `edge`) its border and `shadows` and `depth` its lift.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.descriptionList], const {});
    return so.group(
      context,
      t,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: properties,
      ),
      own: t.rule,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<MinimalProperty>('properties', this.properties))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// One row of a [MinimalDescriptionList]: the property's glyph, its name in
/// the quiet text colour on a fixed label column, then its value in the text colour.
///
/// [mono] prints the value as data (a time, an id, a date), and the
/// figures of its [detail] with it; [tone] leads the value with a status
/// dot; [detail] follows it in the quiet text colour after a middle dot (`12d ·
/// best 21d`); [child] replaces the value with any widget (an avatar and a
/// name). A property with no value prints [placeholder] in the quiet text colour.
/// [onPressed] makes the row the control that edits it; [items] instead opens
/// the property's choices as a [MinimalMenu] anchored to the row, which is
/// what a status, a priority or an assignee usually wants.
///
/// A screen reader hears the label, the value and the detail. A [child]
/// speaks for itself after the label unless [semanticValue] says it in
/// words.
///
/// ```dart
/// MinimalProperty(icon: Icon(LucideIcons.circleDot), label: 'Status', value: 'Active', tone: MinimalTone.success, onPressed: pickStatus)
/// ```
class MinimalProperty extends StatelessWidget {
  /// A property: [label] and its [value].
  const MinimalProperty({
    super.key,
    required this.icon,
    required this.label,
    this.value,
    this.detail,
    this.mono = false,
    this.tone,
    this.child,
    this.placeholder,
    this.semanticValue,
    this.onPressed,
    this.items,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(
         onPressed == null || items == null,
         'onPressed or items, not both',
       );

  /// Its glyph.
  final Widget icon;

  /// What it is.
  final String label;

  /// The row's style, over `components.property`: `fill` its surface (none
  /// unless given), `side` (or `edge`) the rule under it, `shape`,
  /// `borderRadius` and `corners` the surface's and the pressed overlay's outline,
  /// `shadows` and `depth` a lift, `padding` its space (none unless
  /// given), `minimumSize`, `maximumSize` and `fixedSize` its height (the
  /// compact row height at least unless given), `foreground` and
  /// `textStyle` the value's colour and text style, `iconColor` and `iconSize` the
  /// glyph, and `tapTargetSize` the press target.
  final MinimalStyle? style;

  /// Its value; null for none yet.
  final String? value;

  /// The value as a screen reader says it, in place of [value] or of what
  /// a [child] announces.
  final String? semanticValue;

  /// A quiet tail after the value, set off by a middle dot: `best 21d`.
  final String? detail;

  /// Print [value] in mono (a time, an id, a date).
  final bool mono;

  /// A status dot before the value, in the tone's colour.
  final MinimalTone? tone;

  /// The value as a widget, in place of [value].
  final Widget? child;

  /// What an empty property prints.
  final String? placeholder;

  /// Edit the property; null for a row that only reads.
  final VoidCallback? onPressed;

  /// The property's choices, opened as a menu from the value, on its
  /// leading edge; the current one carries `selected: true`.
  final List<MinimalMenuItem>? items;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf([style, t.components.property], const {});
    final OutlinedBorder? face = so.shaped
        ? so.outline(t, RawCorner.small)
        : null;
    final lift = so.lift(t, null);
    // The menu opens from the value, the part that changes: on its leading
    // edge and at least as wide, as a list that opens from a field does.
    BuildContext? valueContext;
    final onPressed =
        this.onPressed ??
        _menuOpener(() => valueContext ?? context, items, label);
    final scaler = MediaQuery.textScalerOf(context);
    final type = t.bodySmall.copyWith(fontSize: _PropertyMetrics.valueType);
    final monoType = t.mono.copyWith(fontSize: _PropertyMetrics.monoType);
    final layered = so.textStyle;
    final ink = so.foregroundColor;
    final valueType = layered == null ? type : type.merge(layered);
    final valueMono = layered == null ? monoType : monoType.merge(layered);
    final shownType = mono ? valueMono : valueType;
    // A larger glyph widens its column, keeping the air the look's has.
    final glyphColumn = math.max(
      _PropertyMetrics.glyphColumn,
      (so.iconSize ?? MinimalIconSize.i18) +
          _PropertyMetrics.glyphColumn -
          MinimalIconSize.i18,
    );
    final tone = this.tone;
    final value = this.value;
    final detail = this.detail;
    final child = this.child;
    // A child with no words of our own speaks for itself.
    final childSpeaks = child != null && semanticValue == null;
    // From 160% text the value stands under its label, at the label's
    // start, rather than truncate in what the label's grown column leaves;
    // there a value with its detail may take a second line.
    final stacked = scaler.scale(10) / 10 >= MinimalChromeMetrics.rowStackScale;

    final Widget shown;
    if (child != null) {
      // A child's text prints in the value's register unless it says
      // otherwise.
      shown = DefaultTextStyle.merge(
        style: valueType.c(ink ?? t.foreground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        child: child,
      );
    } else if (value == null) {
      shown = Text(
        placeholder ?? MinimalLocalizations.of(context).empty,
        style: type.c(t.mutedForeground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    } else {
      final quiet = type.c(t.mutedForeground);
      shown = Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: value,
              style: ink == null ? shownType : shownType.c(ink),
            ),
            if (detail != null) ...[
              TextSpan(text: ' · ', style: quiet),
              // A data row prints the detail's figures as data too:
              // `best 21d`, the word in Geist, the figure in mono.
              for (final (i, word) in detail.split(' ').indexed) ...[
                if (i > 0) TextSpan(text: ' ', style: quiet),
                TextSpan(
                  text: word,
                  style: mono && word.contains(RegExp('[0-9]'))
                      ? monoType.c(t.mutedForeground)
                      : quiet,
                ),
              ],
            ],
          ],
        ),
        maxLines: stacked ? 2 : 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final dot = [
      if (tone != null && value != null) ...[
        _Dot(color: t.tone(tone).indicator),
        const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
      ],
    ];
    final name = minimalCapLabel(
      Text(
        label,
        style: type.c(t.mutedForeground),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
    Widget lead = Row(
      mainAxisSize: stacked ? MainAxisSize.max : MainAxisSize.min,
      children: [
        SizedBox(
          width: glyphColumn,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: minimalGlyph(
              icon,
              size: so.iconSize ?? MinimalIconSize.i18,
              color: so.iconColor,
            ),
          ),
        ),
        const SizedBox.square(dimension: _PropertyMetrics.columnGap),
        if (stacked)
          Flexible(child: name)
        else ...[
          SizedBox(
            width: scaler.scale(_PropertyMetrics.labelColumn),
            child: name,
          ),
          const SizedBox.square(dimension: _PropertyMetrics.columnGap),
          ...dot,
        ],
      ],
    );
    // Our own words by their capitals; a child places its own.
    final valuePart = Builder(
      builder: (context) {
        valueContext = context;
        return child == null ? minimalCapLabel(shown) : shown;
      },
    );

    // Only the words below are announced, unless the child speaks: then
    // the label is ours and the rest is the child's.
    if (childSpeaks) lead = ExcludeSemantics(child: lead);

    Widget row = Container(
      // A row that opens its picker stands at least the tap floor (40 at a
      // finger); a pointer keeps the compact row.
      constraints: so.boxConstraints(
        BoxConstraints(
          minHeight: math.max(
            t.rowHeightCompact,
            onPressed == null ? 0 : minimalTapTargetHeight(context),
          ),
        ),
      ),
      padding: so.paddingIn(context),
      decoration: so.backgroundColor == null && lift == null && face == null
          ? null
          : minimalFrame(
              face ?? const RoundedRectangleBorder(),
              fill: so.backgroundColor,
              shadows: lift,
            ),
      // Painted over the row's foot: the label and value are centred on
      // the whole row, the rule's pixel with it.
      foregroundDecoration: BoxDecoration(
        border: Border(bottom: so.rule(t.rule)),
      ),
      child: stacked
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  lead,
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: glyphColumn + _PropertyMetrics.columnGap,
                    ),
                    child: Row(
                      children: [
                        ...dot,
                        Flexible(child: valuePart),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : Row(
              children: [
                lead,
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: MinimalSpacing.s4,
                    ),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      heightFactor: 1,
                      child: valuePart,
                    ),
                  ),
                ),
              ],
            ),
    );

    final spoken =
        semanticValue ??
        value ??
        (child != null
            ? null
            : placeholder ?? MinimalLocalizations.of(context).empty);
    final announced = [
      label,
      ?spoken,
      if (value != null && detail != null) detail,
    ].join(', ');
    if (!childSpeaks) row = ExcludeSemantics(child: row);
    if (onPressed == null) {
      return Semantics(container: true, label: announced, child: row);
    }
    // Opening its menu, it is a menu button: Down opens it too.
    return minimalOpensOnDown(
      open: this.onPressed == null ? onPressed : null,
      child: MinimalPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        shape: face ?? t.shapes.mark,
        style: so.press,
        // Reaching past the words, the ring stays inside the reach, clear of
        // a card's edge.
        outset: MinimalFieldMetrics.rowReach,
        focusInside: true,
        semanticLabel: announced,
        child: row,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(StringProperty('value', value, defaultValue: null))
      ..add(StringProperty('semanticValue', semanticValue, defaultValue: null))
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(EnumProperty<MinimalTone>('tone', tone, defaultValue: null))
      ..add(StringProperty('placeholder', placeholder, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        IterableProperty<MinimalMenuItem>('items', items, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A create form's property as a 28 px pill — `⟳ Every evening`,
/// `🔔 21:30` — the control that opens the property's menu or picker.
///
/// Every pill is the same outline. [hasValue] is a property that has a value:
/// its glyph and value in the text colour. An unset one prints the property's name
/// (`Goal`, `Start date`) and its glyph in the quiet text colour. [name] tells a screen reader which property a set pill holds.
/// No [onPressed] means disabled. Line several up in a [MinimalPropertyBar].
///
/// ```dart
/// MinimalPropertyPill(icon: Icon(LucideIcons.bell), label: '21:30', name: 'Reminder', mono: true, hasValue: true, onPressed: pickTime)
/// ```
class MinimalPropertyPill extends StatelessWidget {
  /// A pill showing a property.
  const MinimalPropertyPill({
    super.key,
    required this.icon,
    required this.label,
    this.name,
    this.hasValue = false,
    this.mono = false,
    this.onPressed,
    this.items,
    this.focusNode,
    this.autofocus = false,
    this.style,
  }) : assert(
         onPressed == null || items == null,
         'onPressed or items, not both',
       );

  /// Its glyph.
  final Widget icon;

  /// The pill's style, over `components.propertyPill`, for its state
  /// (`selected` when [hasValue], `disabled` with nothing to open): `fill`
  /// its surface (none unless given), `side` (or `edge`) its border, `shape`,
  /// `borderRadius` and `corners` its outline, `shadows` and `depth` a
  /// lift, `padding` its space, `minimumSize`, `maximumSize` and
  /// `fixedSize` its size, `foreground` and `textStyle` the label's colour and
  /// type, `iconColor` and `iconSize` the glyph, and `tapTargetSize` the
  /// press target.
  final MinimalStyle? style;

  /// The value when [hasValue], else the property's name.
  final String label;

  /// The property the pill edits, announced before a set value.
  final String? name;

  /// Whether the property has a value: printed in the text colour (else the name
  /// in the muted text colour).
  final bool hasValue;

  /// Print [label] in mono (a time, a date).
  final bool mono;

  /// Opens its choice; null leaves it still.
  final VoidCallback? onPressed;

  /// The property's choices, opened as a menu anchored to the pill.
  final List<MinimalMenuItem>? items;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final onPressed =
        this.onPressed ?? _menuOpener(() => context, items, this.name ?? label);
    final so = RawStyleOf(
      [style, t.components.propertyPill],
      {
        if (hasValue) WidgetState.selected,
        if (onPressed == null) WidgetState.disabled,
      },
    );
    final outline = so.outlineOr(
      t,
      RawCorner.small,
      MinimalShapes.inset(t.shapes.small, 1),
    );
    final ink =
        so.foregroundColor ?? (hasValue ? t.foreground : t.mutedForeground);
    final type = mono
        ? t.mono.copyWith(fontSize: _PropertyMetrics.pillType).medium
        : t.control.copyWith(fontSize: _PropertyMetrics.pillType);
    final name = this.name;
    final announced = hasValue
        ? (name == null ? label : '$name, $label')
        : MinimalLocalizations.of(context).notSet(label);
    // Opening its menu, it is a menu button: Down opens it too.
    return minimalOpensOnDown(
      open: this.onPressed == null ? onPressed : null,
      child: MinimalPressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: onPressed,
        enabled: onPressed != null,
        shape: outline,
        style: so.press,
        semanticLabel: announced,
        child: ExcludeSemantics(
          child: Container(
            constraints: so.boxConstraints(
              const BoxConstraints(minHeight: MinimalChromeMetrics.controlSm),
            ),
            padding:
                so.paddingIn(context) ??
                const EdgeInsets.symmetric(
                  horizontal: _PropertyMetrics.pillPad,
                  vertical: MinimalSpacing.s2,
                ),
            decoration: minimalFrame(
              outline,
              // A set value prints in the ink, an unset name in the muted ink;
              // neither is filled (nothing on the page is a tinted pill).
              fill: so.backgroundColor,
              side:
                  so.side ??
                  minimalLineSide(so.sideColor ?? t.border, t.hairline),
              shadows: so.lift(t, null),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                minimalGlyph(
                  icon,
                  size: so.iconSize ?? MinimalIconSize.i14,
                  color:
                      so.iconColor ??
                      (hasValue ? t.foreground : t.mutedForeground),
                ),
                const SizedBox.square(dimension: MinimalChromeMetrics.iconGap),
                Flexible(
                  child: minimalCapLabel(
                    Text(
                      label,
                      style: so.text(type, ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
      ..add(DiagnosticsProperty<Widget>('icon', icon))
      ..add(StringProperty('label', label))
      ..add(StringProperty('name', name, defaultValue: null))
      ..add(FlagProperty('hasValue', value: hasValue, ifTrue: 'hasValue'))
      ..add(FlagProperty('mono', value: mono, ifTrue: 'mono'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        IterableProperty<MinimalMenuItem>('items', items, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A create form's row of [MinimalPropertyPill]s, wrapping onto a second
/// line rather than overflowing: the set properties first, then the ones
/// still to choose, their surfaces 6 px apart or as far as their targets
/// need. Every pill keeps the minimum tap target, the first and last lines'
/// included, its target taking the space between the surfaces.
///
/// ```dart
/// MinimalPropertyBar(pills: [MinimalPropertyPill(icon: Icon(LucideIcons.repeat), label: 'Every evening', hasValue: true, onPressed: pickRepeat), MinimalPropertyPill(icon: Icon(LucideIcons.target), label: 'Goal', onPressed: pickGoal)])
/// ```
class MinimalPropertyBar extends StatelessWidget {
  /// A row of [pills].
  const MinimalPropertyBar({super.key, required this.pills});

  /// The pills, start to end.
  final List<MinimalPropertyPill> pills;

  @override
  Widget build(BuildContext context) => RawChipGroup(
    spacing: MinimalChromeMetrics.iconGap,
    runSpacing: MinimalChromeMetrics.iconGap,
    children: pills,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IterableProperty<MinimalPropertyPill>('pills', pills));
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: _PropertyMetrics.dot,
    height: _PropertyMetrics.dot,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Opens [items] as a menu anchored to the widget at [context]; null when
/// there are no items to open.
VoidCallback? _menuOpener(
  BuildContext Function() anchorContext,
  List<MinimalMenuItem>? items,
  String label,
) {
  if (items == null || items.isEmpty) return null;
  return () {
    final context = anchorContext();
    final box = context.findRenderObject()! as RenderBox;
    showMinimalMenu(
      context,
      anchor: box.localToGlobal(Offset.zero) & box.size,
      items: items,
      semanticLabel: label,
    );
  };
}
