import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:linkbox/core/services/file_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('linkbox/files');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final store = FileStore();
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test(
    'retries once after permission and returns the name chosen by Downloads',
    () async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'saveText');
        expect(call.arguments, {'name': 'backup.json', 'content': 'বাংলা'});
        return ++calls == 1 ? null : 'backup (1).json';
      });
      expect(
        await store.saveToDownloads('backup.json', 'বাংলা'),
        'backup (1).json',
      );
      expect(calls, 2);
    },
  );

  test('permission denial fails without retrying', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls++;
      throw PlatformException(code: 'files');
    });
    await expectLater(
      store.saveToDownloads('backup.json', '{}'),
      throwsA(isA<FileStoreException>()),
    );
    expect(calls, 1);
  });
}
