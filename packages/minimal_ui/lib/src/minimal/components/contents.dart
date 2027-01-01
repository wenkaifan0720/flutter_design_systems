/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../glyphs.dart';
import '../helpers/cap_label.dart';
import '../helpers/controls.dart';
import '../helpers/field.dart';
import '../helpers/kit_paint.dart';
import '../theme.dart';
import 'pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the titles of a `MinimalSection` and a `MinimalFormSection` in
/// [child] by itself. Put a heading of your own in a [RawContentsHeading].
///
/// ```dart
/// MinimalContents(child: SingleChildScrollView(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: const [MinimalSection(title: 'Install', child: Text('Add the package.')), MinimalSection(title: 'Configure', child: Text('Choose a theme.'))])))
/// ```
///
/// A long article that is built as it is read names its headings by their row:
///
/// ```dart
/// MinimalContents(
///   child: CustomScrollView(
///     slivers: [
///       RawSliverList.builder(
///         headings: const {0: RawContentsEntry('Install'), 40: RawContentsEntry('Configure')},
///         itemCount: 90,
///         itemBuilder: (context, index) => Text('Paragraph $index'),
///       ),
///     ],
///   ),
/// )
/// ```
class MinimalContents extends StatelessWidget {
  /// Shows the headings of [child].
  const MinimalContents({
    super.key,
    this.controller,
    this.onChanged,
    this.maxPageWidth = 720,
    required this.child,
  });

  /// Goes to a heading by its id, such as for a link, and knows which one is
  /// read.
  final RawContentsController? controller;

  /// Called with the heading that is read when people have gone to another one
  /// and rest there, such as to put it in the address of the page.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// The most the width of the page can be, with its padding. In more room it
  /// stands in the middle, together with its list.
  final double maxPageWidth;

  /// The page, with its scroll view. On a `MinimalScaffold` set `scroll` to
  /// false.
  final Widget child;

  static const double _side = 200, _page = 640;

  @override
  Widget build(BuildContext context) => RawContents(
    controller: controller,
    onChanged: onChanged,
    // Large text needs more room, and sooner gets the button.
    sideWidth: math.min(
      _side * 1.5,
      MediaQuery.textScalerOf(context).scale(_side),
    ),
    minPageWidth: _page,
    maxPageWidth: maxPageWidth,
    sideBuilder: (context, contents) => _Side(contents: contents),
    topBuilder: (context, contents) =>
        _Top(contents: contents, maxPageWidth: maxPageWidth),
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawContentsController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(ObjectFlagProperty.has('onChanged', onChanged))
      ..add(DoubleProperty('maxPageWidth', maxPageWidth, defaultValue: 720));
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, motion = MinimalMotion.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: MinimalSpacing.s16,
        top: MinimalSpacing.s20,
        end: MinimalChromeMetrics.gutter,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Text(
              RawWidgetsLocalizations.of(context).contentsLabel,
              style: t.caption.medium.c(t.foreground),
            ),
          ),
          const SizedBox(height: MinimalSpacing.s8),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: BorderDirectional(start: t.rule),
              ),
              child: RawContentsList(
                contents: contents,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                markDuration: motion.slow,
                markCurve: motion.curve,
                markBuilder: (context) => Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: SizedBox(
                    width: 2,
                    height: double.infinity,
                    child: ColoredBox(color: t.primary),
                  ),
                ),
                entryBuilder: (context, entry, states) => _Entry(
                  entry: entry,
                  states: states,
                  depth: contents.depthOf(entry),
                  style: t.caption,
                  color: states.contains(WidgetState.hovered)
                      ? t.foreground
                      : t.mutedForeground,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents, required this.maxPageWidth});

  final RawContentsDetails contents;
  final double maxPageWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // The button goes from edge to edge, and begins and ends with the page,
      // as its list does on a phone.
      final page = math.min(box.maxWidth, maxPageWidth),
          margin = (box.maxWidth - page) / 2 + MinimalChromeMetrics.gutter,
          width = box.maxWidth - 2 * margin;
      return RawPopover(
        placement: const RawPopoverPlacement(
          gap: MinimalSpacing.s4,
          // Its own padding keeps it off the edges.
          margin: 0,
          matchAnchorWidth: false,
        ),
        semanticLabel: RawWidgetsLocalizations.of(context).contentsLabel,
        anchorBuilder: (context, anchor) => _button(
          context,
          margin,
          width,
          anchor.toggle,
          isOpen: anchor.isOpen,
        ),
        overlayBuilder: (context, info) => Padding(
          padding: EdgeInsets.fromLTRB(margin, 0, margin, MinimalSpacing.s8),
          child: minimalKitPresence(
            context,
            info,
            MinimalKitPanel(
              width: box.maxWidth < MinimalLayout.compact
                  ? width
                  : math.min(360, width),
              maxHeight: info.maxSize.height - MinimalSpacing.s8,
              child: _entries(context, info.close),
            ),
          ),
        ),
      );
    },
  );

  Widget _button(
    BuildContext context,
    double margin,
    double width,
    VoidCallback toggle, {
    required bool isOpen,
  }) {
    final t = context.minimalTheme, motion = MinimalMotion.of(context);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(border: Border(bottom: t.rule)),
      child: MinimalPressable(
        onPressed: toggle,
        radius: 0,
        child: Container(
          constraints: BoxConstraints(
            minHeight: math.max(40, minimalTapTargetHeight(context)),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: margin,
            vertical: MinimalSpacing.s8,
          ),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width / 3),
                child: minimalCapLabel(
                  Text(
                    RawWidgetsLocalizations.of(context).contentsLabel,
                    style: t.caption.c(t.mutedForeground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: MinimalSpacing.s8),
              Expanded(
                child: minimalCapLabel(
                  Text(
                    contents.current.label,
                    style: t.caption.medium.c(t.foreground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: MinimalSpacing.s8),
              AnimatedRotation(
                turns: isOpen ? .5 : 0,
                duration: motion.fast,
                curve: motion.curve,
                child: MinimalGlyph(
                  RawGlyph.expand,
                  size: MinimalIconSize.i14,
                  color: t.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _entries(BuildContext context, VoidCallback close) {
    final t = context.minimalTheme, motion = MinimalMotion.of(context);
    return RawContentsList(
      contents: contents,
      padding: const EdgeInsets.all(MinimalSpacing.s4),
      markDuration: motion.slow,
      markCurve: motion.curve,
      markBuilder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          color: t.colors.selection,
          shape: t.shapes.small,
        ),
      ),
      onShown: (_) => close(),
      entryBuilder: (context, entry, states) => _Entry(
        entry: entry,
        states: states,
        depth: contents.depthOf(entry),
        style: t.body,
        color: t.foreground,
        hoverColor: t.muted,
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.states,
    required this.depth,
    required this.style,
    required this.color,
    this.hoverColor,
  });

  final RawContentsEntry entry;
  final Set<WidgetState> states;
  final int depth;
  final TextStyle style;
  final Color color;
  final Color? hoverColor;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme;
    final isRead = states.contains(WidgetState.selected);
    return Container(
      constraints: BoxConstraints(
        minHeight: math.max(28, minimalTapTargetHeight(context)),
      ),
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsetsDirectional.fromSTEB(
        MinimalSpacing.s12 + depth * MinimalSpacing.s12,
        MinimalSpacing.s4,
        MinimalSpacing.s8,
        MinimalSpacing.s4,
      ),
      decoration: ShapeDecoration(
        color: states.contains(WidgetState.hovered) && !isRead
            ? hoverColor
            : null,
        shape: t.shapes.small,
      ),
      foregroundDecoration: minimalFocusEdge(
        t,
        shown: states.contains(WidgetState.focused),
        shape: t.shapes.small,
      ),
      child: Text(
        entry.label,
        style: (isRead ? style.medium : style).c(isRead ? t.foreground : color),
      ),
    );
  }
}
