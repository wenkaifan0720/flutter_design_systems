import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../material/part.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'entries.dart';
import 'menus.dart';
import 'rim_scroll.dart';

/// A small enamel plate in a chrome rim that floats over the page, sliding
/// a few pixels toward its anchor as it opens.
class _Plate extends StatelessWidget {
  const _Plate({
    required this.child,
    this.animation,
    this.above = false,
    this.radius,
    this.rim = 3,
    this.padding = const EdgeInsets.all(18),
    this.small = false,
  });

  final Widget child;
  final Animation<double>? animation;
  final bool above;
  final double? radius;
  final double rim;
  final EdgeInsetsGeometry padding;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    Widget plate = InkPaint(
      painter: _PlatePainter(m, radius ?? theme.shapes.menu, rim),
      child: StreamlineSeat(
        child: Padding(
          padding: padding,
          child: DefaultTextStyle.merge(
            style: (small ? theme.textTheme.small : theme.textTheme.body)
                .copyWith(color: c.ink),
            child: child,
          ),
        ),
      ),
    );
    final a = animation;
    if (a != null && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      plate = SlideTransition(
        position: a.drive(
          Tween(begin: Offset(0, above ? 0.03 : -0.03), end: Offset.zero),
        ),
        child: plate,
      );
    }
    return plate;
  }
}

class _PlatePainter extends CustomPainter {
  _PlatePainter(this.m, this.radius, this.rim);

  final Metal m;
  final double radius;
  final double rim;

  @override
  void paint(Canvas c, Size s) => m.panel(c, rr(Offset.zero & s, radius), rim);

  @override
  bool shouldRepaint(_PlatePainter old) =>
      old.m != m || old.radius != radius || old.rim != rim;
}

/// A short note about [child], on a small enamel tag in a chrome rim. It
/// shows after the pointer rests on [child] for half a second, while
/// [child] has keyboard focus, and on a long press.
///
/// ```dart
/// StreamlineTooltip(
///   message: 'Refresh times',
///   child: StreamlineIconButton(
///     icon: const StreamlineIcon(StreamlineIcons.refresh),
///     semanticLabel: 'Refresh',
///     onPressed: refresh,
///   ),
/// )
/// ```
///
/// {@category Overlays}
class StreamlineTooltip extends StatelessWidget {
  /// A tooltip saying [message] (or showing [richMessage]) over [child].
  const StreamlineTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
  }) : assert(message != null || richMessage != null);

  /// The note, in plain words.
  final String? message;

  /// The note as a widget, for styled words.
  final Widget? richMessage;

  /// What the note is about.
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: RawTooltipPlacement(
      placement: const RawPopoverPlacement(
        side: RawPopoverSide.above,
        align: RawPopoverAlign.center,
        gap: 6,
        matchAnchorWidth: false,
        maxWidth: 280,
        preferredExtent: 48,
      ),
      builder: (context, positionDelegate) => RawTooltip(
        semanticsTooltip: message ?? '',
        hoverDelay: const Duration(milliseconds: 500),
        positionDelegate: positionDelegate,
        tooltipBuilder: (context, animation) => _Plate(
          animation: animation,
          above: true,
          radius: 9,
          rim: 2,
          small: true,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: DefaultTextStyle.merge(
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            child: richMessage ?? Text(message!),
          ),
        ),
        child: RawTooltipFocusTrigger(child: child),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(StringProperty('message', message));
  }
}

const RawPopoverPlacement _placement = RawPopoverPlacement(
  gap: 8,
  margin: 12,
  matchAnchorWidth: false,
  maxWidth: 360,
  preferredExtent: 240,
);

/// A small enamel plate in a chrome rim, opened from an anchor: details, a
/// short form, a choice that needs room. Escape, a tap outside and the
/// `close` that [content] is given shut it; focus moves into it as it opens
/// and back as it shuts.
///
/// ```dart
/// StreamlinePopover(
///   semanticLabel: 'Fare rules',
///   builder: (context, anchor) => StreamlineButton(
///     onPressed: anchor.toggle,
///     child: const Text('Rules'),
///   ),
///   content: (context, close) => const Text('Changes are free until noon.'),
/// )
/// ```
///
/// {@category Overlays}
class StreamlinePopover extends StatelessWidget {
  /// A popover of [content], opened by what [builder] builds.
  const StreamlinePopover({
    super.key,
    required this.builder,
    required this.content,
    this.semanticLabel,
    this.width = 320,
  });

  /// Builds the anchor; call the anchor's toggle to open and shut it.
  final Widget Function(BuildContext context, RawOverlayAnchor anchor) builder;

  /// Builds what the plate holds; call close to shut it.
  final Widget Function(BuildContext context, VoidCallback close) content;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its widest.
  final double width;

  @override
  Widget build(BuildContext context) => RawPopover(
    semanticLabel: semanticLabel,
    placement: _placement,
    anchorBuilder: builder,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        child: SingleChildScrollView(child: content(context, info.close)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('semanticLabel', semanticLabel))
      ..add(DoubleProperty('width', width));
  }
}

/// A preview of what [child] names (a person, a place, a booking), on a
/// small enamel plate that shows while the pointer rests on [child]. It
/// adds nothing a touch can't reach elsewhere: it is for a mouse.
///
/// ```dart
/// StreamlineHoverCard(
///   card: (context) => const Text('Lisbon Santa Apolónia, platform 4'),
///   child: const Text('Santa Apolónia'),
/// )
/// ```
///
/// {@category Overlays}
class StreamlineHoverCard extends StatelessWidget {
  /// A hover card built by [card], shown over [child].
  const StreamlineHoverCard({
    super.key,
    required this.card,
    required this.child,
    this.width = 300,
  });

  /// Builds what the card shows.
  final WidgetBuilder card;

  /// What the card is about.
  final Widget child;

  /// Its widest.
  final double width;

  @override
  Widget build(BuildContext context) => RawPopover(
    trigger: RawPopoverTrigger.hover,
    focusOnOpen: false,
    placement: _placement,
    anchorBuilder: (context, anchor) => child,
    overlayBuilder: (context, info) => ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: width,
        maxHeight: info.maxSize.height,
      ),
      child: _Plate(
        animation: info.animation,
        above: info.side == RawPopoverSide.above,
        child: SingleChildScrollView(child: Builder(builder: card)),
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('width', width));
  }
}

/// The grip a sheet is dragged by: a short chrome bar seated in its enamel.
/// Keyboard focus lights the lamp under it.
class _Grip extends StatelessWidget {
  const _Grip();

  @override
  Widget build(BuildContext context) => RawBottomSheetDragHandle(
    builder: (context, states) => SizedBox(
      height: 28,
      child: Center(
        child: SizedBox(
          width: 52,
          height: 12,
          child: MetalPart(
            states: states,
            reactive: false,
            paint: (c, s, v) {
              final m = Metal.of(context);
              final r = stadium(Offset.zero & s);
              if (v.focus > 0) m.footLamp(c, r, v.focus);
              final face = m.seat(c, r, depth: 0.7);
              if (v.focus > 0) m.rimLamp(c, r.inflate(1.5), face, v.focus);
              c.rrect(face, m.chromePaint(face.outerRect));
            },
          ),
        ),
      ),
    ),
  );
}

/// A sheet's or panel's heading, with a close key at its end.
class _Heading extends StatelessWidget {
  const _Heading({required this.title, required this.onClose});

  final Widget? title;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final heading = title;
    final close = onClose;
    return Row(
      children: [
        Expanded(
          child: heading == null
              ? const SizedBox.shrink()
              : Semantics(
                  header: true,
                  child: DefaultTextStyle.merge(
                    style: theme.textTheme.title.copyWith(
                      color: theme.colors.ink,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    child: heading,
                  ),
                ),
        ),
        if (close != null) ...[
          const Gap(8),
          StreamlineIconButton(
            flat: true,
            small: true,
            icon: const StreamlineIcon(StreamlineIcons.close),
            semanticLabel: RawWidgetsLocalizations.of(context).closeButtonLabel,
            onPressed: close,
          ),
        ],
      ],
    );
  }
}

Widget _sheetBody(
  BuildContext context, {
  required Widget child,
  required Widget? title,
  required VoidCallback? onClose,
  required List<Widget> footer,
  ScrollController? scrollController,
  bool grip = false,
  bool expand = false,
}) {
  final theme = StreamlineTheme.of(context);
  final content = SingleChildScrollView(
    controller: scrollController,
    padding: EdgeInsets.only(top: title != null || onClose != null ? 10 : 0),
    child: DefaultTextStyle.merge(
      style: theme.textTheme.body.copyWith(color: theme.colors.ink),
      child: child,
    ),
  );
  return Column(
    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (grip) const _Grip() else const SizedBox(height: 20),
      if (title != null || onClose != null)
        _Heading(title: title, onClose: onClose),
      if (expand) Expanded(child: content) else Flexible(child: content),
      if (footer.isNotEmpty) ...[
        const SizedBox(height: 20),
        OverflowBar(
          spacing: 12,
          overflowSpacing: 12,
          alignment: MainAxisAlignment.end,
          overflowAlignment: OverflowBarAlignment.end,
          overflowDirection: VerticalDirection.up,
          children: footer,
        ),
      ],
    ],
  );
}

/// The enamel of a sheet: a chrome-framed panel whose frame runs on past
/// the screen's [edges].
class _SheetPainter extends CustomPainter {
  _SheetPainter(this.m, this.radius, this.edges);

  final Metal m;
  final double radius;
  final EdgeInsets edges;

  @override
  void paint(Canvas c, Size s) {
    final panel = Rect.fromLTRB(
      -edges.left,
      -edges.top,
      s.width + edges.right,
      s.height + edges.bottom,
    );
    m.panel(c, rr(panel, radius), 3);
  }

  @override
  bool shouldRepaint(_SheetPainter old) =>
      old.m != m || old.radius != radius || old.edges != edges;
}

/// A bottom sheet: an enamel panel risen from the foot of the screen, its
/// chrome frame running on past the edge and a chrome grip seated at its
/// top. Parts on it sit in seats. Show one with [showStreamlineBottomSheet].
///
/// {@category Overlays}
class StreamlineSheet extends StatelessWidget {
  /// A sheet holding [child].
  const StreamlineSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.scrollController,
  });

  /// What the sheet holds.
  final Widget child;

  /// Its heading.
  final Widget? title;

  /// Keys at its foot, the leading action last.
  final List<Widget> footer;

  /// Shows a close key in the heading that calls this.
  final VoidCallback? onClose;

  /// The scroll controller a draggable sheet hands its content.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final r = m.theme.shapes.dialog;
    return InkPaint(
      painter: _SheetPainter(m, r, EdgeInsets.only(bottom: r)),
      child: StreamlineSeat(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 0),
          child: SafeArea(
            top: false,
            // The last key as far from the foot as the content from the
            // sides.
            minimum: const EdgeInsets.only(bottom: 22),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              scrollController: scrollController,
              grip: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows a [StreamlineSheet] built by [builder], rising from the foot over
/// a darkened page; drag it down, tap outside or press Escape to close it.
///
/// {@category Overlays}
Future<T?> showStreamlineBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  bool barrierDismissible = true,
  List<double>? snapSizes,
  double maxWidth = 640,
}) {
  final theme = StreamlineTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawBottomSheetRoute<T>(
      snapSizes: snapSizes,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, details) => StreamlineTheme(
        data: theme,
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: StreamlineSheet(
              title: title,
              footer: footer,
              onClose: details.close,
              scrollController: details.scrollController,
              child: Builder(builder: builder),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A side sheet: the bottom sheet's panel, slid in from the end edge (or
/// the start), its frame running on past the screen's edges.
///
/// {@category Overlays}
class StreamlineSideSheet extends StatelessWidget {
  /// A side sheet holding [child].
  const StreamlineSideSheet({
    super.key,
    required this.child,
    this.title,
    this.footer = const [],
    this.onClose,
    this.edge = RawSheetEdge.end,
  });

  /// What the sheet holds.
  final Widget child;

  /// Its heading.
  final Widget? title;

  /// Keys at its foot, the leading action last.
  final List<Widget> footer;

  /// Shows a close key in the heading that calls this.
  final VoidCallback? onClose;

  /// The edge it slides in from.
  final RawSheetEdge edge;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final r = m.theme.shapes.dialog;
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final atLeft = (edge == RawSheetEdge.start) == ltr;
    return InkPaint(
      painter: _SheetPainter(
        m,
        r,
        EdgeInsets.only(
          left: atLeft ? r : 0,
          right: atLeft ? 0 : r,
          top: r,
          bottom: r,
        ),
      ),
      child: StreamlineSeat(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: SafeArea(
            minimum: const EdgeInsets.only(bottom: 24),
            child: _sheetBody(
              context,
              child: child,
              title: title,
              onClose: onClose,
              footer: footer,
              expand: true,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty('edge', edge));
  }
}

/// Shows a [StreamlineSideSheet] built by [builder], slid in from [edge]
/// over a darkened page.
///
/// {@category Overlays}
Future<T?> showStreamlineSideSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Widget? title,
  List<Widget> footer = const [],
  String? semanticLabel,
  RawSheetEdge edge = RawSheetEdge.end,
  double width = 380,
  bool barrierDismissible = true,
}) {
  final theme = StreamlineTheme.of(context);
  return Navigator.of(context, rootNavigator: true).push<T>(
    RawSideSheetRoute<T>(
      edge: edge,
      width: width,
      barrierDismissible: barrierDismissible,
      barrierColor: theme.colors.scrim,
      semanticLabel: semanticLabel,
      builder: (context, sheet) => StreamlineTheme(
        data: theme,
        child: StreamlineSideSheet(
          title: title,
          footer: footer,
          edge: edge,
          onClose: sheet.close,
          child: Builder(builder: builder),
        ),
      ),
    ),
  );
}

/// One choice of a [StreamlineActionSheet].
///
/// {@category Overlays}
@immutable
class StreamlineSheetAction {
  /// A choice named [label] that runs [onPressed].
  const StreamlineSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// Its name.
  final String label;

  /// What it does.
  final VoidCallback onPressed;

  /// An icon before the name.
  final Widget? icon;

  /// Whether it destroys something: it becomes the stop key, last.
  final bool isDestructiveAction;
}

/// A sheet of choices about one thing, risen from the foot: flush enamel
/// plates for the choices, a destructive choice as the stop key below
/// them, and a key to cancel at the foot. Show one with
/// [showStreamlineActionSheet].
///
/// {@category Overlays}
class StreamlineActionSheet extends StatelessWidget {
  /// A sheet of [actions].
  const StreamlineActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
  });

  /// The choices.
  final List<StreamlineSheetAction> actions;

  /// Shuts the sheet without a choice.
  final VoidCallback onCancel;

  /// What the choices are about.
  final Widget? title;

  /// More on it.
  final Widget? message;

  /// The cancel key's legend.
  final Widget? cancelLabel;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final head = title;
    final more = message;
    final plain = [
      for (final a in actions)
        if (!a.isDestructiveAction) a,
    ];
    final stops = [
      for (final a in actions)
        if (a.isDestructiveAction) a,
    ];
    return StreamlineSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (head != null || more != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 14),
              child: Column(
                children: [
                  if (head != null)
                    Semantics(
                      header: true,
                      child: DefaultTextStyle.merge(
                        style: theme.textTheme.label.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                        child: head,
                      ),
                    ),
                  if (more != null) ...[
                    const Gap(4),
                    DefaultTextStyle.merge(
                      style: theme.textTheme.small.copyWith(color: c.inkSoft),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      child: more,
                    ),
                  ],
                ],
              ),
            ),
          for (final a in plain) _SheetRow(action: a),
          for (final a in stops) ...[
            const Gap(10),
            StreamlineButton(
              isDestructiveAction: true,
              icon: a.icon,
              onPressed: a.onPressed,
              child: Text(a.label),
            ),
          ],
          const Gap(14),
          StreamlineButton(
            onPressed: onCancel,
            child: cancelLabel ?? Text(words.cancelButtonLabel),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('actions', actions.length));
  }
}

/// A choice in an action sheet: a flush enamel plate that travels a little
/// when pressed; the pointer and keyboard focus light the lamp behind it.
class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.action});

  final StreamlineSheetAction action;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: action.onPressed,
    builder: (context, states, _) {
      final m = Metal.of(context);
      final theme = m.theme;
      final c = theme.colors;
      final lit =
          states.contains(WidgetState.focused) ||
          states.contains(WidgetState.hovered);
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: MetalPart(
          states: states.difference({WidgetState.focused, WidgetState.hovered}),
          reactive: false,
          on: lit ? 1 : 0,
          onDuration: const Duration(milliseconds: 80),
          offDuration: const Duration(milliseconds: 150),
          onCurve: Curves.easeOut,
          travel: (v) => v.press,
          paint: (cv, s, v) =>
              m.flush(cv, rr(Offset.zero & s, theme.shapes.row), v, lamp: v.on),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: IconTheme.merge(
              data: IconThemeData(color: c.ink, size: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (action.icon != null) ...[action.icon!, const Gap(10)],
                  Flexible(
                    child: Text(
                      action.label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.body.copyWith(color: c.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Shows a [StreamlineActionSheet] of [actions], risen from the foot; runs
/// the one chosen once the sheet has shut.
///
/// {@category Overlays}
Future<void> showStreamlineActionSheet({
  required BuildContext context,
  required List<StreamlineSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
}) async {
  final theme = StreamlineTheme.of(context);
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<StreamlineSheetAction>(
        RawBottomSheetRoute<StreamlineSheetAction>(
          barrierColor: theme.colors.scrim,
          semanticLabel: semanticLabel,
          builder: (context, details) => StreamlineTheme(
            data: theme,
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: StreamlineActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  actions: [
                    for (final a in actions)
                      StreamlineSheetAction(
                        a.label,
                        icon: a.icon,
                        isDestructiveAction: a.isDestructiveAction,
                        onPressed: () => Navigator.of(context).pop(a),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
  chosen?.onPressed();
}

/// A command for a [StreamlineCommandPalette].
///
/// {@category Overlays}
@immutable
class StreamlineCommand {
  /// A command named [label] that runs [onPressed].
  const StreamlineCommand({
    required this.label,
    this.onPressed,
    this.icon,
    this.group,
    this.keywords = const [],
    this.shortcut,
  });

  /// Its name, which the search matches.
  final String label;

  /// Runs it; it is off when null.
  final VoidCallback? onPressed;

  /// An icon before its name.
  final Widget? icon;

  /// The group it is listed under.
  final String? group;

  /// More words the search matches.
  final List<String> keywords;

  /// A keyboard shortcut shown after its name.
  final String? shortcut;

  RawCommand _raw() => RawCommand(
    label: label,
    leading: icon,
    onPressed: onPressed,
    group: group,
    keywords: keywords,
    shortcut: shortcut,
    enabled: onPressed != null,
  );
}

/// Every command at the keyboard: a search window on an enamel plate in a
/// chrome frame, the matching commands below it as flush rows, the lamp
/// behind the one Enter would run. Arrows move the lamp; Enter runs it.
/// [showStreamlineCommandPalette] shows one over the page.
///
/// {@category Overlays}
class StreamlineCommandPalette extends StatelessWidget {
  /// A palette of [commands].
  const StreamlineCommandPalette({
    super.key,
    required this.commands,
    this.hintText,
    this.onSelected,
  });

  /// The commands, in order.
  final List<StreamlineCommand> commands;

  /// The search window's hint.
  final String? hintText;

  /// Called with the command chosen.
  final ValueChanged<StreamlineCommand>? onSelected;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final raws = [for (final command in commands) command._raw()];
    final chosen = onSelected;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: _Plate(
        radius: theme.shapes.card,
        padding: const EdgeInsets.all(12),
        child: RawCommandPalette(
          commands: raws,
          autofocus: true,
          maxHeight: 360,
          onSelected: chosen == null
              ? null
              : (r) => chosen(commands[raws.indexOf(r)]),
          // A list longer than its room shades the edge it goes on past.
          layoutBuilder: (context, field, list) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              field,
              Flexible(
                child: RimScroll(
                  clip: false,
                  rowExtent: menuRowHeight,
                  child: list,
                ),
              ),
            ],
          ),
          fieldBuilder: (context, field) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: StreamlineSearchField(
              controller: field.controller,
              focusNode: field.focusNode,
              hintText:
                  hintText ??
                  RawWidgetsLocalizations.of(context).searchFieldLabel,
              onEditingComplete: field.submit,
            ),
          ),
          groupBuilder: (context, group) => Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 12, 4),
            child: legendOf(context, Text(group), m.engraved(size: 11)),
          ),
          itemBuilder: (context, command, states) => StreamlineMenuItem(
            label: command.label,
            states: states,
            highlighted:
                states.contains(WidgetState.selected) ||
                states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused),
            icon: command.leading,
            shortcut: command.shortcut,
          ),
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              RawWidgetsLocalizations.of(context).noResultsLabel,
              style: theme.textTheme.body.copyWith(color: c.inkSoft),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('commands', commands.length));
  }
}

/// Shows a [StreamlineCommandPalette] of [commands] over the page, near its
/// top, and runs the command chosen once it has shut.
///
/// {@category Overlays}
Future<void> showStreamlineCommandPalette(
  BuildContext context, {
  required List<StreamlineCommand> commands,
  String? hintText,
}) async {
  final theme = StreamlineTheme.of(context);
  final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  final chosen = await Navigator.of(context, rootNavigator: true)
      .push<StreamlineCommand>(
        RawModalDialogRoute<StreamlineCommand>(
          semanticLabel: RawWidgetsLocalizations.of(context)
              .commandPaletteLabel,
          barrierColor: theme.colors.scrim,
          builder: (context, details) {
            Widget palette = StreamlineCommandPalette(
              commands: commands,
              hintText: hintText,
              onSelected: (c) => Navigator.of(context).pop(c),
            );
            if (!reduce) {
              palette = SlideTransition(
                position: details.animation.drive(
                  Tween(begin: const Offset(0, -0.04), end: Offset.zero),
                ),
                child: palette,
              );
            }
            return StreamlineTheme(
              data: theme,
              child: SafeArea(
                child: Align(
                  alignment: const Alignment(0, -0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: palette,
                  ),
                ),
              ),
            );
          },
        ),
      );
  chosen?.onPressed?.call();
}

/// A step of a [StreamlineTour]: a card beside [target] (or in the middle
/// of the page, with no target).
///
/// {@category Overlays}
@immutable
class StreamlineTourStep {
  /// A step titled [title].
  const StreamlineTourStep({
    this.target,
    required this.title,
    this.body,
    this.semanticLabel,
    this.side = RawPopoverSide.below,
    this.targetInteractive = false,
  });

  /// The part it shows; the card stands in the middle when null.
  final GlobalKey? target;

  /// The card's title.
  final Widget title;

  /// What the card says.
  final Widget? body;

  /// What a screen reader says of the step.
  final String? semanticLabel;

  /// Which side of the target the card takes.
  final RawPopoverSide side;

  /// Whether the target can be used during the step.
  final bool targetInteractive;
}

/// A guided tour over [child]: the page dimmed but for the part each step
/// shows, a small enamel card beside it with the step's words and keys to
/// go back, on, or skip the rest.
///
/// ```dart
/// StreamlineTour(
///   steps: [
///     StreamlineTourStep(target: searchKey, title: const Text('Find a train')),
///     StreamlineTourStep(target: ticketsKey, title: const Text('Your tickets')),
///   ],
///   step: step,
///   onStepChanged: (s) => setState(() => step = s),
///   child: page,
/// )
/// ```
///
/// {@category Overlays}
class StreamlineTour extends StatelessWidget {
  /// A tour of [steps] over [child], at [step] (none when null).
  const StreamlineTour({
    super.key,
    required this.steps,
    required this.step,
    required this.onStepChanged,
    required this.child,
    this.onFinish,
    this.onSkip,
  });

  /// The steps, in order.
  final List<StreamlineTourStep> steps;

  /// The step shown; the tour is shut when null.
  final int? step;

  /// Called with the step to show, or null to shut the tour.
  final ValueChanged<int?> onStepChanged;

  /// The page the tour is over.
  final Widget child;

  /// Called when the last step is done.
  final VoidCallback? onFinish;

  /// Called when the rest is skipped.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    return RawTour(
      steps: [
        for (final s in steps)
          RawTourStep(
            target: s.target,
            semanticLabel: s.semanticLabel,
            placement: RawPopoverPlacement(
              side: s.side,
              align: RawPopoverAlign.start,
              gap: 12,
              margin: 12,
              matchAnchorWidth: false,
              maxWidth: 340,
            ),
            padding: const EdgeInsets.all(6),
            radius: theme.shapes.field,
            targetInteractive: s.targetInteractive,
          ),
      ],
      step: step,
      onStepChanged: onStepChanged,
      onFinish: onFinish,
      onSkip: onSkip,
      barrierBuilder: (context, hole, radius) => InkPaint(
        size: Size.infinite,
        painter: _Scrim(theme.colors.scrim, hole, radius),
      ),
      cardBuilder: (context, details) => StreamlineTheme(
        data: theme,
        child: _TourCard(step: steps[details.step], details: details),
      ),
      child: child,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('steps', steps.length))
      ..add(IntProperty('step', step));
  }
}

class _Scrim extends CustomPainter {
  const _Scrim(this.color, this.hole, this.radius);

  final Color color;
  final Rect? hole;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h != null) {
      path
        ..addRRect(RRect.fromRectAndRadius(h, Radius.circular(radius)))
        ..fillType = PathFillType.evenOdd;
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_Scrim old) =>
      old.color != color || old.hole != hole || old.radius != radius;
}

class _TourCard extends StatelessWidget {
  const _TourCard({required this.step, required this.details});

  final StreamlineTourStep step;
  final RawTourDetails details;

  @override
  Widget build(BuildContext context) {
    final m = Metal.of(context);
    final theme = m.theme;
    final c = theme.colors;
    final words = RawWidgetsLocalizations.of(context);
    final body = step.body;
    final back = details.back;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 340),
      child: _Plate(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            legendOf(context, Text(details.stepLabel), m.engraved(size: 11)),
            const SizedBox(height: 6),
            Semantics(
              header: true,
              child: DefaultTextStyle.merge(
                style: theme.textTheme.title.copyWith(color: c.ink),
                maxLines: 3,
                child: step.title,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              DefaultTextStyle.merge(
                style: theme.textTheme.body.copyWith(color: c.inkSoft),
                maxLines: 8,
                child: body,
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!details.isLast)
                  StreamlineButton.text(
                    onPressed: details.skip,
                    child: Text(words.tourSkipButtonLabel),
                  ),
                if (back != null)
                  StreamlineButton(
                    onPressed: back,
                    child: Text(words.backButtonTooltip),
                  ),
                StreamlineButton.primary(
                  autofocus: true,
                  onPressed: details.next,
                  child: Text(
                    details.isLast
                        ? words.doneButtonLabel
                        : words.tourNextButtonLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
