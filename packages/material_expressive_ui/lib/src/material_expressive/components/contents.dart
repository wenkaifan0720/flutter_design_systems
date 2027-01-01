/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../elevation.dart';
import '../glyphs.dart';
import '../internal/tokens/menu_tokens.g.dart';
import '../internal/tokens/standard_menu_tokens.g.dart';
import '../motion.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the title of an `ExpressiveSectionHeader` in [child] by itself. Put a
/// heading of your own in a [RawContentsHeading].
///
/// ```dart
/// const ExpressiveContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         ExpressiveSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         ExpressiveSectionHeader(Text('Configure')),
///         Text('Choose a theme.'),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// A long article that is built as it is read names its headings by their row:
///
/// ```dart
/// ExpressiveContents(
///   child: CustomScrollView(
///     slivers: [
///       RawSliverList.builder(
///         headings: const {
///           0: RawContentsEntry('Install'),
///           40: RawContentsEntry('Configure'),
///         },
///         itemCount: 90,
///         itemBuilder: (context, index) => Text('Paragraph $index'),
///       ),
///     ],
///   ),
/// )
/// ```
///
/// {@category Navigation}
class ExpressiveContents extends StatelessWidget {
  /// Shows the headings of [child].
  const ExpressiveContents({
    super.key,
    this.controller,
    this.onChanged,
    this.maxPageWidth = 720,
    required this.child,
  });

  /// Goes to a heading by its id, such as for a link, and knows which one is
  /// read.
  final RawContentsController? controller;

  /// Called with the heading that is read when people rest at another one, such
  /// as to put it in the address of the page.
  final ValueChanged<RawContentsEntry>? onChanged;

  /// How wide the page is at most. In more room it stands in the middle, together
  /// with its list, and a wheel beside them scrolls it too.
  final double maxPageWidth;

  /// The page, with its scroll view.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawContents(
    controller: controller,
    onChanged: onChanged,
    sideWidth: math.min(316, MediaQuery.textScalerOf(context).scale(216)),
    minPageWidth: 640,
    maxPageWidth: maxPageWidth,
    sideBuilder: (context, contents) => _Side(contents: contents),
    topBuilder: (context, contents) => _Top(contents: contents),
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

const _glide = Duration(milliseconds: 300);
const _glideCurve = Cubic(.2, 0, 0, 1);

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ExpressiveSpacing.s16,
        top: ExpressiveSpacing.s16,
        end: ExpressiveSpacing.s8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ExpressiveSpacing.s16,
                vertical: ExpressiveSpacing.s8,
              ),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: t.type.titleSmall.copyWith(
                  color: t.colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          Flexible(child: _List(contents: contents)),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.contents, this.onShown});

  final RawContentsDetails contents;
  final ValueChanged<RawContentsEntry>? onShown;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    return RawContentsList(
      contents: contents,
      padding: EdgeInsets.only(
        bottom: onShown == null ? MediaQuery.paddingOf(context).bottom : 0,
      ),
      markDuration: _glide,
      markCurve: _glideCurve,
      // The mark of a navigation drawer.
      markBuilder: (context) => DecoratedBox(
        decoration: ShapeDecoration(
          shape: t.shapes.full,
          color: t.colors.secondaryContainer,
        ),
      ),
      onShown: onShown,
      entryBuilder: (context, entry, states) =>
          _Entry(entry: entry, depth: contents.depthOf(entry), states: states),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final isRead = states.contains(WidgetState.selected);
    final ink = isRead
        ? t.colors.onSecondaryContainer
        : t.colors.onSurfaceVariant;
    return ExpressiveStateContainer(
      states: states,
      shape: t.shapes.full,
      color: const Color(0x00000000),
      contentColor: ink,
      focusInward: true,
      child: Container(
        constraints: BoxConstraints(
          minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsetsDirectional.fromSTEB(
          ExpressiveSpacing.s16 + depth * ExpressiveSpacing.s16,
          ExpressiveSpacing.s6,
          ExpressiveSpacing.s16,
          ExpressiveSpacing.s6,
        ),
        child: Text(
          entry.label,
          style: (isRead ? t.type.labelLargeEmphasized : t.type.labelLarge)
              .copyWith(color: ink),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: ExpressiveChromeMetrics.margin,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) {
      final t = context.expressiveTheme;
      // Its spring can pass 1.
      final shown = info.animation.drive(
        Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
      );
      return FadeTransition(
        opacity: shown,
        child: ScaleTransition(
          scale: rawReduceMotionOf(context)
              ? const AlwaysStoppedAnimation(1)
              : shown.drive(Tween(begin: .95, end: 1)),
          alignment: Alignment.topCenter,
          child: ExpressiveSurface(
            shape: t.shapes.large,
            color: t.colors.role(ExpressiveStandardMenuTokens.containerColor),
            shadowElevation: ExpressiveMenuTokens.containerElevation,
            child: Padding(
              padding: const EdgeInsets.all(ExpressiveSpacing.s4),
              child: _List(contents: contents, onShown: (_) => info.close()),
            ),
          ),
        ),
      );
    },
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final t = context.expressiveTheme, c = t.colors;
    return ExpressiveStateContainer(
      states: states,
      shape: t.shapes.none,
      // That of a bar with the page under it.
      color: c.surfaceContainer,
      contentColor: c.onSurface,
      focusInward: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: ExpressiveSpacing.s48),
        padding: EdgeInsets.symmetric(
          horizontal: margin,
          vertical: ExpressiveSpacing.s8,
        ),
        child: Row(
          spacing: ExpressiveSpacing.s8,
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: t.type.labelLarge.copyWith(color: c.onSurfaceVariant),
                sectionStyle: t.type.labelLargeEmphasized.copyWith(
                  color: c.onSurface,
                ),
              ),
            ),
            ExpressiveSpringValue(
              value: isOpen ? .5 : 0,
              motion: ExpressiveMotionKey.defaultSpatial,
              builder: (context, turns, arrow) =>
                  Transform.rotate(angle: turns * 2 * math.pi, child: arrow),
              child: ExpressiveGlyph(
                RawGlyph.expand,
                size: ExpressiveSpacing.s20,
                color: c.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
