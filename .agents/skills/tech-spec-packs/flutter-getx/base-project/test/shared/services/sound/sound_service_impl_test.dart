import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_getx_base/shared/models/enums.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service.dart';
import 'package:flutter_getx_base/shared/services/sound/sound_service_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    // audioplayers requires platform channels even for silent/vibrate.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (call) async => null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async => null,
    );
  });

  test('AssetSource path does not throw on silent / vibrate', () async {
    final service = SoundServiceImpl(useAssetSource: true);
    await service.notify(PlannerSound.start, SoundMode.silent);
    await service.notify(PlannerSound.start, SoundMode.vibrate);
    await service.dispose();
  });
}
