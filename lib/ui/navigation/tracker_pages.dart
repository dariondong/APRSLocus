import 'package:flutter/widgets.dart';

import '../../model/chat_group.dart';
import '../scenes/tracker/tracker_page.dart';

Widget buildTrackerPage(BuildContext context, ChatGroup group) =>
    TrackerPage(group: group);
