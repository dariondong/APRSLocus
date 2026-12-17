import 'package:flutter/widgets.dart';

import '../ui/scenes/satellite/satellite_overlay_controller.dart';

Future<void> toggleSatOverlay(BuildContext context) =>
    SatOverlayController.instance.toggle(context);
