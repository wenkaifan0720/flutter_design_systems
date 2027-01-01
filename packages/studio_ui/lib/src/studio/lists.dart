/// Lists: [StudioListGroup] with its rows, [StudioListTile], and
/// [StudioSectionHeader].
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'parts/control_light.dart';
import 'parts/group_pane.dart';

import 'choices.dart';
import 'display.dart' show StudioTag;
import 'panel.dart';
import 'surface.dart';
import 'theme.dart';
import 'lettering.dart';

/// The heading of a section, with a line after it and an optional button at the
/// end.
///
/// ```dart
/// const StudioSectionHeader(Text('Audio quality'))
/// ```
class StudioSectionHeader extends StatelessWidget {
  /// A heading with [text].
  const StudioSectionHeader(this.text, {super.key, this.trailing, this.style});

  /// The name of the section, as "Audio quality". It is shown in capitals.
  final Widget text;

  /// A widget at the end, as a button "See all".
  final Widget? trailing;

  /// Its style, over [StudioComponentThemes.sectionHeader].
  ///
  /// Uses only `foregroundColor`, `padding`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final layered = RawStyleOf([
      style,
      theme.components.sectionHeader,
    ], const {});
    final header = Semantics(
      header: true,
      child: Padding(
        padding:
            layered.padding(Directionality.of(context)) ??
            const EdgeInsets.only(
              top: StudioSpacing.small,
              bottom: StudioSpacing.small,
            ),
        child: ConstrainedBox(
          constraints: layered.within(const BoxConstraints(minHeight: 24)),
          // The legend takes the width its words need, up to the line less a
          // groove's least; longer (larger text on a phone), it wraps. The
          // groove runs on to the line's end, or to the action that stands
          // there.
          child: Row(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(
                            0,
                            box.maxWidth - StudioSpacing.medium - _leastGroove,
                          ),
                        ),
                        child: StudioLegend(
                          text,
                          color: layered.foregroundColor,
                          maxLines: null,
                        ),
                      ),
                      const SizedBox(width: StudioSpacing.medium),
                      const Expanded(child: StudioGroove()),
                    ],
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: StudioSpacing.small),
                trailing!,
              ],
            ],
          ),
        ),
      ),
    );
    // For the contents of a page.
    final name = studioPlainText(text);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }
}

// The least of a section header's groove beside its legend.
const double _leastGroove = 24;

/// A group of rows on one surface, with lines between them, an optional
/// [header] above and a [footer] below.
///
/// ```dart
/// StudioListGroup(header: Text('Notifications'), children: [StudioListTile.toggle(title: Text('New episodes'), value: on, onChanged: set)])
/// ```
class StudioListGroup extends StatelessWidget {
  /// A group of [children].
  const StudioListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.dividerIndent = StudioSpacing.regular,
    this.style,
  });

  /// Its style, over [StudioComponentThemes.listGroup].
  ///
  /// Doesn't use `depth`.
  final StudioStyle? style;

  /// The rows, usually [StudioListTile]s.
  final List<Widget> children;

  /// A heading above the group.
  final Widget? header;

  /// A note below the group.
  final Widget? footer;

  /// How far the lines between the rows stand from the start, so that they
  /// begin where the text does.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) => studioPartStyled(
    context,
    style: style,
    component: StudioTheme.of(context).components.listGroup,
    child: _build(context),
  );

  Widget _build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) StudioSectionHeader(header!),
        StudioDisplay(
          padding: const EdgeInsets.all(StudioMetrics.recessInset),
          // The rows round at the pane's inner wall, not each on its own: a
          // swipe row slides over the glass and its keys stand inside it.
          child: StudioGroupPane(
            child: RawClipRRect(
              borderRadius: BorderRadius.circular(
                theme.radiusDisplay - StudioMetrics.recessInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, row) in children.indexed) ...[
                    if (i > 0)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: dividerIndent,
                          end: StudioSpacing.small,
                        ),
                        child: SizedBox(
                          height: 1,
                          child: ColoredBox(color: c.displayLine),
                        ),
                      ),
                    row,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              top: StudioSpacing.small,
              start: StudioSpacing.regular,
              end: StudioSpacing.regular,
            ),
            child: StudioSlotText(
              footer!,
              style: theme.textTheme.caption.copyWith(color: c.legendMuted),
            ),
          ),
      ],
    );
  }
}

enum _RowKind { plain, toggle, check }

/// A row in a list, with a title and optional widgets at both ends. With
/// [onTap] it can be pressed. [StudioListTile.toggle] is a row with a switch
/// and [StudioListTile.check] one with a checkbox; a press anywhere on the row
/// changes them.
///
/// ```dart
/// StudioListTile(title: Text('Audio quality'), trailingText: Text('High'), onTap: () => pick())
/// ```
class StudioListTile extends StatelessWidget {
  /// A row with [title].
  const StudioListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.trailingText,
    this.onTap,
    this.selected = false,
    this.showChevron,
    this.isDestructiveAction = false,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.style,
  }) : value = false,
       onChanged = null,
       _kind = _RowKind.plain;

  /// A row with a switch, on when [value] is true. A press anywhere on the row
  /// changes it.
  const StudioListTile.toggle({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.style,
  }) : trailing = null,
       trailingText = null,
       onTap = null,
       selected = false,
       showChevron = false,
       isDestructiveAction = false,
       _kind = _RowKind.toggle;

  /// A row with a checkbox at its end, checked when [value] is true. A press
  /// anywhere on the row changes it.
  const StudioListTile.check({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.leading,
    this.enabled = true,
    this.semanticLabel,
    this.focusNode,
    this.style,
  }) : trailing = null,
       trailingText = null,
       onTap = null,
       selected = false,
       showChevron = false,
       isDestructiveAction = false,
       _kind = _RowKind.check;

  /// The title.
  final Widget title;

  /// A text below the title.
  final Widget? subtitle;

  /// An icon or a picture at the start.
  final Widget? leading;

  /// A widget at the end, up to two thirds of the row wide. A screen reader
  /// reads a [StudioTag] with the row, and any other widget, as a button, on
  /// its own.
  final Widget? trailing;

  /// A value at the end, in a lighter colour.
  final Widget? trailingText;

  /// Called when the row is pressed.
  final VoidCallback? onTap;

  /// Whether it is the selected row, as the one whose details show beside the
  /// list. It then has a light at its end.
  final bool selected;

  /// Whether an arrow at the end shows that the row opens something. Null does
  /// so when it has an [onTap] and no [trailing].
  final bool? showChevron;

  /// Whether a press destroys something; the title is then in the danger
  /// colour.
  final bool isDestructiveAction;

  /// Whether it can be used.
  final bool enabled;

  /// The name for a screen reader; null uses the title.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [StudioComponentThemes.listTile].
  ///
  /// Doesn't use `iconColor`. Also uses `motion`.
  final StudioStyle? style;

  /// Whether the switch is on or the checkbox checked.
  final bool value;

  /// Called with the new value; null disables the switch or the checkbox.
  final ValueChanged<bool>? onChanged;

  final _RowKind _kind;

  /// Where the text of a row with a [leading] icon of 24 begins, for
  /// [StudioListGroup.dividerIndent].
  static const double leadingExtent = 24 + StudioSpacing.medium;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    // A toggle or check row is its control: a tap on the one drawn in it is the
    // row's, and a finger can push the switch.
    final toggle = _kind != _RowKind.plain;
    final check = _kind == _RowKind.check;
    final action = toggle
        ? (enabled && onChanged != null ? () => onChanged!(!value) : null)
        : (enabled ? onTap : null);

    // A tag at the end is the row's status, read with its name; any other
    // part there is a control, which keeps its own node.
    final tag = trailing is StudioTag ? trailing! as StudioTag : null;
    final control = trailing != null && tag == null;

    Widget body(Set<WidgetState> states) {
      final layered = RawStyleOf(
        [style, theme.components.listTile],
        {...states, if (selected) WidgetState.selected},
      );
      final disabled = !enabled || (toggle && onChanged == null);
      final pressed = states.contains(WidgetState.pressed);
      final cue = studioControlLight(states);
      final ink =
          layered.foregroundColor ??
          (disabled
              ? c.disabled
              : isDestructiveAction
              ? c.dangerLegend
              : Color.lerp(c.onDisplay, c.litLegend, cue)!);
      final muted = disabled ? c.disabled : c.onDisplayMuted;
      final chevron =
          showChevron ?? (!toggle && onTap != null && trailing == null);
      // An app's outline, rim, relief and shadows on the row's slot.
      final slot = layered.frameOn(
        StudioDecoration(
          fill:
              layered.backgroundColor ??
              Color.lerp(c.displayLow, c.shadow, 0.06)!,
          fillLow:
              layered.backgroundColor ?? Color.lerp(c.display, c.shadow, 0.03)!,
          depth: StudioDepth.sunk,
          radius: theme.radiusDisplay - StudioMetrics.recessInset,
          foreground: ink,
          // The keyboard's light comes up behind the row's legend.
          focus: c.focusRing.withValues(
            alpha: states.contains(WidgetState.focused) && !disabled ? 1 : 0,
          ),
          // Under a pointer the row starts into its slot, as a tree's and a table's rows do; a press sinks it home.
          presence: pressed || selected
              ? 1
              : states.contains(WidgetState.hovered) && !disabled
              ? 0.5
              : 0,
        ),
      );
      return AnimatedStudioSurface(
        style: layered,
        states: states,
        decoration: slot,
        motion: StudioTheme.of(context).motion.lamp,
        child: ConstrainedBox(
          constraints: layered.within(
            BoxConstraints(
              minHeight: subtitle == null
                  ? theme.rowHeight
                  : theme.rowHeight + 12,
            ),
          ),
          child: Padding(
            padding:
                layered.padding(Directionality.of(context)) ??
                const EdgeInsetsDirectional.only(
                  start: StudioSpacing.regular - StudioMetrics.recessInset,
                  end: StudioSpacing.medium - StudioMetrics.recessInset,
                  top: StudioSpacing.small,
                  bottom: StudioSpacing.small,
                ),
            // A value at the end takes its own width (up to under half the
            // row), the title the rest, so a short value leaves the title
            // the row.
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  if (leading != null) ...[
                    IconTheme.merge(
                      data: IconThemeData(
                        // The glyph grows with the reader's text, as the
                        // title beside it does, up to a row avatar's 40.
                        size:
                            layered.iconSize ??
                            math.min(
                              40,
                              MediaQuery.textScalerOf(context).scale(24),
                            ),
                        // The surface's ink, eased with its face.
                        color: IconTheme.of(context).color ?? ink,
                      ),
                      child: leading!,
                    ),
                    const SizedBox(width: StudioSpacing.medium),
                  ],
                  Expanded(
                    child: ExcludeSemantics(
                      // The row's name says them.
                      excluding: control,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RawCapCenter(
                            capHeightFactor: theme.capHeightFactor,
                            child: StudioSlotText(
                              title,
                              style: layered.text(
                                theme.textTheme.body.copyWith(
                                  // The surface's ink, eased with its face
                                  // from state to state (a hover, focus).
                                  color:
                                      DefaultTextStyle.of(context)
                                          .style
                                          .color ??
                                      ink,
                                  fontWeight: FontWeight.w500,
                                  height: 22 / 16,
                                ),
                              ),
                            ),
                          ),
                          if (subtitle != null)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: StudioSpacing.hair,
                              ),
                              child: StudioSlotText(
                                subtitle!,
                                style: theme.textTheme.secondary.copyWith(
                                  color: muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (trailingText != null) ...[
                    const SizedBox(width: StudioSpacing.medium),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth.isFinite
                            ? box.maxWidth * 0.45
                            : double.infinity,
                      ),
                      // Centred on its capitals, as the title is, so the two
                      // stand on one line.
                      child: RawCapCenter(
                        capHeightFactor: theme.capHeightFactor,
                        child: StudioSlotText(
                          trailingText!,
                          semanticsLabel: control ? '' : null,
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.body.copyWith(color: muted),
                        ),
                      ),
                    ),
                  ],
                  if (trailing case final end?) ...[
                    const SizedBox(width: StudioSpacing.medium),
                    // Its own width, up to two thirds of the line: a long
                    // tag ellipsizes rather than pushing the title out.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth.isFinite
                            ? box.maxWidth * 2 / 3
                            : double.infinity,
                      ),
                      child: control ? end : ExcludeSemantics(child: end),
                    ),
                  ],
                  if (toggle) ...[
                    const SizedBox(width: StudioSpacing.medium),
                    // The row is the switch or the checkbox: the one in it
                    // shows it, at its drawn size on the row's end edge.
                    // The row is its target, so it keeps no target of its
                    // own, and every row stands at the row height.
                    ExcludeSemantics(
                      child: ExcludeFocus(
                        child: IgnorePointer(
                          ignoring: check,
                          child: RawTapTargetScope(
                            targets: const RawTapTargets(
                              touch: Size.zero,
                              pointer: Size.zero,
                            ),
                            child: check
                                ? StudioCheckbox(
                                    value: value,
                                    onChanged: disabled ? null : (_) {},
                                  )
                                : StudioSwitch(
                                    value: value,
                                    onChanged: disabled ? null : onChanged,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  // The chosen row's lamp, at the end as a key's is.
                  if (selected) ...[
                    const SizedBox(width: StudioSpacing.medium),
                    StudioControlLamp(on: true, states: states),
                  ],
                  if (chevron) ...[
                    const SizedBox(width: StudioSpacing.small),
                    Transform.flip(
                      flipX: Directionality.of(context) == TextDirection.rtl,
                      child: CustomPaint(
                        size: const Size(16, 16),
                        painter: _ChevronPainter(muted),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    // The row's name from its words; a slot holding another widget reads itself (its node is kept).
    final words = [
      studioPlainText(title),
      studioPlainText(subtitle),
      if (!toggle) studioPlainText(trailingText),
      studioPlainText(tag?.label),
    ];
    final plain =
        studioPlainText(title) != null &&
        (subtitle == null || studioPlainText(subtitle) != null) &&
        (toggle ||
            trailingText == null ||
            studioPlainText(trailingText) != null) &&
        (tag == null || studioPlainText(tag.label) != null);
    final label = semanticLabel ?? (plain ? words.nonNulls.join(', ') : null);
    final exclude = !control && label != null;
    if (action == null && !toggle) {
      return Semantics(
        container: true,
        selected: selected ? true : null,
        label: label,
        excludeSemantics: exclude,
        child: ExcludeSemantics(
          excluding: exclude,
          child: body({if (!enabled) WidgetState.disabled}),
        ),
      );
    }
    return RawButton(
      onPressed: action,
      focusNode: focusNode,
      selected: selected,
      semanticSelected: selected ? true : null,
      role: check
          ? RawButtonRole.checkbox
          : toggle
          ? RawButtonRole.toggleSwitch
          : RawButtonRole.button,
      checked: toggle ? value : null,
      semanticLabel: label,
      // A control at the end keeps its own node beside the row's.
      excludeSemantics: exclude,
      mergeSemantics: !control,
      builder: (context, states, _) => body(states),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

class _ChevronPainter extends CustomPainter {
  _ChevronPainter(this.color);

  final Color color;

  static const double _stroke = 1.8;

  @override
  void paint(Canvas canvas, Size size) {
    // Its tip on the box's end edge, where a switch row's switch ends.
    final tip = size.width - _stroke / 2;
    final back = tip - size.width * 0.28;
    canvas.drawPath(
      Path()
        ..moveTo(back, size.height * 0.22)
        ..lineTo(tip, size.height * 0.5)
        ..lineTo(back, size.height * 0.78),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => old.color != color;
}
