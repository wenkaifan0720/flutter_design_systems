import 'package:flutter/widgets.dart';

import 'first_use.dart';
import 'scene.dart';

void main() {
  SceneBinding.instance;
  firstFrameOn(TargetPlatform.windows);
}
