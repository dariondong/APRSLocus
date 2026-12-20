import '../../model/device/device_info.dart';

abstract class DeviceDirectory {
  AprsDeviceInfo? lookup(String? toCall);
}

class EmptyDeviceDirectory implements DeviceDirectory {
  const EmptyDeviceDirectory();

  @override
  AprsDeviceInfo? lookup(String? toCall) => null;
}

class DeviceDirectoryRegistry {
  static DeviceDirectory current = const EmptyDeviceDirectory();
}
