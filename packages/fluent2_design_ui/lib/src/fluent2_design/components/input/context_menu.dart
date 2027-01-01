// The menu a field shows over a selection, in Fluent 2's menu rows, in place of Material's or Cupertino's toolbar. The
// field is ui_core's RawTextField, with Flutter's gestures, autofill and semantics.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../chrome_metrics.dart';
import '../../localizations.dart';
import '../../parts/field_text.dart';
import '../../parts/mobile.dart';
import '../../parts/menu_lead.dart';
import '../../parts/relief.dart';
import '../../parts/windows.dart';
import '../../theme.dart';
import '../menu/menu.dart';
import '../pressable/pressable.dart';

/// The menu for selected text, with Cut, Copy, Paste and what else the platform
/// offers. The text fields use it by themselves.
///
/// ```dart
/// RawTextField(contextMenuBuilder: Fluent2FieldContextMenu.editable)
/// ```
class Fluent2FieldContextMenu extends StatelessWidget {
  /// A menu with [items] at [anchors].
  const Fluent2FieldContextMenu({
    super.key,
    required this.anchors,
    required this.items,
  });

  /// Where the selection is. The menu opens above it, or below when there is no
  /// room.
  final TextSelectionToolbarAnchors anchors;

  /// The entries.
  final List<ContextMenuButtonItem> items;

  /// The menu for the text field of [state], for `contextMenuBuilder`.
  static Widget editable(BuildContext context, EditableTextState state) =>
      Fluent2FieldContextMenu(
        anchors: state.contextMenuAnchors,
        items: state.contextMenuButtonItems,
      );

  /// The label of [item], in the app's language.
  static String labelOf(BuildContext context, ContextMenuButtonItem item) {
    if (item.label != null) return item.label!;
    final w = Fluent2Localizations.of(context);
    final language = Localizations.maybeLocaleOf(context)?.languageCode;
    if (w.runtimeType == Fluent2LocalizationsEn &&
        language != null &&
        language != 'en') {
      return RawTextSelectionMenu.labelOf(context, item);
    }
    return switch (item.type) {
      ContextMenuButtonType.cut => w.cut,
      ContextMenuButtonType.copy => w.copy,
      ContextMenuButtonType.paste => w.paste,
      ContextMenuButtonType.selectAll => w.selectAll,
      ContextMenuButtonType.delete => w.remove(''),
      ContextMenuButtonType.lookUp => w.lookUp,
      ContextMenuButtonType.searchWeb => w.searchWeb,
      ContextMenuButtonType.share => w.share,
      ContextMenuButtonType.liveTextInput => w.scanText,
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final t = context.fluent2Theme;
    final padding = MediaQuery.paddingOf(context);
    final gap = t.spacing.s;
    final shift = Offset(gap, padding.top + gap);
    return Padding(
      padding: EdgeInsets.fromLTRB(gap, padding.top + gap, gap, gap),
      child: CustomSingleChildLayout(
        delegate: _MenuLayout(
          anchorAbove: anchors.primaryAnchor - shift - Offset(0, gap),
          anchorBelow:
              (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
              shift +
              Offset(0, gap),
        ),
        child: DefaultTextStyle(
          style: fluent2MaterialBodyStyle(t),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: Fluent2Mobile.menuMinWidth(t),
              maxWidth: Fluent2ChromeMetrics.menuMaxWidth,
            ),
            child: IntrinsicWidth(
              child: _plate(
                t,
                // A pointer opens it, the focus left in the field: no row
                // lights until the pointer moves ([Fluent2MenuLead]).
                Fluent2MenuLead(
                  keys: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in items)
                        Fluent2Pressable(
                          onPressed: item.onPressed,
                          semanticLabel: labelOf(context, item),
                          ring: false,
                          builder: (context, states) => Fluent2MenuRowSurface(
                            label: labelOf(context, item),
                            states: states,
                            ring: true,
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
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<TextSelectionToolbarAnchors>('anchors', anchors),
      )
      ..add(IterableProperty<ContextMenuButtonItem>('items', items));
  }
}

// The menu above the selection where it fits, else below it where it fits;
// where neither side has room (a short view, a large text size), on the side
// with more, moved in as far as it must to stay inside the overlay.
class _MenuLayout extends SingleChildLayoutDelegate {
  _MenuLayout({required this.anchorAbove, required this.anchorBelow});

  final Offset anchorAbove;
  final Offset anchorBelow;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final roomAbove = anchorAbove.dy;
    final roomBelow = size.height - anchorBelow.dy;
    final above =
        roomAbove >= childSize.height ||
        (roomBelow < childSize.height && roomAbove > roomBelow);
    final anchor = above ? anchorAbove : anchorBelow;
    return Offset(
      TextSelectionToolbarLayoutDelegate.centerOn(
        anchor.dx,
        childSize.width,
        size.width,
      ),
      clampDouble(
        above ? anchor.dy - childSize.height : anchor.dy,
        0,
        math.max(0.0, size.height - childSize.height),
      ),
    );
  }

  @override
  bool shouldRelayout(_MenuLayout oldDelegate) =>
      anchorAbove != oldDelegate.anchorAbove ||
      anchorBelow != oldDelegate.anchorBelow;
}

// The menu's plate: Fluent's surface, or on Windows a MenuFlyout's acrylic
// ([Fluent2WinSurface]).
Widget _plate(Fluent2ThemeData t, Widget child) => fluent2OnWindows(t)
    ? Fluent2WinSurface(
        padding: const EdgeInsets.all(Fluent2ChromeMetrics.menuPadding),
        shadows: t.shadows.shadow16,
        child: child,
      )
    : Container(
        padding: fluent2OnMobile(t)
            ? Fluent2Mobile.menuPadding(t)
            : const EdgeInsets.all(Fluent2ChromeMetrics.menuPadding),
        clipBehavior: fluent2OnMobile(t) ? Clip.antiAlias : Clip.none,
        decoration: RawBoxDecoration(
          color: t.colors.neutralBackground1,
          borderRadius: Fluent2Mobile.menuRadius(t),
          border: Border.all(color: fluent2FloatingLine(t, t.shadows.shadow16)),
          boxShadow: t.shadows.shadow16,
        ),
        child: child,
      );
