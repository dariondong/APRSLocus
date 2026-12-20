import 'package:flutter/widgets.dart';

import '../../model/station.dart';
import '../scenes/map/station_detail.dart';

Widget buildStationDetail(BuildContext context, Station station) =>
    StationDetail(station: station);
