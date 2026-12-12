import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:co_pilot/core/connect/connect_api_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('requests and parses the live Connect API manifest over TCP', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final serverSubscription = server.listen((peer) {
      peer.listen((request) {
        if (request.length < 5) return;
        final requestData = ByteData.sublistView(Uint8List.fromList(request));
        expect(requestData.getInt32(0, Endian.little), -1);
        expect(request[4], 0);

        final manifest = utf8.encode('554,3,aircraft/0/latitude\n1048637,-1,commands/Autopilot.SetAltitude\n');
        final innerLength = ByteData(4)..setInt32(0, manifest.length, Endian.little);
        final payload = <int>[...innerLength.buffer.asUint8List(), ...manifest];
        final header = ByteData(8)
          ..setInt32(0, -1, Endian.little)
          ..setInt32(4, payload.length, Endian.little);
        final response = <int>[...header.buffer.asUint8List(), ...payload];
        peer.add(response.sublist(0, 6));
        peer.add(response.sublist(6));
      });
    });

    final client = ConnectApiClient();
    try {
      await client.connect(host: '127.0.0.1', port: server.port);
      final entries = await client.fetchManifest();
      expect(entries, hasLength(2));
      expect(entries.first.path, 'aircraft/0/latitude');
      expect(entries.last.path, 'commands/Autopilot.SetAltitude');
    } finally {
      await client.dispose();
      await serverSubscription.cancel();
      await server.close();
    }
  });
}
