import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_client.dart';

class AdminTelemetryScreen extends StatefulWidget {
  const AdminTelemetryScreen({super.key});
  @override
  State<AdminTelemetryScreen> createState() => _AdminTelemetryScreenState();
}

class _AdminTelemetryScreenState extends State<AdminTelemetryScreen> {
  Map<String, dynamic> _data = {};
  bool _loading = true;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _load();
    _poll = Timer.periodic(const Duration(seconds: 15), (_) => _load());
  }

  @override
  void dispose() { _poll?.cancel(); super.dispose(); }

  Future<void> _load() async {
    final res = await ApiClient.getAny('/admin/telemetry');
    if (mounted) setState(() { if (res is Map) _data = Map<String, dynamic>.from(res); _loading = false; });
  }

  Future<void> _unlockIp(String user, String ip) async {
    final r = await ApiClient.postAny('/admin/unlock-ip', {'username': user, 'ip_address': ip});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${r is Map ? (r['message'] ?? 'IP d\u00e9bloqu\u00e9e') : 'IP d\u00e9bloqu\u00e9e'}')));
    _load();
  }
  Widget _kpi(String label, String val, IconData ic, Color col) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFF1B2E4B), borderRadius: BorderRadius.circular(12), border: Border.all(color: col.withValues(alpha: 0.5))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(ic, color: col, size: 20), const SizedBox(height: 6),
        Text(val, style: TextStyle(color: col, fontSize: 22, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ]),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sessions = (_data['online_sessions'] as List?) ?? [];
    final dls = (_data['recent_downloads'] as List?) ?? [];
    final fblocks = (_data['forum_blocks'] as List?) ?? [];
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A192F),
        cardColor: const Color(0xFF112240),
        listTileTheme: const ListTileThemeData(textColor: Colors.white, subtitleTextStyle: TextStyle(color: Colors.white70, fontSize: 12)),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF0A192F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B2E4B), foregroundColor: Colors.white,
        title: const Text('Console Admin • Live & GitHub', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: [IconButton(icon: const Icon(Icons.refresh, color: Color(0xFFD4AF37)), onPressed: _load)],
      ),
      body: _loading ? const Center(child: CircularProgressIndicator()) : RefreshIndicator(
        onRefresh: _load,
        child: ListView(padding: const EdgeInsets.all(14), children: [
          Row(children: [
            _kpi('En ligne (2 min)', '${_data['online_count'] ?? 0}', Icons.sensors, const Color(0xFF4ADE80)),
            const SizedBox(width: 8),
            _kpi('Total GitHub DL', '${_data['total_downloads'] ?? 0}', Icons.download_rounded, const Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            _kpi('DL Aujourd\'hui', '${_data['today_downloads'] ?? 0}', Icons.today, Colors.lightBlueAccent),
          ]),
          const SizedBox(height: 16),
          const Text('🟢 Internautes connectés en direct (fenêtre 2 min)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFD4AF37))),
          const SizedBox(height: 6),
          if (sessions.isEmpty) const Card(color: const Color(0xFF112240), child: Padding(padding: EdgeInsets.all(14), child: Text('Aucune session active dans les 2 dernières minutes.')))
          else ...sessions.map((s) => Card(color: const Color(0xFF112240), child: ListTile(
            dense: true, minLeadingWidth: 16, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2), leading: const Icon(Icons.circle, color: Colors.green, size: 12),
            title: Text('${s['username'] ?? 'Invité'} (${s['role'] ?? 'visitor'})', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Page: ${s['page']} • ${s['platform']} • IP: ${s['ip_address']}'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('${s['last_seen']}'.split(' ').last, style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
                      const SizedBox(width: 6),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFD4AF37), side: const BorderSide(color: Color(0xFFD4AF37)), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), minimumSize: Size.zero),
                        onPressed: () => _unlockIp('${s['username'] ?? ''}', '${s['ip_address'] ?? ''}'),
                        child: const Text('D\u00e9bloquer IP', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                      ),
                    ]),
          ))),
          const SizedBox(height: 16),
          const Text('📥 Derniers téléchargements (GitHub Releases)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFFD4AF37))),
          const SizedBox(height: 6),
          if (dls.isEmpty) const Card(color: const Color(0xFF112240), child: Padding(padding: EdgeInsets.all(14), child: Text('Aucun téléchargement enregistré.')))
          else ...dls.map((d) => Card(color: const Color(0xFF112240), child: ListTile(
            dense: true, leading: const Icon(Icons.file_download_done, color: Color(0xFFD4AF37)),
            title: Text('${d['platform']} • ${d['source']}', style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('User: ${(d['username'] ?? '').toString().isEmpty ? 'Anonyme' : d['username']} • IP: ${d['ip_address']}'),
            trailing: Text('${d['ts']}', style: const TextStyle(fontSize: 10.5, color: Colors.white70)),
          ))) ]),
      ),
      ),
    );
  }
}
