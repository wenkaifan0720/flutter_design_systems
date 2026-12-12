/// Brutal's other actions: [BrutalButtonGroup] (a toolbar, one raised strip
/// of cells on shared rules), [BrutalToggleGroup] (a flat strip of cells that
/// stay pressed), [BrutalLink] (underlined words) and [BrutalKbd] (keys as
/// small raised caps).
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'shared/glyph_slot.dart';
import 'shared/pointer_rule.dart';
import 'shared/state_rule.dart';
import 'surface.dart';
import 'theme.dart';
import 'shared/slot.dart';

/// One cell of a [BrutalButtonGroup]: words, a glyph, or both.
@immutable
class BrutalButtonGroupItem {
  /// A cell that runs [onPressed]; null disables it.
  const BrutalButtonGroupItem({
    required this.onPressed,
    this.label,
    this.icon,
    this.tooltip,
    this.selected,
  }) : assert(label != null || icon != null, 'Give the cell words or a glyph');

  /// What a press does; null disables the cell.
  final VoidCallback? onPressed;

  /// The text.
  final Widget? label;

  /// A glyph, before the text when there are any.
  final Widget? icon;

  /// What a screen reader calls a cell of a glyph alone.
  final String? tooltip;

  /// Whether the cell is a toggle that is on (true) or off (false): on, it
  /// stays text colour with paper words, and a screen reader hears it
  /// selected or not. Null: a plain command.
  final bool? selected;
}

/// A toolbar: cells butted on shared rules in one raised strip with its
/// hard shadow. A pressed cell goes text colour with paper words, and so does
/// a toggle cell while it is on ([BrutalButtonGroupItem.selected]); the
/// keyboard's cell gets the inset focus rule. Its text grows with the
/// reader's text to twice their size, as Material's time picker's figures
/// do, and keep that size beyond, so they stay whole in the strip's height;
/// too long for its room, the strip scrolls.
///
/// The strip is one Tab stop: Tab enters on the cell last used, else the
/// first, and the next Tab leaves. Left and Right move between the cells,
/// round the ends, mirrored right to left; Home and End go to the first and
/// the last; cells that are off are passed over. It is one toolbar to a
/// screen reader, named by [semanticLabel].
///
/// ```dart
/// BrutalButtonGroup(semanticLabel: 'Ticket', items: [BrutalButtonGroupItem(label: Text('Print'), icon: const Icon(LucideIcons.printer), onPressed: printTicket), BrutalButtonGroupItem(label: Text('Share'), icon: const Icon(LucideIcons.share2), onPressed: share)])
/// ```
class BrutalButtonGroup extends StatelessWidget {
  /// A strip of [items].
  const BrutalButtonGroup({
    super.key,
    required this.items,
    this.semanticLabel,
    this.style,
  });

  /// The cells, start to end.
  final List<BrutalButtonGroupItem> items;

  /// What a screen reader calls the toolbar.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.buttonGroupStyle]: `fill` and `edge`
  /// for the strip; `foreground`, `padding`, `minimumSize` (the strip's
  /// height), `textStyle` and `iconSize` for each cell in its states.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.buttonGroupStyle];
    final strip = RawStyleOf(layers, const {});
    // The strip's height, and its width as long as its cells, as its
    // style's sizes hold them.
    final box = strip.boxOf(
      BoxConstraints.tightFor(
        height: strip.minimumSize?.height ?? theme.controlHeight,
      ),
    );
    final height = box.constrainHeight(
      strip.minimumSize?.height ?? theme.controlHeight,
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: _maxTextScale,
      child: RawToolbar(
        semanticLabel: semanticLabel,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: 1,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: box.copyWith(minHeight: height, maxHeight: height),
            child: BrutalSurface(
              // A held cell's ink takes the strip's corners.
              clipBehavior: Clip.antiAlias,
              decoration: strip.form(
                BrutalSurfaceDecoration(
                  fill: strip.backgroundColor ?? c.surface,
                  border:
                      strip.side?.color ?? strip.sideColor ?? theme.ruleColor,
                  foreground: c.foreground,
                  shadow: theme.shadowColor,
                ),
              ),
              // Too wide for its room (at large text), the cells scroll inside
              // the frame.
              // No scrollbar over the cells, as over a strip of tabs.
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, item) in items.indexed) ...[
                        if (i > 0)
                          SizedBox(
                            width: theme.borderWidth,
                            child: ColoredBox(
                              color:
                                  strip.side?.color ??
                                  strip.sideColor ??
                                  theme.ruleColor,
                            ),
                          ),
                        _cell(context, theme, item, height, layers),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // How far its words grow with the reader's text.
  static const double _maxTextScale = 2;

  Widget _cell(
    BuildContext context,
    BrutalThemeData theme,
    BrutalButtonGroupItem item,
    double h,
    List<BrutalStyle?> layers,
  ) {
    final c = theme.colors;
    return brutalTapTarget(
      context,
      RawStyleOf(layers, const {}),
      child: RawButton(
        mouseCursor: brutalCursor(layers),
        onPressed: item.onPressed,
        selected: item.selected ?? false,
        semanticSelected: item.selected,
        semanticLabel: brutalTextOf(item.label) ?? item.tooltip,
        excludeSemantics:
            item.label == null || brutalTextOf(item.label) != null,
        builder: (context, states, _) {
          final layered = RawStyleOf(layers, states);
          final disabled = states.contains(WidgetState.disabled);
          final on = states.contains(WidgetState.selected);
          final lit = on || states.contains(WidgetState.pressed);
          final words =
              layered.foregroundColor ??
              (disabled
                  ? (on ? c.surface : c.disabled)
                  : lit
                  ? c.paper
                  : c.foreground);
          return ConstrainedBox(
            constraints: BoxConstraints(minWidth: h - 2 * theme.borderWidth),
            child: AnimatedBrutalSurface(
              motion: BrutalTheme.of(context).motion.color,
              decoration: layered.formCell(
                context,
                BrutalSurfaceDecoration(
                  fill: lit
                      ? (disabled ? c.disabled : c.foreground)
                      : c.foreground.withValues(alpha: 0),
                  border: c.foreground.withValues(alpha: 0),
                  foreground: words,
                  borderWidth: 0,
                ),
              ),
              child: CustomPaint(
                foregroundPainter: brutalCellMark(
                  states,
                  focus: lit ? c.paper : c.foreground,
                  ink: words,
                ),
                child: Padding(
                  padding:
                      layered.padding(Directionality.of(context)) ??
                      EdgeInsets.symmetric(
                        horizontal: item.label == null
                            ? 0
                            : BrutalSpacing.regular +
                                  theme.density.paddingDelta,
                      ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (item.icon != null)
                        BrutalGlyphSlot(
                          item.icon!,
                          size: layered.iconSize ?? 20,
                          color: words,
                        ),
                      if (item.icon != null && item.label != null)
                        const SizedBox(width: BrutalSpacing.small),
                      if (item.label != null)
                        brutalSlot(
                          item.label!,
                          layered.text(
                            theme.textTheme.label.copyWith(color: words),
                          ),
                          (w, s) => RawCapCenter(
                            capHeightFactor: BrutalTheme.of(context)
                                .capHeightFactor,
                            child: Text(w, maxLines: 1, style: s),
                          ),
                          maxLines: 1,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('items', items.length));
  }
}

/// Toggles in a flat ruled strip: each cell stays text colour, its glyph or words
/// paper, while it is on. Several may be on at once unless
/// [multiSelectionEnabled] is false; then it is one choice, read as a radio
/// group. Given [iconOf], each cell is a square glyph and [labelOf] names it
/// for a screen reader.
///
/// The arrows move along the strip, Space and Enter press. A null
/// [onSelectionChanged] disables it.
///
/// ```dart
/// BrutalToggleGroup<String>(options: const ['bold', 'italic', 'underline'], selected: styles, onSelectionChanged: (next) => setState(() => styles = next), labelOf: (s) => s, iconOf: (s) => Icon(icons[s]!))
/// ```
class BrutalToggleGroup<T> extends StatelessWidget {
  /// A strip of toggles over [options].
  const BrutalToggleGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelectionChanged,
    required this.labelOf,
    this.iconOf,
    this.multiSelectionEnabled = true,
    this.emptySelectionAllowed = true,
    this.semanticLabel,
    this.style,
  });

  /// The toggles, start to end.
  final List<T> options;

  /// Those on.
  final Set<T> selected;

  /// Called with the new set when a toggle is pressed; null disables it.
  final ValueChanged<Set<T>>? onSelectionChanged;

  /// Each toggle's words (or, with [iconOf], its name).
  final String Function(T value) labelOf;

  /// Each toggle's glyph; the cells show glyphs alone when given.
  final Widget Function(T value)? iconOf;

  /// Whether more than one may be on.
  final bool multiSelectionEnabled;

  /// Whether every toggle may be off.
  final bool emptySelectionAllowed;

  /// What a screen reader calls the group.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.toggleGroupStyle]: `fill` and `edge`
  /// for the strip; `foreground`, `padding`, `minimumSize` (the strip's
  /// height), `textStyle` and `iconSize` for each cell in its states.
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `iconSize`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final enabled = onSelectionChanged != null;
    final layers = [style, theme.toggleGroupStyle];
    final strip = RawStyleOf(layers, {if (!enabled) WidgetState.disabled});
    final rule = strip.ruleColor(c) ?? (enabled ? c.foreground : c.disabled);
    // The strip's height, and its width as long as its cells, as its
    // style's sizes hold them.
    final box = strip.boxOf(
      BoxConstraints.tightFor(
        height: strip.minimumSize?.height ?? theme.controlHeight,
      ),
    );
    final height = box.constrainHeight(
      strip.minimumSize?.height ?? theme.controlHeight,
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: box.copyWith(minHeight: height, maxHeight: height),
        child: BrutalSurface(
          // An on cell's ink takes the strip's corners.
          clipBehavior: Clip.antiAlias,
          decoration: strip.form(
            BrutalSurfaceDecoration(
              fill: strip.backgroundColor ?? c.surface,
              border: rule,
              foreground: c.foreground,
            ),
          ),
          child: RawSegmentedButton<T>(
            options: options,
            selected: selected,
            onSelectionChanged: onSelectionChanged,
            multiSelectionEnabled: multiSelectionEnabled,
            emptySelectionAllowed: emptySelectionAllowed,
            labelOf: labelOf,
            semanticLabel: semanticLabel,
            minimumSize: Size.zero,
            // Too wide for its room (at large text), the cells scroll inside
            // the frame.
            // No scrollbar over the cells, as over a strip of tabs.
            layoutBuilder: (context, items) => ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, item) in items.indexed) ...[
                      if (i > 0)
                        SizedBox(
                          width: theme.borderWidth,
                          child: ColoredBox(color: rule),
                        ),
                      item,
                    ],
                  ],
                ),
              ),
            ),
            itemBuilder: (context, value, states) {
              final layered = RawStyleOf(layers, states);
              final disabled = states.contains(WidgetState.disabled);
              final on = states.contains(WidgetState.selected);
              final lit = on || states.contains(WidgetState.pressed);
              final words =
                  layered.foregroundColor ??
                  (disabled
                      ? (on ? c.surface : c.disabled)
                      : lit
                      ? c.paper
                      : c.foreground);
              final icon = iconOf?.call(value);
              return ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: height - 2 * theme.borderWidth,
                ),
                child: AnimatedBrutalSurface(
                  motion: BrutalTheme.of(context).motion.color,
                  decoration: layered.formCell(
                    context,
                    BrutalSurfaceDecoration(
                      fill: lit
                          ? (disabled ? c.disabled : c.foreground)
                          : c.foreground.withValues(alpha: 0),
                      border: c.foreground.withValues(alpha: 0),
                      foreground: words,
                      borderWidth: 0,
                    ),
                  ),
                  child: CustomPaint(
                    foregroundPainter: brutalCellMark(
                      states,
                      focus: lit ? c.paper : c.foreground,
                      ink: words,
                    ),
                    child: Center(
                      widthFactor: 1,
                      child: icon != null
                          ? BrutalGlyphSlot(
                              icon,
                              size: layered.iconSize ?? 20,
                              color: words,
                            )
                          : Padding(
                              padding:
                                  layered.padding(Directionality.of(context)) ??
                                  const EdgeInsets.symmetric(
                                    horizontal: BrutalSpacing.regular,
                                  ),
                              child: RawCapCenter(
                                capHeightFactor: BrutalTheme.of(context)
                                    .capHeightFactor,
                                child: Text(
                                  labelOf(value),
                                  maxLines: 1,
                                  style: layered.text(
                                    theme.textTheme.label.copyWith(
                                      fontSize: 15,
                                      height: 20 / 15,
                                      color: words,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<T>('selected', selected))
      ..add(
        FlagProperty(
          'multiSelectionEnabled',
          value: multiSelectionEnabled,
          ifTrue: 'multiple',
        ),
      )
      ..add(
        FlagProperty(
          'enabled',
          value: onSelectionChanged != null,
          ifFalse: 'disabled',
        ),
      );
  }
}

/// Words that go somewhere: text colour, underlined on a 2 px rule. A press
/// inverts them (paper words on a text-coloured bar); the keyboard's link gets the
/// focus bar under it. A null [onPressed] greys it.
///
/// Reads [style]'s `foreground` (the text and their rule, in its states)
/// and `textStyle`, then [BrutalThemeData.linkStyle]'s.
///
/// ```dart
/// BrutalLink(Text('Terms of sale'), onPressed: () => open(terms))
/// ```
class BrutalLink extends StatelessWidget {
  /// A link reading [label].
  const BrutalLink(
    this.label, {
    super.key,
    required this.onPressed,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The text.
  final Widget label;

  /// Where it goes; null disables it.
  final VoidCallback? onPressed;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// Its style, over [BrutalThemeData.linkStyle].
  ///
  /// Reads only `foreground`, `iconColor`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `mouseCursor`, `depth`, `shadows`,
  /// `tapTargetSize`, `motion`, `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    return brutalTapTarget(
      context,
      RawStyleOf([style, theme.linkStyle], const {}),
      child: RawButton(
        mouseCursor: brutalCursor([style, theme.linkStyle]),
        onPressed: onPressed,
        focusNode: focusNode,
        autofocus: autofocus,
        role: RawButtonRole.link,
        semanticLabel: brutalTextOf(label),
        excludeSemantics: brutalTextOf(label) != null,
        builder: (context, states, _) {
          final layered = RawStyleOf([style, theme.linkStyle], states);
          final disabled = states.contains(WidgetState.disabled);
          final pressed = states.contains(WidgetState.pressed);
          final words =
              layered.foregroundColor ??
              (disabled
                  ? c.disabled
                  : pressed
                  ? c.paper
                  : c.foreground);
          return BrutalSurface(
            decoration: layered.form(
              BrutalSurfaceDecoration(
                fill: pressed
                    ? c.foreground
                    : c.foreground.withValues(alpha: 0),
                border: c.foreground.withValues(alpha: 0),
                foreground: words,
                borderWidth: 0,
                focus: states.contains(WidgetState.focused)
                    ? theme.focusColorOn(pressed ? c.foreground : c.surface)
                    : c.foreground.withValues(alpha: 0),
              ),
            ),
            child: brutalSlot(
              label,
              layered.text(
                theme.textTheme.body.copyWith(
                  color: words,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                  decorationColor: words,
                  // Under a pointer its rule goes heavy.
                  decorationThickness:
                      theme.borderWidth * (brutalPointed(states) ? 2 : 1),
                ),
              ),
              (w, s) => Text(w, style: s),
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<Widget>('label', label))
      ..add(
        FlagProperty('enabled', value: onPressed != null, ifFalse: 'disabled'),
      );
  }
}

/// Keys to press together, each a small raised cap in the rule over its
/// hard shadow. [BrutalKbd.shortcut] prints a keyboard shortcut's keys in
/// the platform's order and the reader's words (ui_core's
/// [rawShortcutKeys]: `⇧ ⌘ N` on a Mac, `Ctrl Shift N` elsewhere); the
/// plain constructor prints the [keys] it is given. A screen reader hears
/// [semanticLabel], or the shortcut in words, or the keys one after another.
///
/// Reads [style]'s `fill`, `foreground`, `edge`, `padding`, `minimumSize`
/// and `textStyle` for each cap, then [BrutalThemeData.kbdStyle]'s.
///
/// ```dart
/// const BrutalKbd.shortcut(SingleActivator(LogicalKeyboardKey.keyK, control: true))
/// ```
class BrutalKbd extends StatelessWidget {
  /// The caps for [keys].
  const BrutalKbd(this.keys, {super.key, this.semanticLabel, this.style})
    : activator = null;

  /// The caps of [activator]'s keys (a [SingleActivator] or a
  /// [CharacterActivator]), as Flutter's own menus print them.
  const BrutalKbd.shortcut(
    MenuSerializableShortcut this.activator, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : keys = const [];

  /// The keys, in the order they are held; empty for [BrutalKbd.shortcut].
  final List<String> keys;

  /// The shortcut whose keys it prints, for [BrutalKbd.shortcut].
  final MenuSerializableShortcut? activator;

  /// What a screen reader hears.
  final String? semanticLabel;

  /// Its style, over [BrutalThemeData.kbdStyle].
  ///
  /// Reads only `fill`, `foreground`, `iconColor`, `edge`, `side`, `shape`,
  /// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
  /// `fixedSize`, `textStyle`, `depth`, `shadows`, `motion`,
  /// `backgroundBuilder` and `foregroundBuilder`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.kbdStyle], const {});
    final minimum = layered.minimumSize ?? const Size(28, 28);
    final activator = this.activator;
    final keys = activator == null
        ? this.keys
        : rawShortcutKeys(context, activator);
    return Semantics(
      label:
          semanticLabel ??
          (activator == null
              ? keys.join(' ')
              : rawShortcutLabel(context, activator, appleSymbols: false)),
      excludeSemantics: true,
      child: Padding(
        // The shadows' room, so a line under the caps does not run into them.
        padding: EdgeInsetsDirectional.only(
          end: theme.shadow.offset.dx.abs(),
          bottom: theme.shadow.offset.dy.abs(),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, key) in keys.indexed) ...[
              if (i > 0) const SizedBox(width: BrutalSpacing.small),
              ConstrainedBox(
                constraints: layered.boxOf(
                  BoxConstraints(
                    minWidth: minimum.width,
                    minHeight: minimum.height,
                  ),
                ),
                child: BrutalSurface(
                  decoration: layered.on(
                    BrutalSurfaceDecoration(
                      fill: c.surface,
                      border: theme.ruleColor,
                      foreground: c.foreground,
                      shadow: theme.shadowColor,
                    ),
                  ),
                  child: Padding(
                    padding:
                        layered.padding(Directionality.of(context)) ??
                        const EdgeInsets.symmetric(
                          horizontal: BrutalSpacing.tight + 2,
                        ),
                    child: Center(
                      widthFactor: 1,
                      heightFactor: 1,
                      child: RawCapCenter(
                        capHeightFactor: BrutalTheme.of(context)
                            .capHeightFactor,
                        child: Text(
                          key,
                          maxLines: 1,
                          style: layered.text(
                            theme.textTheme.caption.copyWith(
                              letterSpacing: 0,
                              height: 16 / 12,
                              color: layered.foregroundColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<String>('keys', keys))
      ..add(
        DiagnosticsProperty<MenuSerializableShortcut>(
          'activator',
          activator,
          defaultValue: null,
        ),
      );
  }
}
