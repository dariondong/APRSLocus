import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../model/chat_group.dart';
import '../state.dart';
import '../ui/scenes/tracker/tracker_page.dart';

Widget buildTrackerPage(BuildContext context, ChatGroup group) {
  final state = context.read<AppState>();
  return TrackerPage(state: state, group: group);
}
