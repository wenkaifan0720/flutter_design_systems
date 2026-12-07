import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Material, MaterialType;
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../parts/corners.dart';
import '../../parts/field_text.dart';
import '../../parts/relief.dart';
import '../../parts/route_motion.dart';
import '../../parts/sizes.dart';
import '../../parts/windows.dart';
import '../../parts/words.dart';
import '../../styled.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../host.dart';

/// Fluent 2's Dialog, its surface drawn in place: the surface centred over the
/// overlay, at most 600 wide, its corners 8, 24 round its parts, in `shadow64`;
/// the [title] in subtitle1, the [message] and [content] 8 under it in body1,
/// the [actions] 24 under that at the end, 8 apart, the primary last (on a
/// narrow phone they stack, the primary on top). An alert dialog: no dismiss in
/// its head, closed by its own acts. Raise one with [showFluent2Dialog];
/// [confirm] is the short form of a yes-or-no question. An
/// act that loses something is a [Fluent2Button.danger]: the primary on
/// danger's solid when the loss is what the dialog asks for (Delete), a
/// secondary in danger's text colour beside another primary (Discard by Save).
///
/// ```dart
/// Fluent2Dialog(title: Text('Delete Q3 plan.docx?'), content: const Text('It moves to the recycle bin for 30 days.'), actions: [Fluent2Button(onPressed: cancel, child: Text('Cancel')), Fluent2Button(appearance: Fluent2ButtonAppearance.primary, danger: true, onPressed: delete, child: Text('Delete'))])
/// ```
class Fluent2Dialog extends StatelessWidget {
  /// A dialog titled [title].
  const Fluent2Dialog({
    this.style,
    super.key,
    required this.title,
    this.message,
    this.content,
    this.actions = const [],
  });

  /// This dialog's own look, slot by slot, over its component theme
  /// ([Fluent2ThemeData.dialogTheme]): the slots its doc names.
  ///
  /// Reads only `fill`, `edge`, `overlay`, `side`, `shape`, `borderRadius`,
  /// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `textStyle`, `depth` and `shadows`.
  final Fluent2Style? style;

  /// The dialog's title; an empty one draws no head, and a screen reader
  /// hears ui_core's word for a dialog in the app's language.
  final Widget title;

  /// Its text, in body1 under the title; [content] follows them.
  final Widget? message;

  /// Whatever the text alone cannot say.
  final Widget? content;

  /// The acts, the primary last.
  final List<Widget> actions;

  /// Raises [dialog] over the whole app; completes with the value it pops
  /// with (null when the overlay is tapped or Escape pressed). The route
  /// [showFluent2Dialog] raises, which an app calls.
  ///
  /// It is ui_core's dialog route (`RawModalDialogRoute`): it fades in from
  /// .95 of its size on a spring that settles in Fluent's `durationGentle`,
  /// and under Reduce Motion only fades. Focus moves into it, Tab stays
  /// inside it, and as it closes the focus goes back to what held it. A
  /// screen reader hears a dialog named by its title, or with [isAlert] an
  /// alert dialog (the overlay still closes it).
  static Future<T?> show<T>(
    BuildContext context,
    Widget Function(BuildContext context) dialog, {
    bool isAlert = false,
  }) {
    final t = context.fluent2Theme;
    final navigator = Fluent2Host.navigatorOf(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    return navigator.push(
      RawModalDialogRoute<T>(
        motion: const RawMotion.spring(
          dampingRatio: Fluent2Motion.springDamping,
          stiffness: Fluent2Motion.springGentle,
        ),
        isAlert: isAlert,
        barrierDismissible: true,
        barrierLabel: RawWidgetsLocalizations.of(context)
            .modalBarrierDismissLabel,
        // On Windows the smoke behind a ContentDialog
        // (`ContentDialogSmokeFill`: `SmokeFillColorDefault`).
        barrierColor: fluent2OnWindows(t)
            ? Fluent2WinColors.of(t).smokeFillColorDefault
            : t.overlay,
        builder: (dialogContext, details) => themes.wrap(
          fluent2DialogRise(details.animation, Builder(builder: dialog)),
        ),
      ),
    );
  }

  /// Asks [title] (with [message]), an alert dialog to a screen reader, and
  /// completes true on [confirmLabel], false on [cancelLabel], null when
  /// dismissed. With [danger] the confirming act is a loss ('Delete'), on
  /// danger's solid. The labels default to "OK" and "Cancel" in the app's
  /// language. The short form of [showFluent2Dialog] for a delete:
  /// `Fluent2Dialog.confirm(context, title: 'Delete Middlemarch?', confirmLabel: 'Delete', danger: true)`.
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    String? message,
    String? confirmLabel,
    String? cancelLabel,
    bool danger = false,
  }) => show<bool>(
    context,
    isAlert: true,
    (dialogContext) => Fluent2Dialog(
      title: Text(title),
      content: message == null ? null : Text(message),
      actions: [
        Fluent2Button(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(
            cancelLabel ??
                RawWidgetsLocalizations.of(dialogContext).cancelButtonLabel,
          ),
        ),
        Fluent2Button(
          appearance: Fluent2ButtonAppearance.primary,
          danger: danger,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(
            confirmLabel ??
                RawWidgetsLocalizations.of(dialogContext).okButtonLabel,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final look = Fluent2StyleOf([style, t.dialogTheme], const {});
    if (fluent2OnWindows(t) &&
        look.backgroundColor == null &&
        look.side == null &&
        look.sideColor == null &&
        look.shape == null &&
        look.padding(TextDirection.ltr) == null) {
      return _windows(context, t);
    }
    final narrow = MediaQuery.sizeOf(context).width < 480;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.l),
        child: ConstrainedBox(
          constraints: fluent2Constraints(
            look,
            maxWidth: Fluent2ChromeMetrics.dialogWidth,
          ),
          // The route round it is the dialog a screen reader hears; its
          // title names it.
          child: Semantics(
            namesRoute: true,
            explicitChildNodes: true,
            label: switch (fluent2PlainText(title)) {
              final words? when words.isNotEmpty => words,
              _ => RawWidgetsLocalizations.of(context).dialogLabel,
            },
            child: Material(
              type: MaterialType.transparency,
              // What an app puts here reads Fluent 2's typeface.
              textStyle: fluent2MaterialBodyStyle(context.fluent2Theme),
              child: Fluent2Plate(
                fill: look.backgroundColor ?? t.colors.neutralBackground1,
                side:
                    look.side ??
                    (look.sideColor != null || t.isDark
                        ? BorderSide(
                            color: look.sideColor ?? t.colors.neutralStroke2,
                            width: t.strokes.thin,
                          )
                        : BorderSide.none),
                radius: BorderRadius.circular(t.radiusXLarge),
                shape: look.outline(t, RawCorner.large),
                shadows: fluent2Shadows(look, t.shadows.shadow64),
                padding:
                    look.padding(Directionality.of(context)) ??
                    const EdgeInsets.all(Fluent2ChromeMetrics.dialogPadding),
                child: DefaultTextStyle(
                  style: t.body1.merge(look.textStyle),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (fluent2PlainText(title) != '')
                        Semantics(
                          header: true,
                          child: fluent2Text(title, style: t.subtitle1),
                        ),
                      if (message != null || content != null) ...[
                        if (fluent2PlainText(title) != '')
                          const SizedBox(
                            height: Fluent2ChromeMetrics.dialogGap,
                          ),
                        Flexible(
                          child: SingleChildScrollView(
                            child: message == null
                                ? content
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    spacing: Fluent2ChromeMetrics.dialogGap,
                                    children: [fluent2Text(message!), ?content],
                                  ),
                          ),
                        ),
                      ],
                      if (actions.isNotEmpty) ...[
                        const SizedBox(
                          height: Fluent2ChromeMetrics.dialogActionsGap,
                        ),
                        // Under 480 Fluent stacks a dialog's acts, the
                        // primary on top; wider they stand at the end at
                        // their own widths while they fit, and stack once
                        // they don't (long words, large text).
                        if (narrow)
                          Fluent2ActsFill(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: t.spacing.s,
                              children: actions.reversed.toList(),
                            ),
                          )
                        else
                          Fluent2ActsFill(
                            child: RawActionBar(
                              spacing: t.spacing.s,
                              overflowSpacing: t.spacing.s,
                              children: actions,
                            ),
                          ),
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

  // WinUI's ContentDialog (`ContentDialog_themeresources.xaml`): on
  // `SolidBackgroundFillColorBase` in `SurfaceStrokeColorDefault` at
  // `OverlayCornerRadius`, 320 to 548 wide; the title (20 semibold, 12 over
  // the content) and the content on `LayerFillColorAlt` with 24 round them
  // over a `CardStrokeColorDefault` separator, then the buttons 24 in, in
  // equal columns 8 apart, the primary first; one alone takes the end half.
  Widget _windows(BuildContext context, Fluent2ThemeData t) {
    final w = Fluent2WinColors.of(t);
    final radius = BorderRadius.circular(t.radiusXLarge);
    final acts = actions.reversed.toList();
    final room = MediaQuery.sizeOf(context).width - 2 * t.spacing.l;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(t.spacing.l),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: math.min(Fluent2WinMetrics.dialogMinWidth, room),
            maxWidth: Fluent2WinMetrics.dialogMaxWidth,
          ),
          child: Semantics(
            namesRoute: true,
            explicitChildNodes: true,
            label: switch (fluent2PlainText(title)) {
              final words? when words.isNotEmpty => words,
              _ => RawWidgetsLocalizations.of(context).dialogLabel,
            },
            child: Material(
              type: MaterialType.transparency,
              // What an app puts here reads Fluent 2's typeface.
              textStyle: fluent2MaterialBodyStyle(context.fluent2Theme),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: w.surfaceStrokeColorDefault),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: w.solidBackgroundFillColorBase,
                    borderRadius: radius,
                    boxShadow: t.shadows.shadow64,
                  ),
                  child: ClipRRect(
                    borderRadius: radius,
                    child: DefaultTextStyle(
                      style: t.body1.c(w.textFillColorPrimary),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Flexible(
                            child: SingleChildScrollView(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: w.layerFillColorAlt,
                                  border: actions.isEmpty
                                      ? null
                                      : Border(
                                          bottom: BorderSide(
                                            color: w.cardStrokeColorDefault,
                                          ),
                                        ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(
                                    Fluent2WinMetrics.dialogPadding,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (fluent2PlainText(title) != '')
                                        Semantics(
                                          header: true,
                                          child: fluent2Text(
                                            title,
                                            style: t.subtitle1.c(
                                              w.textFillColorPrimary,
                                            ),
                                          ),
                                        ),
                                      if (message != null ||
                                          content != null) ...[
                                        if (fluent2PlainText(title) != '')
                                          const SizedBox(
                                            height: Fluent2WinMetrics
                                                .dialogTitleGap,
                                          ),
                                        ?message == null
                                            ? content
                                            : Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                spacing: Fluent2ChromeMetrics
                                                    .dialogGap,
                                                children: [
                                                  fluent2Text(message!),
                                                  ?content,
                                                ],
                                              ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (acts.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.all(
                                Fluent2WinMetrics.dialogPadding,
                              ),
                              child: Fluent2ActsFill(
                                child: Row(
                                  spacing:
                                      Fluent2WinMetrics.dialogButtonSpacing,
                                  children: [
                                    if (acts.length == 1) const Spacer(),
                                    for (final act in acts)
                                      Expanded(child: act),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      )
      ..add(fluent2WidgetProperty('title', title))
      ..add(fluent2WidgetProperty('message', message, defaultValue: null));
  }
}
