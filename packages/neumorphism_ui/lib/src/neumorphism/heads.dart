// Heads and small words: a section's head, a card, a set straight into the wall, the page's head, states and tags. Sentence
// case throughout, one family, no tracked caps.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'helpers/icon_slot.dart';

import 'frames.dart';
import 'merge.dart';
import 'component_themes.dart';
import 'styled.dart';
import 'helpers/part_layout.dart';
import 'ornaments.dart';
import 'rows.dart'
    show
        NeumorphicKvRow,
        NeumorphicLevelRow,
        NeumorphicStepRow,
        NeumorphicTodoRow,
        NeumorphicTotalRow;
import 'theme.dart';
import 'helpers/geometry.dart';
import 'helpers/cap_label.dart';
import 'helpers/reach.dart' show NeumorphicSurfacePlace;
import 'helpers/moulded.dart';
import 'helpers/slot.dart';

/// Text with `*bold*` spans, for a sentence that leans on one fact: 'Lights on: *5 of 9*'.
///
/// ```dart
/// NeumorphicText('Lights on: *5 of 9*', style: TextStyle(fontSize: 16))
/// ```
class NeumorphicText extends StatelessWidget {
  /// Creates a [NeumorphicText].
  const NeumorphicText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxLines,
  }) : assert((maxLines ?? 1) > 0);

  /// The text to display.
  final String text;

  /// The text style used to draw the text.
  final TextStyle style;

  /// The horizontal alignment of the text.
  final TextAlign? textAlign;

  /// The maximum number of displayed text lines.
  final int? maxLines;
  @override
  Widget build(BuildContext context) {
    if (!text.contains('*')) {
      return Text(text, style: style, textAlign: textAlign, maxLines: maxLines);
    }
    final parts = text.split('*');
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++)
            if (parts[i].isNotEmpty)
              TextSpan(
                text: parts[i],
                style: i.isOdd
                    ? style.copyWith(
                        fontWeight: FontWeight.w800,
                        color: NeumorphicTheme.of(context).colors.text,
                      )
                    : style,
              ),
        ],
      ),
      textAlign: textAlign,
      maxLines: maxLines,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// A small line over a section: 'Household, all home'. 12/16 in the third text colour.
///
/// ```dart
/// NeumorphicEyebrow('TODAY')
/// ```
class NeumorphicEyebrow extends StatelessWidget {
  /// Creates a [NeumorphicEyebrow].
  const NeumorphicEyebrow(this.text, {super.key, this.style, this.textAlign});

  /// The text to display.
  final String text;

  /// The horizontal alignment of the text.
  final TextAlign? textAlign;

  /// The part's own style, over the theme's [NeumorphicThemeData.labelStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.labelStyle,
    ], NeumorphicStatesScope.of(context));
    return Text(
      text,
      textAlign: textAlign,
      style: t.textTheme.micro
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('text', text))
      ..add(
        EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null),
      );
  }
}

/// A section's head: a bold title and its meta on one baseline, the meta dropping under when there's no space.
///
/// ```dart
/// NeumorphicSectionHeader(title: Text('This week'), subtitle: Text('3 of 7 done'))
/// ```
class NeumorphicSectionHeader extends StatelessWidget {
  /// Creates a [NeumorphicSectionHeader].
  const NeumorphicSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.style,
  });

  /// The primary heading.
  final Widget title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// A widget in the meta's place.
  final Widget? trailing;

  /// Overrides the heading's text. Only foreground and textStyle apply;
  /// the containing card owns the surface, inset and shape.
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.headingStyle,
    ], NeumorphicStatesScope.of(context));
    // A heading to a screen reader, as a page's section heading is.
    final heading = Semantics(
      header: true,
      child: neumorphicText(
        title,
        style: t.textTheme.title
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor),
      ),
    );
    // A head with nothing at its end is its title alone: an empty end dropped under a title that wrapped (large text,
    // a phone) and left a blank line and its gap under the head.
    if (trailing == null && subtitle == null) return heading;
    return NeumorphicSplit(
      gap: 12,
      start: heading,
      end:
          trailing ??
          neumorphicText(
            subtitle ?? const Text(''),
            style: t.textTheme.caption.tabular
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
            textAlign: TextAlign.end,
          ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}

/// A slab with its head: the part most screens are built from. Its children stack on an 18 gap, and a `NeumorphicGrow` among
/// them takes a stretched card's spare height. A run of ruled rows stands together as one list, so each row's text sits
/// midway between its rules. Radius 20; it takes no radius or colour of its own.
///
/// ```dart
/// NeumorphicCard(title: Text('This week'), subtitle: Text('3 of 7 done'), children: [NeumorphicKvRow(label: Text('A label'), value: Text('A value'), isFirst: true)])
/// ```
class NeumorphicCard extends StatelessWidget {
  /// Creates a [NeumorphicCard].
  const NeumorphicCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    this.gap = 18,
    this.children = const [],
    this.style,
    this.merge,
  }) : assert(gap >= 0);

  /// The primary heading.
  final Widget? title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// Optional content at the end of the card heading.
  final Widget? trailing;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// The content widgets, in reading order.
  final List<Widget> children;

  /// Frame and heading styling, before the card component theme. Unstyled
  /// child text and icons inherit its content settings; inner controls retain
  /// their own component styles.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `overlay`, `side`,
  /// `shape`, `borderRadius`, `corners`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `alignment`, `textStyle`, `iconSize`,
  /// `mouseCursor`, `depth`, `shadows`, `tapTargetSize`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// Whether the card, standing in another surface, is moulded from it as the look draws it ([NeumorphicMerge.merge]: a
  /// card on a card is a part, with no second big shadow) or moulded on its own ([NeumorphicMerge.separate]: a second
  /// slab); null leaves it to the nearest [NeumorphicMergeScope] and the theme's [NeumorphicThemeData.merges].
  final NeumorphicMerge? merge;
  @override
  Widget build(BuildContext context) => NeumorphicSlab(
    style: style,
    merge: merge,
    child: NeumorphicColumn(
      gap: gap,
      children: [
        if (title != null)
          NeumorphicSectionHeader(
            title: title!,
            subtitle: subtitle,
            trailing: trailing,
            style: NeumorphicStyle.layered([
              style,
              NeumorphicTheme.of(context).cardStyle,
            ]),
          ),
        ..._rowsTogether(children),
      ],
    ),
  );

  // On the card's gap a run of rows would stand each rule twice as far from the row above it as from the row below.
  static List<Widget> _rowsTogether(List<Widget> children) {
    final out = <Widget>[];
    var run = <Widget>[];
    void close() {
      if (run.isEmpty) return;
      out.add(run.length == 1 ? run.single : NeumorphicColumn(children: run));
      run = <Widget>[];
    }

    for (final child in children) {
      if (child is NeumorphicKvRow ||
          child is NeumorphicTotalRow ||
          child is NeumorphicStepRow ||
          child is NeumorphicTodoRow ||
          child is NeumorphicLevelRow) {
        run.add(child);
      } else {
        close();
        out.add(child);
      }
    }
    close();
    return out;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: 18))
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(EnumProperty<NeumorphicMerge>('merge', merge, defaultValue: null));
  }
}

/// A heading and its parts set straight into the wall, with no slab behind them: a control you use, not data you read.
/// The second level of a page, between the hero and the cards.
///
/// ```dart
/// NeumorphicWallSet(title: Text('Modes'), subtitle: Text('Next at 22:30'), child: NeumorphicPushGroup(items: const []))
/// ```
class NeumorphicWallSet extends StatelessWidget {
  /// Creates a [NeumorphicWallSet].
  const NeumorphicWallSet({
    super.key,
    this.style,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.gap = 14,
  }) : assert(gap >= 0);

  /// The primary heading.
  final Widget? title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// Optional content at the end of the section heading.
  final Widget? trailing;

  /// The content placed inside this component.
  final Widget child;

  /// Space between adjacent children, in logical pixels.
  final double gap;

  /// The part's own style, over the theme's [NeumorphicThemeData.headingStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => NeumorphicColumn(
    gap: gap,
    children: [
      if (title != null)
        NeumorphicSectionHeader(
          title: title!,
          subtitle: subtitle,
          trailing: trailing,
          style: style,
        ),
      child,
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      )
      ..add(DoubleProperty('gap', gap, defaultValue: 14));
  }
}

/// A small head inside a card: 'By use, kWh'.
///
/// ```dart
/// NeumorphicSubHead(title: Text('Rooms'), subtitle: Text('Three available'))
/// ```
class NeumorphicSubHead extends StatelessWidget {
  /// Creates a [NeumorphicSubHead].
  const NeumorphicSubHead({
    required this.title,
    super.key,
    this.style,
    this.subtitle,
  });

  /// The primary heading.
  final Widget title;

  /// Secondary information displayed beside the heading.
  final Widget? subtitle;

  /// The part's own style, over the theme's [NeumorphicThemeData.headingStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.headingStyle,
    ], NeumorphicStatesScope.of(context));
    // With nothing beside it the head is its words alone: an empty end that couldn't share a wrapped title's line
    // dropped under it as a blank line, a hole over what the head names.
    if (subtitle == null) {
      return neumorphicText(
        title,
        style: t.textTheme.micro
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor),
      );
    }
    return NeumorphicSplit(
      gap: 12,
      start: neumorphicText(
        title,
        style: t.textTheme.micro
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor),
      ),
      end: neumorphicText(
        subtitle!,
        style: t.textTheme.micro.tabular
            .merge(look.textStyle)
            .copyWith(color: look.foregroundColor),
        textAlign: TextAlign.end,
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      );
  }
}

/// The page's title: a small line over it, a small line under, what stands beside it. 30 on a phone, 48 at 300 on a desktop.
///
/// ```dart
/// NeumorphicPageHead(overline: Text('Today, 13:05'), title: Text('A page'), subtitle: Text('4 items'))
/// ```
class NeumorphicPageHead extends StatelessWidget {
  /// Creates a [NeumorphicPageHead].
  const NeumorphicPageHead({
    super.key,
    this.style,
    required this.title,
    this.overline,
    this.subtitle,
    this.trailing,
    this.chips = const [],
  });

  /// The primary heading.
  final Widget title;

  /// Short text displayed above the main heading.
  final Widget? overline;

  /// Supporting text displayed below the main heading.
  final Widget? subtitle;

  /// At the head's end, on a desktop and a phone alike.
  final Widget? trailing;

  /// Small raised facts under the title.
  final List<Widget> chips;

  /// The part's own style, over the theme's [NeumorphicThemeData.headingStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.headingStyle,
    ], NeumorphicStatesScope.of(context));
    final words = NeumorphicColumn(
      gap: t.desk ? 8 : 4,
      children: [
        if (overline != null)
          neumorphicText(
            overline!,
            style: t.textTheme.caption
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
          ),
        neumorphicText(
          title,
          style: t.textTheme.page
              .merge(look.textStyle)
              .copyWith(color: look.foregroundColor),
        ),
        if (subtitle != null)
          neumorphicText(
            subtitle!,
            style: t.textTheme.caption.tabular
                .merge(look.textStyle)
                .copyWith(color: look.foregroundColor),
          ),
      ],
    );
    return NeumorphicColumn(
      gap: 18,
      children: [
        if (trailing == null)
          words
        else
          NeumorphicFitRow(
            fill: 0,
            gap: 16,
            fillShare: .5,
            align: NeumorphicFitAlign.bottom,
            // A key at the head's end stands its face on the end keyline.
            children: [
              words,
              NeumorphicSurfacePlace(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing!,
              ),
            ],
          ),
        if (chips.isNotEmpty)
          Wrap(spacing: 10, runSpacing: 10, children: chips),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('title', title))
      ..add(
        DiagnosticsProperty<Widget>('overline', overline, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty<Widget>('subtitle', subtitle, defaultValue: null),
      );
  }
}

/// A label over what it names.
///
/// ```dart
/// NeumorphicLabel('EMAIL')
/// ```
class NeumorphicLabel extends StatelessWidget {
  /// Creates a [NeumorphicLabel].
  const NeumorphicLabel(this.text, {super.key, this.style});

  /// The text to display.
  final String text;

  /// The part's own style, over the theme's [NeumorphicThemeData.labelStyle].
  ///
  /// Reads only `foreground` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.labelStyle,
    ], NeumorphicStatesScope.of(context));
    return Text(
      text,
      style: t.textTheme.micro
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties.add(StringProperty('text', text));
  }
}

/// Where a thing stands, as text. Live is the pigment's: an LED and pigment text. Any other state is plain text colour.
///
/// ```dart
/// NeumorphicStatus(label: Text('On, 30%'), live: true)
/// ```
class NeumorphicStatus extends StatelessWidget {
  /// Creates a [NeumorphicStatus].
  const NeumorphicStatus({
    required this.label,
    super.key,
    this.style,
    this.live = false,
    this.icon,
  });

  /// The text displayed by this indicator.
  final Widget label;

  /// Whether to emphasize the active state with the pigment colour.
  final bool live;

  /// The glyph displayed with the content.
  final Widget? icon;

  /// The part's own style, over the theme's [NeumorphicThemeData.labelStyle].
  ///
  /// Reads only `foreground`, `textStyle` and `iconSize`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    if (live) {
      return neumorphicTextOr(
        label,
        (words) => NeumorphicLiveText(
          words,
          icon: icon,
          led: icon == null,
          style: style,
        ),
      );
    }
    final look = neumorphicStyleOf([
      style,
      t.labelStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicFitRow(
      fill: icon == null ? 0 : 1,
      shrink: true,
      gap: 4,
      children: [
        if (icon != null)
          neumorphicIconSlot(
            icon,
            size: look.iconSize ?? 14,
            color: look.foregroundColor ?? t.colors.textTertiary,
          ),
        neumorphicText(
          label,
          style: t.textTheme.micro.tabular
              .merge(look.textStyle)
              .copyWith(color: look.foregroundColor),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DiagnosticsProperty<Widget>('icon', icon, defaultValue: null));
  }
}

/// A small stamped label: a count, a kind. A small box on the control scale, never a pill.
///
/// ```dart
/// NeumorphicTag(label: Text('New'))
/// ```
class NeumorphicTag extends StatelessWidget {
  /// Creates a [NeumorphicTag].
  const NeumorphicTag({required this.label, super.key, this.style});

  /// Chip plate and text before the chip component theme.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `iconSize`, `depth` and `shadows`.
  final NeumorphicStyle? style;

  /// The label to display.
  final Widget label;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _build);

  Widget _build(BuildContext context, BoxConstraints box) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.chipStyle,
    ], NeumorphicStatesScope.of(context));
    final words = t.textTheme.micro
        .copyWith(color: t.colors.textSecondary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    const padding = EdgeInsets.fromLTRB(8, 3, 8, 3);
    final shape = neumorphicInlineRoleShape(
      context,
      shape: t.shapes.capsule,
      text: neumorphicStringOf(label) ?? '',
      textStyle: words,
      width: box.hasBoundedWidth ? box.maxWidth : double.infinity,
      padding: look.padding(Directionality.of(context)) ?? padding,
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: NeumorphicSurface(
        style: style,
        themeStyle: t.chipStyle,
        shape: shape,
        cast: NeumorphicSurfaceLevel.groove,
        radius: t.shapes.cap,
        padding: padding,
        child: neumorphicLabel(neumorphicText(label, style: words)),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty<Widget>('label', label));
  }
}
