/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material.dart';
import 'select.dart';
import 'shared/control_light.dart';
import 'shared/glyphs.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [ApplianceSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const ApplianceContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         ApplianceSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         ApplianceSectionHeader(Text('Configure')),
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
/// ApplianceContents(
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
class ApplianceContents extends StatelessWidget {
  /// Shows the headings of [child].
  const ApplianceContents({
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
    final theme = ApplianceTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ApplianceSpacing.regular,
        top: ApplianceSpacing.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(
                left: ApplianceSpacing.medium,
                right: ApplianceSpacing.medium,
                bottom: ApplianceSpacing.small,
              ),
              child: Text(
                upperCaseFor(
                  RawWidgetsLocalizations.of(context).contentsLabel,
                  Localizations.maybeLocaleOf(context),
                ),
                style: theme.textTheme.legend,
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
  // Null beside the page.
  final ValueChanged<RawContentsEntry>? onShown;

  @override
  Widget build(BuildContext context) => RawContentsList(
    contents: contents,
    padding: EdgeInsets.only(
      bottom: onShown == null ? MediaQuery.paddingOf(context).bottom : 0,
    ),
    onShown: onShown,
    entryBuilder: (context, entry, states) =>
        _Entry(entry: entry, depth: contents.depthOf(entry), states: states),
  );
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
    final theme = ApplianceTheme.of(context), c = theme.colors;
    final isRead = states.contains(WidgetState.selected);
    final isDown = isRead || states.contains(WidgetState.pressed);
    // The lamp is that of the keys. Under a pointer the row has a quiet fill.
    final lamp = applianceControlLight(states);
    final backlight = lamp == 0 && states.contains(WidgetState.hovered)
        ? c.text.withValues(alpha: 0.08)
        : c.signal.withValues(alpha: isDown ? 0 : lamp * 0.16);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(36, RawTapTargets.of(context).sizeOn().height),
      ),
      child: AnimatedApplianceSurface(
        decoration: ApplianceSurfaceDecoration(
          top: isDown ? c.keyDownTop : backlight,
          bottom: isDown ? c.keyDownBottom : backlight,
          lift: isDown ? -0.6 : 0,
          travel: isDown ? 0.6 : 0,
          radius: BorderRadius.circular(
            theme.radiusTrough - ApplianceSpacing.tight,
          ),
          foreground: c.text,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            ApplianceSpacing.medium + depth * ApplianceSpacing.regular,
            ApplianceSpacing.small,
            ApplianceSpacing.medium,
            ApplianceSpacing.small,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            heightFactor: 1,
            child: Text(
              entry.label,
              style: theme.textTheme.body.copyWith(
                fontSize: 15,
                color: isDown || lamp > 0 ? c.text : c.textMuted,
                fontWeight: isRead ? FontWeight.w600 : FontWeight.w500,
                decoration: lamp > 0 ? TextDecoration.underline : null,
                decorationColor: c.signal.withValues(alpha: lamp),
                decorationThickness: 1.5,
              ),
            ),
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
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: ApplianceSpacing.pageMargin(MediaQuery.widthOf(context)),
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => ApplianceMenuReveal(
      animation: info.animation,
      below: info.side == RawPopoverSide.below,
      child: ApplianceMenuPlate(
        scroll: false,
        child: _List(contents: contents, onShown: (_) => info.close()),
      ),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final theme = ApplianceTheme.of(context), c = theme.colors;
    final lamp = applianceControlLight(states);
    final fill = states.contains(WidgetState.pressed)
        ? 0.1
        : states.contains(WidgetState.hovered)
        ? 0.05
        : 0.0;
    return ApplianceHousing(
      seam: AxisDirection.down,
      child: ColoredBox(
        color: c.text.withValues(alpha: fill),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: theme.controlHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: ApplianceSpacing.small,
            ),
            child: Row(
              spacing: ApplianceSpacing.small,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: theme.textTheme.secondary,
                    sectionStyle: theme.textTheme.body.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: lamp > 0 ? TextDecoration.underline : null,
                      decorationColor: c.signal.withValues(alpha: lamp),
                      decorationThickness: 1.5,
                    ),
                  ),
                ),
                IconTheme.merge(
                  data: IconThemeData(
                    size: 20,
                    color: Color.lerp(c.textMuted, c.signalText, lamp),
                  ),
                  child: isOpen
                      ? applianceCollapseGlyph(context)
                      : applianceExpandGlyph(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
