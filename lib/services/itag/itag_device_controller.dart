import '../ble/ble_service.dart';
import '../../models/itag_device.dart';

class ItagDeviceController {
  final BleService ble;
  ItagDevice device;

  ItagDeviceController(this.ble, this.device);

  /// Connect and refresh the device from the BLE registry.
  /// If [autoReadBattery] is true and the device supports it, read battery once.
  Future<void> init({bool autoReadBattery = false}) async {
    await ble.connect(device);
    device = ble.getDevice(device.id);

    if (autoReadBattery && device.capabilities.canReadBattery) {
      try {
        final level = await readBattery();
        // Optionally: persist battery level on device model if you add that field.
        // e.g., device = device.copyWith(batteryLevel: level);
      } catch (_) {
        // ignore read errors in init
      }
    }
  }

  Future<void> beep() => ble.beep(device);

  Future<int> readBattery() => ble.readBattery(device);
}
