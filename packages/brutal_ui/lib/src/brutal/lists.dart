/// [BrutalListGroup], [BrutalListTile], [BrutalSectionHeader] and [BrutalRule].
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'collections.dart' show BrutalSwipeRow;
import 'shared/row_inset.dart';
import 'shared/on_ink.dart';
import 'shared/pointer_rule.dart';
import 'shared/ruled_column.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// A small heading over a group, in capitals, with an optional button at the
/// end of its line.
///
/// ```dart
/// const BrutalSectionHeader(Text('Notifications'))
/// ```
class BrutalSectionHeader extends StatelessWidget {
  /// A heading with a [label].
  const BrutalSectionHeader(this.label, {super.key, this.trailing, this.style});

  /// The text, shown in capitals.
  final Widget label;

  /// A widget at the end of the line, such as a text button.
  final Widget? trailing;

  /// Its style, over [BrutalThemeData.sectionHeaderStyle].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    final header = Padding(
      padding:
          layered.padding(Directionality.of(context)) ??
          const EdgeInsets.only(bottom: BrutalSpacing.small),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(
              child: brutalSlot(
                label,
                layered.text(
                  theme.textTheme.caption.copyWith(
                    color: layered.foregroundColor,
                  ),
                ),
                (w, s) => Text(
                  theme.letters(
                    w,
                    locale: Localizations.maybeLocaleOf(context),
                  ),
                  semanticsLabel: w,
                  style: s,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    // For the contents of a page.
    final name = brutalTextOf(label);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// Rows in one frame with lines between them.
///
/// The frame has no shadow, and a pressed row stays in its place and turns its
/// colours over. The texts of all rows start on one line, and what is at their
/// ends ends on one.
///
/// ```dart
/// BrutalListGroup(header: Text('Account'), children: [BrutalListTile(title: Text('Name'), trailingText: 'Ada Park', onTap: () {}), BrutalListTile(title: Text('Email'), trailingText: 'ada@example.com')])
/// ```
class BrutalListGroup extends StatelessWidget {
  /// A group with [children].
  const BrutalListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows, usually [BrutalListTile]s.
  final List<Widget> children;

  /// A heading over the frame, as a [BrutalSectionHeader].
  final Widget? header;

  /// A help text below the frame.
  final Widget? footer;

  /// Its style, over [BrutalThemeData.listGroupStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` for the border and the lines,
  /// `side`, `shape`, `borderRadius`, `corners`, `padding`, `textStyle` for the
  /// footer and `iconSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.listGroupStyle], const {});
    final rule = layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) BrutalSectionHeader(header!),
        // The group clips to its own square, and its rows run to its sides
        // under the frame's rule, drawn over them: a pressed row's ink and
        // the act a swipe uncovers meet the rule on no pixel they share,
        // and nothing a row moves shows past the frame. A list tile and a
        // swipe row keep their words clear of the rule with room of their
        // own; any other row stands inside it.
        // A style's outline shapes the frame, and the rows' fills take its
        // corners.
        brutalClip(
          theme,
          shape: layered.outlineIn(theme),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: brutalFrame(
              theme,
              rule,
              theme.borderWidth,
              shape: layered.outlineIn(theme),
            ),
            child: ColoredBox(
              color: layered.backgroundColor ?? c.surface,
              child: Padding(
                padding:
                    layered.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(vertical: theme.borderWidth),
                child: IconTheme.merge(
                  data: IconThemeData(
                    color: c.foreground,
                    size: layered.iconSize,
                  ),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: c.foreground),
                    // A rule between each two rows; a row that draws
                    // nothing adds none.
                    child: BrutalRuledColumn(
                      gap: theme.borderWidth,
                      rule: rule,
                      children: [
                        for (final row in children)
                          brutalToSides(
                            row,
                            theme.borderWidth,
                            keepsTextClear:
                                row is BrutalListTile || row is BrutalSwipeRow,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.only(top: BrutalSpacing.small),
            child: brutalSlot(
              footer!,
              layered.text(theme.textTheme.secondary),
              (w, s) => Text(w, style: s),
            ),
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('header', header, defaultValue: null))
      ..add(DiagnosticsProperty<Widget>('footer', footer, defaultValue: null))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A line in the width of the theme's borders, horizontal or [vertical].
///
/// ```dart
/// const BrutalRule()
/// ```
class BrutalRule extends StatelessWidget {
  /// A line in this [color].
  const BrutalRule({super.key, this.color, this.vertical = false, this.style});

  /// The colour; null uses that of the style, or of the theme's borders.
  final Color? color;

  /// Whether the line is vertical.
  final bool vertical;

  /// Its style, over [BrutalThemeData.ruleStyle].
  ///
  /// Uses only `sideColor`, `side`, `minimumSize`, `maximumSize` and
  /// `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.ruleStyle], const {});
    final colour =
        color ?? layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    // Its sizes set its weight across the line.
    final weight = layered.sizeOf(Size(theme.borderWidth, theme.borderWidth));
    return LimitedBox(
      maxWidth: vertical ? double.infinity : 0,
      maxHeight: vertical ? 0 : double.infinity,
      child: SizedBox(
        width: vertical ? weight.width : double.infinity,
        height: vertical ? double.infinity : weight.height,
        child: ColoredBox(color: colour),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(FlagProperty('vertical', value: vertical, ifTrue: 'vertical'))
      ..add(
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}

/// A row of a [BrutalListGroup]: an icon or a small picture, a [title], a
/// [subtitle], and at the end a text, a component or an arrow.
///
/// With [onTap] it can be pressed, which turns its colours over. A [selected]
/// row keeps them turned over.
///
/// ```dart
/// BrutalListTile(leading: const Icon(LucideIcons.bell), title: Text('Reminders'), subtitle: Text('A day before each event'), trailing: BrutalSwitch(value: on, onChanged: (v) => setState(() => on = v)))
/// ```
class BrutalListTile extends StatelessWidget {
  /// A row with a [title].
  const BrutalListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.leadingSize = 24,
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
  });

  /// The title.
  final Widget title;

  /// A second line below the [title].
  final Widget? subtitle;

  /// An icon, an avatar or a small picture at the start, in a square of
  /// [leadingSize]. A screen reader skips it.
  final Widget? leading;

  /// The size of the square for [leading]: 24 for an icon, 40 or more for a
  /// picture.
  final double leadingSize;

  /// A component at the end, such as a switch or a tag.
  final Widget? trailing;

  /// A text at the end, in the colour of secondary text.
  final String? trailingText;

  /// Called on a tap; null for a row that can't be tapped.
  final VoidCallback? onTap;

  /// Whether the row is selected.
  final bool selected;

  /// Whether there is an arrow at the end; null shows one with [onTap] and
  /// without [trailing].
  final bool? showChevron;

  /// Whether the row destroys something. Its text is then red.
  final bool isDestructiveAction;

  /// Whether the row is enabled. The text of a disabled one is grey.
  final bool enabled;

  /// The name for a screen reader; null uses the texts.
  final String? semanticLabel;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// Its style, over [BrutalThemeData.listTileStyle].
  ///
  /// Uses `backgroundColor` and `foregroundColor` for the row in its state,
  /// `padding`, the height of `minimumSize`, `textStyle` for the title,
  /// `iconSize` for [leading] and `mouseCursor`. Doesn't use `sideColor`.
  final BrutalStyle? style;

  /// How far the text of a row moves in for an icon at the start.
  static const double leadingExtent = 24 + BrutalSpacing.medium;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final named = semanticLabel != null;
    // On the ink of a chosen or pressed row, what stands at its end is in the
    // look turned over (paper for ink), so a plain glyph button, a value or a
    // checkbox reads there as it does on the page.
    final given = RawStyleOf(
      [style, theme.listTileStyle],
      {if (selected) WidgetState.selected},
    );
    BrutalThemeData look({required bool turned}) =>
        turned && enabled && given.backgroundColor == null
        ? _turnedOver(theme)
        : theme;
    Widget dressed(Set<WidgetState> states, Widget end) => BrutalInkScope(
      page: theme,
      child: AnimatedBrutalTheme(
        data: look(turned: selected || states.contains(WidgetState.pressed)),
        child: end,
      ),
    );
    // The row in its states, [end] at its end: [trailing], or its room.
    Widget body(Set<WidgetState> states, Widget? end) {
      final layered = RawStyleOf(
        [style, theme.listTileStyle],
        {...states, if (selected) WidgetState.selected},
      );
      final disabled = !enabled;
      final lit = selected || states.contains(WidgetState.pressed);
      final ink =
          layered.foregroundColor ??
          (layered.backgroundColor != null && !disabled
              ? c.onColor(layered.backgroundColor!)
              : disabled
              ? c.disabled
              : lit
              ? c.paper
              : isDestructiveAction
              ? c.danger
              : c.foreground);
      final chevron = showChevron ?? (onTap != null && trailing == null);
      return AnimatedBrutalSurface(
        motion: BrutalTheme.of(context).motion.color,
        decoration: layered.form(
          BrutalSurfaceDecoration(
            fill:
                layered.backgroundColor ??
                (lit && !disabled
                    ? c.foreground
                    : c.foreground.withValues(alpha: 0)),
            border: c.foreground.withValues(alpha: 0),
            foreground: ink,
            borderWidth: 0,
          ),
        ),
        // In a group the face runs on under the group's rule at each side;
        // the words and the focus keep inside it.
        builder: (context, now) {
          // Whether the words have turned: with the face, not before it.
          final turned = (now == ink) == lit;
          final muted = disabled
              ? c.disabled
              : layered.backgroundColor != null
              ? c.onColor(layered.backgroundColor!)
              : turned
              ? c.paper
              : c.textMuted;
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: BrutalRowInset.of(context),
            ),
            child: BrutalCellMark(
              states,
              focus: theme.focusColorOn(
                layered.backgroundColor ?? (lit ? c.foreground : c.surface),
              ),
              ink: now,
              child: ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(
                    minHeight:
                        layered.minimumSize?.height ??
                        (subtitle == null ? 56 : 72),
                  ),
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      const EdgeInsets.symmetric(
                        horizontal: BrutalSpacing.regular,
                        vertical: BrutalSpacing.medium,
                      ),
                  child: Row(
                    children: [
                      if (leading != null) ...[
                        IconTheme.merge(
                          data: IconThemeData(
                            size: layered.iconSize ?? 24,
                            color: now,
                          ),
                          child: SizedBox.square(
                            dimension: leadingSize,
                            // Decoration: the title names the row (a monogram
                            // would say its title again).
                            child: ExcludeSemantics(
                              child: Center(child: leading),
                            ),
                          ),
                        ),
                        const SizedBox(width: BrutalSpacing.medium),
                      ],
                      Expanded(
                        child: ExcludeSemantics(
                          excluding: named,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              brutalSlot(
                                title,
                                layered.text(
                                  theme.textTheme.label.copyWith(color: now),
                                ),
                                (w, s) => RawCapCenter(
                                  capHeightFactor: BrutalTheme.of(context)
                                      .capHeightFactor,
                                  child: Text(w, style: s),
                                ),
                              ),
                              if (subtitle != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: BrutalSpacing.tight,
                                  ),
                                  child: brutalSlot(
                                    subtitle!,
                                    theme.textTheme.secondary.copyWith(
                                      color: muted,
                                    ),
                                    (w, s) => Text(w, style: s),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (trailingText != null) ...[
                        const SizedBox(width: BrutalSpacing.medium),
                        // The value at the row's end, taking at most half the
                        // row before it ends in an ellipsis.
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: ExcludeSemantics(
                              excluding: named,
                              child: Text(
                                trailingText!,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.body.copyWith(
                                  color: muted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (end != null) ...[
                        const SizedBox(width: BrutalSpacing.medium),
                        BrutalInkScope(
                          page: theme,
                          child: BrutalTheme(
                            data: look(turned: turned),
                            child: end,
                          ),
                        ),
                      ],
                      if (chevron) ...[
                        const SizedBox(width: BrutalSpacing.small),
                        Transform.flip(
                          flipX:
                              Directionality.of(context) == TextDirection.rtl,
                          child: SizedBox.square(
                            dimension: 20,
                            child: CustomPaint(
                              painter: _ArrowPainter(now, theme.borderWidth),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    if (onTap == null) {
      return RawValueSemantics(
        container: true,
        selected: selected ? true : null,
        label: semanticLabel,
        value: named ? trailingText : null,
        child: body({if (!enabled) WidgetState.disabled}, trailing),
      );
    }
    Widget pressable(Widget? end, [WidgetStatesController? controller]) =>
        RawButton(
          mouseCursor: brutalCursor([style, theme.listTileStyle]),
          onPressed: enabled ? onTap : null,
          focusNode: focusNode,
          selected: selected,
          semanticSelected: selected ? true : null,
          semanticLabel: semanticLabel,
          semanticValue: named ? trailingText : null,
          statesController: controller,
          builder: (context, states, _) => body(states, end),
        );
    final end = trailing;
    return end == null
        ? pressable(null)
        : _EndedRow(end: end, dressed: dressed, row: pressable);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DoubleProperty('leadingSize', leadingSize, defaultValue: 24))
      ..add(FlagProperty('selected', value: selected, ifTrue: 'selected'))
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'disabled'));
  }
}

// A row that presses, with something at its end. An end that holds a control
// (a button, a switch) stands on the row, whose fill runs under it, with a node
// and a press of its own; any other (a tag, an icon) is in the row, read with
// it. Which it is shows once it is built.
class _EndedRow extends StatefulWidget {
  const _EndedRow({
    required this.end,
    required this.dressed,
    required this.row,
  });

  final Widget end;

  /// Builds the end of the row for its states.
  final Widget Function(Set<WidgetState> states, Widget end) dressed;
  final Widget Function(Widget end, WidgetStatesController states) row;

  @override
  State<_EndedRow> createState() => _EndedRowState();
}

class _EndedRowState extends State<_EndedRow> {
  final _states = WidgetStatesController();
  // The row stays itself when its end turns out to be a control: it may have the
  // focus already.
  final _row = GlobalKey(), _end = GlobalKey();
  bool _control = false;

  @override
  void dispose() {
    _states.dispose();
    super.dispose();
  }

  void _sort(Duration _) {
    final built = _end.currentContext;
    if (!mounted || built == null) return;
    var control = false;
    void visit(Element element) {
      control = control || element.widget is Focus;
      if (!control) element.visitChildElements(visit);
    }

    built.visitChildElements(visit);
    if (control != _control) setState(() => _control = control);
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_sort);
    final end = KeyedSubtree(key: _end, child: widget.end);
    Widget row(Widget end) =>
        KeyedSubtree(key: _row, child: widget.row(end, _states));
    if (!_control) return row(end);
    return RawListRow(
      control: ValueListenableBuilder(
        valueListenable: _states,
        builder: (context, states, end) => widget.dressed(states, end!),
        child: end,
      ),
      builder: (context, room) => row(room),
    );
  }
}

/// The [theme] for what stands on a selected or pressed row: the colours of the
/// text and of the page change places.
BrutalThemeData _turnedOver(BrutalThemeData theme) {
  final c = theme.colors;
  final over = c.copyWith(
    brightness: c.brightness == Brightness.light
        ? Brightness.dark
        : Brightness.light,
    paper: c.foreground,
    surface: c.foreground,
    foreground: c.paper,
    textMuted: Color.lerp(c.paper, c.foreground, 0.3),
    disabled: Color.lerp(c.paper, c.foreground, 0.45),
  );
  TextStyle recolour(TextStyle style) => style.copyWith(
    color: style.color == c.textMuted ? over.textMuted : over.foreground,
  );
  final t = theme.textTheme;
  return theme.copyWith(
    colors: over,
    textTheme: t.copyWith(
      display: recolour(t.display),
      headline: recolour(t.headline),
      title: recolour(t.title),
      body: recolour(t.body),
      label: recolour(t.label),
      secondary: recolour(t.secondary),
      caption: recolour(t.caption),
    ),
  );
}

/// An arrow towards the end, for a row that opens something.
class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color, this.width);

  final Color color;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter
      ..color = color;
    canvas
      ..drawLine(Offset(w * 0.2, h / 2), Offset(w * 0.8, h / 2), paint)
      ..drawPath(
        Path()
          ..moveTo(w * 0.55, h * 0.25)
          ..lineTo(w * 0.8, h / 2)
          ..lineTo(w * 0.55, h * 0.75),
        paint,
      );
  }

  @override
  bool shouldRepaint(_ArrowPainter old) =>
      old.color != color || old.width != width;
}
