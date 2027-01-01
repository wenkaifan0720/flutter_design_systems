import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme.dart';

/// [child], a control that says [errorText] as its hint, with the text under it
/// in the danger colour. A screen reader is told the error as it comes, and the
/// control keeps its focus.
class LedgerErrorUnder extends StatefulWidget {
  /// [child] with [errorText] under it.
  const LedgerErrorUnder({
    super.key,
    required this.errorText,
    this.spacing = 0,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    required this.child,
  });

  /// The error text; null draws [child] alone.
  final String? errorText;

  /// The space between the control and the text.
  final double spacing;

  /// How the control and the text line up.
  final CrossAxisAlignment crossAxisAlignment;

  /// The control.
  final Widget child;

  @override
  State<LedgerErrorUnder> createState() => _LedgerErrorUnderState();
}

class _LedgerErrorUnderState extends State<LedgerErrorUnder> {
  final GlobalKey _control = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final errorText = widget.errorText;
    final t = context.ledgerTheme;
    final control = KeyedSubtree(key: _control, child: widget.child);
    return RawErrorAnnouncer(
      errorText: errorText,
      child: errorText == null
          ? control
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: widget.crossAxisAlignment,
              spacing: widget.spacing,
              children: [
                control,
                ExcludeSemantics(
                  child: Text(
                    errorText,
                    textAlign:
                        widget.crossAxisAlignment == CrossAxisAlignment.center
                        ? TextAlign.center
                        : TextAlign.start,
                    style: t.bodySmall.sized(12).line(16).colored(t.over),
                  ),
                ),
              ],
            ),
    );
  }
}
