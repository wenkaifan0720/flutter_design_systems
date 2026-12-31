// testFieldHeight on fields drawn here: one whose button takes the field's height, and a tag input beside it. The button's
// shadow falls on the edge, its face leaves it free.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/field_height.dart';

void main() {
  testFieldHeight(
    loadFonts: () async {},
    app: (child) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      builder: (context, _) => Overlay.wrap(child: child),
    ),
    onEdge: const {'text field with an end piece'},
    ownStart: const {'date field'},
    lists: const {'combobox'},
    fields: {
      'text field': () => const _Field(text: 'Hall'),
      'text field with a button': () =>
          const _Field(text: 'Hall', end: _Button()),
      'select': () => const _Field(text: 'Loft'),
      'combobox': () => const _WithList(),
      // Something is drawn before the text.
      'search field': () => const _Field(
        start: SizedBox(width: 40, height: 28, child: _ink),
        text: 'Hall',
      ),
      'date field': () => const _Field(text: '18', inset: 20),
      'text field with an end piece': () =>
          const _Field(end: SizedBox(width: 40, child: _ink)),
      'tag input with a tag': () => const _Field(
        start: SizedBox(width: 40, height: 28, child: _ink),
        end: _Button(),
      ),
    },
  );
}

const _ink = ColoredBox(color: Color(0xFF3344AA), child: SizedBox.expand());

// 48 high under a finger and 36 under a pointer, with what stands in it no higher, and more where the letters are larger.
class _Field extends StatelessWidget {
  const _Field({this.start, this.text = '', this.inset = 12, this.end});

  final Widget? start;
  final String text;
  final double inset;
  final Widget? end;

  @override
  Widget build(BuildContext context) {
    final touch = RawTapTargets.of(context).inputOn() == RawInput.touch;
    final high = math.max(
      touch ? 48.0 : 36.0,
      MediaQuery.textScalerOf(context).scale(20) + 16,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFDDDDDD)),
      child: SizedBox(
        height: high,
        child: Row(
          children: [
            ?start,
            Padding(
              padding: EdgeInsetsDirectional.only(start: inset),
              child: Text(text, maxLines: 1),
            ),
            const Spacer(),
            if (end case final _Button button)
              // As far from the end as from the top.
              Padding(
                padding: EdgeInsetsDirectional.only(
                  end: (high - _Button.side) / 2,
                ),
                child: button,
              )
            else
              ?end,
          ],
        ),
      ),
    );
  }
}

// A tap opens a list with two rows, one of them with a shortcut at its end.
class _WithList extends StatelessWidget {
  const _WithList();

  @override
  Widget build(BuildContext context) => RawPopover(
    placement: const RawPopoverPlacement(margin: 0),
    anchorBuilder: (context, anchor) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: anchor.toggle,
      child: const _Field(text: 'Hall'),
    ),
    overlayBuilder: (context, info) => const Padding(
      padding: EdgeInsetsDirectional.only(start: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Text('Kitchen'), Spacer(), Text('K')]),
          Text('Loft'),
        ],
      ),
    ),
  );
}

// The area that can be pressed is 44 high, higher than a pointer's field.
class _Button extends StatelessWidget {
  const _Button();

  static const side = 20.0;

  @override
  Widget build(BuildContext context) => const RawTapTargetPadding(
    minSize: Size(side, 44),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Color(0xFF3344AA),
        boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 24)],
      ),
      child: SizedBox.square(dimension: side),
    ),
  );
}
