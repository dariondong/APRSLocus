import '../../../domain/radio/rf_relay_controller.dart';
import '../../widgets/common_widgets.dart';

String rfStatusText(S s, RfStatus status, [String? peer]) {
  final label = switch (status) {
    RfStatus.idle => '',
    RfStatus.waitingIngress => s.k10RfWaitIngress,
    RfStatus.ingress => s.k10RfIngress,
    RfStatus.noIngress => s.k10RfNoIngress,
    RfStatus.waitingAck => s.k10RfWaitAck,
    RfStatus.ack => s.k10RfAck,
    RfStatus.rej => s.k10RfRej,
    RfStatus.noAck => s.k10RfNoAck,
    RfStatus.txAccepted => s.k10RfTxAccepted,
    RfStatus.txUnconfirmed => s.k10RfTxUnconfirmed,
  };
  return peer != null && label.isNotEmpty ? '$label · $peer' : label;
}
