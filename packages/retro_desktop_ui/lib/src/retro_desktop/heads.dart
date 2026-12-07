// Heads and small type. A window's title bar is the section head, so there are few: a sentence, an eyebrow, a label.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'controls.dart';
import 'parts/layout.dart';
import 'theme.dart';
import 'component_themes.dart';
import 'tokens.dart';
import 'parts/words.dart';
import 'parts/face.dart' show retroDesktopPartStyled;

/// Text that sets `*words*` in italic, and keeps all else as given: a sentence with one title in it.
///
/// ```dart
/// RetroDesktopText('Read *The Lamp Room*, ch. 3 to 4', style: t.textTheme.row)
/// ```
class RetroDesktopText extends StatelessWidget {
  /// Creates a [RetroDesktopText].
  const RetroDesktopText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : assert(maxLines == null || maxLines > 0);

  /// The text displayed by this part.
  final String text;

  /// {@macro retro_desktop.style}
  final TextStyle style;

  /// How text is aligned within its available width.
  final TextAlign? textAlign;

  /// The maximum number of text lines to display.
  final int? maxLines;

  /// How text beyond the available lines is handled.
  final TextOverflow? overflow;
  @override
  Widget build(BuildContext context) {
    if (!text.contains('*')) {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      );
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
                    ? style.copyWith(fontStyle: FontStyle.italic)
                    : style,
              ),
        ],
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', text))
      ..add(DiagnosticsProperty<TextStyle>('style', style))
      ..add(EnumProperty<TextAlign>('textAlign', textAlign, defaultValue: null))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null))
      ..add(
        EnumProperty<TextOverflow>('overflow', overflow, defaultValue: null),
      );
  }
}

/// A small line over a head: who it is for, what it is, when.
///
/// ```dart
/// RetroDesktopEyebrow('Good morning · 09:20')
/// ```
class RetroDesktopEyebrow extends StatelessWidget {
  /// Creates a [RetroDesktopEyebrow].
  const RetroDesktopEyebrow(this.text, {super.key});

  /// The text displayed by this part.
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    return Text(
      text,
      style: t.textTheme.caption.copyWith(color: t.colors.textTertiary),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// A page's sentence in the system typeface, 30 lp to 34: what the active window is saying. One to a window.
///
/// ```dart
/// RetroDesktopHeadline('4 left today')
/// ```
class RetroDesktopHeadline extends StatelessWidget {
  /// Creates a [RetroDesktopHeadline].
  const RetroDesktopHeadline(this.text, {super.key});

  /// The text displayed by this part.
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: RetroDesktopTheme.of(context).textTheme.head);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// A small head in the system typeface, with its line: inside a window, over what belongs to it.
///
/// ```dart
/// RetroDesktopSectionHeader(Text('Storage and sync'), subtitle: Text('All changes saved'), trailing: RetroDesktopButton(Text('Manage'), size: RetroDesktopButtonSize.small))
/// ```
class RetroDesktopSectionHeader extends StatelessWidget {
  /// Creates a [RetroDesktopSectionHeader].
  const RetroDesktopSectionHeader(
    this.title, {
    super.key,
    this.style,
    this.subtitle,
    this.trailing,
    this.leading,
  });

  /// The heading displayed above the content.
  final Widget title;

  /// Supporting text shown with the main content.
  final Widget? subtitle;

  /// Optional content after the main content in reading order.
  final Widget? trailing;

  /// A drawing before the text, about 40 square: a `RetroDesktopDeskArt`.
  final Widget? leading;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final text = RetroDesktopColumn(
      gap: 2,
      children: [
        // A heading to a screen reader, as a page's section heading is: the
        // title alone, the note under it read after it.
        Semantics(
          container: true,
          header: true,
          child: RetroDesktopSlotText(title, style: t.textTheme.pixel(18, 18)),
        ),
        if (subtitle != null)
          RetroDesktopSlotText(
            subtitle!,
            style: t.textTheme.meta.copyWith(color: t.colors.textSecondary),
          ),
      ],
    );
    final words = leading == null
        ? text
        : RetroDesktopFitRow(fill: 1, gap: 12, children: [leading!, text]);
    if (trailing == null) return words;
    return RetroDesktopFitRow(
      fill: 0,
      gap: 8,
      fillShare: .5,
      children: [words, trailing!],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      );
  }
}

/// A small head over what follows inside a window: a triangle if [isExpanded] says it can fold, a small note at its
/// end.
///
/// ```dart
/// RetroDesktopPartHead(Text('Next 12 hours'), subtitle: Text('sky, °C, rain %'), isExpanded: true)
/// ```
class RetroDesktopPartHead extends StatelessWidget {
  /// Creates a [RetroDesktopPartHead].
  const RetroDesktopPartHead(
    this.title, {
    super.key,
    this.style,
    this.subtitle,
    this.isExpanded,
  });

  /// The heading displayed above the content.
  final Widget title;

  /// Supporting text shown with the main content.
  final Widget? subtitle;

  /// Whether the part under the head is open: a triangle pointing down, or right when false; null draws none.
  final bool? isExpanded;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle` and `iconSize`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        RetroDesktopSpacing.s2,
        RetroDesktopSpacing.s2,
        RetroDesktopSpacing.s4,
        RetroDesktopSpacing.s8,
      ),
      child: RetroDesktopFitRow(
        fill: 0,
        gap: 8,
        fillShare: .5,
        children: [
          Row(
            children: [
              if (isExpanded != null) ...[
                RetroDesktopTriangleMark(
                  isExpanded!
                      ? AxisDirection.down
                      : (rtl ? AxisDirection.left : AxisDirection.right),
                ),
                const SizedBox(width: RetroDesktopSpacing.s8),
              ],
              Expanded(
                child: RetroDesktopSlotText(
                  title,
                  style: t.textTheme.pixel(18, 18),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (subtitle != null)
            RetroDesktopSlotText(
              subtitle!,
              style: t.textTheme.caption.copyWith(color: t.colors.textTertiary),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<RetroDesktopStyle>(
        'style',
        style,
        defaultValue: null,
      ),
    );
    properties
      ..add(StringProperty('title', retroDesktopPlainText(title)))
      ..add(
        StringProperty(
          'subtitle',
          retroDesktopPlainText(subtitle),
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('isExpanded', isExpanded, defaultValue: null),
      );
  }
}

/// A small label over a value or a field.
///
/// ```dart
/// RetroDesktopLabel('Notebook')
/// ```
class RetroDesktopLabel extends StatelessWidget {
  /// Creates a [RetroDesktopLabel].
  const RetroDesktopLabel(this.text, {super.key});

  /// The text displayed by this part.
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: RetroDesktopTheme.of(context).textTheme.caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// Whose it is: two letters on a small chip in the text colour, at the menu bar's end or a row's start.
///
/// ```dart
/// RetroDesktopMonogram('AC')
/// ```
class RetroDesktopMonogram extends StatelessWidget {
  /// Creates a [RetroDesktopMonogram].
  const RetroDesktopMonogram(this.initials, {super.key, this.style});

  /// The letters displayed when an image is unavailable.
  final String initials;

  /// {@macro retro_desktop.style}
  ///
  /// Reads only `fill`, `foreground`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize` and `textStyle`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    T? slot<T>(WidgetStateProperty<T?>? Function(RetroDesktopStyle) get) =>
        RetroDesktopStyle.first([style, t.avatarTheme], get, const {});
    final text = t.textTheme
        .pixel(15, 15, color: t.colors.paper)
        .merge(slot((s) => s.textStyle))
        .copyWith(color: slot((s) => s.foregroundColor));
    final factor =
        (MediaQuery.textScalerOf(context).scale(text.fontSize ?? 15) / 15)
            .clamp(1.0, double.infinity);
    final minimum = slot((s) => s.minimumSize) ?? Size.zero;
    final width = (26 * factor).clamp(minimum.width, double.infinity);
    final height = (19 * factor).clamp(minimum.height, double.infinity);
    return retroDesktopOwnSize(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: slot((s) => s.backgroundColor) ?? t.colors.text,
          shape: t.shapes
              .styled(
                slot((s) => s.shape),
                t.shapes.full,
                radius: slot((s) => s.borderRadius),
                corners: slot((s) => s.corners),
                textDirection: Directionality.of(context),
              )
              .copyWith(side: slot((s) => s.side) ?? BorderSide.none),
        ),
        child: Center(
          child: Padding(
            padding: slot((s) => s.padding) ?? EdgeInsets.zero,
            child: Text(initials, style: text, maxLines: 1, softWrap: false),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('initials', initials))
      ..add(
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
