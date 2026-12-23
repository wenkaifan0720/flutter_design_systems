/// Brutal's lists: [BrutalListGroup], a table of rows in one frame, every
/// row on a full-width rule it shares with the next; [BrutalListTile], one
/// row; and [BrutalSectionHeader], the caption over a group.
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

/// The caption over a group: small capitals in bold, tracked, in the text colour, with
/// an optional [trailing] action at the end of its line.
///
/// Reads [style]'s `foreground`, `padding` and `textStyle`, then
/// [BrutalThemeData.sectionHeaderStyle]'s.
///
/// ```dart
/// const BrutalSectionHeader(Text('Notifications'))
/// ```
class BrutalSectionHeader extends StatelessWidget {
  /// A caption reading [label].
  const BrutalSectionHeader(this.label, {super.key, this.trailing, this.style});

  /// The text; shown in capitals.
  final Widget label;

  /// An action at the line's end, such as a text button.
  final Widget? trailing;

  /// Its style, over [BrutalThemeData.sectionHeaderStyle].
  ///
  /// Reads only `foreground`, `padding` and `textStyle`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.sectionHeaderStyle], const {});
    return Padding(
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
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<Widget>('label', label));
  }
}

/// Rows in one square frame, each on a full-width rule it shares with the
/// next: a table you can see. The frame is flat (it has no shadow; only
/// what you press has one) and its rows do not move when pressed: a
/// pressed row turns over to text colour.
///
/// The group marks itself a keyline region: its rows' words start on one
/// line, after a leading glyph on a second, and their trailing parts end on
/// one.
///
/// Reads [style]'s `fill` (the frame), `edge` (the frame's and the rows'
/// rules) and `textStyle` (the footer), then
/// [BrutalThemeData.listGroupStyle]'s.
///
/// ```dart
/// BrutalListGroup(header: Text('Account'), children: [BrutalListTile(title: Text('Name'), trailingText: 'Ada Park', onTap: () {}), BrutalListTile(title: Text('Email'), trailingText: 'ada@example.com')])
/// ```
class BrutalListGroup extends StatelessWidget {
  /// A group of [children].
  const BrutalListGroup({
    super.key,
    required this.children,
    this.header,
    this.footer,
    this.style,
  });

  /// The rows, usually [BrutalListTile]s.
  final List<Widget> children;

  /// A caption over the frame, as [BrutalSectionHeader] draws it.
  final Widget? header;

  /// Help under the frame.
  final Widget? footer;

  /// Its style, over [BrutalThemeData.listGroupStyle].
  ///
  /// Reads only `fill`, `edge`, `side`, `shape`, `borderRadius`, `corners`,
  /// `padding`, `textStyle` and `iconSize`.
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

/// A full-width (or, [vertical], full-height) rule in the look's border
/// width: the line two cells share.
///
/// Reads [style]'s `edge` (its colour, under [color]), then
/// [BrutalThemeData.ruleStyle]'s.
///
/// ```dart
/// const BrutalRule()
/// ```
class BrutalRule extends StatelessWidget {
  /// A rule in [color], text colour when null.
  const BrutalRule({super.key, this.color, this.vertical = false, this.style});

  /// Its colour; text colour when null.
  final Color? color;

  /// Whether it stands upright.
  final bool vertical;

  /// Its style, over [BrutalThemeData.ruleStyle].
  ///
  /// Reads only `edge`, `side`, `minimumSize`, `maximumSize` and `fixedSize`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final layered = RawStyleOf([style, theme.ruleStyle], const {});
    final colour =
        color ?? layered.side?.color ?? layered.sideColor ?? theme.ruleColor;
    // Its sizes set its weight across the line.
    final weight = layered.sizeOf(Size(theme.borderWidth, theme.borderWidth));
    return SizedBox(
      width: vertical ? weight.width : null,
      height: vertical ? null : weight.height,
      child: ColoredBox(color: colour),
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

/// One row of a [BrutalListGroup]: an optional [leading] glyph (or a
/// thumbnail, in a [leadingSize] square), a [title]
/// and a [subtitle], and at the end a [trailingText] value, a [trailing]
/// control or, when it opens something, a chevron.
///
/// With [onTap] it can be pressed: the cell turns over to text colour, its text to
/// paper, and its keyboard focus is a bar inside the lower edge (a row
/// shares its rules, so a ring outside it would sit on its neighbours).
/// [selected] turns it over to text colour to stay.
///
/// Reads [style]'s `fill` (in its states: pressed, selected), `foreground`,
/// `padding`, `minimumSize` (its least height), `textStyle` (the title) and
/// `iconSize` (the leading glyph), then [BrutalThemeData.listTileStyle]'s.
///
/// ```dart
/// BrutalListTile(leading: const Icon(LucideIcons.bell), title: Text('Reminders'), subtitle: Text('A day before each event'), trailing: BrutalSwitch(value: on, onChanged: (v) => setState(() => on = v)))
/// ```
class BrutalListTile extends StatelessWidget {
  /// A row reading [title].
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
    this.style,
  });

  /// The row's words.
  final Widget title;

  /// A second line under [title].
  final Widget? subtitle;

  /// A glyph or a person's monogram at the start, seated in a [leadingSize]
  /// square: decoration, kept out of the row's name ([title] and
  /// [semanticLabel] name it).
  final Widget? leading;

  /// The side of the square [leading] is seated in: 24 for a glyph or a
  /// monogram, more for a thumbnail a person makes out (40 or more), its
  /// words moving along with it.
  final double leadingSize;

  /// A control at the end: a switch, a checkbox, a tag.
  final Widget? trailing;

  /// A value at the end, in the muted text colour.
  final String? trailingText;

  /// Called when the row is pressed; null: the row is not a button.
  final VoidCallback? onTap;

  /// Whether the row stands chosen, filled with text colour.
  final bool selected;

  /// Whether a chevron ends the row; null: it does when [onTap] is set and
  /// there is no [trailing].
  final bool? showChevron;

  /// Whether the row's action destroys something: its text is red.
  final bool isDestructiveAction;

  /// Whether it can be pressed; off, its text goes grey.
  final bool enabled;

  /// What a screen reader calls it when [title] is not the right name.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.listTileStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  /// How far a row's words stand from its start when it has a [leading]
  /// glyph, past the first keyline.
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
    Widget dressed(Set<WidgetState> states, Widget end) => BrutalInkScope(
      page: theme,
      child: AnimatedBrutalTheme(
        data:
            (selected || states.contains(WidgetState.pressed)) &&
                enabled &&
                given.backgroundColor == null
            ? _turnedOver(theme)
            : theme,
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
      final muted = disabled
          ? c.disabled
          : layered.backgroundColor != null
          ? c.onColor(layered.backgroundColor!)
          : lit
          ? c.paper
          : c.textMuted;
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
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: BrutalRowInset.of(context)),
          child: CustomPaint(
            foregroundPainter: brutalCellMark(
              states,
              focus: theme.focusColorOn(
                layered.backgroundColor ?? (lit ? c.foreground : c.surface),
              ),
              ink: ink,
            ),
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
                          color: ink,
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
                                theme.textTheme.label.copyWith(color: ink),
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
                      dressed(states, end),
                    ],
                    if (chevron) ...[
                      const SizedBox(width: BrutalSpacing.small),
                      Transform.flip(
                        flipX: Directionality.of(context) == TextDirection.rtl,
                        child: SizedBox.square(
                          dimension: 20,
                          child: CustomPaint(
                            painter: _ArrowPainter(ink, theme.borderWidth),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (onTap == null) {
      return Semantics(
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

  /// The end as it stands on the row in its states.
  final Widget Function(Set<WidgetState> states, Widget end) dressed;
  final Widget Function(Widget end, WidgetStatesController states) row;

  @override
  State<_EndedRow> createState() => _EndedRowState();
}

class _EndedRowState extends State<_EndedRow> {
  final _states = WidgetStatesController();
  final _end = GlobalKey();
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
    if (!_control) return widget.row(end, _states);
    return RawListRow(
      control: ValueListenableBuilder(
        valueListenable: _states,
        builder: (context, states, end) => widget.dressed(states, end!),
        child: end,
      ),
      builder: (context, room) => widget.row(room, _states),
    );
  }
}

/// [theme] turned over for a control on an coloured row: its text colour is the
/// page's paper, its paper and surfaces the text colour, its supporting words a step
/// toward the text colour, and its type recoloured to match.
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

/// A plain arrow pointing to the end side: the row opens something. Drawn
/// with square caps, mirrored in right-to-left text.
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
