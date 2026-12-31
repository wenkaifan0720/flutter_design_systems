/// The search field, and a button that looks like one and opens the search.
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/face.dart';
import '../helpers/field.dart';
import '../helpers/styled.dart';
import '../helpers/tap_band.dart';
import '../helpers/text_entry.dart';
import '../localizations.dart';
import '../theme.dart';
import 'button.dart';
import 'code.dart';
import 'filter_bar.dart';
import 'pressable.dart';

/// Where a [MinimalSearchField] stands.
enum MinimalSearchPresentation {
  /// In the page, above a list.
  inline,

  /// Over the page: taller and with a shadow, as in `MinimalScaffold.floating`.
  toolbar,
}

/// A search field. Escape clears it, and when it is empty removes the focus or closes the menu it is in.
///
/// With two or more [scopes] a row of filters under it chooses what is searched.
///
/// ```dart
/// MinimalSearchField(hintText: 'Search habits', onChanged: filter, clearable: true)
/// ```
class MinimalSearchField extends StatefulWidget {
  /// A search field with the hint [hintText].
  const MinimalSearchField({
    super.key,
    this.hintText,
    this.presentation = MinimalSearchPresentation.inline,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onEditingComplete,
    this.autofocus = false,
    this.focusNode,
    this.enabled = true,
    this.showCancel = false,
    this.clearable = false,
    this.onCancel,
    this.onFocusChange,
    this.scopes = const <String>[],
    this.scopeIndex = 0,
    this.onScopeChanged,
    this.shortcut,
    this.style,
  });

  /// Shown while it is empty; [MinimalLocalizations.search] when null.
  final String? hintText;

  /// Whether it stands in the page or over it.
  final MinimalSearchPresentation presentation;

  /// The text; null creates a controller.
  final TextEditingController? controller;

  /// Called as the text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard's action button is pressed. The field then loses the focus.
  final ValueChanged<String>? onSubmitted;

  /// Called when the keyboard's action button is pressed, before [onSubmitted]; the field keeps the focus.
  ///
  /// If it should keep it, leave [onSubmitted] null. In a browser the field takes no more text otherwise.
  final VoidCallback? onEditingComplete;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it can be used.
  final bool enabled;

  /// Whether a cancel button shows while the field has the focus. It clears the text, removes the focus and calls
  /// [onCancel].
  final bool showCancel;

  /// Whether it has a clear button while it holds text. With [MinimalSearchPresentation.toolbar] it always has.
  final bool clearable;

  /// Called by the cancel button, after the text is cleared.
  final VoidCallback? onCancel;

  /// Called when it gains or loses the focus.
  final ValueChanged<bool>? onFocusChange;

  /// What can be searched, such as `All`, `Open` and `Done`. One alone isn't shown.
  final List<String> scopes;

  /// The index of the selected scope.
  final int scopeIndex;

  /// Called with the index of the scope pressed; null disables them.
  final ValueChanged<int>? onScopeChanged;

  /// The keyboard shortcut for the search, shown in the empty field: `/` or `⌘ K`. Your app has to handle it. Leave it
  /// null on a phone.
  final String? shortcut;

  /// Its style, over [MinimalComponentThemes.searchField].
  ///
  /// Doesn't use `overlayColor` and `tapTargetSize`. Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  State<MinimalSearchField> createState() => _MinimalSearchFieldState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('hintText', hintText, defaultValue: null))
      ..add(
        EnumProperty<MinimalSearchPresentation>(
          'presentation',
          presentation,
          defaultValue: MinimalSearchPresentation.inline,
        ),
      )
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has('onChanged', onChanged),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<String>>.has(
          'onSubmitted',
          onSubmitted,
        ),
      )
      ..add(
        ObjectFlagProperty<VoidCallback>.has(
          'onEditingComplete',
          onEditingComplete,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('enabled', value: enabled, ifFalse: 'enabled: false'))
      ..add(FlagProperty('showCancel', value: showCancel, ifTrue: 'showCancel'))
      ..add(FlagProperty('clearable', value: clearable, ifTrue: 'clearable'))
      ..add(ObjectFlagProperty<VoidCallback>.has('onCancel', onCancel))
      ..add(
        ObjectFlagProperty<ValueChanged<bool>>.has(
          'onFocusChange',
          onFocusChange,
        ),
      )
      ..add(IterableProperty<String>('scopes', scopes))
      ..add(IntProperty('scopeIndex', scopeIndex, defaultValue: 0))
      ..add(
        ObjectFlagProperty<ValueChanged<int>>.has(
          'onScopeChanged',
          onScopeChanged,
        ),
      )
      ..add(StringProperty('shortcut', shortcut, defaultValue: null))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}

class _MinimalSearchFieldState extends State<MinimalSearchField>
    with MinimalFieldOwner<MinimalSearchField> {
  @override
  TextEditingController? get externalController => widget.controller;

  @override
  FocusNode? get externalFocusNode => widget.focusNode;

  @override
  void focusChanged(bool focused) => widget.onFocusChange?.call(focused);

  @override
  void didUpdateWidget(MinimalSearchField old) {
    super.didUpdateWidget(old);
    syncField(oldController: old.controller, oldFocusNode: old.focusNode);
  }

  void _clear() {
    controller.clear();
    widget.onChanged?.call('');
  }

  void _cancel() {
    _clear();
    focusNode.unfocus();
    widget.onCancel?.call();
  }

  // Whether the press of Escape that is still held has done something here.
  // Held longer, it must not close what is round the field.
  bool _escaped = false;

  void _escape() {
    if (controller.text.isNotEmpty) {
      _clear();
    } else {
      focusNode.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final toolbar = widget.presentation == MinimalSearchPresentation.toolbar;
    final focused = focusNode.hasFocus;
    final hasText = controller.text.isNotEmpty;
    final shortcut = widget.shortcut;
    final showClear =
        hasText && widget.enabled && (toolbar || widget.clearable);
    final so = RawStyleOf(
      [widget.style, t.components.searchField],
      {
        if (focused) WidgetState.focused,
        if (!widget.enabled) WidgetState.disabled,
      },
    );
    final layered = so.textStyle;
    final query = layered == null && so.foregroundColor == null
        ? t.body
        : so.text(t.body, so.foregroundColor ?? t.body.color ?? t.foreground);
    // The text field's height at the theme's density, so the two line up,
    // grown as the text field's is with larger text: the query keeps its
    // air above and below.
    final height = minimalGrownHeight(
      context,
      t.density.height(
        toolbar ? MinimalChromeMetrics.controlLg : MinimalChromeMetrics.control,
      ),
    );

    Widget input = MinimalBareTextField(
      controller: controller,
      focusNode: focusNode,
      enabled: widget.enabled,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      onEditingComplete: widget.onEditingComplete,
      autofocus: widget.autofocus,
      textInputAction: TextInputAction.search,
      style: query,
      hint: widget.hintText ?? MinimalLocalizations.of(context).search,
      hintStyle: (layered == null ? t.body : t.body.merge(layered)).c(
        t.mutedForeground,
      ),
    );
    // The line by its capitals, as every label beside it: caret, hint and
    // taps move with it.
    input = minimalCapLabel(input);

    final shape = so.outlineOr(t, RawCorner.small, t.shapes.small);
    // The rim lerps to each state: focus, rest.
    final field = MinimalAnimatedBox(
      constraints: so.boxConstraints(BoxConstraints(minHeight: height)),
      padding:
          so.paddingIn(context) ??
          EdgeInsetsDirectional.only(
            start: MinimalFieldMetrics.inset,
            end: showClear ? MinimalSpacing.s2 : MinimalFieldMetrics.inset,
          ),
      decoration: minimalFrame(
        shape,
        // Disabled, it sinks onto the quiet fill, as a text field does.
        fill: so.backgroundColor ?? (widget.enabled ? t.card : t.sunken),
        side:
            so.side ??
            minimalLineSide(
              so.sideColor ?? (focused ? t.ring : t.border),
              t.hairline,
            ),
        shadows: so.lift(t, toolbar ? t.shadowMd : null),
      ),
      foregroundDecoration: minimalFocusEdge(t, shown: focused, shape: shape),
      builder: (context, _) => Row(
        children: [
          MinimalGlyph(
            RawGlyph.search,
            size: so.iconSize ?? MinimalIconSize.i16,
            color:
                so.iconColor ?? (focused ? t.mutedForeground : t.textTertiary),
          ),
          const SizedBox.square(dimension: MinimalSpacing.s8),
          // The input's node reaches its outline: outermost in the slot,
          // so no box round the line stops a tap past it.
          Expanded(
            child: MinimalFieldTarget(
              child: Focus(
                canRequestFocus: false,
                skipTraversal: true,
                includeSemantics: false,
                onKeyEvent: (_, event) {
                  if (event.logicalKey != LogicalKeyboardKey.escape) {
                    return KeyEventResult.ignored;
                  }
                  if (event is KeyRepeatEvent && _escaped) {
                    return KeyEventResult.handled;
                  }
                  _escaped = false;
                  if (event is! KeyDownEvent) return KeyEventResult.ignored;
                  // Check the controller at the keypress, including an edit
                  // that has not drawn its next frame yet.
                  if (controller.text.isEmpty &&
                      ModalRoute.of(context) is PopupRoute<dynamic>) {
                    return KeyEventResult.ignored;
                  }
                  _escape();
                  _escaped = true;
                  return KeyEventResult.handled;
                },
                child: input,
              ),
            ),
          ),
          if (showClear) ...[
            const SizedBox.square(dimension: MinimalSpacing.s4),
            // Its target spans the box inside the rim: in the taller
            // toolbar box a tap above or below the glyph clears too.
            minimalInlineTargets(
              context,
              height: height - 2 * t.hairline,
              MinimalPressable(
                onPressed: () {
                  _clear();
                  focusNode.requestFocus();
                },
                tapAlignment: AlignmentDirectional.centerEnd,
                semanticLabel: MinimalLocalizations.of(context).clearSearch,
                shape: t.shapes.mark,
                // As tall as the box inside its rim at most: a compact
                // field (28) keeps its height with the glyph in it.
                child: SizedBox.square(
                  dimension: math.min(
                    MinimalChromeMetrics.controlSm,
                    height - 2 * t.hairline,
                  ),
                  child: MinimalGlyph(
                    RawGlyph.clear,
                    size: so.iconSize ?? MinimalIconSize.i16,
                    // The clear button's only mark: 3:1 at least.
                    color: so.iconColor ?? t.mutedForeground,
                  ),
                ),
              ),
            ),
          ] else if (shortcut != null && !focused) ...[
            const SizedBox.square(dimension: MinimalSpacing.s8),
            MinimalKbd.chord(shortcut),
          ],
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Disabled, the field says so round its glyphs and words alike.
        Semantics(
          enabled: widget.enabled ? null : false,
          child: Opacity(
            opacity: widget.enabled ? 1 : t.disabledOpacity,
            child: Row(
              children: [
                // A tap anywhere on the box or the band round it focuses the
                // field, its glyph and its padding too (the field's own tap,
                // placing the caret, and the clear glyph's win the arena where
                // they land).
                Expanded(
                  // At a finger the box stands in a band as tall as the floor,
                  // laid out: a tap in it lands on the box's nearest edge.
                  child: MinimalTapBand(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      // A pointer's convenience: the field's own node is the
                      // screen reader's.
                      excludeFromSemantics: true,
                      onTap: widget.enabled ? focusNode.requestFocus : null,
                      child: field,
                    ),
                  ),
                ),
                if (widget.showCancel && focused) ...[
                  const SizedBox.square(dimension: MinimalSpacing.s4),
                  MinimalButton(
                    variant: MinimalButtonVariant.ghost,
                    size: toolbar
                        ? MinimalButtonSize.large
                        : MinimalButtonSize.medium,
                    onPressed: _cancel,
                    child: Text(MinimalLocalizations.of(context).cancel),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (widget.scopes.length >= 2)
          Semantics(
            label: MinimalLocalizations.of(context).searchScope,
            container: true,
            child: MinimalFilterBar(
              divider: false,
              padding: EdgeInsetsDirectional.zero,
              children: [
                for (final (i, label) in widget.scopes.indexed)
                  MinimalFilter(
                    Text(label),
                    selected: i == widget.scopeIndex,
                    onPressed: widget.enabled && widget.onScopeChanged != null
                        ? () => widget.onScopeChanged!(i)
                        : null,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The space above and below something [face] high that makes it as high as a tap target.
double _airRound(BuildContext context, double face) =>
    math.max(0, (minimalTapTargetHeight(context) - face) / 2);

/// The dot on the filter button while a filter is on.
abstract final class _SearchMetrics {
  static const double filterDot = 6;
  static const double filterDotInset = 5;
}

/// A button that looks like a search field and opens your app's search page. With [onFilter] a filter button stands
/// beside it.
///
/// ```dart
/// MinimalSearchEntry(label: 'Search habits', shortcut: '/', onPressed: openSearch)
/// ```
class MinimalSearchEntry extends StatelessWidget {
  /// A button that says [label].
  const MinimalSearchEntry({
    super.key,
    required this.label,
    this.detail,
    this.onPressed,
    this.onFilter,
    this.filtersActive = false,
    this.filterAction,
    this.shortcut,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// What it says, such as "Search habits".
  final String label;

  /// A second line.
  final String? detail;

  /// Called when pressed; null disables it.
  final VoidCallback? onPressed;

  /// Called by the filter button; null leaves the button out.
  final VoidCallback? onFilter;

  /// Whether a filter is on, which the filter button shows.
  final bool filtersActive;

  /// Your own control in place of the filter button.
  final Widget? filterAction;

  /// The keyboard shortcut for the search, shown at the end. Your app has to handle it. Leave it null on a phone.
  final String? shortcut;

  /// {@macro minimal.focusNode}
  final FocusNode? focusNode;

  /// {@macro minimal.autofocus}
  final bool autofocus;

  /// Its style, over [MinimalComponentThemes.searchField]. The filter button doesn't use it.
  ///
  /// Also uses `iconColor`.
  final MinimalStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final so = RawStyleOf(
      [style, t.components.searchField],
      {if (onPressed == null) WidgetState.disabled},
    );
    final detail = this.detail;
    final shortcut = this.shortcut;
    final onFilter = this.onFilter;
    // At a finger the entry and its square are laid out at the tap floor:
    // their compact faces keep their size, with the air round them taking
    // the tap. A two-line entry keeps a one-line entry's air.
    final air = _airRound(
      context,
      minimalGrownHeight(context, MinimalChromeMetrics.control),
    );
    final side = _airRound(context, MinimalChromeMetrics.control);
    final filter =
        filterAction ??
        (onFilter == null
            ? null
            : MinimalPressable(
                tapTarget: false,
                outset: EdgeInsets.symmetric(vertical: -air, horizontal: -side),
                onPressed: onFilter,
                semanticLabel: MinimalLocalizations.of(context)
                    .filters(active: filtersActive),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: air,
                    horizontal: side,
                  ),
                  child: Container(
                    width: MinimalChromeMetrics.control,
                    constraints: const BoxConstraints(
                      minHeight: MinimalChromeMetrics.control,
                    ),
                    decoration: minimalFrame(
                      t.shapes.small,
                      fill: t.card,
                      side: minimalLineSide(
                        filtersActive ? t.foreground : t.border,
                        t.hairline,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        MinimalIcon(
                          LucideIcons.slidersHorizontal,
                          size: MinimalIconSize.i16,
                          color: filtersActive
                              ? t.foreground
                              : t.mutedForeground,
                        ),
                        if (filtersActive)
                          PositionedDirectional(
                            top: _SearchMetrics.filterDotInset,
                            end: _SearchMetrics.filterDotInset,
                            child: Container(
                              width: _SearchMetrics.filterDot,
                              height: _SearchMetrics.filterDot,
                              decoration: BoxDecoration(
                                color: t.foreground,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ));
    final entry = MinimalPressable(
      focusNode: focusNode,
      autofocus: autofocus,
      onPressed: onPressed,
      enabled: onPressed != null,
      tapTarget: false,
      style: so.press,
      outset: EdgeInsets.symmetric(vertical: -air),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: air),
        child: Container(
          // Grown with larger text, as the field it opens is.
          constraints: so.boxConstraints(
            BoxConstraints(
              minHeight: minimalGrownHeight(
                context,
                MinimalChromeMetrics.control,
              ),
            ),
          ),
          padding:
              so.paddingIn(context) ??
              const EdgeInsetsDirectional.fromSTEB(
                MinimalFieldMetrics.inset,
                MinimalSpacing.s4,
                MinimalSpacing.s8,
                MinimalSpacing.s4,
              ),
          // Disabled (nothing to open), it sinks onto the quiet fill, as a
          // disabled field does.
          decoration: minimalFrame(
            so.outlineOr(t, RawCorner.small, t.shapes.small),
            fill: so.backgroundColor ?? (onPressed != null ? t.card : t.sunken),
            side:
                so.side ??
                minimalLineSide(so.sideColor ?? t.border, t.hairline),
            shadows: so.lift(t, null),
          ),
          child: Row(
            children: [
              MinimalGlyph(
                RawGlyph.search,
                size: so.iconSize ?? MinimalIconSize.i16,
                color: so.iconColor ?? t.textTertiary,
              ),
              const SizedBox.square(dimension: MinimalSpacing.s8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: so.text(
                        t.body,
                        so.foregroundColor ?? t.mutedForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: t.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              if (shortcut != null) ...[
                const SizedBox.square(dimension: MinimalSpacing.s8),
                MinimalKbd.chord(shortcut),
              ],
            ],
          ),
        ),
      ),
    );
    if (filter == null) return entry;
    // The square stands as tall as the entry beside it (two lines with a
    // detail), so the pair reads as one unit; a caller's own control keeps
    // its size, centred. The square's own air stands in the gap.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: entry),
          SizedBox.square(
            dimension: filterAction == null
                ? math.max(0, MinimalChromeMetrics.barActionGap - side)
                : MinimalChromeMetrics.barActionGap,
          ),
          if (filterAction == null) filter else Center(child: filter),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label))
      ..add(StringProperty('detail', detail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(ObjectFlagProperty<VoidCallback>.has('onFilter', onFilter))
      ..add(
        FlagProperty(
          'filtersActive',
          value: filtersActive,
          ifTrue: 'filtersActive',
        ),
      )
      ..add(StringProperty('shortcut', shortcut, defaultValue: null))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<MinimalStyle>('style', style, defaultValue: null),
      );
  }
}
