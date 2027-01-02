// Heads and small words: a section's head, a card, a set straight into the wall, the page's head, states and tags. Sentence
// case throughout, one family, no tracked caps.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawContentsHeading;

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

/// A text in which what is between two asterisks is bold.
///
/// ```dart
/// NeumorphicText('Lights on: *5 of 9*', style: TextStyle(fontSize: 16))
/// ```
class NeumorphicText extends StatelessWidget {
  /// A text that says [text].
  const NeumorphicText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxLines,
  }) : assert((maxLines ?? 1) > 0);

  /// The text.
  final String text;

  /// The style of the text.
  final TextStyle style;

  /// How it is aligned.
  final TextAlign? textAlign;

  /// The most lines it shows; null sets no limit.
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

/// A small line above a title, such as a date.
///
/// ```dart
/// NeumorphicEyebrow('TODAY')
/// ```
class NeumorphicEyebrow extends StatelessWidget {
  /// A line that says [text].
  const NeumorphicEyebrow(this.text, {super.key, this.style, this.textAlign});

  /// The text.
  final String text;

  /// How it is aligned.
  final TextAlign? textAlign;

  /// The style; it overrides [NeumorphicThemeData.labelStyle]. Uses only `foregroundColor` and `textStyle`.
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

/// The heading of a section, with a [subtitle] or a [trailing] button at its end.
///
/// ```dart
/// NeumorphicSectionHeader(title: Text('This week'), subtitle: Text('3 of 7 done'))
/// ```
class NeumorphicSectionHeader extends StatelessWidget {
  /// A heading with [title].
  const NeumorphicSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.style,
  });

  /// The heading, usually a [Text].
  final Widget title;

  /// A second text at the end of the line, or below the title if there is no space.
  final Widget? subtitle;

  /// A widget at the end, such as a "See all" button, in place of the [subtitle].
  final Widget? trailing;

  /// The style; it overrides [NeumorphicThemeData.headingStyle]. Uses only `foregroundColor` and `textStyle`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final header = _header(context);
    // For the contents of a page.
    final name = neumorphicStringOf(title);
    return name == null
        ? header
        : RawContentsHeading(
            label: name,
            includeSemantics: false,
            child: header,
          );
  }

  Widget _header(BuildContext context) {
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

/// A card with a [title] and its [children] below each other. A [NeumorphicGrow] round a child gives it the height that
/// is left. For a card without a title, you can also use a [NeumorphicSlab].
///
/// ```dart
/// NeumorphicCard(title: Text('This week'), subtitle: Text('3 of 7 done'), children: [NeumorphicKvRow(label: Text('A label'), value: Text('A value'), isFirst: true)])
/// ```
class NeumorphicCard extends StatelessWidget {
  /// A card with [children].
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

  /// The title.
  final Widget? title;

  /// A second text at the end of the line, or below the title if there is no space.
  final Widget? subtitle;

  /// A widget at the end of the title's line, such as a button.
  final Widget? trailing;

  /// The space between the [children].
  final double gap;

  /// The content, from top to bottom.
  final List<Widget> children;

  /// The style; it overrides [NeumorphicThemeData.cardStyle]. Text and icons inside use it too, but buttons and other
  /// controls keep their own styles.
  ///
  /// Also uses `iconColor`, `overlayColor`, `alignment`, `mouseCursor`, `tapTargetSize`, `motion`, `backgroundBuilder`
  /// and `foregroundBuilder`.
  final NeumorphicStyle? style;

  /// How it is drawn on another surface: as one piece with it, or as on the page. Null uses the nearest
  /// [NeumorphicMergeScope], then [NeumorphicThemeData.merges].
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

/// A title with its content below, directly on the page and without a card.
///
/// ```dart
/// NeumorphicWallSet(title: Text('Modes'), subtitle: Text('Next at 22:30'), child: NeumorphicPushGroup(items: const []))
/// ```
class NeumorphicWallSet extends StatelessWidget {
  /// A section with [child].
  const NeumorphicWallSet({
    super.key,
    this.style,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.gap = 14,
  }) : assert(gap >= 0);

  /// The title.
  final Widget? title;

  /// A second text at the end of the line, or below the title if there is no space.
  final Widget? subtitle;

  /// A widget at the end of the title's line, such as a button.
  final Widget? trailing;

  /// The content.
  final Widget child;

  /// The space between the title and [child].
  final double gap;

  /// The style; it overrides [NeumorphicThemeData.headingStyle]. Uses only `foregroundColor` and `textStyle`.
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

/// A small title inside a card.
///
/// ```dart
/// NeumorphicSubHead(title: Text('Rooms'), subtitle: Text('Three available'))
/// ```
class NeumorphicSubHead extends StatelessWidget {
  /// A small title that says [title].
  const NeumorphicSubHead({
    required this.title,
    super.key,
    this.style,
    this.subtitle,
  });

  /// The title.
  final Widget title;

  /// A second text with the title.
  final Widget? subtitle;

  /// The style; it overrides [NeumorphicThemeData.headingStyle]. Uses only `foregroundColor` and `textStyle`.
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

/// The title of a page, with a small text above and below it. In a window of 1024 or wider it is larger.
///
/// ```dart
/// NeumorphicPageHead(overline: Text('Today, 13:05'), title: Text('A page'), subtitle: Text('4 items'))
/// ```
class NeumorphicPageHead extends StatelessWidget {
  /// A heading with [title].
  const NeumorphicPageHead({
    super.key,
    this.style,
    required this.title,
    this.overline,
    this.subtitle,
    this.trailing,
    this.chips = const [],
  });

  /// The title.
  final Widget title;

  /// A small text above the title.
  final Widget? overline;

  /// The text below the title.
  final Widget? subtitle;

  /// A widget at the end, such as a button.
  final Widget? trailing;

  /// Short facts below the title, such as [NeumorphicTag]s.
  final List<Widget> chips;

  /// The style; it overrides [NeumorphicThemeData.headingStyle]. Uses only `foregroundColor` and `textStyle`.
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.headingStyle,
    ], NeumorphicStatesScope.of(context));
    final alone = overline == null && subtitle == null;
    final name = neumorphicText(
      title,
      style: t.textTheme.page
          .merge(look.textStyle)
          .copyWith(color: look.foregroundColor),
    );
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
        if (alone && trailing != null) neumorphicLabel(name) else name,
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
            // In one line, the middle of the title; under more, the foot of the head.
            align: alone
                ? NeumorphicFitAlign.center
                : NeumorphicFitAlign.bottom,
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

/// A small label above a value or a field.
///
/// ```dart
/// NeumorphicLabel('EMAIL')
/// ```
class NeumorphicLabel extends StatelessWidget {
  /// A label that says [text].
  const NeumorphicLabel(this.text, {super.key, this.style});

  /// The text.
  final String text;

  /// The style; it overrides [NeumorphicThemeData.labelStyle]. Uses only `foregroundColor` and `textStyle`.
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

/// The state of something as a short text, such as "Online". With [live] it has an LED and the accent colour.
///
/// ```dart
/// NeumorphicStatus(label: Text('On, 30%'), live: true)
/// ```
class NeumorphicStatus extends StatelessWidget {
  /// A state called [label].
  const NeumorphicStatus({
    required this.label,
    super.key,
    this.style,
    this.live = false,
    this.icon,
  });

  /// The text.
  final Widget label;

  /// Whether it is on, so that it has the accent colour.
  final bool live;

  /// An icon before the text, in place of the LED.
  final Widget? icon;

  /// The style; it overrides [NeumorphicThemeData.labelStyle]. Uses only `foregroundColor`, `textStyle` and `iconSize`.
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

/// A small label for a state or a category. It can't be pressed.
///
/// ```dart
/// NeumorphicTag(label: Text('New'))
/// ```
class NeumorphicTag extends StatelessWidget {
  /// A tag with [label].
  const NeumorphicTag({required this.label, super.key, this.style});

  /// The style; it overrides [NeumorphicThemeData.chipStyle].
  final NeumorphicStyle? style;

  /// The text, usually a [Text].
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
