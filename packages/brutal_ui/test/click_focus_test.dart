import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/click_focus.dart';

void main() => testClickHidesFocus(
  app: (home) => BrutalApp(home: home),
  controls: {
    'radios': () => RadioGroup<String>(
      groupValue: 'Pickup',
      onChanged: (_) {},
      child: RawRadioGroupTraversal<String>(
        child: BrutalFormField(
          labelText: 'Delivery method',
          mergeSemantics: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final name in const ['Pickup', 'Courier'])
                // A press on the words chooses too.
                MergeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        // The row takes the press, so the circle needs no
                        // room beside it.
                        RawTapTargetScope(
                          targets: const RawTapTargets(touch: Size(24, 40)),
                          child: BrutalRadio<String>(value: name),
                        ),
                        Flexible(child: Text(name)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
    'segments': () => BrutalSegmentedButton<String>(
      segments: const [
        BrutalSegment(value: 'Week', label: Text('Week')),
        BrutalSegment(value: 'Month', label: Text('Month')),
      ],
      semanticLabel: 'Reporting period',
      value: 'Week',
      onChanged: (_) {},
    ),
  },
);
