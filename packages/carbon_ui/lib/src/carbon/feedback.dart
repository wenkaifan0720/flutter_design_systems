/// Carbon's status: tags (a small flat plane of words in its tone, a pip
/// in its tone's shape before them) and a progress bar (a thin track filled
/// with the accent up to its value).
library;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'parts/spring.dart';
import 'parts/styled.dart';
import 'icons.dart';
import 'layer.dart';
import 'parts/words.dart';
import 'theme.dart';

/// What a [CarbonTag] says about its thing. Each tone has its own pip, so
/// it never rests on colour alone: success a filled dot, info a ring,
/// warning a filled square, danger a hollow square, neutral a dash.
///
/// {@category Feedback}
enum CarbonTone {
  /// A plain fact.
  neutral,

  /// Something to know.
  info,

  /// Done, well.
  success,

  /// Needs a look.
  warning,

  /// Wrong, or lost.
  danger,
}

/// Carbon's tag colours (`Tag`'s `type`), each from `@carbon/themes`'
/// tag tokens (`tag-background-*`, `tag-color-*`, `tag-hover-*`).
///
/// {@category Feedback}
enum CarbonTagType {
  /// `red`: errors, critical or urgent things.
  red,

  /// `magenta`.
  magenta,

  /// `purple`: special status, priority.
  purple,

  /// `blue`: information.
  blue,

  /// `cyan`.
  cyan,

  /// `teal`.
  teal,

  /// `green`: success, approved, active.
  green,

  /// `gray`: Carbon's default; neutral.
  gray,

  /// `cool-gray`.
  coolGray,

  /// `warm-gray`.
  warmGray,

  /// `high-contrast`: `background-inverse` with `text-inverse`.
  highContrast,

  /// `outline`: the page's background ringed in `background-inverse`.
  outline,
}

/// Carbon's tag sizes: `sm` 18, `md` 24 (the default), `lg` 32.
///
/// {@category Feedback}
enum CarbonTagSize {
  /// 18 high.
  sm,

  /// 24 high.
  md,

  /// 32 high.
  lg,
}

/// A tag's colours: its plane, words, plane under a pointer and frame.
typedef _CarbonTagInk = ({Color fill, Color ink, Color hover, Color? line});

/// The colours Carbon gives a tag of [type] in [c].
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

/// A tag's height for [size]: Carbon's 18, 24, 32.
double _carbonTagHeight(CarbonTagSize size) => switch (size) {
  CarbonTagSize.sm => 18,
  CarbonTagSize.md => 24,
  CarbonTagSize.lg => 32,
};

/// Carbon's tag (`Tag`, `DismissibleTag`): words in `label-01` on a
/// 16-round pill in its [type]'s colours, 8 in from its ends (12 at `lg`),
/// at most 208 wide, the text cut with an ellipsis. Words that are cut
/// show whole as Carbon's definition tooltip does: the tag's words become
/// a tab stop, and keyboard focus or a press shows them under the tag on
/// the high-contrast plane until Escape, a press elsewhere or the focus
/// leaving. An [icon] (16) stands
/// 4 before the text. With [onClose] it is Carbon's dismissible tag: a
/// round close key as high as the tag at its end, washed in the type's
/// hover colour under a pointer, ringed 1 px in `focus` on the keyboard.
///
/// [type] picks Carbon's colour; without it [tone] does: neutral `gray`,
/// info `blue`, success `green`, warning `purple`, danger `red`.
///
/// ```dart
/// const CarbonTag(label: Text('Reading'), tone: CarbonTone.info)
/// ```
///
/// {@category Feedback}
class CarbonTag extends StatelessWidget {
  /// A tag.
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

  /// Its text, in `label-01` on one line (a [Text] takes it).
  final Widget label;

  /// Its name to a screen reader; null: [label]'s words.
  final String? semanticLabel;

  /// What it says about its thing, when no [type] is given.
  final CarbonTone tone;

  /// Carbon's colour; null: from [tone].
  final CarbonTagType? type;

  /// Carbon's size.
  final CarbonTagSize size;

  /// A 16 glyph before the text (Carbon's `renderIcon`).
  final IconData? icon;

  /// Called by the close key; null: no close key.
  final VoidCallback? onClose;

  /// The close key's name to a screen reader, before the tag's words
  /// (Dismiss Design). Left at Dismiss, another language hears ui_core's word
  /// for it, the tag's words after it (Schließen, Design in German).
  final String closeSemanticLabel;

  /// Whether it is on; off, it is `layer` with `text-disabled`.
  final bool enabled;

  /// Overrides, over [CarbonThemeData.tagStyle]: its plane
  /// ([RawStyle.backgroundColor]), a frame ([RawStyle.side], else [RawStyle.sideColor]),
  /// its outline ([RawStyle.shape], [RawStyle.borderRadius] or
  /// [RawStyle.corners]), [RawStyle.shadows], its text
  /// ([RawStyle.foregroundColor], [RawStyle.textStyle]), its glyph
  /// ([RawStyle.iconColor], [RawStyle.iconSize]), the space inside
  /// ([RawStyle.padding]), its size ([RawStyle.minimumSize],
  /// [RawStyle.maximumSize], [RawStyle.fixedSize]) and what stands under
  /// and over it ([RawStyle.backgroundBuilder],
  /// [RawStyle.foregroundBuilder]).
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CarbonStyle? style;

  /// The Carbon colour a [tone] stands for.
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
        maxWidth: 208,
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

/// Carbon's progress bar (`ProgressBar`): an optional [label] in
/// `body-compact-01` 8 over an 8-high track in `border-subtle` (4 with
/// [small]), filled with `interactive` from its start up to [value], 0 to
/// 1, and an optional [helperText] in `helper-text-01` 8 under it.
///
/// ```dart
/// CarbonProgressBar(value: 0.62, label: 'Uploading', semanticLabel: 'Pages read')
/// ```
///
/// {@category Feedback}
class CarbonProgressBar extends StatelessWidget {
  /// A progress bar at [value].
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

  /// How far, 0 to 1.
  final double value;

  /// Carbon's `label`, over the track.
  final String? label;

  /// Carbon's `helperText`, under it.
  final String? helperText;

  /// Carbon's `small` size: a 4-high track.
  final bool small;

  /// What it measures, for a screen reader; null: [label].
  final String? semanticLabel;

  /// The fill's colour; the style's [RawStyle.foregroundColor], else
  /// `interactive`, when null.
  final Color? color;

  /// Overrides, over [CarbonThemeData.progressStyle]: the track
  /// ([RawStyle.backgroundColor]), a frame ([RawStyle.side] colour, else
  /// [RawStyle.sideColor]), the fill's text colour ([RawStyle.foregroundColor]), the track's
  /// height and width ([RawStyle.fixedSize], [RawStyle.minimumSize],
  /// [RawStyle.maximumSize]) and the motion the fill grows on
  /// ([RawStyle.motion]).
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `minimumSize`,
  /// `maximumSize`, `fixedSize` and `motion`.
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
    return Semantics(
      label: semanticLabel ?? label,
      value: '${(v * 100).round()}%',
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
          child: _DefinitionNote(
            words: said,
            below: info.side != RawPopoverSide.above,
          ),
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
  const _DefinitionNote({required this.words, required this.below});

  final String words;
  final bool below;

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    final c = theme.colors;
    final caret = CustomPaint(
      size: const Size(12, 6),
      painter: _CaretPainter(color: c.backgroundInverse, up: below),
    );
    final note = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 176),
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: below ? [caret, note] : [note, caret],
    );
  }
}

class _CaretPainter extends CustomPainter {
  const _CaretPainter({required this.color, required this.up});

  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final path = up
        ? (Path()
            ..moveTo(0, size.height)
            ..lineTo(size.width / 2, 0)
            ..lineTo(size.width, size.height))
        : (Path()
            ..moveTo(0, 0)
            ..lineTo(size.width / 2, size.height)
            ..lineTo(size.width, 0));
    canvas.drawPath(path..close(), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_CaretPainter old) => old.color != color || old.up != up;
}
