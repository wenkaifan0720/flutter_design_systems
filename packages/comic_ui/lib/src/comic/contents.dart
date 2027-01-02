/// The contents of a page: "On this page".
library;

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'chrome_metrics.dart';
import 'knobs.dart';
import 'parts/content.dart';
import 'parts/glyph.dart';
import 'press.dart';
import 'raised.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart'
    show RawContentsController, RawContentsEntry, RawContentsHeading;

/// Shows the headings of a long page in a list, which marks the one that is read
/// and goes to any of them.
///
/// The list stands at the side of a wide page. On a narrow one a button above
/// it, with the name of the section, opens the list.
///
/// It finds the headings by itself: each [ComicSectionHeader] on the page, and each
/// title in a [RawContentsHeading].
///
/// ```dart
/// const ComicContents(
///   child: SingleChildScrollView(
///     child: Column(
///       crossAxisAlignment: CrossAxisAlignment.stretch,
///       children: [
///         ComicSectionHeader(Text('Install')),
///         Text('Add the package.'),
///         ComicSectionHeader(Text('Configure')),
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
/// ComicContents(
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
class ComicContents extends StatelessWidget {
  /// Shows the headings of [child].
  const ComicContents({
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
    final t = ComicTheme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: ComicSpace.gap,
        top: ComicSpace.room,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The list has this name already.
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ComicSpace.near,
                bottom: ComicSpace.close,
              ),
              child: comicText(
                Text(RawWidgetsLocalizations.of(context).contentsLabel),
                t.type.item,
                capitals: true,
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
    entryBuilder: (context, entry, states) => _Entry(
      entry: entry,
      depth: contents.depthOf(entry),
      states: states,
      isInMenu: onShown != null,
    ),
  );
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.entry,
    required this.depth,
    required this.states,
    required this.isInMenu,
  });

  final RawContentsEntry entry;
  final int depth;
  final Set<WidgetState> states;
  final bool isInMenu;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    return ComicMenuRowBox(
      // Its ground says which one is read.
      states: states.difference({WidgetState.selected}),
      label: Text(entry.label),
      checked: states.contains(WidgetState.selected),
      mark: isInMenu,
      lead: depth * ComicSpace.gap,
      ground: isInMenu ? null : t.colors.card.withValues(alpha: 0),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.contents});

  final RawContentsDetails contents;

  @override
  Widget build(BuildContext context) => RawContentsMenu(
    contents: contents,
    pagePadding: ComicChromeMetrics.margin,
    buttonBuilder: _button,
    overlayBuilder: (context, info) => ScaleTransition(
      scale: info.animation.drive(
        Tween(
          begin: .92,
          end: 1.0,
        ).chain(CurveTween(curve: ComicTheme.of(context).motion.enter)),
      ),
      alignment: Alignment.topCenter,
      child: ComicRaisedFrame(
        child: _List(contents: contents, onShown: (_) => info.close()),
      ),
    ),
  );

  Widget _button(BuildContext context, RawOverlayAnchor anchor, double margin) {
    final t = ComicTheme.of(context);
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: t.colors.darkModeLine,
            width: t.borderWidth(3),
          ),
        ),
      ),
      child: ComicPressable(
        onPressed: anchor.toggle,
        expanded: anchor.isOpen,
        sink: false,
        child: ColoredBox(
          color: t.colors.card,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: ComicSpace.close,
              ),
              child: Row(
                spacing: ComicSpace.close,
                children: [
                  Expanded(
                    child: RawContentsTitle(
                      contents: contents,
                      style: t.type.small,
                      sectionStyle: t.type.title,
                    ),
                  ),
                  ComicGlyph(
                    anchor.isOpen ? RawGlyph.collapse : RawGlyph.expand,
                    color: t.colors.text,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
