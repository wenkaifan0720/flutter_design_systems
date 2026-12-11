import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/relief.dart';
import '../../icons.dart';
import '../../parts/well.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../badge/badge.dart';
import '../charts/charts.dart';
import '../pressable/pressable.dart';
import '../../styled.dart';
import '../icon/icon.dart';
import '../../parts/words.dart';

/// How large a [Fluent2Stat]'s figure is: [medium] title1 (32/40, the
/// default, a tile in a row), [large] largeTitle (40/52, the one lead
/// figure of a view).
enum Fluent2StatSize {
  /// The medium size.
  medium,

  /// The large size.
  large,
}

/// A stat's change against a named period: its text ([text], "+12%
/// vs last week"), its direction ([up]) and whether that direction is good
/// ([good]; null takes up as good). Drawn as a tint badge in success's
/// green when good, danger's red when not, with the arrow of its
/// direction.
///
/// ```dart
/// Fluent2StatDelta('-3 h vs last week', up: false, good: true)
/// ```
@immutable
class Fluent2StatDelta {
  /// A change reading [text], going [up] or down.
  const Fluent2StatDelta(this.text, {this.child, this.up = true, this.good});

  /// The change's words, such as "+12% vs last week".
  final String text;

  /// [text] as a widget of the app's own, drawn in its place; [text]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? child;

  /// Whether the figure went up.
  final bool up;

  /// Whether the change is good; null takes up as good.
  final bool? good;

  /// Whether it reads as good news.
  bool get isGood => good ?? up;
}

/// One figure and what it measures, a dashboard's stat tile (Fluent has no stat component; this one is composed
/// from its type ramp, its Card surface and its Badge): the [label] in
/// caption1 over the [value] in title1 (largeTitle at [Fluent2StatSize.large])
/// with figures of one width and an optional [unit] after it in body1, a
/// [delta] badge beside it, a quiet [caption] under it, a [trend]
/// sparkline at its foot and an [icon] at its start. On a Fluent card
/// (`neutralCardBackground`, 4 corners, 12 round, `shadow4`) unless
/// [framed] is false; with [onPressed] the card opens what it counts. Read as
/// one: label, value, delta, caption.
///
/// ```dart
/// Fluent2Stat(label: Text('Files shared'), value: Text('1,284'), delta: Fluent2StatDelta('+12% vs last week'), caption: Text('Across 6 channels'))
/// ```
class Fluent2Stat extends StatelessWidget {
  /// A stat: [value] under its [label].
  const Fluent2Stat({
    required this.label,
    required this.value,
    this.unit,
    this.delta,
    this.caption,
    this.icon,
    this.trend,
    this.size = Fluent2StatSize.medium,
    this.framed = true,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// What the figure counts.
  final Widget label;

  /// The figure, formatted ("1,284", "6.2").
  final Widget value;

  /// The unit after the figure ("GB", "h").
  final Widget? unit;

  /// The change against a period; null shows none.
  final Fluent2StatDelta? delta;

  /// A quiet line under the figure.
  final Widget? caption;

  /// A glyph before the label, in the brand.
  final Widget? icon;

  /// The figure's recent values, drawn as a sparkline at the foot.
  final List<double>? trend;

  /// Fluent's `size`: the figure's type.
  final Fluent2StatSize size;

  /// Draw the card round it.
  final bool framed;

  /// What a press on the card does; null is a still tile.
  final VoidCallback? onPressed;

  /// {@macro fluent2.focusNode}
  final FocusNode? focusNode;

  /// {@macro fluent2.autofocus}
  final bool autofocus;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.stat]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth`, `shadows` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.stat],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final d = delta;
    final figure = (size == Fluent2StatSize.large ? t.largeTitle : t.title1)
        .figuresIn(t)
        .c(t.textPrimary);
    final head = Row(
      spacing: t.spacing.sNudge,
      children: [
        if (icon != null) fluent2IconSlot(icon!, size: 16, color: t.accentText),
        // The label runs on to a second line before it would be cut (a
        // tile's half of a phone at a large text size).
        Expanded(
          child: fluent2Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.textSecondary),
          ),
        ),
      ],
    );
    final figureText = Text.rich(
      TextSpan(
        children: [
          fluent2Span(context, value, style: figure),
          if (unit != null)
            fluent2Span(
              context,
              unit!,
              before: ' ',
              style: t.body1.c(t.textSecondary),
            ),
        ],
      ),
      maxLines: 1,
      softWrap: false,
    );
    // The words a screen reader hears; null where a part is not a [Text].
    final heardLabel = fluent2PlainText(label);
    final heardFigure = fluent2PlainText(value);
    final heardValue = heardFigure == null
        ? null
        : [heardFigure, ?fluent2PlainText(unit)].join(' ');
    final onRawStat = heardLabel != null && heardValue != null;
    // A figure is never cut: where it does not fit (a large text size, a
    // narrow tile) it is drawn smaller, whole, its baseline with it.
    final number = onRawStat
        ? RawStatValue(
            fit: true,
            alignment: AlignmentDirectional.centerStart,
            child: figureText,
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: figureText,
          );
    final badge = d == null
        ? null
        : Fluent2LabelBadge(
            label: d.child ?? Text(d.text),
            icon: Fluent2Icon(
              d.up ? Fluent2Icons.arrowUp : Fluent2Icons.arrowDown,
            ),
            appearance: Fluent2BadgeAppearance.tint,
            color: d.isGood
                ? Fluent2BadgeColor.success
                : Fluent2BadgeColor.danger,
          );
    final line = trend;
    final body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        head,
        SizedBox(height: t.spacing.xs),
        Wrap(
          spacing: t.spacing.s,
          runSpacing: t.spacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [number, ?badge],
        ),
        if (caption != null) ...[
          SizedBox(height: t.spacing.xxs),
          fluent2Text(
            caption!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: t.caption1.c(t.textTertiary),
          ),
        ],
        if (line != null && line.length > 1) ...[
          SizedBox(height: t.spacing.s),
          Fluent2Sparkline(
            values: line,
            area: true,
            height: 28,
            background: !framed
                ? null
                : fluent2OnWindows(t)
                ? Color.alphaBlend(
                    fluent2WinCardFill(t, Fluent2Press.rest),
                    fluent2SolidBackground(t),
                  )
                : t.colors.neutralCardBackground,
          ),
        ],
      ],
    );
    final caption0 = caption;
    // One node: the label as its name, the figure, the change and the
    // caption as its value (RawStat), where the label and figure have words.
    final Widget content = onRawStat
        ? RawStat(
            label: heardLabel,
            value: heardValue,
            change: d == null ? null : _unsigned(d.text),
            trend: d == null
                ? null
                : d.up
                ? RawStatTrend.up
                : RawStatTrend.down,
            increaseIsPositive: d == null || d.isGood == d.up,
            history: line,
            footnote: caption0 == null ? null : fluent2PlainText(caption0),
            builder: (context, _) => body,
          )
        : Semantics(
            label: [
              ?fluent2PlainText(label),
              [?fluent2PlainText(value), ?fluent2PlainText(unit)].join(' '),
              if (d != null) d.text,
              if (caption0 != null) ?fluent2PlainText(caption0),
            ].join(', '),
            excludeSemantics: true,
            child: body,
          );
    if (!framed) return content;
    // On Windows, WinUI's card ([fluent2WinCardFill]): no shadow.
    final windows = fluent2OnWindows(t);
    Widget card(Fluent2Press press) => Container(
      padding: EdgeInsets.all(t.spacing.m),
      decoration: BoxDecoration(
        color: windows
            ? fluent2WinCardFill(t, press)
            : press.pick(
                t.colors.neutralCardBackground,
                t.colors.neutralCardBackgroundHover,
                t.colors.neutralCardBackgroundPressed,
              ),
        borderRadius: BorderRadius.circular(t.radiusMedium),
        border: Border.all(
          color: windows
              ? Fluent2WinColors.of(t).cardStrokeColorDefault
              : t.isDark
              ? fluent2Step(t, t.colors.neutralStroke2)
              : t.colors.transparentStroke,
        ),
        boxShadow: windows
            ? null
            : fluent2Shadows(
                Fluent2StyleOf(
                  [style, t.components.stat],
                  {
                    if (press == Fluent2Press.hover) WidgetState.hovered,
                    if (press == Fluent2Press.pressed) WidgetState.pressed,
                  },
                ),
                t.shadows.shadow4,
              ),
      ),
      child: content,
    );
    final tap = onPressed;
    if (tap == null) return card(Fluent2Press.rest);
    // The card is a button that says the stat's sentence as its own.
    return MergeSemantics(
      child: Fluent2Pressable(
        focusNode: focusNode,
        autofocus: autofocus,
        onPressed: tap,
        excludeChild: false,
        builder: (context, states) => card(states.press),
      ),
    );
  }

  // A change's words without their sign: RawStat says the direction.
  static String _unsigned(String text) =>
      text.replaceFirst(RegExp(r'^\s*[+\-−]\s*'), '');

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(fluent2WidgetProperty('label', label))
      ..add(fluent2WidgetProperty('value', value))
      ..add(fluent2WidgetProperty('unit', unit, defaultValue: null))
      ..add(
        DiagnosticsProperty<Fluent2StatDelta>(
          'delta',
          delta,
          defaultValue: null,
        ),
      )
      ..add(fluent2WidgetProperty('caption', caption, defaultValue: null))
      ..add(fluent2WidgetProperty('icon', icon, defaultValue: null))
      ..add(IterableProperty<double>('trend', trend, defaultValue: null))
      ..add(
        EnumProperty<Fluent2StatSize>(
          'size',
          size,
          defaultValue: Fluent2StatSize.medium,
        ),
      )
      ..add(FlagProperty('framed', value: framed, ifFalse: 'framed: false'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

/// One item of a [Fluent2MetaLine]: its [text] and an optional [icon]
/// before it; [keepOnPhone] holds it whole while the others shorten (a time, a
/// count).
///
/// ```dart
/// Fluent2MetaItem('Edited 2h ago', icon: Fluent2Icon(Fluent2Icons.clock), keepOnPhone: true)
/// ```
@immutable
class Fluent2MetaItem {
  /// One item of a meta line, reading [text].
  const Fluent2MetaItem(
    this.text, {
    this.child,
    this.icon,
    this.keepOnPhone = false,
  });

  /// The item's words.
  final String text;

  /// [text] as a widget of the app's own, drawn in its place; [text]
  /// still names it (for a screen reader, search and type-ahead).
  final Widget? child;

  /// The glyph before [text]; null shows none.
  final Widget? icon;

  /// Whether the item stays whole while the others shorten on a narrow screen.
  final bool keepOnPhone;
}

/// What parts a [Fluent2MetaLine]'s items: a middle [dot] (the default) or
/// a [bullet].
enum Fluent2MetaSeparator {
  /// A middle dot between the items.
  dot,

  /// A bullet between the items.
  bullet,
}

/// One dense line of facts about an item, as Fluent's list rows and file
/// cards set them ("Kai Tanaka · Edited 2h ago · 4 comments"): [items] in
/// caption1 in the second text colour, each after its optional 12 glyph, parted
/// by the [separator] in the third text colour; the items not kept shorten with an
/// ellipsis so the line never wraps (the kept ones too, once even they
/// overrun the width). Derived: composed from Fluent's
/// caption1 and text colours. Read as one, the items in order.
///
/// ```dart
/// Fluent2MetaLine(items: const [Fluent2MetaItem('Kai Tanaka', icon: Fluent2Icon(Fluent2Icons.person)), Fluent2MetaItem('Edited 2h ago', keepOnPhone: true)])
/// ```
class Fluent2MetaLine extends StatelessWidget {
  /// A line of [items] with a mark between each.
  const Fluent2MetaLine({
    required this.items,
    this.separator = Fluent2MetaSeparator.dot,
    this.style,
    super.key,
  });

  /// The items, in order.
  final List<Fluent2MetaItem> items;

  /// The mark between items.
  final Fluent2MetaSeparator separator;

  /// How it looks over its component theme
  /// ([Fluent2ComponentThemes.stat]): a plate, border, outline, padding and
  /// least size round the whole part, and the text colour of the text and icons it
  /// leaves unstyled ([Fluent2Styled]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize` and `tapTargetSize`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [style, context.fluent2Theme.components.stat],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    final t = context.fluent2Theme;
    final mark = separator == Fluent2MetaSeparator.dot ? '·' : '•';
    Widget item(Fluent2MetaItem i) {
      final words = fluent2Text(
        i.child ?? Text(i.text),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: t.caption1.c(t.textSecondary),
      );
      if (i.icon == null) return words;
      return Row(
        mainAxisSize: MainAxisSize.min,
        spacing: t.spacing.xs,
        children: [
          fluent2IconSlot(i.icon!, size: 12, color: t.textTertiary),
          Flexible(child: words),
        ],
      );
    }

    final style = t.caption1.c(t.textSecondary);
    return Semantics(
      label: items.map((i) => i.text).join(', '),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, box) {
          // The kept items stay whole while they and the marks fit; past
          // that every item shortens, so the line never overflows.
          final scaler = MediaQuery.textScalerOf(context);
          final direction = Directionality.of(context);
          double natural(String text) {
            final painter = TextPainter(
              text: TextSpan(text: text, style: style),
              textScaler: scaler,
              textDirection: direction,
              maxLines: 1,
            )..layout();
            final w = painter.width;
            painter.dispose();
            return w;
          }

          var fixed = 0.0;
          for (final (n, i) in items.indexed) {
            if (n > 0) fixed += natural(mark) + t.spacing.xs * 2;
            if (i.keepOnPhone) {
              fixed += natural(i.text) + (i.icon == null ? 0 : 16);
            }
          }
          final keepWhole = fixed <= box.maxWidth;
          // At a large text size the items run on to more lines, each whole,
          // rather than shrink to a letter; each mark rides the item before
          // it, so no line starts with one.
          final size = style.fontSize ?? 12;
          if (scaler.scale(size) > size * 1.3) {
            return Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (n, i) in items.indexed)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: item(i)),
                      if (n < items.length - 1)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: t.spacing.xs,
                          ),
                          child: Text(
                            mark,
                            style: t.caption1.c(t.textTertiary),
                          ),
                        ),
                    ],
                  ),
              ],
            );
          }
          return Row(
            children: [
              for (final (n, i) in items.indexed) ...[
                if (n > 0)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: t.spacing.xs),
                    child: Text(mark, style: t.caption1.c(t.textTertiary)),
                  ),
                if (i.keepOnPhone && keepWhole)
                  item(i)
                else
                  Flexible(child: item(i)),
              ],
            ],
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(IterableProperty<Fluent2MetaItem>('items', items))
      ..add(
        EnumProperty<Fluent2MetaSeparator>(
          'separator',
          separator,
          defaultValue: Fluent2MetaSeparator.dot,
        ),
      );
  }
}

/// A figure that counts its way to [value] (a total updating, a tile
/// arriving): its digits run from the value before (from [from] on its
/// first showing, when given) over 500 ms, easing out, in figures of one
/// width so the line never jitters; at once under Reduce
/// Motion. Formatted by [format] (whole numbers, grouped in the app's
/// language, by default). A screen reader hears only where it lands.
///
/// ```dart
/// Fluent2Counter(value: 1284, from: 0, style: Fluent2CounterStyle.title1)
/// ```
class Fluent2Counter extends StatelessWidget {
  /// A figure that counts to [value].
  const Fluent2Counter({
    required this.value,
    this.from,
    this.format,
    this.style = Fluent2CounterStyle.title1,
    this.color,
    super.key,
  });

  /// The figure shown.
  final double value;

  /// Where it starts on its first showing; null starts at [value].
  final double? from;

  /// The text a value is drawn in; null rounds to a whole number, grouped
  /// in the app's language (`RawWidgetsLocalizations.formatDecimal`: 1,284
  /// in English).
  final String Function(double value)? format;

  /// The figure's type.
  final Fluent2CounterStyle style;

  /// The text colour; null is the first text colour.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final type = switch (style) {
      Fluent2CounterStyle.body1Strong => t.body1Strong,
      Fluent2CounterStyle.subtitle1 => t.subtitle1,
      Fluent2CounterStyle.title1 => t.title1,
      Fluent2CounterStyle.largeTitle => t.largeTitle,
    }.figuresIn(t).c(color ?? t.textPrimary);
    final say =
        format ??
        (double v) =>
            RawWidgetsLocalizations.of(context).formatDecimal(v.round());
    return Semantics(
      label: say(value),
      liveRegion: true,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: from ?? value, end: value),
        duration: Fluent2Motion.on(context)
            ? t.motion.ultraSlow
            : Duration.zero,
        curve: t.motion.decelerateMid,
        // Never cut: drawn smaller, whole, where it does not fit.
        builder: (context, shown, _) => FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(say(shown), maxLines: 1, style: type),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('from', from, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double value)?>.has(
          'format',
          format,
        ),
      )
      ..add(
        EnumProperty<Fluent2CounterStyle>(
          'style',
          style,
          defaultValue: Fluent2CounterStyle.title1,
        ),
      )
      ..add(ColorProperty('color', color, defaultValue: null));
  }
}

/// The ramp step a [Fluent2Counter] is set in.
enum Fluent2CounterStyle {
  /// Set in body1 strong.
  body1Strong,

  /// Set in subtitle1.
  subtitle1,

  /// Set in title1.
  title1,

  /// Set in largeTitle.
  largeTitle,
}
