import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/button_ends.dart';
import '../../parts/cap_center.dart';
import '../../parts/corners.dart';
import '../../parts/end_glyph.dart';
import '../../parts/face.dart';
import '../../parts/pointer_wash.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';

/// How tall a [LedgerButton] stands, at [LedgerDensity.standard] (each
/// density step takes 4 off).
enum LedgerButtonSize {
  /// 32, its text 13: the small action at a section head's end or in a row.
  small,

  /// 40, its text 14: actions side by side under a slip.
  medium,

  /// 48, its text 15: a page's or a sheet's action.
  large,
}

enum _Face { ringed, filled, ink, text }

/// A round button: its [label] and an optional [icon] (before the text, or
/// after with [iconAfter]; a left or right chevron or arrow turns the other
/// way in a right-to-left page). [expand] stretches it across its space: its
/// column on a phone; from 600 up to 320 (`LedgerLayout.fieldMeasure`),
/// wider only for longer text, at the start of its slot; in a
/// [LedgerButtonRow], its share of the row.
///
/// - `LedgerButton(label)` is the ordinary action, ringed in the text colour (at
///   [LedgerButtonSize.small], ringed in the rule on the raised paper).
/// - `LedgerButton.filled` is the page's one action: the accent green printed
///   on the page, its text in the raised paper.
/// - `LedgerButton.ink` is a firm action on a raised surface (a sheet's or a
///   dialog's confirm): filled with the text colour.
/// - `LedgerButton.text` has no frame: its text alone.
///
/// [isDestructiveAction] draws any of them in the danger red. A null
/// [onPressed] disables it: written in pencil, not text colour (no fill, the light
/// rule round it, its text in the tertiary text colour). Held, the surface stays where
/// it is and its text colour deepens a shade, as a stamp pressed harder leaves
/// more ([LedgerImpression]); a ringed one's paper takes an overlay of the text colour,
/// and a frameless one's text takes the text colour underline. The touch target is
/// the minimum tap target (40 for a finger) at every size and density; what shrinks is
/// the drawn surface.
/// [semanticLabel] names it for a screen reader when its text says less
/// than the action ("Change category" for a Change).
///
/// ```dart
/// LedgerButton.filled(Text('Move money'), icon: Icon(LucideIcons.arrowRightLeft), onPressed: () {})
/// ```
///
/// ```dart
/// LedgerButton(Text('Add money'), size: LedgerButtonSize.medium, icon: Icon(LucideIcons.plus), onPressed: () {})
/// ```
///
/// ```dart
/// LedgerButton.ink(Text('Freeze card'), onPressed: () {})
/// ```
///
/// ```dart
/// LedgerButton.text(Text('View all'), onPressed: () {})
/// ```
class LedgerButton extends StatelessWidget {
  /// The ordinary action, ringed in the text colour.
  const LedgerButton(
    this.label, {
    required this.onPressed,
    this.icon,
    this.iconAfter = false,
    this.expand = false,
    this.isDestructiveAction = false,
    this.size = LedgerButtonSize.large,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _face = _Face.ringed;

  /// The page's one action, filled in the accent green.
  const LedgerButton.filled(
    this.label, {
    required this.onPressed,
    this.icon,
    this.iconAfter = false,
    this.expand = false,
    this.isDestructiveAction = false,
    this.size = LedgerButtonSize.large,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _face = _Face.filled;

  /// A firm action on a raised surface, filled with the text colour.
  const LedgerButton.ink(
    this.label, {
    required this.onPressed,
    this.icon,
    this.iconAfter = false,
    this.expand = false,
    this.isDestructiveAction = false,
    this.size = LedgerButtonSize.large,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _face = _Face.ink;

  /// An action with no frame: its text alone, in the text colour.
  const LedgerButton.text(
    this.label, {
    required this.onPressed,
    this.icon,
    this.iconAfter = false,
    this.expand = false,
    this.isDestructiveAction = false,
    this.size = LedgerButtonSize.large,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : _face = _Face.text;

  /// Its text.
  final Widget label;

  /// What a press does; null disables it.
  final VoidCallback? onPressed;

  /// A Lucide glyph beside the text.
  final Widget? icon;

  /// Whether the glyph follows the text.
  final bool iconAfter;

  /// Whether it fills its space's width.
  final bool expand;

  /// Whether the action destroys or removes something: drawn in the danger
  /// red.
  final bool isDestructiveAction;

  /// How tall it stands.
  final LedgerButtonSize size;

  /// The spoken name; null speaks the [label].
  final String? semanticLabel;

  /// Its focus node, which the caller disposes; null keeps its own.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// This button's look, over its kind's component theme
  /// (`components.filledButton`, `.inkButton` or `.textButton`) and under
  /// that the shared `components.button`, which reaches every kind.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  final _Face _face;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('label', label))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ledgerSlotProperty('icon', icon, defaultValue: null))
      ..add(FlagProperty('iconAfter', value: iconAfter, ifTrue: 'iconAfter'))
      ..add(FlagProperty('expand', value: expand, ifTrue: 'expand'))
      ..add(
        FlagProperty(
          'isDestructiveAction',
          value: isDestructiveAction,
          ifTrue: 'isDestructiveAction',
        ),
      )
      ..add(EnumProperty<LedgerButtonSize>('size', size))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final live = onPressed != null;
    final danger = isDestructiveAction;
    final small = size == LedgerButtonSize.small;
    // Disabled, an act is written in pencil, not ink: no fill, the light
    // rule round it and its words in the third ink; a frameless one keeps
    // only the words.
    final (Color? fill, Color ink, Color? ring) = switch (_face) {
      _ when !live => (
        null,
        t.textTertiary,
        _face == _Face.text ? null : t.border,
      ),
      _Face.filled => (
        danger ? t.danger : t.accent,
        danger ? t.onDanger : t.onAccent,
        null,
      ),
      _Face.ink => (
        danger ? t.danger : t.surfaceInverse,
        danger ? t.onDanger : t.textInverse,
        null,
      ),
      // A destructive act's words on the paper in the vermilion as words
      // (`over`, 4.5:1 there); its ring in the vermilion itself.
      _Face.ringed when small => (
        t.surface,
        danger ? t.over : t.textPrimary,
        danger ? t.danger : t.border,
      ),
      _Face.ringed => (
        null,
        danger ? t.over : t.textPrimary,
        danger ? t.danger : t.borderStrong,
      ),
      _Face.text => (null, danger ? t.over : t.textPrimary, null),
    };
    final (
      double base,
      double pad,
      double glyphSize,
      double gap,
    ) = switch (size) {
      LedgerButtonSize.small => (
        LedgerChromeMetrics.quietButton,
        LedgerChromeMetrics.quietPad,
        LedgerChromeMetrics.quietGlyph,
        LedgerChromeMetrics.quietGap,
      ),
      LedgerButtonSize.medium => (
        _mediumHeight,
        _mediumPad,
        LedgerChromeMetrics.buttonGlyph,
        LedgerChromeMetrics.buttonGap,
      ),
      LedgerButtonSize.large => (
        LedgerChromeMetrics.button,
        LedgerChromeMetrics.buttonPad,
        LedgerChromeMetrics.buttonGlyph,
        LedgerChromeMetrics.buttonGap,
      ),
    };
    final themed = switch (_face) {
      _Face.ringed => t.components.button,
      _Face.filled => t.components.filledButton,
      _Face.ink => t.components.inkButton,
      _Face.text => t.components.textButton,
    };
    final lettering = switch (size) {
      LedgerButtonSize.small => t.buttonSmall.colored(ink),
      LedgerButtonSize.medium => t.button.sized(_mediumWords).colored(ink),
      LedgerButtonSize.large => t.button.colored(ink),
    }.copyWith(leadingDistribution: TextLeadingDistribution.even);
    final height = t.density.height(base, least: _floor);
    // From 600 a button keeps to its words; one that [expand]s fills its
    // room up to the measure (320), wider only for longer words, at the
    // start of its slot: never a banner across a wide column.
    // In a row of acts ([LedgerButtonRow]) the row gives each its share,
    // up to the measure each: a button there fills its share.
    final inRow = LedgerButtonEnds.of(context) != null;
    final measured = LedgerLayout.keepsMeasure(context) && !inRow;
    final ends = _face == _Face.text
        ? _textPad
        : small
        ? pad
        : LedgerButtonEnds.of(context) ?? pad;
    // Ledger's themes give the primary act no drop (ink casts none); an
    // app that gives it one sees it go while the act is held.
    final shadow = _face == _Face.filled && live && !danger
        ? t.primaryShadow
        : null;
    final frameless = _face == _Face.text;
    // At a large text size a label too long for its line wraps whole and
    // the face grows taller (its height the least it stands), never cut.
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    // Held, [LedgerPressable] deepens the face's ink in place and washes
    // its bare paper; a frameless act's words keep the ink underline. Every
    // change of fill, rim and ink moves in Ledger's one motion
    // ([LedgerSurface]).
    final face = Builder(
      builder: (context) {
        final states = LedgerPressStates.of(context);
        final held = states.contains(WidgetState.pressed);
        final hovered = !held && states.contains(WidgetState.hovered);
        // The kind's part theme over the shared one (PLAN §6): an app's
        // `button` reaches every kind, a kind's own wins where it speaks.
        final so = LedgerStyleOf(
          [style, themed, if (_face != _Face.ringed) t.components.button],
          {...states, if (!live) WidgetState.disabled},
        );
        final least = so.minimumSize;
        final tall = ledgerGrownHeight(
          context,
          math.max(height, least?.height ?? 0),
        );
        final room = so.padding(Directionality.of(context));
        // Under a pointer the act answers before it is pressed, in its own
        // ground ([LedgerOwnPointerAnswer]): a fill lifts a tenth toward its
        // own words (a press sinks it toward the ink), a ring's paper takes
        // the pointer's wash, as deep as any other surface's
        // ([LedgerPointerWash.depth]).
        final Color? hoveredFill = fill != null
            ? Color.lerp(fill, ink, _hoverLift)
            : ring != null
            ? t.textPrimary.withValues(alpha: LedgerPointerWash.depth)
            : null;
        // Held, a ring's paper keeps a wash under the impression: the
        // pointer's where a pointer is over it, so a press shows past the
        // hover as far as it shows on a touch screen, where the wash is a
        // quarter of a press's.
        final Color? heldWash = ring != null
            ? t.textPrimary.withValues(
                alpha: states.contains(WidgetState.hovered)
                    ? LedgerPointerWash.depth
                    : _impression / 4,
              )
            : null;
        // Held, a filled face's fill sinks a quarter of the way into the
        // page's ink, and [LedgerImpression] deepens it with the rest of its
        // marks. A fill already in the ink (an ink key) goes deeper still,
        // away from the paper: darker by day, lighter by night. Either way a
        // press shows past the hover, with no pointer at all. A ringed face
        // keeps a wash of its paper under the press's impression, which
        // takes its marks and its paper a step deeper than the pointer did.
        final Color? pressedFill = fill == null
            ? heldWash
            : RawPalette.contrastRatio(fill, t.textPrimary) < _inkKeyContrast
            ? Color.lerp(
                fill,
                fill.computeLuminance() < t.surface.computeLuminance()
                    ? const Color(0xFF000000)
                    : const Color(0xFFFFFFFF),
                _inkKeyDeepen,
              )
            : Color.lerp(fill, t.textPrimary, _pressSink);
        return LedgerSurface(
          style: so.dress(
            LedgerSurfaceStyle(
              foregroundColor: ink,
              rule: frameless && (held || hovered) && live ? ink : null,
              decoration: BoxDecoration(
                color: !live
                    ? fill
                    : held
                    ? pressedFill
                    : hovered
                    ? hoveredFill
                    : fill,
                borderRadius: ledgerRadius(t, so, RawCorner.full),
                border: ring == null ? null : Border.all(color: ring),
                boxShadow: held ? null : shadow,
              ),
            ),
          ),
          builder: (context, s, _) {
            final type = so.textStyleIn(lettering, s.foregroundColor);
            final words = s.rule == null
                ? type
                : type.copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: s.rule,
                  );
            // A left or right chevron or arrow turns the other way in a
            // right-to-left page: Continue's arrow points on.
            final glyph = icon == null
                ? null
                : ledgerIcon(
                    context,
                    icon!,
                    size: so.iconSize ?? glyphSize,
                    color: s.foregroundColor,
                  );
            return Container(
              constraints: so.sized(
                BoxConstraints(
                  minHeight: tall,
                  maxHeight: larger ? double.infinity : tall,
                  minWidth: least?.width ?? 0,
                ),
              ),
              padding:
                  room ??
                  EdgeInsets.symmetric(
                    horizontal: ends,
                    vertical: larger ? _largerPad : 0,
                  ),
              decoration: s.decoration,
              child: Row(
                mainAxisSize: expand && !measured
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: gap,
                children: [
                  if (glyph != null && !iconAfter) glyph,
                  Flexible(
                    child: larger
                        ? ledgerText(
                            label,
                            textAlign: TextAlign.center,
                            style: words,
                          )
                        : ledgerCapCenter(
                            words,
                            ledgerText(
                              label,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: words,
                            ),
                          ),
                  ),
                  if (glyph != null && iconAfter) glyph,
                ],
              ),
            );
          },
        );
      },
    );
    final rest = LedgerStyleOf([style, themed], const {});
    final button = RawTapTargetPadding(
      minSize: rest.tapTargetSize,
      child: LedgerOwnPointerAnswer(
        child: LedgerPressable(
          onTap: onPressed,
          semanticLabel: semanticLabel ?? ledgerTextOf(label),
          borderRadius: ledgerRadius(t, rest, RawCorner.full),
          focusNode: focusNode,
          autofocus: autofocus,
          child: face,
        ),
      ),
    );
    if (!measured) return button;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: expand
          ? ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: LedgerLayout.fieldMeasure,
              ),
              child: button,
            )
          : button,
    );
  }

  // `.memo-acts .btn`: 40 tall, 0 16, 14; its glyph and gap the `.btn`'s.
  static const double _mediumHeight = 40;
  static const double _mediumPad = 16;
  static const double _mediumWords = 14;

  // A frameless button keeps its words 8 from the reach of its press.
  static const double _textPad = 8;

  // Grown with a large text, its words stand 4 clear of its rim (a face of
  // one line keeps its height).
  static const double _largerPad = 4;

  // No face shorter than this at any density.
  static const double _floor = 28;

  // How far a held face goes into the ink ([LedgerImpression.pressed]).
  static const double _impression = LedgerImpression.pressed;

  // How far a hovered fill lifts toward its words: a tenth, as a pointer's
  // highlight reads on a filled act without passing for a press.
  static const double _hoverLift = .1;

  // Under this contrast with the page's ink a fill is the ink itself: a
  // press can't deepen it.
  static const double _inkKeyContrast = 1.5;

  // How far a held fill sinks into the page's ink: a quarter, a plain step
  // past the hover's tenth.
  static const double _pressSink = .25;

  // How far a held ink key goes past the ink, away from the paper.
  static const double _inkKeyDeepen = .6;
}
