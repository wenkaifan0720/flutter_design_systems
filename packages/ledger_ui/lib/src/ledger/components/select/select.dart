import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../parts/cap_center.dart';
import '../../parts/end_glyph.dart';
import '../../parts/field_frame.dart';
import '../../parts/option_paper.dart';
import '../../localizations.dart';
import '../../theme.dart';
import '../pressable/pressable.dart';
import '../text-field/text_field.dart';

import '../../style.dart';
import '../../parts/styled.dart';

/// An option of a [LedgerSelect].
@immutable
class LedgerSelectItem<T> {
  /// An option called [label].
  const LedgerSelectItem({
    required this.value,
    required this.label,
    this.icon,
    this.enabled = true,
  });

  /// The value it stands for.
  final T value;

  /// Its text, in the field and in the list.
  final String label;

  /// The icon before its text in the list.
  final Widget? icon;

  /// Whether it can be chosen.
  final bool enabled;
}

/// A field that opens a list to choose one option from.
///
/// It is as wide as its parent.
///
/// ```dart
/// LedgerSelect<String>(labelText: 'Currency', value: 'USD', items: const [LedgerSelectItem(value: 'USD', label: 'US dollar'), LedgerSelectItem(value: 'EUR', label: 'Euro')], onChanged: (v) {})
/// ```
class LedgerSelect<T> extends StatefulWidget {
  /// A choice from [items].
  const LedgerSelect({
    required this.items,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.hintText,
    this.helperText,
    this.errorText,
    this.isRequired = false,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  });

  /// The options.
  final List<LedgerSelectItem<T>> items;

  /// The chosen value; null for none.
  final T? value;

  /// Called with the value that is chosen; null disables it.
  final ValueChanged<T>? onChanged;

  /// The label above it.
  final String? labelText;

  /// Shown while nothing is chosen; null takes [LedgerLocalizations.chooseOne].
  final String? hintText;

  /// The help text under it.
  final String? helperText;

  /// The error text under it.
  final String? errorText;

  /// Whether something must be chosen.
  final bool isRequired;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// {@macro ledger.autofocus}
  final bool autofocus;

  /// Its style, over [LedgerComponentThemes.select].
  ///
  /// Doesn't use `overlayColor`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<LedgerSelectItem<T>>('items', items))
      ..add(DiagnosticsProperty<T>('value', value, defaultValue: null))
      ..add(ObjectFlagProperty<ValueChanged<T>>.has('onChanged', onChanged))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(StringProperty('helperText', helperText, defaultValue: null))
      ..add(StringProperty('errorText', errorText, defaultValue: null))
      ..add(FlagProperty('isRequired', value: isRequired, ifTrue: 'isRequired'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  State<LedgerSelect<T>> createState() => _LedgerSelectState<T>();
}

class _LedgerSelectState<T> extends State<LedgerSelect<T>> {
  FocusNode? _ownFocus;
  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  bool _open = false;

  @override
  void dispose() {
    _ownFocus?.dispose();
    super.dispose();
  }

  LedgerSelectItem<T>? get _chosen {
    for (final item in widget.items) {
      if (item.value == widget.value) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final words = LedgerTextField.textStyleOf(t);
    final enabled = widget.onChanged != null;
    final chosen = _chosen;
    final hint = widget.hintText ?? LedgerLocalizations.of(context).chooseOne;
    final so = LedgerStyleOf(
      [widget.style, t.components.select],
      {
        if (!enabled) WidgetState.disabled,
        if (widget.errorText != null || RawInputDecorator.isErrorOf(context))
          WidgetState.error,
      },
    );
    return RawInputDecorator(
      labelText: widget.labelText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      required: widget.isRequired,
      enabled: enabled,
      focusNode: _focus,
      builder: (context, parts) => LedgerFieldFrame(
        parts: parts,
        focusNode: _focus,
        open: _open,
        line: parts.control,
        style: ledgerLayered(widget.style, t.components.select),
      ),
      child: RawPopover(
        onOpenChanged: (open) => setState(() => _open = open),
        arrowKeyNavigation: true,
        semanticLabel: widget.labelText,
        placement: const RawPopoverPlacement(
          gap: 6,
          matchAnchorWidth: true,
          preferredExtent: 240,
        ),
        anchorBuilder: (context, anchor) => RawSelectKeys(
          isOpen: anchor.isOpen,
          onOpen: enabled ? anchor.open : null,
          child: LedgerPressable(
            onTap: enabled ? anchor.toggle : null,
            focusNode: _focus,
            autofocus: widget.autofocus,
            semanticLabel: widget.labelText == null ? hint : null,
            value: chosen?.label,
            expanded: anchor.isOpen,
            isError:
                widget.errorText != null ||
                RawInputDecorator.isErrorOf(context),
            child: ConstrainedBox(
              constraints: so.sized(
                BoxConstraints.tightFor(
                  height: ledgerGrownHeight(
                    context,
                    LedgerTextField.heightOf(t),
                  ),
                ),
              ),
              child: Row(
                spacing: LedgerSpacing.s8,
                children: [
                  Expanded(
                    child: ledgerCapCenter(
                      words,
                      Text(
                        chosen?.label ?? hint,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: chosen == null
                            ? so.textStyleIn(
                                words.copyWith(fontWeight: FontWeight.w400),
                                t.textTertiary,
                              )
                            : so.textStyleIn(
                                words,
                                so.foregroundColor ??
                                    (enabled ? t.textPrimary : t.textTertiary),
                              ),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: anchor.isOpen ? .5 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: LedgerEndGlyph(
                      LucideIcons.chevronDown,
                      role: RawGlyph.dropdown,
                      size: so.iconSize ?? _chevron,
                      color:
                          so.foregroundColor ??
                          (enabled ? t.textSecondary : t.textTertiary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        overlayBuilder: (context, info) => FadeTransition(
          // The overlay's spring can pass 1; an opacity can't.
          opacity: info.animation.drive(_unit),
          child: _SelectList<T>(
            items: widget.items,
            value: widget.value,
            maxHeight: info.maxSize.height,
            onChosen: (value) {
              info.close();
              widget.onChanged?.call(value);
            },
          ),
        ),
      ),
    );
  }

  static const double _chevron = 18;

  static final Animatable<double> _unit = Animatable<double>.fromCallback(
    (v) => v.clamp(0.0, 1.0),
  );
}

class _SelectList<T> extends StatefulWidget {
  const _SelectList({
    required this.items,
    required this.value,
    required this.maxHeight,
    required this.onChosen,
  });

  final List<LedgerSelectItem<T>> items;
  final T? value;
  final double maxHeight;

  final ValueChanged<T> onChosen;

  @override
  State<_SelectList<T>> createState() => _SelectListState<T>();
}

class _SelectListState<T> extends State<_SelectList<T>> {
  late List<FocusNode> _nodes = _made();

  List<FocusNode> _made() => [for (final item in widget.items) _node(item)];

  // Wherever the keyboard goes in a long list (an arrow, Home, End, a
  // letter), its option is scrolled into view.
  FocusNode _node(LedgerSelectItem<T> item) {
    late final FocusNode node;
    node = FocusNode(debugLabel: item.label)..addListener(() => _inView(node));
    return node;
  }

  void _inView(FocusNode node) {
    final at = node.context;
    if (!node.hasPrimaryFocus || at == null || !at.mounted) return;
    for (final policy in const [
      ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
      ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ]) {
      Scrollable.ensureVisible(at, alignmentPolicy: policy);
    }
  }

  @override
  void didUpdateWidget(_SelectList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) {
      for (final n in _nodes) {
        n.dispose();
      }
      _nodes = _made();
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final value = widget.value;
    final onChosen = widget.onChosen;
    final maxHeight = widget.maxHeight;
    final t = context.ledgerTheme;
    final words = t.rowTitle.copyWith(
      leadingDistribution: TextLeadingDistribution.even,
    );
    // The overlay holds the list to the field's width, wider only as far as
    // its widest option (its rows' intrinsic width) needs.
    final glyphs = items.any((i) => i.icon != null);
    final mo = LedgerStyleOf([t.components.menu], const {});
    final paper = ledgerMenuPaper(t, mo);
    return ConstrainedBox(
      constraints: mo.sized(BoxConstraints(maxHeight: maxHeight)),
      child: ledgerOnPaper(
        paper,
        SingleChildScrollView(
          padding:
              mo.padding(Directionality.of(context)) ??
              const EdgeInsets.symmetric(vertical: LedgerSpacing.s4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _pad),
                    child: SizedBox(
                      height: 1,
                      child: ColoredBox(color: t.hairline),
                    ),
                  ),
                // The chosen option stands on the menu's paper, its words
                // semibold and the green tick at its end, as a menu's
                // chosen item does; a pointer or the keyboard marks the
                // words ([LedgerOptionLabel]) and washes the row as far
                // as a pointer washes any surface.
                LedgerPressable(
                  onTap: item.enabled ? () => onChosen(item.value) : null,
                  focusNode: _nodes[i],
                  // A list opens on what is chosen: the popover leaves
                  // the focus on it as it mounts and keeps it in view.
                  autofocus: item.enabled && item.value == value,
                  semanticLabel: item.label,
                  selected: item.value == value,
                  borderRadius: BorderRadius.zero,
                  rulesFocus: false,
                  child: Builder(
                    builder: (context) => Container(
                      height: t.density.height(_row, least: 24),
                      color: item.value == value ? t.menuSelected : null,
                      padding: const EdgeInsets.symmetric(horizontal: _pad),
                      child: Row(
                        spacing: _gap,
                        children: [
                          if (item.icon case final g?)
                            ledgerIcon(
                              context,
                              g,
                              size: _glyph,
                              color: t.textSecondary,
                            )
                          else if (glyphs)
                            // The glyphs' column, kept on every row so
                            // every option's words start on one x.
                            const SizedBox(width: _glyph),
                          Expanded(
                            child: ledgerCapCenter(
                              words,
                              LedgerOptionLabel(
                                Text(item.label),
                                states: {
                                  ...LedgerPressStates.of(context),
                                  if (item.value == value) WidgetState.selected,
                                },
                                style: mo.textStyleIn(
                                  words,
                                  mo.foregroundColor ??
                                      (item.enabled
                                          ? t.textPrimary
                                          : t.textTertiary),
                                ),
                              ),
                            ),
                          ),
                          if (item.value == value)
                            LedgerRoleGlyph(
                              RawGlyph.check,
                              LucideIcons.check,
                              size: _glyph,
                              color: t.accent,
                            )
                          else
                            // The tick's column, kept on every row.
                            const SizedBox(width: _glyph),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static const double _row = 48;
  static const double _pad = 16;
  static const double _glyph = 18;
  static const double _gap = 12;
}
