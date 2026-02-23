import '../../models/itag_device.dart';
import '../../models/connection_state.dart';
import '../../models/itag_capabilities.dart';

abstract class BleService {
  static late BleService instance;

  Stream<List<ItagDevice>> get scanResults;

  Future<void> startScan({Duration timeout});
  Future<void> stopScan();

  ItagDevice getDevice(String id);

  Future<void> connect(ItagDevice device);
  Future<void> disconnect(ItagDevice device);

  Stream<ItagConnectionState> connectionStateFor(ItagDevice device);

  // Actions
  Future<void> beep(ItagDevice device);
  Future<int> readBattery(ItagDevice device);

  // Debug hooks (real service returns null)
  ItagDevice? createDebugDevice() => null;
  void clearDebugDevices() {}
}
