import 'dart:convert';
import 'dart:typed_data';

class ConnectValueCodec {
  const ConnectValueCodec();

  Object decode(int dataType, Uint8List payload) {
    final data = ByteData.sublistView(payload);
    switch (dataType) {
      case 0:
        if (payload.length != 1) throw const FormatException('Boolean must be one byte');
        return payload[0] != 0;
      case 1:
        if (payload.length < 4) throw const FormatException('Int32 payload is incomplete');
        return data.getInt32(0, Endian.little);
      case 2:
        if (payload.length < 4) throw const FormatException('Float32 payload is incomplete');
        return data.getFloat32(0, Endian.little);
      case 3:
        if (payload.length < 8) throw const FormatException('Float64 payload is incomplete');
        return data.getFloat64(0, Endian.little);
      case 4:
        if (payload.length < 4) throw const FormatException('String payload is incomplete');
        final length = data.getInt32(0, Endian.little);
        if (length < 0 || length > payload.length - 4) {
          throw const FormatException('String length is invalid');
        }
        return utf8.decode(payload.sublist(4, 4 + length));
      case 5:
        if (payload.length < 8) throw const FormatException('Int64 payload is incomplete');
        return data.getInt64(0, Endian.little);
      default:
        throw UnsupportedError('Unknown Connect API data type: $dataType');
    }
  }

  Uint8List encode(int dataType, Object value) {
    switch (dataType) {
      case 0:
        if (value is! bool) throw ArgumentError.value(value, 'value', 'Expected bool');
        return Uint8List.fromList([value ? 1 : 0]);
      case 1:
        if (value is! int) throw ArgumentError.value(value, 'value', 'Expected int');
        final data = ByteData(4)..setInt32(0, value, Endian.little);
        return data.buffer.asUint8List();
      case 2:
        if (value is! num) throw ArgumentError.value(value, 'value', 'Expected number');
        final data = ByteData(4)..setFloat32(0, value.toDouble(), Endian.little);
        return data.buffer.asUint8List();
      case 3:
        if (value is! num) throw ArgumentError.value(value, 'value', 'Expected number');
        final data = ByteData(8)..setFloat64(0, value.toDouble(), Endian.little);
        return data.buffer.asUint8List();
      case 4:
        if (value is! String) throw ArgumentError.value(value, 'value', 'Expected string');
        final bytes = utf8.encode(value);
        final header = ByteData(4)..setInt32(0, bytes.length, Endian.little);
        return Uint8List.fromList([...header.buffer.asUint8List(), ...bytes]);
      case 5:
        if (value is! int) throw ArgumentError.value(value, 'value', 'Expected int64');
        final data = ByteData(8)..setInt64(0, value, Endian.little);
        return data.buffer.asUint8List();
      default:
        throw UnsupportedError('Unknown Connect API data type: $dataType');
    }
  }
}
