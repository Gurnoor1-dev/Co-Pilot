import 'package:co_pilot/core/connect/connect_manifest.dart';
import 'package:flutter_test/flutter_test.dart';
void main() {
  group('ConnectManifestEntry.parse', () {
    test('parses state and command IDs from the manifest', () {
      final entries = ConnectManifestEntry.parse(
        '554,3,aircraft/0/latitude\n1048637,-1,commands/Autopilot.SetAltitude\n',
      );
      expect(entries, hasLength(2));
      expect(entries.first.id, 554);
      expect(entries.first.dataType, 3);
      expect(entries.first.isCommand, isFalse);
      expect(entries.last.id, 1048637);
      expect(entries.last.isCommand, isTrue);
    });
    test('rejects malformed rows', () {
      expect(() => ConnectManifestEntry.parse('not-a-manifest-row'), throwsFormatException);
    });
  });
}
