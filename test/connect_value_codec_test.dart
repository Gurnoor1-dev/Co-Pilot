import 'dart:typed_data';
import 'package:co_pilot/core/connect/connect_value_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const codec = ConnectValueCodec();
  test('round trips little-endian booleans and integers', () {
    expect(codec.decode(0, codec.encode(0, true)), isTrue);
    expect(codec.decode(1, codec.encode(1, 35000)), 35000);
    expect(codec.decode(5, codec.encode(5, 1234567890123)), 1234567890123);
  });
  test('round trips float, double and UTF-8 string', () {
    expect((codec.decode(2, codec.encode(2, 123.5)) as double), closeTo(123.5, .001));
    expect(codec.decode(3, codec.encode(3, 123.456)), closeTo(123.456, .000001));
    expect(codec.decode(4, codec.encode(4, 'Co-Pilot ✈')), 'Co-Pilot ✈');
  });
  test('rejects malformed string lengths', () {
    final bytes = Uint8List.fromList([255, 255, 255, 127]);
    expect(() => codec.decode(4, bytes), throwsFormatException);
  });
}
