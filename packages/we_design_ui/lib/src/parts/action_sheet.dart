import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'opening.dart';
import 'page.dart';
import 'route_theme.dart';
import 'select.dart';

/// An action of a [WeActionSheet].
///
/// {@category Overlays}
@immutable
class WeSheetAction {
  /// An action with [label].
  const WeSheetAction(
    this.label, {
    required this.onPressed,
    this.icon,
    this.isDestructiveAction = false,
  });

  /// The label.
  final String label;

  /// Called when the action is pressed, after the sheet has closed; null
  /// disables it.
  final VoidCallback? onPressed;

  /// An icon before the label.
  final Widget? icon;

  /// Whether it deletes something. It is then red.
  final bool isDestructiveAction;
}

/// A list of actions at the bottom of a phone, with a Cancel button.
///
/// Open it with [showWeActionSheet], which shows a menu instead in a wide
/// window.
///
/// {@category Overlays}
class WeActionSheet extends StatelessWidget {
  /// A sheet with [actions].
  const WeActionSheet({
    super.key,
    required this.actions,
    required this.onCancel,
    this.title,
    this.message,
    this.cancelLabel,
    this.style,
  });

  /// The actions.
  final List<WeSheetAction> actions;

  /// Called when Cancel is pressed.
  final VoidCallback onCancel;

  /// The title.
  final Widget? title;

  /// A text below the title.
  final Widget? message;

  /// The label of the Cancel button; "Cancel" in the app's language when null.
  final Widget? cancelLabel;

  /// Its style, over [WeThemeData.sheetStyle].
  ///
  /// Uses only `backgroundColor`, the border, `borderRadius`, `shadows`,
  /// `foregroundColor` and `textStyle`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).sheetStyle];
    final part = WePart(context, layers, const {});
    final c = part.colors;
    final head = title != null || message != null;
    final foot = MediaQuery.paddingOf(context).bottom;
    final face = part.face(
      WeFace(
        fill: c.card,
        corners: BorderRadius.vertical(
          top: Radius.circular(part.corners.sheet),
        ),
      ),
    );
    return WeSurface(
      face: face,
      overhang: const EdgeInsets.only(bottom: 24),
      child: RawClipRRect(
        borderRadius: face.corners!,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (head)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (title case final words?)
                        Semantics(
                          header: true,
                          child: weWords(
                            words,
                            style: part.type.caption,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      if (message case final words?)
                        weWords(
                          words,
                          style: part.type.caption,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, action) in actions.indexed)
                      _Row(
                        label: Text(action.label),
                        icon: action.icon,
                        lined: i > 0 || head,
                        isDestructiveAction: action.isDestructiveAction,
                        onPressed: action.onPressed,
                        layers: layers,
                      ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 8, child: ColoredBox(color: c.bar)),
            _Row(
              label:
                  cancelLabel ??
                  Text(RawWidgetsLocalizations.of(context).cancelButtonLabel),
              onPressed: onCancel,
              layers: layers,
            ),
            SizedBox(height: foot),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('actions', actions.length))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.onPressed,
    required this.layers,
    this.icon,
    this.lined = false,
    this.isDestructiveAction = false,
  });

  final Widget label;
  final Widget? icon;
  final VoidCallback? onPressed;
  final List<WeStyle?> layers;
  // Whether a line parts it from what is over it.
  final bool lined;
  final bool isDestructiveAction;

  @override
  Widget build(BuildContext context) => RawButton(
    onPressed: onPressed,
    builder: (context, states, _) {
      final part = WePart(context, [
        for (final layer in layers) weItemStyle(layer),
      ], states);
      final c = part.colors;
      final ink = part.ink(isDestructiveAction ? c.danger : c.ink);
      return WePressable(
        child: Stack(
          children: [
            part.surface(
              WeFace(veil: part.veil, radius: 0, focusGap: -4),
              rim: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: part.rowHeight),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: part.fieldRoom,
                  ),
                  child: weWords(
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (icon case final glyph?) ...[
                          glyph,
                          const SizedBox(width: 8),
                        ],
                        Flexible(child: label),
                      ],
                    ),
                    style: part.text(part.type.body, ink),
                    iconSize: 24,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            if (lined)
              const Positioned(top: 0, left: 0, right: 0, child: WeHairline()),
          ],
        ),
      );
    },
  );
}

/// Opens a [WeActionSheet] with [actions], or in a wide window a menu where the
/// user pressed.
///
/// The chosen action is called after it has closed.
///
/// ```dart
/// showWeActionSheet(
///   context: context,
///   title: const Text('Proof the studio map'),
///   actions: [
///     WeSheetAction('Duplicate', onPressed: duplicate),
///     WeSheetAction(
///       'Delete',
///       isDestructiveAction: true,
///       onPressed: delete,
///     ),
///   ],
/// );
/// ```
///
/// {@category Overlays}
Future<void> showWeActionSheet({
  required BuildContext context,
  required List<WeSheetAction> actions,
  Widget? title,
  Widget? message,
  Widget? cancelLabel,
  String? semanticLabel,
  WeStyle? style,
}) async {
  final theme = WeOverPage.themeOf(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final dressed = weRouteTheme(context);
  final chosen = await navigator.push<WeSheetAction>(
    weIsPhone(context)
        ? RawBottomSheetRoute<WeSheetAction>(
            motion: weSheetMotion,
            closeMotion: weSheetMotion,
            useSafeArea: true,
            coversNavigationBar: true,
            barrierColor: theme.colors.scrim,
            semanticLabel: semanticLabel,
            builder: (context, details) => dressed(
              Align(
                alignment: Alignment.bottomCenter,
                heightFactor: 1,
                child: WeActionSheet(
                  title: title,
                  message: message,
                  cancelLabel: cancelLabel,
                  onCancel: details.close,
                  style: style,
                  actions: [
                    for (final action in actions)
                      WeSheetAction(
                        action.label,
                        icon: action.icon,
                        isDestructiveAction: action.isDestructiveAction,
                        onPressed: action.onPressed == null
                            ? null
                            : () => Navigator.of(context).pop(action),
                      ),
                  ],
                ),
              ),
            ),
          )
        : _ActionMenuRoute(
            pageBuilder: (context, _, _) => dressed(
              _ActionMenu(
                actions: actions,
                place: WePressPlace.of(context),
                title: title,
                message: message,
                semanticLabel: semanticLabel,
                style: style,
              ),
            ),
          ),
  );
  chosen?.onPressed?.call();
}

// Holds the menu, which opens and closes by itself, until it has faded out.
class _ActionMenuRoute extends PageRouteBuilder<WeSheetAction> {
  _ActionMenuRoute({required super.pageBuilder})
    : super(
        opaque: false,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: weQuick,
      );

  // With Reduce Motion the menu fades too, and Flutter would shorten the time.
  @override
  AnimationController createAnimationController() => AnimationController(
    duration: transitionDuration,
    reverseDuration: reverseTransitionDuration,
    animationBehavior: AnimationBehavior.preserve,
    vsync: navigator!,
  );
}

// The actions as a menu at [place].
class _ActionMenu extends StatefulWidget {
  const _ActionMenu({
    required this.actions,
    required this.place,
    required this.title,
    required this.message,
    required this.semanticLabel,
    required this.style,
  });

  final List<WeSheetAction> actions;
  final Offset place;
  final Widget? title, message;
  final String? semanticLabel;
  final WeStyle? style;

  @override
  State<_ActionMenu> createState() => _ActionMenuState();
}

class _ActionMenuState extends State<_ActionMenu> {
  final MenuController _menu = MenuController();
  late final Offset _place = widget.place;
  WeSheetAction? _chosen;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _menu.open(position: _place);
    });
  }

  @override
  Widget build(BuildContext context) {
    final type = WeTheme.of(context).textTheme;
    final head = [?widget.title, ?widget.message];
    final entries = [
      for (final action in widget.actions)
        WeMenuEntry(
          label: action.label,
          leading: action.icon,
          isDestructiveAction: action.isDestructiveAction,
          onPressed: action.onPressed == null ? null : () => _chosen = action,
        ),
    ];
    final lined = weLinedEntries(entries);
    return RawContextMenu(
      controller: _menu,
      menuChildren: entries,
      semanticLabel: widget.semanticLabel,
      motion: weOpeningMotion,
      consumeOutsideTaps: true,
      onOpenChanged: (open) {
        if (!open && mounted) Navigator.of(context).pop(_chosen);
      },
      itemBuilder: (context, entry, level, states) => weMenuEntryRow(
        entry,
        states,
        lined: lined.contains(entry),
        style: widget.style,
      ),
      surfaceBuilder: (context, info, items) => weMenuList(
        info,
        [
          if (head.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: weSide,
                vertical: 12,
              ),
              child: DefaultTextStyle(
                style: type.caption,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: head,
                ),
              ),
            ),
            const WeHairline(),
          ],
          ...items,
        ],
        style: widget.style,
        width: 274,
      ),
      child: const SizedBox.expand(),
    );
  }
}
