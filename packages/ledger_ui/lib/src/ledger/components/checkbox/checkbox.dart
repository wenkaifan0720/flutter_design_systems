import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/corners.dart';
import '../../parts/face.dart';
import '../../parts/state_bleed.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../../parts/content.dart';

import '../../parts/end_glyph.dart';

/// The box a [LedgerCheckbox] and a [LedgerRadio] stand in: the mark
/// alone, or the mark and its text on one line of the control height
/// (48 at [LedgerDensity.standard]), the whole line one target.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.mark,
    required this.onTap,
    required this.label,
    required this.semanticLabel,
    required this.checked,
    required this.mixed,
    required this.radio,
    required this.isError,
    required this.focusNode,
    required this.autofocus,
    required this.corners,
    this.live,
    this.press,
    this.leading,
    this.style,
  });

  final Widget mark;
  final VoidCallback? onTap;
  final String? label;
  final String? semanticLabel;
  final bool checked;
  final bool mixed;
  final bool radio;
  final bool isError;
  final FocusNode? focusNode;
  final bool autofocus;
  final BorderRadiusGeometry corners;

  // Whether it can be pressed; null: while [onTap] is set.
  final bool? live;

  // Its control over the face, when not a [LedgerPressable] on [onTap] (a
  // radio's [LedgerRadioPress]): given the face, the words for a screen
  // reader and the corner of its press.
  final Widget Function(
    Widget face,
    String? label,
    BorderRadiusGeometry corners,
  )?
  press;

  // Drawn between the mark and the words.
  final Widget? leading;

  // The part's style at rest: its line's padding, its words and its
  // target.
  final RawStyleOf? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final live = this.live ?? onTap != null;
    final so = style;
    final words = label;
    final Widget face;
    if (words == null) {
      face = mark;
    } else {
      // The line is the density's height at least; words that wrap (a long
      // label, large text) grow it rather than being cut, 4 clear of the
      // next line's words.
      face = ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: t.density.height(_line, least: 24),
        ),
        child: Padding(
          padding:
              so?.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(
                vertical: LedgerSpacing.s4,
                horizontal: _bleed,
              ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: _gap,
            children: [
              mark,
              ?leading,
              Flexible(
                child: Text(
                  words,
                  style: _words(
                    so,
                    t.body
                        .line(20)
                        .copyWith(
                          leadingDistribution: TextLeadingDistribution.even,
                        ),
                    live ? t.textPrimary : t.textTertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final corner = words == null ? corners : ledgerStep(t, RawCorner.small);
    final control =
        press?.call(face, semanticLabel ?? words, corner) ??
        LedgerPressable(
          onTap: onTap,
          semanticLabel: semanticLabel ?? words,
          checked: mixed ? null : checked,
          mixed: mixed,
          inMutuallyExclusiveGroup: radio,
          isError: isError,
          focusNode: focusNode,
          autofocus: autofocus,
          borderRadius: corner,
          child: face,
        );
    final drawn = Opacity(opacity: live ? 1 : _off, child: control);
    // A bare mark stands on its column's start keyline, its target growing
    // toward the end.
    // A labelled line's box and words stay on the column's keyline; its
    // hover reaches the line's padding past them on each side.
    return words == null
        ? RawTapTargetPadding(
            alignment: AlignmentDirectional.centerStart,
            minSize: so?.tapTargetSize,
            child: drawn,
          )
        : so?.padding(Directionality.of(context)) == null
        ? StateBleed(by: _bleed, child: drawn)
        : drawn;
  }

  static TextStyle _words(RawStyleOf? so, TextStyle base, Color ink) =>
      so == null ? base.colored(ink) : so.textStyleIn(base, ink);

  static const double _line = 48;
  static const double _gap = 12;

  // A labelled line's padding round its box: (48 - 20) / 2.
  static const double _bleed = 14;
  static const double _off = .45;
}

/// A checkbox: a 20 square ringed in the text colour, filled with the text colour and
/// ticked in the paper when [value] is true, a dash when it is null (with
/// [tristate]). With a [label] the text stands after it on its line (two or
/// more when they wrap), and the line is the target. [isError] rings it in the danger red; a null
/// [onChanged] disables it.
///
/// ```dart
/// LedgerCheckbox(value: true, label: Text('Email me a receipt'), onChanged: (v) {})
/// ```
class LedgerCheckbox extends StatelessWidget {
  /// A checkbox at [value], changed by [onChanged].
  const LedgerCheckbox({
    required this.value,
    required this.onChanged,
    this.tristate = false,
    this.label,
    this.semanticLabel,
    this.isError = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : assert(tristate || value != null);

  /// Ticked, not, or (with [tristate]) partly.
  final bool? value;

  /// Called with the next value; null disables it.
  final ValueChanged<bool?>? onChanged;

  /// Whether it passes through a partly-ticked state (null).
  final bool tristate;

  /// Its text, after it on its line.
  final Widget? label;

  /// The spoken name, when the text is not it (or there are none).
  final String? semanticLabel;

  /// Whether what it holds is wrong.
  final bool isError;

  /// The checkbox's focus; never disposed when given.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// This box's look, over `components.checkbox`. Its `foreground` is the mark,
  /// its sizes the box's side and `iconSize` the mark's; a ticked or mixed
  /// box is `selected`, an error one `error`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows` and
  /// `tapTargetSize`.
  final LedgerStyle? style;

  void _next() {
    final next = switch (value) {
      false => true,
      true => tristate ? null : false,
      null => false,
    };
    onChanged!(next);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<bool?>>.has('onChanged', onChanged))
      ..add(FlagProperty('tristate', value: tristate, ifTrue: 'tristate'))
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'))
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
    final on = value ?? true;
    // Its own error, or the error of a field round it.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    final ring = wrong ? t.danger : t.borderStrong;
    final rest = LedgerStyleOf(
      [style, t.components.checkbox],
      {
        if (wrong) WidgetState.error,
        if (onChanged == null) WidgetState.disabled,
      },
    );
    // The box fills with ink and its mark inks in, in Ledger's one motion.
    final mark = Builder(
      builder: (context) {
        final so = LedgerStyleOf(
          [style, t.components.checkbox],
          {
            ...LedgerPressStates.of(context),
            if (value ?? true) WidgetState.selected,
            if (wrong) WidgetState.error,
            if (onChanged == null) WidgetState.disabled,
          },
        );
        return LedgerSurface(
          style: so.dress(
            LedgerSurfaceStyle(
              foregroundColor: on
                  ? t.background
                  : t.background.withValues(alpha: 0),
              decoration: BoxDecoration(
                color: on ? (wrong ? t.danger : t.textPrimary) : t.surface,
                borderRadius: ledgerOwnRadius(
                  t,
                  so,
                  RawCorner.extraSmall,
                  const BorderRadius.all(Radius.circular(_radius)),
                ),
                border: Border.all(
                  color: on ? const Color(0x00000000) : ring,
                  width: 1.5,
                ),
              ),
            ),
          ),
          builder: (context, s, _) => Container(
            constraints: so.sized(
              BoxConstraints.tight(const Size.square(_size)),
            ),
            decoration: s.decoration,
            // No mark at all once it has faded out: an empty box carries none.
            child: s.foregroundColor.a == 0
                ? null
                : LedgerRoleGlyph(
                    value == null ? RawGlyph.indeterminate : RawGlyph.check,
                    value == null ? LucideIcons.minus : LucideIcons.check,
                    size: so.iconSize ?? 14,
                    color: s.foregroundColor,
                  ),
          ),
        );
      },
    );
    return _Choice(
      mark: mark,
      onTap: onChanged == null ? null : _next,
      label: ledgerTextOf(label),
      semanticLabel: semanticLabel,
      checked: value ?? false,
      mixed: value == null,
      radio: false,
      isError: wrong,
      focusNode: focusNode,
      autofocus: autofocus,
      corners: ledgerOwnRadius(
        t,
        rest,
        RawCorner.extraSmall,
        const BorderRadius.all(Radius.circular(_radius)),
      ),
      style: rest,
    );
  }

  static const double _size = 20;
  static const double _radius = 4;
}

/// A radio: a 20 ring in the text colour, an dark dot in it when [value] is the
/// group's choice. With a [label] the text stands after it on one line, and
/// the line is the target; with [toggleable] a press on the chosen one
/// clears the choice (null). A [leading] part (a palette's colour) stands
/// between the ring and the text.
///
/// Under a RadioGroup it is one of the group's radios, as Flutter's Radio
/// is: the group holds the choice and takes it, Tab reaches the group at its
/// choice and the arrows move and choose (with ui_core's
/// RawRadioGroupTraversal inside the group). Alone, [groupValue] is the
/// choice and [onChanged] takes it; a null [onChanged] disables it.
///
/// Built on Flutter's RawRadio.
///
/// ```dart
/// LedgerRadio<String>(value: 'monthly', groupValue: plan, label: Text('Monthly'), onChanged: (v) {})
/// ```
class LedgerRadio<T> extends StatelessWidget {
  /// A radio for [value], of the RadioGroup above it or of the set at
  /// [groupValue].
  const LedgerRadio({
    required this.value,
    this.groupValue,
    this.onChanged,
    this.enabled,
    this.toggleable = false,
    this.label,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.leading,
    this.style,
    this.isError = false,
    super.key,
  });

  /// Whether the choice is wrong, as [LedgerCheckbox.isError]: its ring and
  /// its dot in the danger red, and a screen reader hears it as invalid. A
  /// radio takes no message; a [LedgerField] round it gives one, and marks
  /// it wrong as this does.
  final bool isError;

  /// Drawn between the ring and the text, 12 from each: what the text
  /// names, seen (a palette's colour, an account's mark). A screen reader
  /// hears the text alone, so it adds nothing to the radio's name.
  final Widget? leading;

  /// What choosing it sets.
  final T value;

  /// The set's chosen value, for a radio under no RadioGroup.
  final T? groupValue;

  /// Called with [value] when it is chosen, for a radio under no
  /// RadioGroup; null disables it.
  final ValueChanged<T?>? onChanged;

  /// Whether it can be chosen; null: under a RadioGroup it can, alone while
  /// [onChanged] is set.
  final bool? enabled;

  /// Whether a press on the chosen one clears the choice.
  final bool toggleable;

  /// Its text, after it on its line.
  final Widget? label;

  /// The spoken name, when the text is not it (or there are none).
  final String? semanticLabel;

  /// The radio's focus; never disposed when given.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its look, over `components.radio`.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `overlay`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows` and `tapTargetSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<T>('value', value))
      ..add(
        DiagnosticsProperty<T>('groupValue', groupValue, defaultValue: null),
      )
      ..add(ObjectFlagProperty<ValueChanged<T?>>.has('onChanged', onChanged))
      ..add(DiagnosticsProperty<bool>('enabled', enabled, defaultValue: null))
      ..add(FlagProperty('toggleable', value: toggleable, ifTrue: 'toggleable'))
      ..add(ledgerSlotProperty('label', label, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(ledgerSlotProperty('leading', leading, defaultValue: null))
      ..add(FlagProperty('isError', value: isError, ifTrue: 'isError'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final group = RadioGroup.maybeOf<T>(context);
    final RadioGroupRegistry<T> registry =
        group ?? _Alone<T>(groupValue, onChanged ?? (_) {});
    final live = enabled ?? (group != null || onChanged != null);
    final on = value == registry.groupValue;
    // Its own error, or the error of a field round it: the ring and the dot
    // in the danger red, as a checkbox's box.
    final wrong = isError || RawInputDecorator.isErrorOf(context);
    final so = LedgerStyleOf(
      [style, t.components.radio],
      {
        if (on) WidgetState.selected,
        if (!live) WidgetState.disabled,
        if (wrong) WidgetState.error,
      },
    );
    final face = so.dress(
      LedgerSurfaceStyle(
        foregroundColor: wrong ? t.danger : t.textPrimary,
        decoration: BoxDecoration(
          color: t.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: wrong ? t.danger : t.borderStrong,
            width: 1.5,
          ),
        ),
      ),
    );
    final box = so.sized(BoxConstraints.tight(const Size.square(_size)));
    final side = box.minWidth;
    final dot = side * _dot / _size;
    // A ring given corners keeps its dot concentric inside it.
    final outer = face.decoration.borderRadius;
    final mark = Container(
      constraints: box,
      decoration: face.decoration,
      alignment: Alignment.center,
      // The dot inks in where it stands (and fades when another is chosen).
      child: LedgerEase(
        value: on ? 1 : 0,
        builder: (context, ink, dot) => Opacity(opacity: ink, child: dot),
        child: Container(
          width: dot,
          height: dot,
          decoration: outer == null
              ? BoxDecoration(
                  color: face.foregroundColor,
                  shape: BoxShape.circle,
                )
              : BoxDecoration(
                  color: face.foregroundColor,
                  borderRadius: ledgerNested(
                    outer,
                    (side - dot) / 2,
                    Directionality.of(context),
                  ),
                ),
        ),
      ),
    );
    return _Choice(
      mark: mark,
      onTap: null,
      live: live,
      press: (face, label, corners) => LedgerRadioPress<T>(
        value: value,
        enabled: live,
        registry: registry,
        toggleable: toggleable,
        semanticLabel: label,
        borderRadius: corners,
        focusNode: focusNode,
        autofocus: autofocus,
        isError: wrong,
        child: face,
      ),
      label: ledgerTextOf(label),
      semanticLabel: semanticLabel,
      checked: on,
      mixed: false,
      radio: true,
      isError: wrong,
      focusNode: focusNode,
      autofocus: autofocus,
      corners: outer ?? BorderRadius.all(Radius.circular(side / 2)),
      leading: leading,
      style: LedgerStyleOf(
        [style, t.components.radio],
        {if (!live) WidgetState.disabled},
      ),
    );
  }

  static const double _size = 20;
  static const double _dot = 10;
}

// The group of a radio under no RadioGroup: its own [groupValue] and
// [onChanged].
class _Alone<T> extends RadioGroupRegistry<T> {
  _Alone(this.groupValue, this.onChanged);

  @override
  final T? groupValue;

  @override
  final ValueChanged<T?> onChanged;

  @override
  void registerClient(RadioClient<T> radio) {}

  @override
  void unregisterClient(RadioClient<T> radio) {}
}
