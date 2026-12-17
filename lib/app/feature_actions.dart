import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../state.dart';
import '../ui/scenes/satellite/satellite_overlay_controller.dart';

Future<void> toggleSatOverlay(BuildContext context) =>
    SatOverlayController.instance.toggle(context, context.read<AppState>());
