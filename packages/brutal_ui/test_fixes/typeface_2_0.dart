import 'package:brutal_ui/brutal_ui.dart';

// 2.0.0 takes ui_core's typeface: BrutalTypeface is RawTypeface.
const BrutalTypeface face = BrutalTypeface(family: 'A', capHeightFactor: 0.7);
const BrutalTypeface own = BrutalTypeface.spaceGrotesk;
final double? cap = face.capHeightFactor;
