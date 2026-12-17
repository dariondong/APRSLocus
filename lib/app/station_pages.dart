import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../model/station.dart';
import '../state.dart';
import '../ui/scenes/map/station_detail.dart';

Widget buildStationDetail(BuildContext context, Station station) =>
    StationDetail(state: context.read<AppState>(), station: station);
