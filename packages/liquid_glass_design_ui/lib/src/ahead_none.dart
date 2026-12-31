/// Whether programs may be made ahead here: in a browser alone.
bool get may => false;

/// Loads the layer. Whether it is there.
Future<bool> bring() async => false;

/// Whether it stands between the engine and the graphics card.
bool get on => false;

/// What is read back from here on is drawn ahead, until [end].
void begin() {}

/// Ends what [begin] began.
void end() {}

/// How many programs are still on their way.
int get left => 0;

/// Takes the layer away for good.
void out() {}
