class ConnectManifestEntry {
  const ConnectManifestEntry({
    required this.id,
    required this.dataType,
    required this.path,
  });
  final int id;
  final int dataType;
  final String path;
  bool get isCommand => dataType == -1 || path.startsWith('commands/');
  static List<ConnectManifestEntry> parse(String source) {
    return source
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map((line) {
          final first = line.indexOf(',');
          final second = first < 0 ? -1 : line.indexOf(',', first + 1);
          if (first <= 0 || second <= first) {
            throw FormatException('Invalid Connect manifest entry: $line');
          }
          final id = int.tryParse(line.substring(0, first));
          final type = int.tryParse(line.substring(first + 1, second));
          if (id == null || type == null) {
            throw FormatException('Invalid Connect manifest numbers: $line');
          }
          return ConnectManifestEntry(
            id: id,
            dataType: type,
            path: line.substring(second + 1),
          );
        })
        .toList(growable: false);
  }
}
