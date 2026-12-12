import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'connect_manifest.dart';

class ConnectFrame {
  const ConnectFrame(this.id, this.payload);
  final int id;
  final Uint8List payload;
}

class ConnectApiClient {
  Socket? _socket;
  StreamSubscription<List<int>>? _subscription;
  final List<int> _buffer = <int>[];
  final Map<int, Completer<ConnectFrame>> _pending = <int, Completer<ConnectFrame>>{};
  final StreamController<ConnectFrame> _frames =
      StreamController<ConnectFrame>.broadcast();
  Stream<ConnectFrame> get frames => _frames.stream;
  bool get isConnected => _socket != null;

  Future<void> connect({
    String host = '127.0.0.1',
    int port = 10112,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    await disconnect();
    final socket = await Socket.connect(host, port, timeout: timeout);
    _socket = socket;
    socket.setOption(SocketOption.tcpNoDelay, true);
    _subscription = socket.listen(
      _onData,
      onError: (_) => unawaited(disconnect()),
      onDone: () => unawaited(disconnect()),
      cancelOnError: true,
    );
  }

  Future<void> disconnect() async {
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) await subscription.cancel();
    _socket?.destroy();
    _socket = null;
    _buffer.clear();
    for (final completer in _pending.values) {
      if (!completer.isCompleted) {
        completer.completeError(StateError('Connect API disconnected'));
      }
    }
    _pending.clear();
  }

  Future<List<ConnectManifestEntry>> fetchManifest({
    Duration timeout = const Duration(seconds: 8),
  }) async {
    final frame = await _request(-1, timeout: timeout);
    if (frame.payload.length < 4) {
      throw const FormatException('Manifest response is incomplete');
    }
    final data = ByteData.sublistView(frame.payload);
    final stringLength = data.getInt32(0, Endian.little);
    if (stringLength < 0 || stringLength > frame.payload.length - 4) {
      throw const FormatException('Manifest length is invalid');
    }
    final source = utf8.decode(frame.payload.sublist(4, 4 + stringLength));
    return ConnectManifestEntry.parse(source);
  }

  Future<Uint8List> getRawState(
    int id, {
    Duration timeout = const Duration(seconds: 3),
  }) async {
    return (await _request(id, timeout: timeout)).payload;
  }

  Future<void> runCommand(int id) async {
    _sendRequest(id, hasData: false);
  }

  Future<void> setRawState(int id, Uint8List payload) async {
    final bytes = BytesBuilder(copy: false)
      ..add(_int32(id))
      ..addByte(1)
      ..add(payload);
    _socket?.add(bytes.takeBytes());
    await _socket?.flush();
  }

  Future<ConnectFrame> _request(
    int id, {
    Duration timeout = const Duration(seconds: 3),
  }) {
    if (_socket == null) {
      return Future<ConnectFrame>.error(StateError('Not connected'));
    }
    if (_pending.containsKey(id)) {
      return Future<ConnectFrame>.error(
        StateError('A request for state $id is already pending'),
      );
    }
    final completer = Completer<ConnectFrame>();
    _pending[id] = completer;
    _sendRequest(id, hasData: false);
    return completer.future.timeout(timeout, onTimeout: () {
      _pending.remove(id);
      throw TimeoutException('No response for Connect state $id');
    });
  }

  void _sendRequest(int id, {required bool hasData}) {
    final socket = _socket;
    if (socket == null) throw StateError('Not connected');
    socket.add(<int>[..._int32(id), hasData ? 1 : 0]);
  }

  List<int> _int32(int value) {
    final data = ByteData(4)..setInt32(0, value, Endian.little);
    return data.buffer.asUint8List();
  }

  void _onData(List<int> bytes) {
    _buffer.addAll(bytes);
    while (_buffer.length >= 8) {
      final header = ByteData.sublistView(
        Uint8List.fromList(_buffer.sublist(0, 8)),
      );
      final id = header.getInt32(0, Endian.little);
      final length = header.getInt32(4, Endian.little);
      if (length < 0 || length > 16 * 1024 * 1024) {
        unawaited(disconnect());
        return;
      }
      if (_buffer.length < 8 + length) return;
      final payload = Uint8List.fromList(_buffer.sublist(8, 8 + length));
      _buffer.removeRange(0, 8 + length);
      final frame = ConnectFrame(id, payload);
      _frames.add(frame);
      final pending = _pending.remove(id);
      if (pending != null && !pending.isCompleted) pending.complete(frame);
    }
  }

  Future<void> dispose() async {
    await disconnect();
    await _frames.close();
  }
}
