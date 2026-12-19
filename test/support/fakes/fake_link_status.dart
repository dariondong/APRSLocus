import 'package:aprslocus/domain/radio/link/ports/link_status_read.dart';

class FakeLinkStatus implements LinkStatusRead {
  final Set<String> up = {};

  @override
  bool isUp(String src) => up.contains(src);

  @override
  bool get anyLinkUp => up.isNotEmpty;

  @override
  bool get rxActive => up.isNotEmpty;
}
