// 2.0.0: StudioTypeface is a RawTypeface; its cap height is `capHeight`.
import 'package:studio_ui/studio_ui.dart';

const StudioTypeface mine = StudioTypeface(
  family: 'Mine',
  capHeightFactor: 0.72,
);

double? capsOf(StudioTypeface face) => face.capHeightFactor;
