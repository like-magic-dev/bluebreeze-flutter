# Unreleased

**Breaking changes**

- `BBManager.supportsExtended` is now a `Future<bool>`. It waits until Bluetooth is powered on,
  then asks the adapter, and stays pending while Bluetooth is off or unauthorized. On a device
  without Bluetooth LE it completes with `false` at once. It used to be read once, when the
  plugin started, and kept, but neither platform reports extended support before Bluetooth is
  powered on: an app started with Bluetooth off got `false` until it restarted, and on iOS so
  did an app started before the user allowed Bluetooth.

**Fixes**

- Android: take the native BlueBreeze 1.1.1, which scans for extended advertisements when
  Bluetooth was off when the app started.

# 1.1.0

**Breaking changes**

- Every observable property is now a `BBObservable` instead of a plain value + `...Stream` getter:
  - `value` returns the current value (previously the property itself).
  - `values` emits the current value, then new values.
  - `updates` emits only new values, like the previous `...Stream` getters.
- Removed all stream accessors. Use `updates` on the matching property instead.
- Renamed `BBCharacteristic.notifyEnabled` to `isNotifying`, matching the native libraries.

# 1.0.1

Add informative error messages for all native errors.

# 1.0.0

BlueBreeze's first stable release. This version focuses on correctness of the platform bridge,
full public API documentation, and a clean, idiomatic Dart API surface.
