// Rows and lists. Each row draws its own 2 px rule on its top edge; in a list the first has none.
import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import 'controls.dart';
import 'entries.dart' show ComicRadioGroup, ComicSegmentedButton;
import 'actions.dart' show ComicLink;
import 'heads.dart' show ComicTag;
import 'parts/swipe_rule.dart';
import 'raised.dart' show ComicMenuAnchor;
import 'layout.dart';
import 'theme.dart';
import 'parts/content.dart';
import 'press.dart';
import 'component_themes.dart';
import 'parts/pop.dart' show ComicPopInside;
import 'parts/row_frame.dart';
import 'parts/cap_label.dart';
import 'parts/style_guard.dart';
import 'styled.dart' show ComicStyleOf, comicDisabledRowSide;
import 'knobs.dart' show ComicSpace;
import 'parts/field_label.dart';
import 'parts/glyph.dart';
import 'parts/corners.dart' show comicShapeOr;

// Keep the row's native separating rule when its part or divider theme gives it a side.
ComicStyle? _disabledRuleStyle(ComicThemeData theme, ComicStyleOf part) {
  final look = comicStyleOf([
    ...part.layers,
    theme.components.dividerStyle,
  ], part.states);
  final side = comicDisabledRowSide(theme, look, color: theme.colors.divider);
  if (side == null) return null;
  return ComicStyle(
    side: WidgetStatePropertyAll(
      side.copyWith(width: look.side?.width ?? theme.rule(2)),
    ),
  );
}

/// A row with a rule on its top edge. [strong] is the 3 px contour a total stands under.
///
/// ```dart
/// ComicRuled(child: Text('A row'))
/// ```
class ComicRuled extends StatelessWidget {
  /// Creates a [ComicRuled].
  const ComicRuled({
    super.key,
    this.style,
    required this.child,
    this.rule = true,
    this.strong = false,
  });

  /// This ruled's style, over [ComicComponentThemes.dividerStyle]: side (a light rule's colour and width; a strong rule keeps the contour).
  ///
  /// `padding` doesn't apply: a rule has no space of its own; the row it rules keeps its own.
  ///
  /// Reads only `edge` and `side`.
  final ComicStyle? style;

  /// Content placed inside this widget.
  final Widget child;

  /// Whether to draw a separating rule.
  final bool rule;

  /// Uses the emphasized rule or colour treatment.
  final bool strong;
  @override
  Widget build(BuildContext context) {
    if (!rule) return child;
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.dividerStyle], const {});
    final side = strong ? null : look.side;
    return _Ruled(
      color: strong ? c.nightLine : side?.color ?? look.sideColor ?? c.divider,
      thickness: strong ? t.borderWidth(3) : side?.width ?? t.rule(2),
      lights: ComicRowFrame.highlightsOf(context),
      swiped: ComicSwipeRuleAnchor.on(context),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(
        FlagProperty(
          'rule',
          value: rule,
          ifFalse: 'rule: false',
          defaultValue: true,
        ),
      )
      ..add(
        FlagProperty(
          'strong',
          value: strong,
          ifTrue: 'strong',
          defaultValue: false,
        ),
      );
  }
}

class _Ruled extends SingleChildRenderObjectWidget {
  const _Ruled({
    required this.color,
    required this.thickness,
    required this.lights,
    required this.swiped,
    required super.child,
  });
  final Color color;
  final double thickness;
  final ComicRowHighlights? lights;
  final bool swiped;

  @override
  _RenderRuled createRenderObject(BuildContext context) =>
      _RenderRuled(color, thickness, lights)..swiped = swiped;

  @override
  void updateRenderObject(BuildContext context, _RenderRuled renderObject) {
    renderObject
      ..color = color
      ..thickness = thickness
      ..lights = lights
      ..swiped = swiped;
  }
}

class _RenderRuled extends RenderShiftedBox {
  _RenderRuled(this._color, this._thickness, this._lights) : super(null);

  // In a group, the rule stands aside where a lit row meets it.
  ComicRowHighlights? _lights;
  set lights(ComicRowHighlights? value) {
    if (value == _lights) return;
    if (attached) _lights?.removeListener(markNeedsPaint);
    _lights = value;
    if (attached) _lights?.addListener(markNeedsPaint);
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _lights?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _lights?.removeListener(markNeedsPaint);
    super.detach();
  }

  Color _color;
  double _thickness;
  set color(Color value) {
    if (_color == value) return;
    _color = value;
    markNeedsPaint();
  }

  set thickness(double value) {
    if (_thickness == value) return;
    _thickness = value;
    markNeedsLayout();
  }

  // In a swipe, the rule stands where the row rests while the row slides
  // under it, so a list's rules stay whole beside a slid row.
  bool _swiped = false;
  set swiped(bool value) {
    if (_swiped == value) return;
    _swiped = value;
    markNeedsPaint();
  }

  EdgeInsets get _inset => EdgeInsets.only(top: _thickness);
  double _height(double height) => height == 0 ? 0 : height + _thickness;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(child?.getMinIntrinsicHeight(width) ?? 0);
  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(child?.getMaxIntrinsicHeight(width) ?? 0);
  @override
  double computeMinIntrinsicWidth(double height) =>
      child?.getMinIntrinsicWidth(math.max(0, height - _thickness)) ?? 0;
  @override
  double computeMaxIntrinsicWidth(double height) =>
      child?.getMaxIntrinsicWidth(math.max(0, height - _thickness)) ?? 0;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final size = child.getDryLayout(constraints.deflate(_inset));
    return constraints.constrain(Size(size.width, _height(size.height)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints.deflate(_inset), parentUsesSize: true);
    final height = child.size.height;
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      height == 0 ? 0 : _thickness,
    );
    size = constraints.constrain(Size(child.size.width, _height(height)));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final span = _lights?.spanOf(this);
    final aside =
        span != null && _lights!.touches(span.$1, span.$1 + _thickness);
    if ((child?.size.height ?? 0) > 0 && !aside) {
      final slide = _swiped ? comicSwipeSlideOf(this) : 0.0;
      context.canvas.drawRect(
        Rect.fromLTWH(offset.dx - slide, offset.dy, size.width, _thickness),
        Paint()..color = _color,
      );
    }
    super.paint(context, offset);
  }
}

/// Stacks rows and shares a panel's slack evenly among them, so a list in a taller panel doesn't end on a hole. Wrap it in
/// `ComicGrow` when it should take that slack.
///
/// ```dart
/// ComicList(children: [ComicKvRow(Text('Fat'), Text('12 g')), ComicKvRow(Text('Salt'), Text('1 g'))])
/// ```
class ComicList extends StatelessWidget {
  /// Creates a [ComicList].
  const ComicList({super.key, required this.children, this.gap = 0});

  /// Child widgets in their display order.
  final List<Widget> children;

  /// Space between adjacent children in logical pixels.
  final double gap;
  @override
  Widget build(BuildContext context) => ComicColumn(
    gap: gap,
    children: [
      for (final (i, c) in children.indexed)
        ComicGrow(
          child: ComicListPosition(first: i == 0, child: c),
        ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('gap', gap, defaultValue: 0));
  }
}

/// A label at the start, a value at the end, on one baseline, and [share] if there's a third figure, in the lettering or the
/// number part by its size. Neither word crushes the other.
///
/// ```dart
/// ComicKvRow(Text('Protein'), Text('26 g'), share: Text('52%'))
/// ```
class ComicKvRow extends StatelessWidget {
  /// Creates a [ComicKvRow].
  const ComicKvRow(
    this.label,
    this.value, {
    super.key,
    this.style,
    this.note,
    this.share,
    this.isFirst,
    this.quiet = false,
    this.selected = false,
  });

  /// This kv row's style, over [ComicComponentThemes.listTileStyle]: foreground and textStyle (the label), padding.
  ///
  /// Reads only `foreground`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The visible or spoken name of the component.
  final Widget label;

  /// The current value represented by the control or record.
  final Widget value;

  /// Secondary explanatory text.
  final Widget? note;

  /// The amount or share represented by this entry.
  final Widget? share;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;

  /// A part of the row above: indented and quiet.
  final bool quiet;

  /// The row that matters: its share stands on the lamp.
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf(
      [style, t.components.listTileStyle],
      {if (selected) WidgetState.selected},
    );
    return comicSized(
      look,
      ComicRuled(
        rule: !first,
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              EdgeInsetsDirectional.fromSTEB(
                quiet ? ComicSpace.gap : 0,
                ComicSpace.close,
                0,
                ComicSpace.close,
              ),
          child: ComicFitRow(
            fill: 0,
            gap: 10,
            align: ComicFitAlign.baseline,
            fillShare: .3,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  comicText(
                    label,
                    comicTextStyle(
                      quiet
                          ? t.type.text(
                              16,
                              1.3,
                              weight: FontWeight.w600,
                              color: c.textSecondary,
                            )
                          : t.type.title.leading(1.3),
                      look,
                    ),
                  ),
                  if (note != null) comicText(note!, t.type.meta),
                ],
              ),
              comicText(
                value,
                t.type.data.copyWith(fontSize: 16).leading(1.3).tabular,
                textAlign: TextAlign.end,
              ),
              if (share != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 48),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    heightFactor: 1,
                    child: selected
                        ? DecoratedBox(
                            decoration: ShapeDecoration(
                              color: c.caption,
                              shape:
                                  comicShapeOr(
                                    look,
                                    t.shapes.capsule,
                                    t,
                                    RawCorner.extraSmall,
                                  ).copyWith(
                                    side:
                                        look.side ??
                                        BorderSide(
                                          color: c.nightLine,
                                          width: t.borderWidth(2),
                                        ),
                                  ),
                            ),
                            // 4 px of paper inside the rim, past the capsule's curve.
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                                vertical: 7,
                              ),
                              child: comicText(
                                share!,
                                t.type.data.copyWith(color: c.onCaption),
                              ),
                            ),
                          )
                        : comicText(share!, t.type.data),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('share', share, defaultValue: null))
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'quiet',
          value: quiet,
          ifTrue: 'quiet',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      );
  }
}

/// The row a list of numbers ends on, under the full contour: a word, a big lettered value.
///
/// ```dart
/// ComicTotalRow(Text('Your share'), Text('€145 each'))
/// ```
class ComicTotalRow extends StatelessWidget {
  /// Creates a [ComicTotalRow].
  const ComicTotalRow(
    this.label,
    this.value, {
    super.key,
    this.style,
    this.note,
  });

  /// This total row's style, over [ComicComponentThemes.listTileStyle]: foreground and textStyle (the label and the sum), padding.
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final ComicStyle? style;

  /// The visible or spoken name of the component.
  final Widget label;

  /// The current value represented by the control or record.
  final Widget value;

  /// Secondary explanatory text.
  final Widget? note;
  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.listTileStyle], const {});
    return ComicRuled(
      strong: true,
      child: Padding(
        padding:
            look.padding(Directionality.of(context)) ??
            const EdgeInsets.only(
              top: ComicSpace.close,
              bottom: ComicSpace.close,
            ),
        child: ComicFitRow(
          fill: 0,
          gap: 10,
          fillShare: .3,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                comicText(
                  label,
                  comicTextStyle(t.type.data.copyWith(fontSize: 16), look),
                ),
                if (note != null) comicText(note!, t.type.meta),
              ],
            ),
            comicText(
              value,
              t.type
                  .letter(32, lineHeight: .95)
                  .copyWith(color: look.foregroundColor),
              capitals: true,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('value', value))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null));
  }
}

/// The list row: a mark, a title and its meta, a figure or state beside them, an action. Any row of a list that holds more than
/// a label and a value is this one, with or without the action. A compact action stays beside the text when their
/// measured widths leave a readable text column; long actions and enlarged text stack. Rows with both a trailing
/// value and an action keep the action below on narrow screens.
///
/// ```dart
/// ComicListTile(title: Text('Bring the tent'), subtitle: Text('Sat 09:00'), leading: ComicPerson(initials: 'AB', size: 28), trailing: const ComicTag(Text('Packed')), action: ComicButton(size: ComicButtonSize.small, onPressed: () {}, child: Text('Open')))
/// ```
class ComicListTile extends StatelessWidget {
  /// Creates a [ComicListTile].
  const ComicListTile({
    super.key,
    this.style,
    required this.title,
    this.subtitle,
    this.note,
    this.leading,
    this.trailing,
    this.action,
    this.onTap,
    this.isFirst,
    this.semanticLabel,
    this.selected = false,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
  });

  /// This list tile's style, over [ComicComponentThemes.listTileStyle]: fill (the row's plate in its states: selected, pressed), foreground and textStyle (the title), padding and shape (the plate's outline).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// The primary heading.
  final Widget title;

  /// False: a row that opens something can't be pressed for now, its text faded. A row with no [onTap] is a
  /// plain row of words, not a disabled one.
  final bool enabled;

  /// Overrides the spoken row name. By default it is a [leading] `Icon`'s `semanticLabel`, [title], [subtitle] and
  /// the text of a [trailing] tag, as it is drawn; a mark with no label of its own is left out of it.
  final String? semanticLabel;

  /// Whether the row is the chosen one: highlighted, and said as selected.
  final bool selected;

  /// Whether the row's action destroys something: its text takes the danger tone.
  final bool isDestructiveAction;

  /// Secondary information printed with the entry.
  final Widget? subtitle;

  /// Secondary explanatory text.
  final Widget? note;

  /// A `ComicPerson`, an `Icon`, a `ComicCheckbox`, a `ComicMedia(width: 56)`: its own width stays. A mark that means
  /// something (a favourite's heart) says so with its `Icon.semanticLabel`, read first in the row's name, as
  /// Material's `ListTile` reads it; kept in its space while hidden (`Visibility.maintain`, so titles line up) it speaks
  /// only while it shows. A mark with no label (a monogram, a picture) is left out of the name.
  final Widget? leading;

  /// A figure or a `ComicTag` beside the title, or below when it needs more space: a status, read with the row's name.
  /// A control here (a menu's button, an icon button) stands beside a row that presses, as [action] does, and keeps a
  /// screen reader's node of its own.
  final Widget? trailing;

  /// A `ComicButton(size: ComicButtonSize.small)` or `ComicButton`, one or two words. It keeps its own node, apart
  /// from the row's.
  final Widget? action;

  // What a leading mark says, when it names itself as Material's Icon does: its semanticLabel. A mark kept in its room
  // while hidden (`Visibility.maintain`, so the titles line up) speaks only while it shows.
  static String? _spokenLead(Widget? part) => switch (part) {
    Icon(:final semanticLabel?) when semanticLabel.isNotEmpty => semanticLabel,
    Visibility(:final visible, :final child) =>
      visible ? _spokenLead(child) : null,
    _ => null,
  };

  // What a trailing part says, when the row is read with it: a tag's word, a figure's text.
  static String? _spoken(Widget? part) => switch (part) {
    ComicTag(:final label) => comicTextOf(label),
    Text(:final data?) => data,
    _ => null,
  };

  // A trailing part that only shows something: a tag, words, a glyph, or an app's own widget found to hold no control
  // ([_TrailingSort]).
  static bool _shows(Widget? part) =>
      part is ComicTag ||
      part is Text ||
      part is RichText ||
      part is Icon ||
      part is ComicGlyph ||
      part is _ShownPart;

  // Comic's own controls: each keeps its node and its press beside a row that presses.
  static bool _controls(Widget part) =>
      part is ComicIconButton ||
      part is ComicButton ||
      part is ComicMenuAnchor ||
      part is ComicSwitch ||
      part is ComicCheckbox ||
      part is ComicChip ||
      part is ComicLink;

  // This row with [control] beside it, as an action stands, so the control keeps its node and its press.
  ComicListTile _beside(Widget control) => ComicListTile(
    style: style,
    title: title,
    subtitle: subtitle,
    note: note,
    leading: leading,
    onTap: onTap,
    isFirst: isFirst,
    semanticLabel: semanticLabel,
    selected: selected,
    isDestructiveAction: isDestructiveAction,
    enabled: enabled,
    focusNode: focusNode,
    autofocus: autofocus,
    action: action == null
        ? control
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              control,
              const SizedBox(width: ComicSpace.close),
              action!,
            ],
          ),
  );

  // This row with [part] in it, read after the row's own words and lit with the row.
  ComicListTile _holding(Widget part) => ComicListTile(
    style: style,
    title: title,
    subtitle: subtitle,
    note: note,
    leading: leading,
    trailing: _ShownPart(part),
    action: action,
    onTap: onTap,
    isFirst: isFirst,
    semanticLabel: semanticLabel,
    selected: selected,
    isDestructiveAction: isDestructiveAction,
    enabled: enabled,
    focusNode: focusNode,
    autofocus: autofocus,
  );

  /// The whole row opens something.
  final VoidCallback? onTap;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;

  /// {@macro comic.focusNode}
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  // The plate a row stands on: its style's fill, or the caption's tone when it is chosen; none for a plain row.
  ShapeDecoration? _plate(
    ComicThemeData t,
    RawStyleOf look,
    OutlinedBorder fill,
  ) {
    final plateFill =
        look.backgroundColor ?? (selected ? t.colors.caption : null);
    if (plateFill == null) return null;
    final disabledSide = comicDisabledRowSide(t, look, color: t.colors.divider);
    return ShapeDecoration(
      color: plateFill,
      shape: disabledSide == null
          ? comicShapeWith(comicShapeOr(look, fill, t), look)
          : comicShapeOr(look, fill, t).copyWith(side: disabledSide),
    );
  }

  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final look = comicStyleOf(
      [style, t.components.listTileStyle],
      {if (selected) WidgetState.selected, if (!enabled) WidgetState.disabled},
    );
    // A control in the trailing slot of a row that presses stands beside it, as an action does, so it keeps its node. An
    // app's own widget is sorted by what it holds.
    final part = trailing;
    if (onTap != null && part != null && !_shows(part)) {
      return _controls(part) ? _beside(part) : _TrailingSort(tile: this);
    }
    // Keep nested actions outside the row's named activation node.
    if (onTap != null && action != null) {
      // The action stands on the row, whose fill and press marks run under it to the row's end.
      final main = ComicListTile(
        style: style,
        title: title,
        subtitle: subtitle,
        note: note,
        leading: leading,
        trailing: trailing,
        onTap: onTap,
        isFirst: first,
        semanticLabel: semanticLabel,
        selected: selected,
        isDestructiveAction: isDestructiveAction,
        enabled: enabled,
        focusNode: focusNode,
        autofocus: autofocus,
      );
      Widget line = RawListRow(
        control: action!,
        builder: (context, room) => ComicRowFrame.off(
          child: _RuleHeld(
            child: _PlateHeld(
              child: _RoomHeld(room: room, child: main),
            ),
          ),
        ),
      );
      // A chosen row's plate runs under its action to the row's end, as it
      // reaches past its words where nothing stands there; the action reads
      // in the plate's letters with the row's words.
      final plate = _plate(t, look, t.shapes.small);
      if (plate != null) {
        line = Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: -ComicSpace.close,
              end: -ComicSpace.close,
              top: 0,
              bottom: 0,
              child: ComicStateDecoration(decoration: plate),
            ),
            if (look.backgroundColor == null)
              ComicLetteringScope(t.colors.onCaption, child: line)
            else
              line,
          ],
        );
      }
      // One rule over the row and its action, so the rules of a list reach its action column.
      return ComicRuled(rule: !first, child: line);
    }
    // Read below the selected fill's ComicLetteringScope, so a selected row's words take the fill's letters.
    final words = Builder(
      builder: (context) {
        final t = ComicTheme.of(context);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ComicCapLabel(
              child: comicText(
                title,
                comicTextStyle(
                  t.type.title.copyWith(
                    color: isDestructiveAction && !selected
                        ? t.colors.tones.danger
                        : t.colors.text,
                  ),
                  look,
                ),
              ),
            ),
            if (subtitle != null) comicText(subtitle!, t.type.meta),
            if (note != null) ...[
              const SizedBox(height: ComicSpace.tight),
              comicText(note!, t.type.meta),
            ],
          ],
        );
      },
    );
    // An app's own status in the row is read after the row's own words, merged into the row's name; its mark is read
    // first when it has a label of its own, and is otherwise left out.
    final merged = trailing is _ShownPart && semanticLabel == null;
    final markSaid = _spokenLead(leading);
    final Widget named = merged
        ? Semantics(
            label: [
              ?markSaid,
              ?comicTextOf(title),
              if (comicTextOf(subtitle) case final said? when said.isNotEmpty)
                said,
            ].join(', '),
            excludeSemantics: true,
            child: words,
          )
        : words;
    final lead = merged && leading != null
        ? ExcludeSemantics(child: leading!)
        : leading;
    final grouped = ComicRowFrame.maybeOf(context);
    // A group's first and last rows take up the padding the group leaves to them, so their fill reaches its corners.
    // In a group the first row pads as the last does, so the room above the first row's words equals the room under
    // the last's; a list's first row on the page stands closer to the head above it.
    final ends = grouped == null
        ? EdgeInsets.zero
        : ComicRowFrame.endsOf(context);
    final room = _RoomHeld.of(context);
    final direction = Directionality.of(context);
    final own = look.padding(direction)?.resolve(direction);
    Widget row = Padding(
      padding:
          // Beside an action's room, what the row's own padding keeps at its sides goes round both.
          (room == null ? own : own?.copyWith(left: 0, right: 0))?.add(ends) ??
          EdgeInsets.only(
            top: (first && grouped == null ? 2 : 11) + ends.top,
            bottom: 11 + ends.bottom,
          ),
      child: LayoutBuilder(
        builder: (context, c) {
          if (action == null && trailing != null) {
            return _ListActionRow(
              minimumContent:
                  (leading == null ? 144 : 212) *
                  MediaQuery.textScalerOf(context).scale(16) /
                  16,
              gap: c.maxWidth >= 520 ? 12 : 10,
              content: Row(
                children: [
                  if (leading != null) ...[
                    lead!,
                    const SizedBox(width: ComicSpace.near),
                  ],
                  Expanded(child: named),
                ],
              ),
              action: trailing!,
            );
          }
          if (action != null && trailing == null) {
            return _ListActionRow(
              minimumContent:
                  (leading == null ? 144 : 212) *
                  MediaQuery.textScalerOf(context).scale(16) /
                  16,
              content: Row(
                children: [
                  if (leading != null) ...[
                    lead!,
                    const SizedBox(width: ComicSpace.near),
                  ],
                  Expanded(child: named),
                ],
              ),
              action: action!,
            );
          }
          final wide = c.maxWidth >= 520;
          final side = trailing == null
              ? null
              : ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: c.maxWidth * (wide ? .3 : .4),
                  ),
                  child: trailing,
                );
          final mark = leading == null
              ? const <Widget>[]
              : <Widget>[lead!, const SizedBox(width: ComicSpace.near)];
          if (wide) {
            return Row(
              children: [
                ...mark,
                Expanded(child: named),
                if (side != null) ...[
                  const SizedBox(width: ComicSpace.near),
                  side,
                ],
                if (action != null) ...[
                  const SizedBox(width: ComicSpace.near),
                  action!,
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: action == null
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              ...mark,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: named),
                        if (side != null) ...[
                          const SizedBox(width: ComicSpace.close),
                          side,
                        ],
                      ],
                    ),
                    if (action != null) ...[
                      const SizedBox(height: ComicSpace.close),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
    // An action's room, at the row's end or, where that leaves the words too little, under them.
    if (room != null) {
      row = Padding(
        padding: own?.copyWith(top: 0, bottom: 0) ?? EdgeInsets.zero,
        child: _ListActionRow(
          minimumContent:
              (leading == null ? 144 : 212) *
              MediaQuery.textScalerOf(context).scale(16) /
              16,
          content: row,
          action: room,
        ),
      );
    }
    // In a group a row reaches past the group's padding to a few pixels inside its rim, as an open menu's rows do:
    // its fill and press marks take the group's corner less that inset, concentric, and its words keep the padding.
    // The rules beside a lit row (pressed or chosen) stand aside. A selected row's fill reaches past its words at
    // either side, so they stay on the list's line, not stepped in from every other row's; beside an action the row
    // and its action stand on one plate, drawn round both.
    final fill = grouped ?? t.shapes.small;
    // With an action the fill and the press marks reach as far as a chosen row's plate, past the action too. A row given
    // a padding of its own stands its words off its fill already.
    final beyond = room != null && own == null;
    final reach = grouped != null
        ? ComicRowFrame.reachOf(context) + ends
        : beyond
        ? const EdgeInsets.symmetric(horizontal: ComicSpace.close)
        : EdgeInsets.zero;
    final reaches = grouped != null || beyond;
    final lights = grouped == null ? null : ComicRowFrame.highlightsOf(context);
    if (reaches) {
      row = Padding(
        padding: EdgeInsets.only(left: reach.left, right: reach.right),
        child: row,
      );
    }
    if (onTap != null) {
      final face = ComicScreened(on: !enabled, child: row);
      row = ComicPressable(
        look: look,
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: enabled ? onTap : null,
        semanticLabel: merged
            ? null
            : semanticLabel ??
                  [
                    ?markSaid,
                    ?comicTextOf(title),
                    if (comicTextOf(subtitle) case final said?
                        when said.isNotEmpty)
                      said,
                    if (_spoken(trailing) case final said? when said.isNotEmpty)
                      said,
                  ].join(', '),
        value: comicTextOf(note),
        selected: selected ? true : null,
        outline: grouped == null ? null : WidgetStatePropertyAll(grouped),
        // Rows stand edge to edge, ruled apart, so the keyboard's row pops inside itself (its print along its bottom
        // and end, a band of the card inside it), never lifting over the rule or the row beside it.
        ring: false,
        builder: (context, states) => Stack(
          fit: StackFit.passthrough,
          children: [
            if (lights == null)
              face
            else
              ComicRowHighlight(
                highlights: lights,
                highlighted: selected || states.pressed,
                child: face,
              ),
            Positioned.fill(
              child: ComicPopInside(
                child: ComicHighlight(
                  states: {if (states.focused) WidgetState.focused},
                  shape: grouped ?? t.shapes.small,
                  tint: false,
                  ringGap: t.colors.card,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ],
        ),
      );
    } else if (selected && lights != null) {
      row = ComicRowHighlight(
        highlights: lights,
        highlighted: true,
        child: row,
      );
    }
    final disabledSide = comicDisabledRowSide(t, look, color: t.colors.divider);
    // Beside an action, the plate round both is drawn there.
    final plate = _PlateHeld.on(context) ? null : _plate(t, look, fill);
    if (plate != null) {
      final lettered = look.backgroundColor == null
          ? ComicLetteringScope(t.colors.onCaption, child: row)
          : row;
      row = grouped != null
          ? ComicStateDecoration(decoration: plate, child: lettered)
          : Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: -ComicSpace.close,
                  end: ComicRowFrame.besideAction(context)
                      ? 0
                      : -ComicSpace.close,
                  top: 0,
                  bottom: 0,
                  child: ComicStateDecoration(decoration: plate),
                ),
                lettered,
              ],
            );
    }
    if (plate == null && disabledSide != null && first) {
      row = DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(
          shape: comicShapeOr(look, fill, t).copyWith(side: disabledSide),
        ),
        child: row,
      );
    }
    if (reaches) row = ComicRowReach(reach: reach, child: row);
    return comicSized(
      look,
      comicIconSized(
        look,
        ComicRuled(
          rule: !first && !_RuleHeld.on(context),
          style: _disabledRuleStyle(t, look),
          child: row,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'destructive',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onTap', onTap))
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

// A row whose trailing part is an app's own widget: until it is built no one can tell a status from a control. It
// stands in the row, read with the row's name and lit with it; once built, a part that holds a focusable control (a
// button, a field) moves beside the row with its own node and press, as comic's own controls stand there.
class _TrailingSort extends StatefulWidget {
  const _TrailingSort({required this.tile});
  final ComicListTile tile;
  @override
  State<_TrailingSort> createState() => _TrailingSortState();
}

class _TrailingSortState extends State<_TrailingSort> {
  bool _control = false;
  BuildContext? _part;

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _sort());
    final part = Builder(
      builder: (context) {
        _part = context;
        return widget.tile.trailing!;
      },
    );
    return _control ? widget.tile._beside(part) : widget.tile._holding(part);
  }

  void _sort() {
    final part = _part;
    if (!mounted || part == null || !part.mounted) return;
    var control = false;
    void visit(Element element) {
      if (control) return;
      if (element.widget is Focus) {
        control = true;
        return;
      }
      element.visitChildElements(visit);
    }

    (part as Element).visitChildElements(visit);
    if (control != _control) setState(() => _control = control);
  }
}

// An app's own trailing widget that holds no control.
class _ShownPart extends StatelessWidget {
  const _ShownPart(this.child);
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

/// Holds a row's plate: the plate round the row and its action is drawn
/// round both.
class _PlateHeld extends InheritedWidget {
  const _PlateHeld({required super.child});

  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_PlateHeld>() != null;

  @override
  bool updateShouldNotify(_PlateHeld old) => false;
}

/// Holds the room of a row's action, for the row to put among its words.
class _RoomHeld extends InheritedWidget {
  const _RoomHeld({required this.room, required super.child});

  final Widget room;

  static Widget? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_RoomHeld>()?.room;

  @override
  bool updateShouldNotify(_RoomHeld old) => room != old.room;
}

// A row beside its action: the rule over both is drawn round them, not over the row alone.
class _RuleHeld extends InheritedWidget {
  const _RuleHeld({required super.child});

  static bool on(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_RuleHeld>() != null;

  @override
  bool updateShouldNotify(_RuleHeld old) => false;
}

// Measure the action itself before deciding whether a reading column fits.
// This keeps compact phone actions inline without squeezing long or scaled text.
class _ListActionRow extends MultiChildRenderObjectWidget {
  _ListActionRow({
    required this.minimumContent,
    this.gap = 12,
    required Widget content,
    required Widget action,
  }) : super(children: [content, action]);
  final double minimumContent;
  final double gap;
  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderListActionRow(minimumContent, gap, Directionality.of(context));
  @override
  void updateRenderObject(
    BuildContext context,
    _RenderListActionRow renderObject,
  ) {
    renderObject
      ..minimumContent = minimumContent
      ..gap = gap
      ..direction = Directionality.of(context)
      ..markNeedsLayout();
  }
}

class _ListActionData extends ContainerBoxParentData<RenderBox> {}

class _RenderListActionRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _ListActionData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _ListActionData> {
  _RenderListActionRow(this.minimumContent, this.gap, this.direction);
  double minimumContent;
  double gap;
  TextDirection direction;
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _ListActionData) {
      child.parentData = _ListActionData();
    }
  }

  Size _layout(BoxConstraints constraints, {required bool dry}) {
    final content = firstChild!, action = lastChild!;
    final width = constraints.hasBoundedWidth ? constraints.maxWidth : 520.0;
    Size measure(RenderBox child, BoxConstraints inner) {
      if (dry) return child.getDryLayout(inner);
      child.layout(inner, parentUsesSize: true);
      return child.size;
    }

    // A long action can use the full row when stacked, so do not cap it at
    // the space an inline action would happen to have.
    final actionSize = measure(action, BoxConstraints(maxWidth: width));
    final inline = width - actionSize.width - gap >= minimumContent;
    final contentSize = measure(
      content,
      BoxConstraints.tightFor(
        width: inline ? width - actionSize.width - gap : width,
      ),
    );
    final height = inline
        ? math.max(contentSize.height, actionSize.height)
        : contentSize.height + 10 + actionSize.height;
    final size = constraints.constrain(Size(width, height));
    if (!dry) {
      final contentX = inline && direction == TextDirection.rtl
          ? actionSize.width + gap
          : 0.0;
      final actionX = inline
          ? (direction == TextDirection.rtl ? 0.0 : width - actionSize.width)
          : (direction == TextDirection.rtl ? width - actionSize.width : 0.0);
      (content.parentData! as _ListActionData).offset = Offset(
        contentX,
        inline ? (size.height - contentSize.height) / 2 : 0,
      );
      (action.parentData! as _ListActionData).offset = Offset(
        actionX,
        inline
            ? (size.height - actionSize.height) / 2
            : contentSize.height + 10,
      );
    }
    return size;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _layout(constraints, dry: true);
  @override
  void performLayout() => size = _layout(constraints, dry: false);
  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// A row with a time or a short figure in the lettering in a fixed column, then a title and a meta: an agenda, a schedule. [selected]
/// is the row that matters now, a step off the panel.
///
/// ```dart
/// ComicTimedRow(Text('19:30'), title: Text('Doors'), subtitle: Text('Bring a coat'), trailing: ComicPerson(initials: 'AB', size: 30))
/// ```
class ComicTimedRow extends StatelessWidget {
  /// Creates a [ComicTimedRow].
  const ComicTimedRow(
    this.time, {
    super.key,
    this.style,
    required this.title,
    this.subtitle,
    this.below,
    this.trailing,
    this.isFirst,
    this.selected = false,
    this.inset = 0,
  });

  /// This timed row's style, over [ComicComponentThemes.listTileStyle]: foreground and textStyle (the text), padding.
  ///
  /// Reads only `fill`, `foreground`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// The time printed with this content.
  final Widget time;

  /// The primary heading.
  final Widget title;

  /// Secondary information printed with the entry.
  final Widget? subtitle;

  /// Something small under the text: a sound effect for the fun of it.
  final Widget? below;

  /// Content after the main words.
  final Widget? trailing;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;

  /// Whether this row is emphasized, and said as selected.
  final bool selected;

  /// How far it stands in from its panel, so a [selected] row's fill can run to the contour.
  final double inset;
  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final c = t.colors;
    final desk = t.desk;
    final lettering = t.type.letter(20, lineHeight: 1.05, tracking: .04);
    final look = comicStyleOf(
      [style, t.components.listTileStyle],
      {if (selected) WidgetState.selected},
    );
    final row = Padding(
      padding:
          look.padding(Directionality.of(context)) ??
          EdgeInsets.fromLTRB(inset, desk ? 11 : 10, inset, desk ? 11 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The time's column holds its widest word at any text size: a time never breaks inside itself.
          SizedBox(
            width: math.max(
              desk ? 62.0 : 58.0,
              comicWidestWord(
                    upperCaseFor(
                      (comicTextOf(time) ?? ''),
                      Localizations.maybeLocaleOf(context),
                    ),
                    lettering,
                    textScaler: MediaQuery.textScalerOf(context),
                  ) +
                  1,
            ),
            child: comicText(time, lettering, capitals: true),
          ),
          const SizedBox(width: ComicSpace.close),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                comicText(
                  title,
                  comicTextStyle(t.type.title.leading(1.3), look),
                ),
                if (subtitle != null) comicText(subtitle!, t.type.meta),
                ?below,
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: ComicSpace.close),
            trailing!,
          ],
        ],
      ),
    );
    return comicSized(
      look,
      ComicRuled(
        rule: !first,
        child: switch (look.backgroundColor ?? (selected ? c.inset : null)) {
          final fill? => ColoredBox(color: fill, child: row),
          null => row,
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('time', time))
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'selected',
          value: selected,
          ifTrue: 'selected',
          defaultValue: false,
        ),
      )
      ..add(DoubleProperty('inset', inset, defaultValue: 0));
  }
}

/// A setting: a label, a line under it, a `ComicSwitch` at the end. The whole row presses, and the label never crushes.
///
/// ```dart
/// ComicSwitchRow(label: Text('Reminders'), note: Text('The evening before'), value: on, onChanged: (v) => setState(() => on = v))
/// ```
class ComicSwitchRow extends StatelessWidget {
  /// Creates a [ComicSwitchRow].
  const ComicSwitchRow({
    super.key,
    this.style,
    required this.label,
    this.note,
    required this.value,
    this.onChanged,
    this.isFirst,
    this.focusNode,
    this.autofocus = false,
  });

  /// Per-state appearance of the inner switch: its size properties size the switch, not the row.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `tapTargetSize`.
  final ComicStyle? style;

  /// {@macro comic.label}
  final Widget label;

  /// Secondary explanatory text.
  final Widget? note;

  /// Whether the switch is on.
  final bool value;

  /// No rule above: the first row of a list. Null (the default) asks the list ([ComicListPosition]): [ComicList] and
  /// [ComicListSection] tell their first child, through any wrapper around it. True or false overrides it.
  final bool? isFirst;

  /// Reports a new value; null disables changes.
  final ValueChanged<bool>? onChanged;

  /// Caller-owned focus for the row as one switch.
  final FocusNode? focusNode;

  /// {@macro comic.autofocus}
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final first = ComicListPosition.isFirst(context, isFirst);
    final t = ComicTheme.of(context);
    final look = comicStyleOf([style, t.components.switchStyle], const {});
    // Its size slots size the switch, not the row.
    return ComicPressable(
      autofocus: autofocus,
      semanticLabel: comicTextOf(label),
      hint: comicTextOf(note),
      toggled: value,
      button: false,
      focusNode: focusNode,
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      overlay: look.overlayColor,
      builder: (context, states) => ComicRuled(
        rule: !first,
        style: _disabledRuleStyle(t, look.at(states)),
        child: Padding(
          padding:
              look.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(vertical: ComicSpace.close),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    comicText(label, t.type.title),
                    if (note != null) comicText(note!, t.type.meta),
                  ],
                ),
              ),
              const SizedBox(width: ComicSpace.near),
              ExcludeFocus(
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: ComicSwitch(
                      style: comicMarkStyle(look.at(states)),
                      value: value,
                      onChanged: onChanged == null ? null : (_) {},
                      semanticLabel: comicTextOf(label),
                    ),
                  ),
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<Widget>('note', note, defaultValue: null))
      ..add(
        FlagProperty(
          'value',
          value: value,
          ifTrue: 'value',
          ifFalse: 'value: false',
        ),
      )
      ..add(
        FlagProperty(
          'isFirst',
          value: isFirst,
          ifTrue: 'isFirst',
          defaultValue: false,
        ),
      )
      ..add(ObjectFlagProperty<ValueChanged<bool>>.has('onChanged', onChanged))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        FlagProperty(
          'autofocus',
          value: autofocus,
          ifTrue: 'autofocus',
          defaultValue: false,
        ),
      );
  }
}

/// Figures in equal cells on a contour: a lettered value, a quiet word under it. Four across on a phone if they fit their words,
/// else two; one row on a desktop. An empty list draws nothing. Stand it at the foot of a panel or a splash ([bare] takes off its
/// top rule to stand it free).
///
/// ```dart
/// ComicFacts(const [('162 km', 'by road'), ('Sleeps 6', '3 bedrooms'), ('€145', 'each')])
/// ```
class ComicFacts extends StatelessWidget {
  /// Creates a [ComicFacts].
  const ComicFacts(
    this.items, {
    super.key,
    this.style,
    this.bare = false,
    this.centred = false,
  });

  /// This facts's style, over [ComicComponentThemes.tableStyle]: fill (the band), side (its top rule and the rules between cells), padding (each cell), foreground and textStyle (the figures).
  ///
  /// `shape`, `borderRadius` and `corners` don't apply: its rows stand between rules, with no outline.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  /// Items displayed in their supplied order.
  final List<(String, String)> items;

  /// Omits the surrounding frame.
  final bool bare;

  /// Centre each cell's words, as figures read in a row of four.
  final bool centred;
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final t = ComicTheme.of(context);
    final c = t.colors;
    final big = t.desk ? 28.0 : 20.0;
    final look = comicStyleOf([style, t.components.tableStyle], const {});
    final rule =
        look.side ??
        BorderSide(color: look.sideColor ?? c.nightLine, width: t.rule(2.5));
    final figure = comicTextStyle(
      t.type.letter(big, lineHeight: 1, tracking: .04),
      look,
    );
    final word = t.type.text(
      t.desk ? 14 : 12,
      1.2,
      weight: FontWeight.w700,
      color: c.textSecondary,
    );
    return comicSized(
      look,
      LayoutBuilder(
        builder: (context, box) {
          var need = 0.0;
          final scaler = MediaQuery.textScalerOf(context);
          for (final e in items) {
            need = math.max(
              need,
              comicWidestWord(
                upperCaseFor(e.$1, Localizations.maybeLocaleOf(context)),
                figure,
                textScaler: scaler,
              ),
            );
            need = math.max(
              need,
              comicWidestWord(e.$2, word, textScaler: scaler),
            );
          }
          final w = box.hasBoundedWidth
              ? box.maxWidth
              : MediaQuery.widthOf(context);
          final across = items.length > 2 && need + 22 > w / items.length
              ? 2
              : items.length;
          Widget cell(int i, bool edge) {
            final (value, note) = items[i];
            return DecoratedBox(
              decoration: BoxDecoration(
                border: edge ? null : BorderDirectional(start: rule),
              ),
              child: Padding(
                padding:
                    look
                        .padding(Directionality.of(context))
                        ?.add(
                          EdgeInsetsDirectional.only(
                            start: edge ? 0 : rule.width,
                          ),
                        ) ??
                    EdgeInsetsDirectional.fromSTEB(
                      (t.desk ? 18 : 10) + (edge ? 0 : rule.width),
                      t.desk ? 12 : 9,
                      t.desk ? 18 : 10,
                      t.desk ? 13 : 10,
                    ),
                child: Column(
                  crossAxisAlignment: centred
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      upperCaseFor(value, Localizations.maybeLocaleOf(context)),
                      semanticsLabel: value,
                      style: figure,
                      textAlign: centred ? TextAlign.center : null,
                    ),
                    const SizedBox(height: ComicSpace.fine),
                    Text(
                      centred
                          ? upperCaseFor(
                              note,
                              Localizations.maybeLocaleOf(context),
                            )
                          : note,
                      semanticsLabel: centred ? note : null,
                      style: centred
                          ? t.type.text(
                              t.desk ? 12 : 11,
                              1.2,
                              weight: FontWeight.w800,
                              color: c.textSecondary,
                              tracking: .06,
                            )
                          : word,
                      textAlign: centred ? TextAlign.center : null,
                    ),
                  ],
                ),
              ),
            );
          }

          return DecoratedBox(
            decoration: BoxDecoration(
              color: look.backgroundColor ?? c.card,
              border: bare
                  ? null
                  : Border(
                      top:
                          look.side ??
                          BorderSide(
                            color: look.sideColor ?? c.nightLine,
                            width: t.borderWidth(3),
                          ),
                    ),
            ),
            child: Padding(
              padding: EdgeInsets.only(
                top: bare ? 0 : (look.side?.width ?? t.borderWidth(3)),
              ),
              child: ComicColumn(
                children: [
                  for (var row = 0; row * across < items.length; row++)
                    ComicRuled(
                      rule: row > 0,
                      child: ComicEqualRow(
                        flex: List.filled(across, 1),
                        children: [
                          for (
                            var i = row * across;
                            i < (row + 1) * across;
                            i++
                          )
                            i < items.length
                                ? cell(i, i == row * across)
                                : const SizedBox.shrink(),
                        ],
                      ),
                    ),
                ],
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
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(IterableProperty<(String, String)>('items', items))
      ..add(
        FlagProperty('bare', value: bare, ifTrue: 'bare', defaultValue: false),
      )
      ..add(
        FlagProperty(
          'centred',
          value: centred,
          ifTrue: 'centred',
          defaultValue: false,
        ),
      );
  }
}

/// A labelled group in a form: a label, then the control, a line of help under it.
///
/// ```dart
/// ComicFormField(Text('Your name'), child: ComicTextField(hintText: 'Name'))
/// ```
class ComicFormField extends StatelessWidget {
  /// Creates a [ComicFormField].
  const ComicFormField(
    this.label, {
    super.key,
    this.style,
    required this.child,
    this.helperText,
    this.errorText,
    this.required = false,
    this.enabled = true,
    this.focusNode,
    this.group,
  });

  /// This form field's style, over [ComicComponentThemes.textFieldStyle]: text style and foreground (the label), the rest stays the field's.
  ///
  /// `padding` doesn't apply to the field's frame here: it is handed to its [ComicTextField], which reads it.
  ///
  /// `minimumSize`, `maximumSize` and `fixedSize` don't apply: the control it labels reads them.
  ///
  /// Reads only `foreground` and `textStyle`.
  final ComicStyle? style;

  /// {@macro comic.label}
  final Widget label;

  /// Content placed inside this widget.
  final Widget child;

  /// Supporting guidance displayed with the control.
  final String? helperText;

  /// What is wrong, in the danger tone in place of [helperText].
  final String? errorText;

  /// Whether it must be filled: a mark beside the label, and said aloud.
  final bool required;

  /// Whether the control takes input.
  final bool enabled;

  /// The control's focus: a press on the label asks for it.
  final FocusNode? focusNode;

  /// Whether [child] is a group of controls: the label names the group and each control keeps its own node on a
  /// screen reader. Null reads it from [child]: a [ComicChoices], a [ComicRadioGroup] or a [ComicSegmentedButton] is a
  /// group; a [ComicNumberField]'s less and more keys keep their nodes under the field's, which takes the label, help
  /// and error; anything else is one control, whose node takes the label, help and error. Either way the label is heard
  /// once: a control that names itself as the field does (a switch's `semanticLabel`, a quiet slider's `label`)
  /// does not say it again.
  final bool? group;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context), c = t.colors;
    final look = comicStyleOf([style, t.components.textFieldStyle], const {});
    final many =
        group ??
        (child is ComicChoices ||
            child is ComicRadioGroup ||
            child is ComicSegmentedButton);
    // No room of its own above the label: a form field stands where its column puts it, as a text field or a
    // select beside it does, so a form keeps one rhythm whichever part each row is.
    // A stepper's keys are read as ui_core's field reads them: each its own node, which Tab, a screen reader and the
    // browser's focus reach, under the field's node that names them and says the error.
    final stepper = group == null && child is ComicNumberField;
    return RawInputDecorator(
      mergeSemantics: many
          ? false
          : stepper
          ? null
          : true,
      labelText: comicTextOf(label),
      helperText: helperText,
      errorText: errorText,
      required: required,
      enabled: enabled,
      focusNode: focusNode,
      requiredHint: RawWidgetsLocalizations.of(context).requiredHint,
      builder: (context, parts) => ComicColumn(
        children: [
          ExcludeSemantics(
            // A press on the label asks for the control's focus, with the click cursor over it as over the control.
            child: MouseRegion(
              cursor: enabled && focusNode != null
                  ? SystemMouseCursors.click
                  : MouseCursor.defer,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: enabled ? focusNode?.requestFocus : null,
                child: Text.rich(
                  TextSpan(
                    // The text field's and the select's own label: one label style in a form.
                    text: comicTextOf(label),
                    children: [
                      if (required)
                        TextSpan(
                          text: ' *',
                          style: TextStyle(color: c.tones.danger),
                        ),
                    ],
                  ),
                  style: t.type.title
                      .merge(look.textStyle)
                      .copyWith(
                        color: enabled
                            ? (look.foregroundColor ?? c.text)
                            : c.textSecondary,
                      ),
                ),
              ),
            ),
          ),
          const SizedBox(height: ComicSpace.close),
          // The control shows the error too: a field's rim in the danger tone, not only the line under it.
          comicFieldTrouble(error: parts.isError, child: parts.control),
          // The error line is ui_core's, so it is heard as it appears; the help is read with the control.
          if (parts.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: ComicSpace.close),
              child: DefaultTextStyle.merge(
                style: t.type.small.copyWith(color: c.tones.danger),
                child: error,
              ),
            )
          else if (helperText != null)
            Padding(
              padding: const EdgeInsets.only(top: ComicSpace.close),
              child: ExcludeSemantics(
                child: Text(helperText!, style: t.type.small),
              ),
            ),
        ],
      ),
      // A control that names itself as the field does is not heard saying it again.
      child: ComicFieldLabel(
        label: (comicTextOf(label) ?? ''),
        merged: !many && !stepper,
        child: child,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(
        FlagProperty(
          'required',
          value: required,
          ifTrue: 'required',
          defaultValue: false,
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: enabled,
          ifFalse: 'enabled: false',
          defaultValue: true,
        ),
      )
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<bool>('group', group, defaultValue: null));
  }
}
