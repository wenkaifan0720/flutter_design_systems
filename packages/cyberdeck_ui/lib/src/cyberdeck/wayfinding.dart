/// Finding one's way: [CyberdeckBreadcrumb], [CyberdeckPagination],
/// [CyberdeckStepProgress], [CyberdeckPageDots], [CyberdeckMenuBar] and
/// [CyberdeckCommandPalette].
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'actions.dart' show CyberdeckKbd;
import 'button.dart';
import 'cut.dart';
import 'label.dart';
import 'overlays.dart' show cyberdeckMenuEntryRow, cyberdeckRaise;
import 'text_field.dart';
import 'theme.dart';
import 'touched.dart';

/// A page in a [CyberdeckBreadcrumb].
@immutable
class CyberdeckBreadcrumbItem {
  /// A page called [label].
  const CyberdeckBreadcrumbItem({
    required this.label,
    this.semanticLabel,
    this.onPressed,
  });

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// The name for a screen reader; null reads the [label].
  final String? semanticLabel;

  /// Called when pressed; null for the current page.
  final VoidCallback? onPressed;
}

/// The pages above the current one, such as "Home / Orders / 1042".
///
/// ```dart
/// CyberdeckBreadcrumb(items: [CyberdeckBreadcrumbItem(label: const Text('Shelf'), onPressed: () {}), const CyberdeckBreadcrumbItem(label: Text('Books'))])
/// ```
class CyberdeckBreadcrumb extends StatelessWidget {
  /// A path with [items].
  const CyberdeckBreadcrumb({
    super.key,
    required this.items,
    this.separator,
    this.style,
  });

  /// The pages, the current one last.
  final List<CyberdeckBreadcrumbItem> items;

  /// What is between two pages; null shows an arrow.
  final Widget? separator;

  /// Its style, over [CyberdeckThemeData.breadcrumbStyle]: `padding` is around
  /// each page, and `iconSize` is for the arrow. Uses only `foregroundColor`,
  /// `iconColor`, `shape`, `borderRadius`, `corners`, `padding`, `textStyle`,
  /// `iconSize` and `mouseCursor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.breadcrumbStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final pad =
        layered.padding(dir) ??
        const EdgeInsets.symmetric(
          horizontal: CyberdeckSpacing.tight,
          vertical: CyberdeckSpacing.tight,
        );
    TextStyle words(Color ink) => cyberdeckTextOf(
      cyberdeckLabelStyle(
        context,
        theme.textTheme.caption.copyWith(color: ink),
      ),
      layered.textStyle,
    );
    return RawTapTargetScope(
      // An arrow stands as far from a short step as from a long one.
      targets: RawTapTargets.of(context).inLine,
      child: Wrap(
        spacing: CyberdeckSpacing.tight,
        runSpacing: CyberdeckSpacing.tight,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (i, item) in items.indexed) ...[
            if (i > 0)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: IconTheme.merge(
                    data: IconThemeData(
                      size: layered.iconSize ?? 14,
                      color: layered.iconColor ?? c.textFaint,
                    ),
                    child:
                        separator ??
                        cyberdeckGlyph(context, RawGlyph.chevronEnd),
                  ),
                ),
              ),
            if (item.onPressed == null || i == items.length - 1)
              Padding(
                padding: pad,
                child: cyberdeckText(
                  context,
                  item.label,
                  caps: true,
                  inherit: false,
                  style: words(c.text),
                ),
              )
            else
              RawButton(
                mouseCursor: cyberdeckCursor([style, theme.paginationStyle]),
                onPressed: item.onPressed,
                semanticLabel:
                    item.semanticLabel ?? cyberdeckSemanticLabelOf(item.label),
                builder: (context, states, _) {
                  final focused = states.contains(WidgetState.focused);
                  // Under the pointer or a finger: a finger draws no hover.
                  final touched = cyberdeckTouched(states);
                  return RawTapTargetPadding(
                    child: CyberdeckPips(
                      shown: focused,
                      color: c.focus,
                      border: border,
                      spec: const CyberdeckPipSpec.cut(4),
                      child: Padding(
                        padding: pad,
                        child: cyberdeckText(
                          context,
                          item.label,
                          caps: true,
                          inherit: false,
                          style: words(
                            touched
                                ? c.text
                                : layered.foregroundColor ?? c.lineText,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }
}

/// The numbers of a list's pages, with a button for the next and the previous
/// one.
///
/// ```dart
/// CyberdeckPagination(page: 2, pageCount: 6, onPageChanged: (_) {})
/// ```
class CyberdeckPagination extends StatelessWidget {
  /// The page [page] of [pageCount].
  const CyberdeckPagination({
    super.key,
    required this.page,
    required this.pageCount,
    required this.onPageChanged,
    this.style,
  }) : assert(pageCount >= 1);

  /// The current page; the first is 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the new page; null disables it.
  final ValueChanged<int>? onPageChanged;

  /// The style of the page numbers, over [CyberdeckThemeData.paginationStyle].
  /// `minimumSize` is 36 by 36 by default. Doesn't use `padding`. Also uses
  /// `overlayColor`, `mouseCursor`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final base = RawStyleOf([style, theme.paginationStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.small,
      corners: base.corners,
      shape: base.shape,
      borderRadius: base.borderRadius,
    );
    final start = (page - 2).clamp(1, pageCount);
    final end = (start + 4).clamp(1, pageCount);
    final pages = [for (var p = start; p <= end; p++) p];
    final words = RawWidgetsLocalizations.of(context);
    return Wrap(
      spacing: CyberdeckSpacing.tight,
      runSpacing: CyberdeckSpacing.tight,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        CyberdeckIconButton(
          icon: cyberdeckGlyph(context, RawGlyph.chevronStart),
          semanticLabel: words.previousPageTooltip,
          onPressed: onPageChanged != null && page > 1
              ? () => onPageChanged!(page - 1)
              : null,
        ),
        for (final p in pages)
          RawButton(
            key: ValueKey(p),
            mouseCursor: cyberdeckCursor([style, theme.paginationStyle]),
            selected: p == page,
            semanticSelected: p == page,
            semanticLabel: words.positionLabel(p, pageCount),
            onPressed: onPageChanged == null ? null : () => onPageChanged!(p),
            builder: (context, states, _) {
              final layered = RawStyleOf([
                style,
                theme.paginationStyle,
              ], states);
              final mark = cyberdeckMarkOf(theme, p == page);
              final active = p == page && mark == null;
              final focused = states.contains(WidgetState.focused);
              final touched = !active && cyberdeckTouched(states);
              final rest = cyberdeckMarkedFill(
                theme,
                mark != null,
                layered.backgroundColor ?? c.surface,
              );
              final size = cyberdeckIndicatorSize(
                layered,
                layered.minimumSize ?? const Size.square(36),
              );
              return RawTapTargetPadding(
                child: CyberdeckPips(
                  shown: focused,
                  color: c.focus,
                  border: border,
                  spec: const CyberdeckPipSpec.cut(6),
                  child: CyberdeckSurface(
                    style: layered,
                    fill: active
                        ? c.fill
                        : cyberdeckStateFill(
                            layered,
                            states,
                            rest: rest,
                            stated: cyberdeckTouchedFill(c, states, rest),
                          ),
                    // Under the pointer or held, the cut box takes the
                    // line's ink, as a field's: seen in dark mode too, where a
                    // grey wash barely lifts the chip.
                    edge: cyberdeckStateEdge(
                      layered,
                      active
                          ? c.fillEdge
                          : touched
                          ? c.line
                          : c.edge,
                    ),
                    width:
                        layered.side?.width ??
                        (active ? theme.stroke * 1.5 : theme.stroke),
                    foreground: active
                        ? c.onFill
                        : layered.foregroundColor ?? c.text,
                    border: border,
                    builder: (context, fg) => CustomPaint(
                      foregroundPainter: mark,
                      child: SizedBox(
                        width: size.width,
                        height: size.height,
                        child: Center(
                          child: ExcludeSemantics(
                            child: Text(
                              words
                                  .formatDecimal(p)
                                  .padLeft(2, words.formatDecimal(0)),
                              style: cyberdeckTextOf(
                                theme.textTheme.mono.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: fg,
                                ),
                                layered.textStyle,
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
        CyberdeckIconButton(
          icon: cyberdeckGlyph(context, RawGlyph.chevronEnd),
          semanticLabel: words.nextPageTooltip,
          onPressed: onPageChanged != null && page < pageCount
              ? () => onPageChanged!(page + 1)
              : null,
        ),
      ],
    );
  }
}

/// A step of a [CyberdeckStepProgress].
@immutable
class CyberdeckStep {
  /// A step called [label].
  const CyberdeckStep({required this.label, this.subtitle});

  /// The label. A [Text] is written in capitals.
  final Widget label;

  /// More text below the label.
  final Widget? subtitle;
}

/// The steps of a task, such as a checkout, and which one is current.
///
/// ```dart
/// const CyberdeckStepProgress(currentStep: 1, steps: [CyberdeckStep(label: Text('Details')), CyberdeckStep(label: Text('Confirm'))])
/// ```
class CyberdeckStepProgress extends StatelessWidget {
  /// Steps of which [currentStep] is current.
  const CyberdeckStepProgress({
    super.key,
    required this.steps,
    required this.currentStep,
    this.style,
  });

  /// The steps in their order.
  final List<CyberdeckStep> steps;

  /// The index of the current step.
  final int currentStep;

  /// Its style, over [CyberdeckThemeData.stepProgressStyle]: `backgroundColor`
  /// is for the steps that are reached, `sideColor` or `side` for the others.
  /// `minimumSize` is 28 by 28 by default. Doesn't use `foregroundColor` and
  /// `padding`. Also uses `iconSize`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.stepProgressStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.extraSmall,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final reached = layered.backgroundColor ?? c.fill;
    final size = cyberdeckIndicatorSize(
      layered,
      layered.minimumSize ?? const Size.square(28),
    );
    final words = RawWidgetsLocalizations.of(context);
    return Wrap(
      spacing: CyberdeckSpacing.medium,
      runSpacing: CyberdeckSpacing.small,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, step) in steps.indexed) ...[
          if (i > 0)
            SizedBox(
              width: 24,
              height: 2,
              child: ColoredBox(color: i <= currentStep ? c.fillEdge : c.rule),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: ShapeDecoration(
                  color: i <= currentStep ? reached : c.surface,
                  shape: border.copyWith(
                    side: BorderSide(
                      color: i <= currentStep
                          ? c.fillEdge
                          : layered.side?.color ?? layered.sideColor ?? c.edge,
                      width: layered.side?.width ?? theme.stroke * 1.5,
                    ),
                  ),
                ),
                child: SizedBox(
                  width: size.width,
                  height: size.height,
                  child: Center(
                    child: i < currentStep
                        ? cyberdeckGlyph(
                            context,
                            RawGlyph.check,
                            size: layered.iconSize ?? 15,
                            color: c.onFill,
                          )
                        : Text(
                            words
                                .formatDecimal(i + 1)
                                .padLeft(2, words.formatDecimal(0)),
                            style: theme.textTheme.mono.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: i == currentStep ? c.onFill : c.textMuted,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: CyberdeckSpacing.small),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  cyberdeckText(
                    context,
                    step.label,
                    caps: true,
                    inherit: false,
                    style: cyberdeckTextOf(
                      cyberdeckLabelStyle(
                        context,
                        theme.textTheme.caption.copyWith(
                          color: i <= currentStep ? c.text : c.textMuted,
                        ),
                      ),
                      layered.textStyle,
                    ),
                  ),
                  if (step.subtitle case final detail?)
                    cyberdeckText(
                      context,
                      detail,
                      style: theme.textTheme.secondary,
                    ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Dots that show which of several pages is open, as below a carousel.
///
/// ```dart
/// CyberdeckPageDots(count: 4, selectedIndex: 1, onChanged: (_) {})
/// ```
class CyberdeckPageDots extends StatelessWidget {
  /// Dots for [count] pages.
  const CyberdeckPageDots({
    super.key,
    required this.count,
    required this.selectedIndex,
    this.onChanged,
    this.style,
  });

  /// How many pages there are.
  final int count;

  /// The index of the current page.
  final int selectedIndex;

  /// Called with the index of a pressed dot; null: they can't be pressed.
  final ValueChanged<int>? onChanged;

  /// Its style, over [CyberdeckThemeData.pageDotsStyle]: `backgroundColor` is
  /// for the current dot, `sideColor` for the others, and `side` is the outline
  /// of all. `minimumSize` is that of the current dot, 20 by 8 by default.
  /// Doesn't use `foregroundColor`, `shape`, `borderRadius`, `corners`,
  /// `padding` and `textStyle`. Also uses `mouseCursor` and `motion`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf(
      [style, theme.pageDotsStyle],
      {if (onChanged == null) WidgetState.disabled},
    );
    final activeInk =
        layered.backgroundColor ??
        (c.brightness == Brightness.dark ? c.fill : c.fillEdge);
    final size = cyberdeckIndicatorSize(
      layered,
      layered.minimumSize ?? const Size(20, 8),
    );
    final words = RawWidgetsLocalizations.of(context);
    final side = math.max(
      CyberdeckSpacing.tight,
      (RawTapTargets.of(context).sizeOn().width - size.height) / 2,
    );
    return Semantics(
      label: words.positionLabel(selectedIndex + 1, count),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < count; i++)
            RawButton(
              mouseCursor: cyberdeckCursor([style, theme.pageDotsStyle]),
              onPressed: onChanged == null ? null : () => onChanged!(i),
              semanticLabel: words.positionLabel(i + 1, count),
              semanticSelected: i == selectedIndex,
              // Each slot is its dot's length and one gap as wide as the
              // reach a finger or a pointer needs round a short dot, so the
              // gaps either side of the current page's long dot are the
              // others' and the row is centred on its dots.
              builder: (context, states, _) => RawTapTargetPadding(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  // The keys' pips stand round the dot; under the pointer or
                  // a press another page's dot is outlined in the line's
                  // ink and takes the text's, as a checkbox's box does.
                  child: CyberdeckPips(
                    shown: states.contains(WidgetState.focused),
                    color: c.focus,
                    border: const RoundedRectangleBorder(),
                    spec: const CyberdeckPipSpec.cut(3),
                    child: _DotReticle(
                      shown: i != selectedIndex && cyberdeckTouched(states),
                      color: c.line,
                      child: AnimatedContainer(
                        duration: RawMotion.durationOf(
                          CyberdeckMotion.of(
                            context,
                            own: layered.motion,
                          ).state,
                        ),
                        curve: RawMotion.curveOf(
                          CyberdeckMotion.of(
                            context,
                            own: layered.motion,
                          ).state,
                        ),
                        width: i == selectedIndex ? size.width : size.height,
                        height: size.height,
                        decoration: BoxDecoration(
                          color: i == selectedIndex
                              ? activeInk
                              : cyberdeckTouchedFill(
                                  c,
                                  states,
                                  layered.sideColor ?? c.rule,
                                ),
                          border: Border.fromBorderSide(
                            cyberdeckStateSide(
                              layered.at(states),
                              i == selectedIndex
                                  ? c.fillEdge
                                  : cyberdeckTouched(states)
                                  ? c.line
                                  : c.edge,
                              1,
                              background: i == selectedIndex
                                  ? c.background
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// A page's dot is 8 px: the line that outlines a larger part under the
// pointer stands off it here, a box 4 px out, where it can be seen.
class _DotReticle extends StatelessWidget {
  const _DotReticle({
    required this.shown,
    required this.color,
    required this.child,
  });

  final bool shown;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      Positioned(
        left: -4,
        top: -4,
        right: -4,
        bottom: -4,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: shown ? color : color.withValues(alpha: 0),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// The menus of a desktop app in a row, such as "File" and "Edit".
///
/// ```dart
/// CyberdeckMenuBar(menus: [RawMenuEntry(label: 'File', children: [RawMenuEntry(label: 'New', onPressed: () {})])])
/// ```
class CyberdeckMenuBar extends StatelessWidget {
  /// A bar with [menus].
  const CyberdeckMenuBar({
    super.key,
    required this.menus,
    this.semanticLabel,
    this.style,
    this.menuStyle,
  });

  /// The menus.
  final List<RawMenuEntry> menus;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The style of the bar and its titles, over
  /// [CyberdeckThemeData.menuBarStyle]: `sideColor` or `side` is the line below
  /// it; `overlayColor`, `shape`, `corners` and `textStyle` are for a title.
  /// Also uses `overlayColor`.
  final CyberdeckStyle? style;

  /// The style of the menus, over [CyberdeckThemeData.menuStyle], as
  /// [CyberdeckMenu.style]. They are 180 to 280 wide, unless `minimumSize`
  /// makes them wider.
  final CyberdeckStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final bar = RawStyleOf([style, theme.menuBarStyle], const {});
    final panel = RawStyleOf([menuStyle, theme.menuStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.small,
      corners: bar.corners,
      shape: bar.shape,
      borderRadius: bar.borderRadius,
    );
    final panelBorder = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: panel.corners,
      shape: panel.shape,
      borderRadius: panel.borderRadius,
    );
    final least = panel.minimumSize?.width ?? 180;
    return RawMenuBar(
      motion: RawMotion.none,
      menus: menus,
      semanticLabel: semanticLabel,
      barBuilder: (context, items) => DecoratedBox(
        decoration: BoxDecoration(
          color: bar.backgroundColor ?? c.surface,
          border: Border(
            bottom: bar.side ?? BorderSide(color: bar.sideColor ?? c.rule),
          ),
        ),
        child: Padding(
          padding:
              bar.padding(dir) ??
              const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.small,
                vertical: CyberdeckSpacing.tight,
              ),
          child: Row(mainAxisSize: MainAxisSize.min, children: items),
        ),
      ),
      dividerBuilder: (context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: CyberdeckSpacing.tight),
        child: SizedBox(height: 1, child: ColoredBox(color: c.rule)),
      ),
      surfaceBuilder: (context, info, items) => CyberdeckTheme(
        data: theme,
        child: cyberdeckSized(
          panel,
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: least,
              maxWidth: info.maxSize.width.clamp(least, math.max(least, 280)),
              maxHeight: info.maxSize.height,
            ),
            child: cyberdeckRowsPanel(
              context,
              color: panel.backgroundColor ?? c.raised,
              shape: panelBorder.copyWith(
                side:
                    panel.side ??
                    BorderSide(
                      color: panel.sideColor ?? c.fillEdge,
                      width: theme.stroke * 1.5,
                    ),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  vertical: CyberdeckSpacing.tight,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: items,
                ),
              ),
            ),
          ),
        ),
      ),
      itemBuilder: (context, entry, level, states) {
        if (level == RawMenuLevel.menu) {
          return cyberdeckMenuEntryRow(
            context,
            entry,
            menus,
            states,
            style: menuStyle,
          );
        }
        final off = states.contains(WidgetState.disabled);
        final active =
            !off &&
            (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused) ||
                states.contains(WidgetState.selected) ||
                states.contains(WidgetState.pressed));
        final own = RawStyleOf([style, theme.menuBarStyle], states);
        final rest = own.backgroundColor ?? c.surface;
        final fill = cyberdeckStateFill(
          own,
          states,
          rest: rest,
          stated: active ? c.fill : rest,
        );
        final overlaid = own.overlayColor?.resolve(states) != null;
        final ink = off
            ? c.textFaint
            : active && !overlaid
            ? c.onFill
            : own.foregroundColor ?? c.text;
        return RawTapTargetPadding(
          child: CyberdeckSurface(
            fill: fill,
            edge: active && !overlaid ? c.fillEdge : rest,
            foreground: ink,
            border: border,
            builder: (context, fg) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CyberdeckSpacing.medium,
                vertical: CyberdeckSpacing.small,
              ),
              child: DefaultTextStyle(
                style: cyberdeckTextOf(
                  cyberdeckLabelStyle(
                    context,
                    theme.textTheme.caption.copyWith(color: fg),
                  ),
                  own.textStyle,
                ),
                child: cyberdeckCaps(
                  context,
                  entry.labelWidget ?? Text(entry.label),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A field that finds actions by their names. Show it above the page with
/// [showCyberdeckCommandPalette].
///
/// ```dart
/// CyberdeckCommandPalette(commands: [RawCommand(label: 'Add book', onPressed: () {})])
/// ```
class CyberdeckCommandPalette extends StatelessWidget {
  /// A field that searches [commands].
  const CyberdeckCommandPalette({
    super.key,
    required this.commands,
    this.onSelected,
    this.hintText,
    this.maxHeight = 320,
    this.autofocus = false,
    this.empty,
    this.style,
  });

  /// The actions.
  final List<RawCommand> commands;

  /// Called with the action that is chosen.
  final ValueChanged<RawCommand>? onSelected;

  /// Shown while the field is empty; null takes
  /// [RawWidgetsLocalizations.searchFieldLabel], in the app's language.
  final String? hintText;

  /// The largest height of the list.
  final double maxHeight;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// What is shown when nothing is found; null takes
  /// [RawWidgetsLocalizations.noResultsLabel], in the app's language.
  final Widget? empty;

  /// Its style, over [CyberdeckThemeData.commandPaletteStyle]:
  /// `foregroundColor`, `overlayColor`, `textStyle` and `minimumSize` are for
  /// the rows. Also uses `overlayColor`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final dir = Directionality.of(context);
    final layered = RawStyleOf([style, theme.commandPaletteStyle], const {});
    final border = cyberdeckBorder(
      theme,
      RawCorner.large,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final ground = layered.backgroundColor ?? c.raised;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: ground,
        shape: border.copyWith(
          side:
              layered.side ??
              BorderSide(
                color: layered.sideColor ?? c.fillEdge,
                width: theme.stroke * 1.5,
              ),
        ),
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: border, textDirection: dir),
        child: Padding(
          padding:
              layered.padding(dir) ??
              const EdgeInsets.all(CyberdeckSpacing.regular),
          child: RawCommandPalette(
            focusedByKeysOnly: true,
            commands: commands,
            onSelected: onSelected,
            maxHeight: maxHeight,
            autofocus: autofocus,
            fieldBuilder: (context, field) => CyberdeckTextField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              leading: cyberdeckGlyph(
                context,
                RawGlyph.search,
                size: 18,
                color: c.textMuted,
              ),
              onEditingComplete: field.submit,
            ),
            groupBuilder: (context, group) => Padding(
              padding: const EdgeInsets.fromLTRB(
                CyberdeckSpacing.small,
                CyberdeckSpacing.medium,
                CyberdeckSpacing.small,
                CyberdeckSpacing.tight,
              ),
              child: DefaultTextStyle(
                style: cyberdeckLabelStyle(
                  context,
                  theme.textTheme.caption.copyWith(color: c.textMuted),
                ),
                child: cyberdeckCaps(context, Text(group)),
              ),
            ),
            emptyBuilder: (context) => Padding(
              padding: const EdgeInsets.all(CyberdeckSpacing.large),
              child: cyberdeckText(
                context,
                empty ??
                    Text(RawWidgetsLocalizations.of(context).noResultsLabel),
                style: theme.textTheme.secondary,
              ),
            ),
            itemBuilder: (context, command, states) {
              final row = RawStyleOf([
                style,
                theme.commandPaletteStyle,
              ], states);
              final active =
                  states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.pressed);
              final fill = cyberdeckStateFill(
                row,
                states,
                rest: ground,
                stated: active ? c.fill : ground,
              );
              final overlaid = row.overlayColor?.resolve(states) != null;
              final ink = active && !overlaid
                  ? c.onFill
                  : row.foregroundColor ?? c.text;
              return ConstrainedBox(
                constraints: cyberdeckConstraints(row, minHeight: 40),
                child: ColoredBox(
                  color: fill,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CyberdeckSpacing.medium,
                      vertical: CyberdeckSpacing.small,
                    ),
                    child: Row(
                      children: [
                        if (command.leading case final sign?)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              end: CyberdeckSpacing.small,
                            ),
                            child: IconTheme.merge(
                              data: IconThemeData(color: ink, size: 18),
                              child: sign,
                            ),
                          ),
                        Expanded(
                          child: cyberdeckEntryLabel(
                            command.label,
                            command.labelWidget,
                            style: cyberdeckTextOf(
                              theme.textTheme.body.copyWith(color: ink),
                              row.textStyle,
                            ),
                          ),
                        ),
                        if (command.shortcut != null)
                          CyberdeckKbd(keys: command.shortcut!.split('+')),
                      ],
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
}

/// Shows a [CyberdeckCommandPalette] above the page. [hintText] is shown while
/// its field is empty.
///
/// [style] uses only `backgroundColor`, `foregroundColor`, `sideColor`,
/// `overlayColor`, `side`, `shape`, `borderRadius`, `corners`, `padding`,
/// `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
///
/// ```dart
/// showCyberdeckCommandPalette(context: context, commands: [RawCommand(label: 'Settings', onPressed: () {})])
/// ```
Future<RawCommand?> showCyberdeckCommandPalette({
  required BuildContext context,
  required List<RawCommand> commands,
  String? hintText,
  CyberdeckStyle? style,
}) => cyberdeckRaise<RawCommand>(
  context: context,
  steady: true,
  builder: (dialogContext) => RawPageSemantics(
    label: RawWidgetsLocalizations.of(dialogContext).commandPaletteLabel,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: CyberdeckCommandPalette(
        commands: commands,
        hintText: hintText,
        style: style,
        autofocus: true,
        onSelected: (cmd) {
          Navigator.of(dialogContext).pop(cmd);
          cmd.onPressed?.call();
        },
      ),
    ),
  ),
);
