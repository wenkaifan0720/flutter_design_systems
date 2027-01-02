/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../parts/subtle.dart';
import '../theme.dart';
import 'input/field_core.dart';
import 'pressable/pressable.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Lists the headings of a page, marks the one that is read and goes to any.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the titles of sections, lists and forms in [child] by itself. Put a
/// heading of your own in a [RawContentsHeading].
///
/// ```dart
/// const Fluent2Contents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         Fluent2SectionHeader(Text('Install')),
///         Text('Add the package.'),
///         Fluent2SectionHeader(Text('Configure')),
///         Text('Choose a theme.'),
///       ],
///     ),
///   ),
/// )
/// ```
///
/// In a `Fluent2Scaffold` with `scroll: false` and `EdgeInsets.zero` as its
/// padding, the scroll bar is at the edge of the window.
///
/// A long article that is built as it is read names its headings by their row:
///
/// ```dart
/// Fluent2Contents(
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
class Fluent2Contents extends StatelessWidget {
  /// Shows the headings of [child].
  const Fluent2Contents({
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
    sideWidth: math.min(300, MediaQuery.textScalerOf(context).scale(200)),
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

class _Side extends StatelessWidget {
  const _Side({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: t.spacing.l,
        top: Fluent2Layout.gutter(context),
        end: t.spacing.l,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Text(
              RawWidgetsLocalizations.of(context).contentsLabel,
              style: t.body1Strong.c(t.colors.neutralForeground1),
            ),
          ),
          SizedBox(height: t.spacing.s),
          Flexible(
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: MediaQuery.paddingOf(context).bottom,
                  width: _mark,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: t.colors.neutralStroke2,
                      borderRadius: BorderRadius.circular(t.radiusSmall),
                    ),
                  ),
                ),
                RawContentsList(
                  contents: contents,
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                  markDuration: t.motion.slow,
                  markCurve: t.motion.decelerateMax,
                  markBuilder: (context) => const _Mark(),
                  entryBuilder: (context, entry, states) => _Entry(
                    entry: entry,
                    depth: contents.depthOf(entry),
                    states: states,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// As wide as the mark of an upright tab.
const double _mark = 3;

class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SizedBox(
        width: _mark,
        height: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.colors.compoundBrandStroke,
            borderRadius: BorderRadius.circular(t.radiusSmall),
          ),
        ),
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    return RawContentsMenu(
      contents: contents,
      pagePadding: Fluent2Layout.gutter(context),
      gap: t.spacing.xxs,
      buttonBuilder: (context, anchor, margin) => RawButton(
        onPressed: anchor.toggle,
        expanded: anchor.isOpen,
        builder: (context, states, _) =>
            _face(context, states, margin, isOpen: anchor.isOpen),
      ),
      overlayBuilder: (context, info) => FadeTransition(
        // Its spring can pass 1.
        opacity: info.animation.drive(
          Animatable<double>.fromCallback((v) => v.clamp(0.0, 1.0)),
        ),
        child: Fluent2PopoverSurface(
          child: RawContentsList(
            contents: contents,
            markDuration: t.motion.normal,
            markCurve: t.motion.easyEase,
            markBuilder: (context) => DecoratedBox(
              decoration: BoxDecoration(
                color: fluent2SubtleStep(t, t.colors.subtleBackgroundSelected),
                borderRadius: BorderRadius.circular(t.radiusMedium),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: _Mark(),
              ),
            ),
            onShown: (_) => info.close(),
            entryBuilder: (context, entry, states) => _Entry(
              entry: entry,
              depth: contents.depthOf(entry),
              states: states,
              isInPanel: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final t = context.fluent2Theme, c = t.colors;
    return _Ringed(
      isShown: states.contains(WidgetState.focused),
      child: Container(
        constraints: BoxConstraints(
          minHeight: math.max(40, RawTapTargets.of(context).sizeOn().height),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: margin,
          vertical: t.spacing.s,
        ),
        decoration: BoxDecoration(
          color: states.contains(WidgetState.pressed)
              ? fluent2SubtleStep(t, c.subtleBackgroundPressed)
              : states.contains(WidgetState.hovered)
              ? fluent2SubtleStep(t, c.subtleBackgroundHover)
              : null,
          border: Border(bottom: BorderSide(color: c.neutralStroke2)),
        ),
        child: Row(
          spacing: t.spacing.s,
          children: [
            Expanded(
              child: RawContentsTitle(
                contents: contents,
                style: t.body1.c(c.neutralForeground3),
                sectionStyle: t.body1Strong.c(c.neutralForeground1),
              ),
            ),
            AnimatedRotation(
              turns: isOpen ? .5 : 0,
              duration: Fluent2Motion.of(context, t.motion.normal),
              curve: t.motion.easyEase,
              child: Icon(
                Fluent2Icons.chevronDown16,
                size: 16,
                color: c.neutralForeground3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
    this.isInPanel = false,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInPanel;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme, c = t.colors;
    final isRead = states.contains(WidgetState.selected),
        isHovered = states.contains(WidgetState.hovered),
        isPressed = states.contains(WidgetState.pressed);
    return _Ringed(
      isShown: states.contains(WidgetState.focused),
      child: Container(
        constraints: BoxConstraints(
          minHeight: math.max(
            isInPanel ? 32 : 28,
            RawTapTargets.of(context).sizeOn().height,
          ),
        ),
        decoration: BoxDecoration(
          color: !isInPanel || isRead
              ? null
              : isPressed
              ? fluent2SubtleStep(t, c.subtleBackgroundPressed)
              : isHovered
              ? fluent2SubtleStep(t, c.subtleBackgroundHover)
              : null,
          borderRadius: BorderRadius.circular(t.radiusMedium),
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: EdgeInsetsDirectional.fromSTEB(
          t.spacing.m + depth * t.spacing.m,
          t.spacing.xs,
          t.spacing.s,
          t.spacing.xs,
        ),
        child: Text(
          entry.label,
          style: (isRead ? t.body1Strong : t.body1).c(
            isRead || isInPanel
                ? c.neutralForeground1
                : isHovered
                ? c.neutralForeground2Hover
                : c.neutralForeground2,
          ),
        ),
      ),
    );
  }
}

class _Ringed extends StatelessWidget {
  const _Ringed({required this.isShown, required this.child});

  final bool isShown;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      child,
      if (isShown)
        const Positioned.fill(child: IgnorePointer(child: Fluent2FocusRing())),
    ],
  );
}
