import '../ble/ble_service.dart';
import '../../models/itag_device.dart';

class ItagDeviceController {
  final BleService ble;
  final ItagDevice device;

  ItagDeviceController(this.ble, this.device);

  Future<void> init() async {
    await ble.connect(device);
  }

  Future<void> beep() async {
    await ble.beep(device);
  }
}
