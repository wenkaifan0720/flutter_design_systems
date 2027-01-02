/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'controls.dart';
import 'frames.dart';
import 'helpers/icon_slot.dart';
import 'helpers/moulded.dart';
import 'helpers/panel.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [NeumorphicSectionHeader] on the page, and
/// each title in a [RawContentsHeading].
///
/// ```dart
/// const NeumorphicContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         NeumorphicSectionHeader(title: Text('Install')),
///         Text('Add the package.'),
///         NeumorphicSectionHeader(title: Text('Configure')),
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
/// NeumorphicContents(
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
class NeumorphicContents extends StatelessWidget {
  /// Shows the headings of [child].
  const NeumorphicContents({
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
    final t = NeumorphicTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 20, top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 20, 8),
              child: Text(
                RawWidgetsLocalizations.of(context).contentsLabel,
                style: t.textTheme.caption,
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
    padding: onShown == null
        // Room for the light and the shade round a face.
        ? EdgeInsets.fromLTRB(2, 4, 6, 6 + MediaQuery.paddingOf(context).bottom)
        : const EdgeInsets.all(8),
    mouseCursor: SystemMouseCursors.click,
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
    final t = NeumorphicTheme.of(context), c = t.colors;
    final isRead = states.contains(WidgetState.selected);
    final themeStyle = neumorphicUnsized(t.segmentedButtonStyle);
    const padding = EdgeInsets.symmetric(horizontal: 14, vertical: 8);
    final words = Padding(
      padding: EdgeInsetsDirectional.only(start: depth * 14),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: Text(
          entry.label,
          style: t.textTheme.body.copyWith(
            color: isRead ? c.text : c.textSecondary,
            fontWeight: isRead ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    );
    return NeumorphicTapSurface(
      states: states,
      themeStyle: themeStyle,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 36),
        // Pressed into the page, as the current place in a side navigation.
        child: isRead
            ? NeumorphicSurface(
                cast: NeumorphicSurfaceLevel.groove,
                themeStyle: themeStyle,
                states: states,
                padding: padding,
                child: words,
              )
            : Padding(padding: padding, child: words),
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
    pagePadding: 20,
    buttonBuilder: (context, anchor, margin) => RawButton(
      onPressed: anchor.toggle,
      expanded: anchor.isOpen,
      mouseCursor: SystemMouseCursors.click,
      builder: (context, states, _) =>
          _face(context, states, margin, isOpen: anchor.isOpen),
    ),
    overlayBuilder: (context, info) => NeumorphicPanel(
      presence: info.animation,
      side: info.side,
      padding: EdgeInsets.zero,
      child: _List(contents: contents, onShown: (_) => info.close()),
    ),
  );

  Widget _face(
    BuildContext context,
    Set<WidgetState> states,
    double margin, {
    required bool isOpen,
  }) {
    final t = NeumorphicTheme.of(context), c = t.colors;
    // A Container counts the line below as part of its edge: the words stand in
    // the middle above it.
    return Container(
      decoration: BoxDecoration(
        color: c.background,
        border: Border(
          bottom: BorderSide(color: c.quiet, width: neumorphicRuleWidth),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: math.max(0, margin - 14),
        vertical: 4,
      ),
      child: NeumorphicTapSurface(
        states: states,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: math.min(margin, 14),
              vertical: 8,
            ),
            child: Row(
              spacing: 8,
              children: [
                Expanded(
                  child: RawContentsTitle(
                    contents: contents,
                    style: t.textTheme.body.copyWith(color: c.textSecondary),
                    sectionStyle: t.textTheme.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                neumorphicGlyph(
                  context,
                  isOpen ? RawGlyph.collapse : RawGlyph.expand,
                  size: 18,
                  color: c.textSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
