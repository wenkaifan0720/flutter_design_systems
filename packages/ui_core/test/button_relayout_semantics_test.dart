import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// A button built again, with a screen reader on or not, is laid out again only
// when what it lays out changes. Built inside a LayoutBuilder, a button laid
// out on every build sends what stands round it through an extra layout pass
// (a tab bar whose names ease to their chosen style cut a name short), and a
// long list pays for every row on every frame.
int _layouts = 0;

class _Counted extends SingleChildRenderObjectWidget {
  const _Counted({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderCounted();
}

class _RenderCounted extends RenderProxyBox {
  @override
  void performLayout() {
    _layouts++;
    super.performLayout();
  }
}

void main() {
  for (final readerOn in [false, true]) {
    testWidgets('a button a LayoutBuilder builds again is not laid out again, '
        'screen reader ${readerOn ? 'on' : 'off'}', (tester) async {
      final chosen = ValueNotifier(0);
      addTearDown(chosen.dispose);
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Align(
            alignment: Alignment.topLeft,
            child: ValueListenableBuilder<int>(
              valueListenable: chosen,
              builder: (context, index, _) => LayoutBuilder(
                builder: (context, constraints) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      _Counted(
                        child: RawButton(
                          onPressed: () => chosen.value = i,
                          selected: i == index,
                          builder: (context, states, _) => SizedBox(
                            width: 80,
                            height: 40,
                            child: Text('Tab $i'),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      _layouts = 0;
      for (var i = 1; i <= 3; i++) {
        chosen.value = i % 3;
        await tester.pump();
      }
      expect(_layouts, 0);
    }, semanticsEnabled: readerOn);
  }
}
