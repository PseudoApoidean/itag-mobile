import 'itag/itag_device_controller.dart';
import '../models/itag_device.dart';

abstract class ItagAction {
  Future<void> execute(ItagDeviceController controller);
}

class BeepAction implements ItagAction {
  @override
  Future<void> execute(ItagDeviceController controller) async {
    await controller.beep();
  }
}

List<ItagAction> actionsFor(ItagDevice device) {
  final caps = device.capabilities;
  final actions = <ItagAction>[];

  if (caps.canBeep) actions.add(BeepAction());
  // if (caps.canFlash) actions.add(FlashAction());
  // if (caps.canReadBattery) actions.add(ReadBatteryAction());
  // if (caps.canFindPhone) actions.add(FindPhoneAction());

  return actions;
}
