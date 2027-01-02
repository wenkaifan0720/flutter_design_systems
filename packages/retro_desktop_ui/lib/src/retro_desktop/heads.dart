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

/// A text that shows what is between two asterisks in italics.
///
/// ```dart
/// RetroDesktopText('Read *The Lamp Room*, ch. 3 to 4', style: t.textTheme.row)
/// ```
class RetroDesktopText extends StatelessWidget {
  /// A text that says [text].
  const RetroDesktopText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : assert(maxLines == null || maxLines > 0);

  /// The text.
  final String text;

  /// The style of the text.
  final TextStyle style;

  /// How it is aligned.
  final TextAlign? textAlign;

  /// The greatest number of lines; null for no limit.
  final int? maxLines;

  /// What happens to text that doesn't fit.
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

/// A small line above a title, such as a date.
///
/// ```dart
/// RetroDesktopEyebrow('Good morning · 09:20')
/// ```
class RetroDesktopEyebrow extends StatelessWidget {
  /// A line that says [text].
  const RetroDesktopEyebrow(this.text, {super.key});

  /// The text.
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = retroDesktopThemeHere(context);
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

/// A large title inside a window, one in each window at most.
///
/// ```dart
/// RetroDesktopHeadline('4 left today')
/// ```
class RetroDesktopHeadline extends StatelessWidget {
  /// A title that says [text].
  const RetroDesktopHeadline(this.text, {super.key});

  /// The text.
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: retroDesktopThemeHere(context).textTheme.head);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// A title inside a window, with an optional line below it.
///
/// ```dart
/// RetroDesktopSectionHeader(Text('Storage and sync'), subtitle: Text('All changes saved'), trailing: RetroDesktopButton(Text('Manage'), size: RetroDesktopButtonSize.small))
/// ```
class RetroDesktopSectionHeader extends StatelessWidget {
  /// A title that says [title].
  const RetroDesktopSectionHeader(
    this.title, {
    super.key,
    this.style,
    this.subtitle,
    this.trailing,
    this.leading,
  });

  /// The title.
  final Widget title;

  /// The text below the title.
  final Widget? subtitle;

  /// What is at the end, such as a button.
  final Widget? trailing;

  /// What is before the title, about 40 wide and high, such as a `RetroDesktopDeskArt`.
  final Widget? leading;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopHeading(
    title,
    retroDesktopPartStyled(
      context,
      component: const RetroDesktopStyle(),
      style: style,
      child: _bare(context),
    ),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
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

/// A small title inside a window, with an optional note at its end.
///
/// ```dart
/// RetroDesktopPartHead(Text('Next 12 hours'), subtitle: Text('sky, °C, rain %'), isExpanded: true)
/// ```
class RetroDesktopPartHead extends StatelessWidget {
  /// A title that says [title].
  const RetroDesktopPartHead(
    this.title, {
    super.key,
    this.style,
    this.subtitle,
    this.isExpanded,
  });

  /// The title.
  final Widget title;

  /// The note at the end.
  final Widget? subtitle;

  /// Whether the triangle before it shows that what follows is open; null shows no triangle.
  final bool? isExpanded;

  /// {@macro retro_desktop.style}
  ///
  /// Doesn't use `sideColor`, `overlayColor`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final RetroDesktopStyle? style;
  @override
  Widget build(BuildContext context) => retroDesktopPartStyled(
    context,
    component: const RetroDesktopStyle(),
    style: style,
    child: _bare(context),
  );

  Widget _bare(BuildContext context) {
    final t = retroDesktopThemeHere(context);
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

/// A small label above a value or a field.
///
/// ```dart
/// RetroDesktopLabel('Notebook')
/// ```
class RetroDesktopLabel extends StatelessWidget {
  /// A label that says [text].
  const RetroDesktopLabel(this.text, {super.key});

  /// The text.
  final String text;
  @override
  Widget build(BuildContext context) =>
      Text(text, style: retroDesktopThemeHere(context).textTheme.caption);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('text', text));
  }
}

/// The initials of a person on a small label, such as at the end of the menu bar.
///
/// For a round picture of a person, use a [RetroDesktopAvatar].
///
/// ```dart
/// RetroDesktopMonogram('AC')
/// ```
class RetroDesktopMonogram extends StatelessWidget {
  /// A label that says [initials].
  const RetroDesktopMonogram(this.initials, {super.key, this.style});

  /// The initials.
  final String initials;

  /// {@macro retro_desktop.style}
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
  /// `minimumSize` and `textStyle`.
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
