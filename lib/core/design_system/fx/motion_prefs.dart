import 'package:flutter/widgets.dart';

/// True when the user asked the OS to remove animations (Android
/// «Remove animations», iOS «Reduce motion»). Every ambient effect in
/// `design_system/fx` checks this and holds still.
bool reduceMotionOf(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;
