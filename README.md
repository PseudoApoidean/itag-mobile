# itag-mobile

A Flutter app for finding, connecting to and controlling generic **iTag** Bluetooth LE trackers.
A mobile port of
[`itag-cli`](https://github.com/PseudoApoidean/itag-cli).

## Why

iTag clones advertise the same name and the same service UUIDs while implementing wildly different subsets of them. 
A tag that looks identical to the last one may have no battery service, or an alert characteristic that accepts a write and then ignores it.

After being told to download yet another vendor specific app just to provision my cheap generic tag, I decided to just write my own version that I can adjust as needed.

## Running it

```sh
flutter pub get
flutter devices
flutter run                  # debug: uses the fake BLE backend
flutter run --release        # release: uses the real radio
flutter test
```

Debug builds substitute `DebugBleService` for the real backend, so `flutter run` on its own
shows synthetic devices. Use a release build to talk to real hardware.

## Requirements

- **Flutter**, with Dart SDK `^3.10.7`.
- **Android**: SDK 34.
- **iOS**: a physical device. The simulator has no Bluetooth.
- Android 12+ needs runtime Bluetooth permissions, requested at first scan via
  `permission_handler`.

## More

Issues and planned work are tracked on
[GitHub Issues](https://github.com/PseudoApoidean/itag-mobile/issues).
