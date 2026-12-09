import 'dart:async';

import 'package:bluebreeze/impl/bluebreeze_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelBlueBreeze platform;
  late bool adapterAnswer;

  Future<void> sendState(String value) => platform.methodCallHandler(MethodCall('stateUpdate', {'value': value}));

  setUp(() {
    adapterAnswer = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('bluebreeze'),
      (call) async => switch (call.method) {
        'supportsExtended' => adapterAnswer,
        _ => null,
      },
    );
    platform = MethodChannelBlueBreeze();
  });

  test('supportsExtended waits for Bluetooth to power on before asking the adapter', () async {
    await sendState('poweredOff');
    bool? answer;
    unawaited(platform.supportsExtended.then((value) => answer = value));
    await pumpEventQueue();

    expect(answer, isNull, reason: 'it answered while Bluetooth was off');

    adapterAnswer = true;
    await sendState('poweredOn');
    await pumpEventQueue();

    expect(answer, isTrue);
  });

  test('supportsExtended asks the adapter at once when Bluetooth is already on', () async {
    adapterAnswer = true;
    await sendState('poweredOn');

    expect(await platform.supportsExtended, isTrue);
  });

  test('supportsExtended is false at once when the device has no Bluetooth LE', () async {
    await sendState('unsupported');
    bool? answer;
    unawaited(platform.supportsExtended.then((value) => answer = value));
    await pumpEventQueue();

    expect(answer, isFalse);
  });
}
