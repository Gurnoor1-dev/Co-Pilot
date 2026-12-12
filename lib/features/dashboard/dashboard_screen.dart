import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/connect/connect_api_client.dart';
import '../../core/connect/connect_manifest.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}
class _DashboardScreenState extends State<DashboardScreen> {
  final ConnectApiClient _client = ConnectApiClient();
  final TextEditingController _host = TextEditingController(text: '127.0.0.1');
  List<ConnectManifestEntry> _manifest = const [];
  String _status = 'Not connected';
  String _detail = 'Open Infinite Flight and enable Infinite Flight Connect.';
  bool _busy = false;

  Future<void> _connect() async {
    if (_busy) return;
    setState(() { _busy = true; _status = 'Connecting'; _detail = 'Checking the local simulator endpoint…'; });
    try {
      await _client.connect(host: _host.text.trim());
      final manifest = await _client.fetchManifest();
      if (!mounted) return;
      setState(() { _manifest = manifest; _status = 'Connected'; _detail = 'Connect API v2 · ${manifest.length} manifest entries'; });
    } catch (error) {
      if (!mounted) return;
      setState(() { _status = 'Connection unavailable'; _detail = error.toString(); });
      await _client.disconnect();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect() async {
    await _client.disconnect();
    if (!mounted) return;
    setState(() { _manifest = const []; _status = 'Not connected'; _detail = 'Simulator connection closed.'; });
  }

  @override
  void dispose() {
    unawaited(_client.dispose());
    _host.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final connected = _client.isConnected;
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: SliverList.list(children: [
                Row(children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: const LinearGradient(colors: [Color(0xFF48D6D2), Color(0xFF8B70FF)]),
                    ),
                    child: const Icon(Icons.flight_takeoff_rounded, color: Color(0xFF07111C), size: 27),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('CO-PILOT', style: TextStyle(fontSize: 12, letterSpacing: 2.4, fontWeight: FontWeight.w800, color: Color(0xFF8C9AB3))),
                      Text('Your flight, under control.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    ],
                  )),
                  _StatusPill(connected: connected),
                ]),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                      colors: [Color(0xFF243D62), Color(0xFF342D62), Color(0xFF171E34)],
                    ),
                    border: Border.all(color: Colors.white.withValues(alpha: .09)),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Row(children: [
                      Icon(Icons.auto_awesome_rounded, color: Color(0xFF63E2D8), size: 18),
                      SizedBox(width: 8),
                      Text('AUTONOMOUS FLIGHT SYSTEM', style: TextStyle(fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w800, color: Color(0xFFB8C9E5))),
                    ]),
                    const SizedBox(height: 24),
                    const Text('Ready for\ntake-off?', style: TextStyle(fontSize: 34, height: 1.04, fontWeight: FontWeight.w800, letterSpacing: -1.2)),
                    const SizedBox(height: 12),
                    Text('Connect to Infinite Flight to inspect your aircraft and available controls.',
                      style: TextStyle(color: Colors.white.withValues(alpha: .72), height: 1.45, fontSize: 13)),
                    const SizedBox(height: 22),
                    Row(children: [
                      const Icon(Icons.wifi_tethering_rounded, color: Color(0xFF63E2D8), size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_status, style: const TextStyle(fontWeight: FontWeight.w700))),
                    ]),
                    const SizedBox(height: 6),
                    Text(_detail, style: TextStyle(color: Colors.white.withValues(alpha: .62), fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 22),
                const _SectionHeading(title: 'Simulator connection', subtitle: 'LOCAL · CONNECT API V2'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: _panelDecoration(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Device address', style: TextStyle(color: Color(0xFF9BAAC1), fontSize: 12)),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _host, autocorrect: false, keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        hintText: '127.0.0.1', prefixIcon: Icon(Icons.router_rounded),
                        filled: true, fillColor: Color(0xFF0A1220),
                        border: OutlineInputBorder(borderSide: BorderSide.none, borderRadius: BorderRadius.all(Radius.circular(14))),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text('Port 10112 · Same-device loopback is tested first.', style: TextStyle(color: Color(0xFF8291A9), fontSize: 11)),
                    const SizedBox(height: 14),
                    SizedBox(width: double.infinity, child: FilledButton.icon(
                      onPressed: _busy ? null : connected ? _disconnect : _connect,
                      icon: Icon(connected ? Icons.link_off_rounded : Icons.link_rounded),
                      label: Text(_busy ? 'Connecting…' : connected ? 'Disconnect' : 'Connect simulator'),
                      style: FilledButton.styleFrom(backgroundColor: const Color(0xFF6D75F6), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15)),
                    )),
                  ]),
                ),
                const SizedBox(height: 22),
                const _SectionHeading(title: 'Flight instruments', subtitle: 'LIVE TELEMETRY · NEXT DEVELOPMENT MILESTONE'),
                const SizedBox(height: 12),
                const Row(children: [
                  Expanded(child: _MetricCard(label: 'ALTITUDE', value: '—', unit: 'FT', icon: Icons.height_rounded, tint: Color(0xFF65DCD1))),
                  SizedBox(width: 10),
                  Expanded(child: _MetricCard(label: 'AIRSPEED', value: '—', unit: 'KTS', icon: Icons.speed_rounded, tint: Color(0xFF9B8BFF))),
                ]),
                const SizedBox(height: 10),
                const Row(children: [
                  Expanded(child: _MetricCard(label: 'HEADING', value: '—', unit: 'DEG', icon: Icons.explore_rounded, tint: Color(0xFFFFBD73))),
                  SizedBox(width: 10),
                  Expanded(child: _MetricCard(label: 'VERTICAL SPEED', value: '—', unit: 'FT/MIN', icon: Icons.trending_up_rounded, tint: Color(0xFF79B8FF))),
                ]),
                const SizedBox(height: 22),
                const _SectionHeading(title: 'Automation systems', subtitle: 'SAFETY INTERLOCKED · EXPERIMENTAL'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16), decoration: _panelDecoration(),
                  child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(Icons.shield_moon_rounded, color: Color(0xFFFFC477), size: 23),
                    SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Automation locked', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      SizedBox(height: 5),
                      Text('No aircraft profile has been validated yet. Co-Pilot will not issue flight-control commands until the aircraft-specific control map and safety checks pass.',
                        style: TextStyle(color: Color(0xFF9BAAC1), fontSize: 12, height: 1.45)),
                    ])),
                  ]),
                ),
                if (_manifest.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _SectionHeading(title: 'Aircraft manifest', subtitle: '${_manifest.length} STATES & COMMANDS DISCOVERED'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14), decoration: _panelDecoration(),
                    child: Column(children: [
                      _ManifestCount(label: 'Readable states', count: _manifest.where((e) => !e.isCommand).length),
                      const SizedBox(height: 8),
                      _ManifestCount(label: 'Commands', count: _manifest.where((e) => e.isCommand).length),
                    ]),
                  ),
                ],
                const SizedBox(height: 28),
                const Center(child: Text('BUILT BY GURNOOR  ·  CO-PILOT', style: TextStyle(color: Color(0xFF65738A), fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w700))),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _panelDecoration() => BoxDecoration(
    color: const Color(0xFF101827), borderRadius: BorderRadius.circular(20),
    border: Border.all(color: Colors.white.withValues(alpha: .055)),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.connected});
  final bool connected;
  @override
  Widget build(BuildContext context) {
    final color = connected ? const Color(0xFF64E0C2) : const Color(0xFFFFBD73);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(30), border: Border.all(color: color.withValues(alpha: .28))),
      child: Row(children: [
        Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 7),
        Text(connected ? 'ONLINE' : 'OFFLINE', style: TextStyle(color: color, fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800)),
      ]),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
    const SizedBox(height: 4),
    Text(subtitle, style: const TextStyle(color: Color(0xFF75859D), fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w700)),
  ]);
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.unit, required this.icon, required this.tint});
  final String label, value, unit;
  final IconData icon;
  final Color tint;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: const Color(0xFF101827), borderRadius: BorderRadius.circular(19), border: Border.all(color: Colors.white.withValues(alpha: .055))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, color: tint, size: 19),
      const SizedBox(height: 14),
      Text(label, style: const TextStyle(color: Color(0xFF8493A9), fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(value, style: const TextStyle(fontSize: 25, height: 1, fontWeight: FontWeight.w800)),
        const SizedBox(width: 5),
        Padding(padding: const EdgeInsets.only(bottom: 2), child: Text(unit, style: const TextStyle(color: Color(0xFF8493A9), fontSize: 8))),
      ]),
    ]),
  );
}

class _ManifestCount extends StatelessWidget {
  const _ManifestCount({required this.label, required this.count});
  final String label;
  final int count;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: Color(0xFF9BAAC1))),
      Text('$count', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF65DCD1))),
    ],
  );
}
