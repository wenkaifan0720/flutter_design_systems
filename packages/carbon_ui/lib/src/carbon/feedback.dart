/// Tags and progress bars.
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/caret.dart';
import 'parts/spring.dart';
import 'parts/styled.dart';
import 'icons.dart';
import 'layer.dart';
import 'parts/words.dart';
import 'theme.dart';

/// What something means: a fact, good news, a warning or an error. It gives a tag, a banner or a toast its colour.
///
/// {@category Feedback}
enum CarbonTone {
  /// A plain fact.
  neutral,

  /// Something to know.
  info,

  /// Something went well.
  success,

  /// Something needs attention.
  warning,

  /// Something is wrong.
  danger,
}

/// The colours of a [CarbonTag], by Carbon's own names. They follow light and dark mode.
///
/// {@category Feedback}
enum CarbonTagType {
  /// Red, such as for errors.
  red,

  /// Magenta.
  magenta,

  /// Purple, such as for a priority.
  purple,

  /// Blue, such as for information.
  blue,

  /// Cyan.
  cyan,

  /// Teal.
  teal,

  /// Green, such as for something approved.
  green,

  /// Grey, for something neutral.
  gray,

  /// A cool grey.
  coolGray,

  /// A warm grey.
  warmGray,

  /// Dark in light mode, and light in dark mode.
  highContrast,

  /// The colour of the page, with a border.
  outline,
}

/// The sizes of a [CarbonTag].
///
/// {@category Feedback}
enum CarbonTagSize {
  /// 18 high.
  sm,

  /// 24 high, the default.
  md,

  /// 32 high.
  lg,
}

/// The colours of a tag.
typedef _CarbonTagInk = ({Color fill, Color ink, Color hover, Color? line});

/// The colours of a tag of [type].
_CarbonTagInk _carbonTagInk(CarbonColors c, CarbonTagType type) =>
    switch (type) {
      CarbonTagType.red => (
        fill: c.tagBackgroundRed,
        ink: c.tagColorRed,
        hover: c.tagHoverRed,
        line: null,
      ),
      CarbonTagType.magenta => (
        fill: c.tagBackgroundMagenta,
        ink: c.tagColorMagenta,
        hover: c.tagHoverMagenta,
        line: null,
      ),
      CarbonTagType.purple => (
        fill: c.tagBackgroundPurple,
        ink: c.tagColorPurple,
        hover: c.tagHoverPurple,
        line: null,
      ),
      CarbonTagType.blue => (
        fill: c.tagBackgroundBlue,
        ink: c.tagColorBlue,
        hover: c.tagHoverBlue,
        line: null,
      ),
      CarbonTagType.cyan => (
        fill: c.tagBackgroundCyan,
        ink: c.tagColorCyan,
        hover: c.tagHoverCyan,
        line: null,
      ),
      CarbonTagType.teal => (
        fill: c.tagBackgroundTeal,
        ink: c.tagColorTeal,
        hover: c.tagHoverTeal,
        line: null,
      ),
      CarbonTagType.green => (
        fill: c.tagBackgroundGreen,
        ink: c.tagColorGreen,
        hover: c.tagHoverGreen,
        line: null,
      ),
      CarbonTagType.gray => (
        fill: c.tagBackgroundGray,
        ink: c.tagColorGray,
        hover: c.tagHoverGray,
        line: null,
      ),
      CarbonTagType.coolGray => (
        fill: c.tagBackgroundCoolGray,
        ink: c.tagColorCoolGray,
        hover: c.tagHoverCoolGray,
        line: null,
      ),
      CarbonTagType.warmGray => (
        fill: c.tagBackgroundWarmGray,
        ink: c.tagColorWarmGray,
        hover: c.tagHoverWarmGray,
        line: null,
      ),
      CarbonTagType.highContrast => (
        fill: c.backgroundInverse,
        ink: c.textInverse,
        hover: c.backgroundInverseHover,
        line: null,
      ),
      CarbonTagType.outline => (
        fill: c.background,
        ink: c.textPrimary,
        hover: c.layerHover01,
        line: c.backgroundInverse,
      ),
    };

/// The height of a tag of [size].
double _carbonTagHeight(CarbonTagSize size) => switch (size) {
  CarbonTagSize.sm => 18,
  CarbonTagSize.md => 24,
  CarbonTagSize.lg => 32,
};

/// A small label that says something about what it stands beside, such as a status. With [onClose] it has a button that
/// removes it.
///
/// [type] sets the colour; without it [tone] does. A tag gets no wider than 208: a longer text is cut, and pressing it
/// or moving the focus to it shows all of it.
///
/// ```dart
/// const CarbonTag(label: Text('Reading'), tone: CarbonTone.info)
/// ```
///
/// {@category Feedback}
class CarbonTag extends StatelessWidget {
  /// A tag labelled [label].
  const CarbonTag({
    super.key,
    required this.label,
    this.tone = CarbonTone.neutral,
    this.type,
    this.size = CarbonTagSize.md,
    this.icon,
    this.onClose,
    this.closeSemanticLabel = 'Dismiss',
    this.enabled = true,
    this.semanticLabel,
    this.style,
  });

  /// Its label, usually a [Text], on one line.
  final Widget label;

  /// The name for a screen reader; null uses the text of [label].
  final String? semanticLabel;

  /// What it means, which gives it its colour when there is no [type].
  final CarbonTone tone;

  /// Its colour; null uses the one of [tone].
  final CarbonTagType? type;

  /// Its size.
  final CarbonTagSize size;

  /// An icon before the label.
  final IconData? icon;

  /// Called by its close button; null for a tag without one.
  final VoidCallback? onClose;

  /// What a screen reader calls the close button, before the label: "Dismiss Design". "Dismiss" is translated by
  /// itself; a word of your own isn't.
  final String closeSemanticLabel;

  /// Whether it is enabled. Its close button can't be pressed when it isn't.
  final bool enabled;

  /// Its style, over [CarbonThemeData.tagStyle].
  ///
  /// Doesn't use `overlayColor`. Also uses `backgroundBuilder` and `foregroundBuilder`.
  final CarbonStyle? style;

  /// The colour of a [tone].
  static CarbonTagType typeOf(CarbonTone tone) => switch (tone) {
    CarbonTone.neutral => CarbonTagType.gray,
    CarbonTone.info => CarbonTagType.blue,
    CarbonTone.success => CarbonTagType.green,
    CarbonTone.warning => CarbonTagType.purple,
    CarbonTone.danger => CarbonTagType.red,
  };

  // The close key's name: [closeSemanticLabel] and the tag's words; in another
  // language, left at Dismiss, ui_core's word and the tag's words as a list.
  String _closeLabel(BuildContext context, String? said) {
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    if (closeSemanticLabel != 'Dismiss' || (language ?? 'en') == 'en') {
      return '$closeSemanticLabel $said';
    }
    final words = RawWidgetsLocalizations.of(context);
    return [
      words.modalBarrierDismissLabel,
      if (said != null && said.isNotEmpty) said,
    ].join(words.listSeparator);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final off = !enabled;
    final layered = RawStyleOf(
      [style, theme.tagStyle],
      {if (off) WidgetState.disabled},
    );
    final ink = _carbonTagInk(c, type ?? typeOf(tone));
    final level = CarbonLayer.levelOf(context);
    final words = layered.foregroundColor ?? (off ? c.textDisabled : ink.ink);
    final height = _carbonTagHeight(size);
    final large = size == CarbonTagSize.lg;
    final close = onClose;
    final said = carbonTextOf(label);
    final start = icon != null
        ? (large ? CarbonSpacing.spacing03 : CarbonSpacing.spacing02)
        : (large ? CarbonSpacing.spacing04 : CarbonSpacing.spacing03);
    final end = close != null
        ? 0.0
        : (large ? CarbonSpacing.spacing04 : CarbonSpacing.spacing03);
    final box = Size(64, height);
    final pill = BorderRadius.circular(height / 2 < 16 ? height / 2 : 16);
    final frame = carbonStyledDecoration(
      theme,
      layered,
      CarbonDecoration(
        fill: off ? c.layerAt(level + 1) : ink.fill,
        edge: off ? null : ink.line,
        radii: pill,
      ),
      size: box,
    );
    final body = ConstrainedBox(
      constraints: carbonConstraints(
        layered,
        minHeight: height,
        minWidth: 32,
        maxWidth: carbonRem(context, 208),
      ),
      child: carbonLayers(
        layered,
        const {},
        CarbonFrame(
          decoration: frame,
          child: Padding(
            padding: carbonPadding(
              layered,
              context,
              EdgeInsetsDirectional.only(start: start, end: end),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: layered.iconSize ?? 16,
                    color: layered.iconColor ?? words,
                  ),
                  const SizedBox(width: CarbonSpacing.spacing02),
                ],
                Flexible(
                  child: _TagWords(
                    said: close == null && !off ? said : null,
                    words: carbonText(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.label01
                          .merge(layered.textStyle)
                          .copyWith(color: words),
                    ),
                  ),
                ),
                if (close != null) ...[
                  SizedBox(width: size == CarbonTagSize.sm ? 5 : 2),
                  _TagClose(
                    size: height,
                    hover: ink.hover,
                    color: off ? c.iconDisabled : words,
                    focus: type == CarbonTagType.highContrast
                        ? c.focusInverse
                        : c.focus,
                    semanticLabel: _closeLabel(context, said),
                    onPressed: off ? null : close,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: semanticLabel ?? said,
      child: close == null ? ExcludeSemantics(child: body) : body,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', carbonTextOf(label)))
      ..add(EnumProperty<CarbonTone>('tone', tone))
      ..add(EnumProperty<CarbonTagType>('type', type, defaultValue: null))
      ..add(EnumProperty<CarbonTagSize>('size', size));
  }
}

// Carbon's `.cds--tag__close-icon`: a round key as high as its tag, the
// close glyph (16) in the tag's words' colour, washed in the tag's hover
// colour under a pointer and ringed 1 px inside in `focus` on the keyboard.
class _TagClose extends StatelessWidget {
  const _TagClose({
    required this.size,
    required this.hover,
    required this.color,
    required this.focus,
    required this.semanticLabel,
    required this.onPressed,
  });

  final double size;
  final Color hover;
  final Color color;
  final Color focus;
  final String semanticLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    semanticLabel: semanticLabel,
    excludeSemantics: true,
    mouseCursor: carbonCursor(const []),
    builder: (context, states, _) {
      final lit =
          states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.pressed);
      final ringed = states.contains(WidgetState.focused);
      return RawTapTargetPadding(
        child: Container(
          width: size,
          height: size,
          decoration: ShapeDecoration(
            shape: CircleBorder(
              side: ringed ? BorderSide(color: focus) : BorderSide.none,
            ),
            color: lit && onPressed != null ? hover : null,
          ),
          alignment: Alignment.center,
          child: Icon(CarbonIcons.close, size: 16, color: color),
        ),
      );
    },
  );
}

/// A bar that shows how much of a task is done.
///
/// For how much of something is used, such as storage, use a [CarbonMeter]; while it isn't known how much is done, a
/// [CarbonSpinner].
///
/// ```dart
/// CarbonProgressBar(value: 0.62, label: 'Uploading', semanticLabel: 'Pages read')
/// ```
///
/// {@category Feedback}
class CarbonProgressBar extends StatelessWidget {
  /// A bar at [value].
  const CarbonProgressBar({
    super.key,
    required this.value,
    this.label,
    this.helperText,
    this.small = false,
    this.semanticLabel,
    this.color,
    this.style,
  });

  /// How much is done, from 0 to 1.
  final double value;

  /// The label above it.
  final String? label;

  /// The help text under it.
  final String? helperText;

  /// Whether it is 4 high instead of 8.
  final bool small;

  /// The name for a screen reader; null uses [label].
  final String? semanticLabel;

  /// The colour of the filled length; null uses the style's `foregroundColor`, or the accent colour.
  final Color? color;

  /// Its style, over [CarbonThemeData.progressStyle]. `foregroundColor` is the filled length.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `motion`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final v = value.clamp(0.0, 1.0);
    final layered = RawStyleOf([style, theme.progressStyle], const {});
    final side = layered.side;
    final level = CarbonLayer.levelOf(context);
    final track = carbonSized(
      layered,
      SizedBox(
        height: layered.fixedSize?.height ?? (small ? 4 : 8),
        width: double.infinity,
        child: CarbonSpringValue(
          value: v,
          spring: carbonSpring(layered) ?? CarbonMotion.of(context).stateSpring,
          builder: (context, t, _) => CustomPaint(
            painter: _BarPainter(
              t: t.clamp(0.0, 1.0),
              track: layered.backgroundColor ?? c.borderSubtleAt(level),
              line: side?.style == BorderStyle.none
                  ? null
                  : side?.color ?? layered.sideColor,
              ink: color ?? layered.foregroundColor ?? c.interactive,
              rtl: Directionality.of(context) == TextDirection.rtl,
            ),
          ),
        ),
      ),
    );
    return RawProgressSemantics(
      semanticLabel: semanticLabel ?? label,
      value: v,
      child: label == null && helperText == null
          ? track
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null) ...[
                  ExcludeSemantics(
                    child: Text(
                      label!,
                      style: theme.textTheme.bodyCompact01.copyWith(
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: CarbonSpacing.spacing03),
                ],
                track,
                if (helperText != null) ...[
                  const SizedBox(height: CarbonSpacing.spacing03),
                  Text(
                    helperText!,
                    style: theme.textTheme.helperText01.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('value', value));
  }
}

class _BarPainter extends CustomPainter {
  const _BarPainter({
    required this.t,
    required this.track,
    required this.line,
    required this.ink,
    required this.rtl,
  });

  final double t;
  final Color track;
  final Color? line;
  final Color ink;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = track);
    if (t > 0) {
      final w = size.width * t;
      canvas.drawRect(
        rtl
            ? Rect.fromLTWH(size.width - w, 0, w, size.height)
            : Rect.fromLTWH(0, 0, w, size.height),
        Paint()..color = ink,
      );
    }
    if (line case final frame?) {
      canvas.drawRect(
        rect.deflate(0.5),
        Paint()
          ..color = frame
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) =>
      old.t != t ||
      old.track != track ||
      old.line != line ||
      old.ink != ink ||
      old.rtl != rtl;
}

// Carbon's definition tooltip on a read-only tag whose words don't fit
// (Carbon React wraps a truncated tag's label in a DefinitionTooltip): the
// words become a tab stop with Carbon's 1 px focus border round them
// (`focus-outline('border')`), and keyboard focus or a press shows them
// whole under the words on Carbon's high-contrast plane; Escape, a press
// elsewhere or the focus leaving closes it. No hover: Carbon's opens on
// focus and press only. A screen reader hears the whole words from the tag.
class _TagWords extends StatefulWidget {
  const _TagWords({required this.words, required this.said});

  final Widget words;

  // The whole words, or null for a tag that shows none (one with a close
  // key, a disabled one, or words that are not plain text).
  final String? said;

  @override
  State<_TagWords> createState() => _TagWordsState();
}

class _TagWordsState extends State<_TagWords> {
  bool _cut = false;
  bool _focused = false;
  final MenuController _note = MenuController();

  void _cutChanged(bool cut) {
    if (!mounted || cut == _cut) return;
    if (!cut && _note.isOpen) _note.close();
    setState(() => _cut = cut);
  }

  // Opens on the focus coming, closes on it leaving; a press between
  // toggles it.
  void _statesChanged(Set<WidgetState> states) {
    final focused = states.contains(WidgetState.focused);
    if (focused == _focused) return;
    _focused = focused;
    if (!_cut) return;
    if (focused && !_note.isOpen) {
      _note.open();
    } else if (!focused && _note.isOpen) {
      _note.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final watched = _CutWatch(onChanged: _cutChanged, child: widget.words);
    final said = widget.said;
    if (said == null) return watched;
    return RawPopover(
      controller: _note,
      focusOnOpen: false,
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.below,
        align: RawPopoverAlign.center,
        // The caret's tip 4 under the words, as Carbon's.
        gap: CarbonSpacing.spacing02,
        margin: CarbonSpacing.spacing03,
        matchAnchorWidth: false,
      ),
      anchorBuilder: (context, anchor) => RawButton(
        onPressed: _cut ? anchor.toggle : null,
        mouseCursor: _cut ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onStatesChanged: _statesChanged,
        excludeSemantics: true,
        builder: (context, states, child) => CarbonFocusBorder(
          shown: _cut && states.contains(WidgetState.focused),
          width: 1,
          child: child!,
        ),
        child: watched,
      ),
      overlayBuilder: (context, info) => ExcludeSemantics(
        child: FadeTransition(
          opacity: info.animation,
          child: _DefinitionNote(words: said, info: info),
        ),
      ),
    );
  }
}

// Tells [onChanged], after the frame, whether [child]'s words run past the
// width they were given (and so end in an ellipsis).
class _CutWatch extends SingleChildRenderObjectWidget {
  const _CutWatch({required this.onChanged, required super.child});

  final ValueChanged<bool> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCutWatch(onChanged);

  @override
  void updateRenderObject(BuildContext context, _RenderCutWatch renderObject) =>
      renderObject.onChanged = onChanged;
}

class _RenderCutWatch extends RenderProxyBox {
  _RenderCutWatch(this.onChanged);

  ValueChanged<bool> onChanged;
  bool? _told;

  @override
  void performLayout() {
    super.performLayout();
    final child = this.child;
    if (child == null) return;
    final cut =
        constraints.hasBoundedWidth &&
        child.getMaxIntrinsicWidth(double.infinity) >
            constraints.maxWidth + 0.5;
    if (cut == _told) return;
    _told = cut;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(cut));
  }
}

// Carbon's high-contrast definition note (`.cds--popover--high-contrast`):
// `background-inverse` with `text-inverse` words in body-01, 8 over and
// under and 16 either side, 176 wide at most, 2 px corners, and a 12 by 6
// caret pointing at the words.
class _DefinitionNote extends StatelessWidget {
  const _DefinitionNote({required this.words, required this.info});

  final String words;
  final RawPopoverInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final note = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: carbonRem(context, 176)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.backgroundInverse,
          borderRadius: const BorderRadius.all(Radius.circular(2)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: CarbonSpacing.spacing05,
            vertical: CarbonSpacing.spacing03,
          ),
          child: Text(
            words,
            style: theme.textTheme.body01.copyWith(color: c.textInverse),
          ),
        ),
      ),
    );
    return CarbonCaret.of(info, color: c.backgroundInverse, child: note);
  }
}
