import 'package:bluebreeze/impl/bluebreeze_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelBlueBreeze platform;
  late bool? adapterAnswer;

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

  test('supportsExtended asks the adapter at once when Bluetooth is on', () async {
    adapterAnswer = true;
    await sendState('poweredOn');

    expect(await platform.supportsExtended, isTrue);
  });

  test('supportsExtended asks the adapter at once when Bluetooth is off', () async {
    adapterAnswer = true;
    await sendState('poweredOff');

    expect(await platform.supportsExtended, isTrue);
  });

  test('supportsExtended asks the adapter again on every call', () async {
    await sendState('poweredOff');
    expect(await platform.supportsExtended, isFalse);

    adapterAnswer = true;
    await sendState('poweredOn');
    expect(await platform.supportsExtended, isTrue);
  });

  test('supportsExtended is false when the adapter gives no answer', () async {
    adapterAnswer = null;

    expect(await platform.supportsExtended, isFalse);
  });
}
