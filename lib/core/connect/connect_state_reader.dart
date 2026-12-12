import 'dart:typed_data';
import 'connect_api_client.dart';
import 'connect_manifest.dart';
import 'connect_value_codec.dart';

class ConnectStateReader {
  ConnectStateReader(this.client, this.manifest);
  final ConnectApiClient client;
  final List<ConnectManifestEntry> manifest;
  final ConnectValueCodec _codec = const ConnectValueCodec();

  Future<Object> read(String path) async {
    ConnectManifestEntry? entry;
    for (final item in manifest) {
      if (item.path == path && !item.isCommand) { entry = item; break; }
    }
    if (entry == null) throw StateError('State is not available in this aircraft manifest: $path');
    final payload = await client.getRawState(entry.id);
    return _codec.decode(entry.dataType, payload);
  }

  ConnectManifestEntry? command(String path) {
    for (final entry in manifest) {
      if (entry.isCommand && entry.path == path) return entry;
    }
    return null;
  }

  Future<void> executeVerifiedToggle({
    required String commandPath,
    required String statePath,
    required bool desiredState,
  }) async {
    final commandEntry = command(commandPath);
    if (commandEntry == null) throw StateError('Command unavailable: $commandPath');
    final current = await read(statePath);
    if (current is! bool) throw StateError('Expected boolean verification state: $statePath');
    if (current == desiredState) return;
    await client.runCommand(commandEntry.id);
    final confirmed = await read(statePath);
    if (confirmed != desiredState) {
      throw StateError('Simulator did not confirm $commandPath');
    }
  }
}
